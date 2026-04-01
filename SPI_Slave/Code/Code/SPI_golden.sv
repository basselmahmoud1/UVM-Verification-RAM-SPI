module SPI_gld (SPI_if.gld SPIIF);
import SPI_shared_pkg::*;


reg [3:0] counter;
reg Recieved_address;

state_e  cs, ns;

// State Memory
always @(posedge SPIIF.clk) begin
    if (~SPIIF.rst_n) begin
        cs <= IDLE;
    end
    else begin
        cs <= ns;
    end
end

// Next State Logic
always @(*) begin
    case (cs)
        IDLE : begin
            if (SPIIF.SS_n)
                ns = IDLE;
            else
                ns = CHK_CMD;
        end
        WRITE : begin
            if (SPIIF.SS_n)
                ns = IDLE;
            else
                ns = WRITE;
        end
        CHK_CMD : begin
            if (SPIIF.SS_n)
                ns = IDLE;
            else begin
                if (~SPIIF.MOSI)
                    ns = WRITE;
                else begin
                    if (Recieved_address)
                        ns = READ_DATA;
                    else
                        ns = READ_ADD;
                end
            end
        end
        READ_ADD : begin
            if (SPIIF.SS_n)
                ns = IDLE;
            else
                ns = READ_ADD;
        end
        READ_DATA : begin
            if (SPIIF.SS_n)
                ns = IDLE;
            else
                ns = READ_DATA;
        end
    endcase
end

// Ouput Logic
always @(posedge SPIIF.clk) begin
    if (~SPIIF.rst_n) begin
        SPIIF.rx_data_gld <= 0;
        SPIIF.rx_valid_gld <= 0;
        Recieved_address <= 0;
        SPIIF.MISO_gld <= 0;
        counter <= 0;
    end
    else begin
        case (cs)
            IDLE : begin
                SPIIF.rx_valid_gld <= 0;
            end
            CHK_CMD : begin
                counter <= 10;
            end
            WRITE : begin
                // Data is Ready to be Sent
                if (counter > 0) begin
                    SPIIF.rx_data_gld[counter-1] <= SPIIF.MOSI;
                    counter <= counter - 1;
                end
                else begin
                    SPIIF.rx_valid_gld <= 1;
                end
            end
            READ_ADD : begin
                // Send Read Address
                if (counter > 0) begin
                    SPIIF.rx_data_gld[counter-1] <= SPIIF.MOSI;
                    counter <= counter - 1;
                end
                else begin
                    SPIIF.rx_valid_gld <= 1;
                    // Next Time a Read Command will be Sent
                    Recieved_address <= 1;
                end
            end
            READ_DATA : begin
                if (SPIIF.tx_valid) begin
                    SPIIF.rx_valid_gld <= 0;
                    // Read Data
                    if (counter == 0)
                        Recieved_address <= 0;
                    else begin
                        SPIIF.MISO_gld <= SPIIF.tx_data[counter-1];
                        counter <= counter - 1;
                    end
                end
                // Ask to read the Data
                else begin
                    // Send Data Read Request to RAM
                    if (counter > 0) begin
                        SPIIF.rx_data_gld[counter-1] <= SPIIF.MOSI;
                        counter <= counter - 1;
                    end
                    // Read the Data From the RAM
                    else begin
                        SPIIF.rx_valid_gld <= 1;
                        // It Should be 8 but we have one clock cycle to wait SPIIF.tx_valid = 1 after rx_valid = 1 by 1 clk cycle
                        counter <= 9;
                    end
                end
            end
        endcase
    end
end

endmodule
// parameter IDLE      = 3'b000;
// parameter WRITE     = 3'b001;
// parameter CHK_CMD   = 3'b010;
// parameter READ_ADD  = 3'b011;
// parameter READ_DATA = 3'b100;

// input MOSI, clk, rst_n, SS_n, tx_valid;
// input [7:0] tx_data;
// output reg [9:0] SPIIF.rx_data_gld;
// output reg SPIIF.rx_valid_gld, MISO;