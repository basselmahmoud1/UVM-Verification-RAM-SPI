
import uvm_pkg::*;
`include "uvm_macros.svh"
import SPI_test_pkg::*;

module top();
  // Clock generation
  bit clk ; 
  initial begin
    clk = 0 ;
    forever begin
      #1; clk = ~clk ; 
    end
  end
  // Instantiate the interface and DUT
  SPI_if SPIIF (clk);
  SLAVE SPI_SLAVE (SPIIF);
  SPI_gld GLD (SPIIF);
    
  // Bind assertions module to SPI design unit (adjust instance path as needed)
  bind SPI_SLAVE SPI_assertions SPI_ASSERT (SPIIF);

  // run test using run_test task
  initial begin
    uvm_config_db#(virtual SPI_if)::set(null,"uvm_test_top","SPI_IF",SPIIF);
    run_test("SPI_test");
  end
endmodule