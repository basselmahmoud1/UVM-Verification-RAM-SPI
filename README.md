# UVM Verification Project — RAM & SPI Slave with Wrapper Integration

A complete **Universal Verification Methodology (UVM)** testbench implementation verifying three design units:

- 🧠 **RAM** — A synchronous 8-bit memory with address/data command protocol
- 📡 **SPI Slave** — A Serial Peripheral Interface slave with full FSM verification
- 🔗 **Wrapper** — An integrated system combining SPI Slave ↔ RAM with a unified UVM environment

---

## 📁 Project Structure

```
Modified_compressed/
│
├── RAM/
│   ├── Codes/                   # RAM UVM testbench source files
│   │   ├── RAM.sv               # DUT: Synchronous RAM
│   │   ├── ram_if.sv            # Interface
│   │   ├── ram_sequence_item.sv # Transaction item with constraints
│   │   ├── ram_sequence.sv      # Test sequences (write-only, read-only, read-write)
│   │   ├── ram_sequencer.sv     # Sequencer
│   │   ├── ram_driver.sv        # Driver
│   │   ├── ram_monitor.sv       # Monitor
│   │   ├── ram_agent.sv         # Agent
│   │   ├── ram_scoreboard.sv    # Self-checking scoreboard
│   │   ├── ram_coverage_collector.sv  # Functional coverage
│   │   ├── Ram_golden.sv        # Golden reference model
│   │   ├── ram_SVA.sv           # SystemVerilog Assertions
│   │   ├── ram_env.sv           # UVM Environment
│   │   ├── ram_test.sv          # UVM Test
│   │   ├── ram_Top.sv           # Top-level testbench
│   │   ├── shared_package.sv    # Shared parameters/types
│   │   ├── ram_config.sv        # Configuration object
│   │   ├── run.do               # ModelSim/QuestaSim simulation script
│   │   └── wave.do              # Waveform configuration
│   └── Documents/
│       ├── RAM.docx             # Design & verification documentation
│       ├── RAM.pdf              # PDF version
│       └── Verification_plan.xlsx  # Verification plan spreadsheet
│
├── SPI_Slave/
│   └── Code/
│       ├── Code/                # SPI UVM testbench source files
│       │   ├── SPI_slave.sv     # DUT: SPI Slave FSM
│       │   ├── SPI_if.sv        # Interface
│       │   ├── SPI_sequence_item.sv  # Transaction item
│       │   ├── SPI_sequence.sv  # Test sequences
│       │   ├── SPI_sequencer.sv # Sequencer
│       │   ├── SPI_driver.sv    # Driver
│       │   ├── SPI_monitor.sv   # Monitor
│       │   ├── SPI_agent.sv     # Agent
│       │   ├── SPI_scoreboard.sv # Self-checking scoreboard
│       │   ├── SPI_coverage.sv  # Functional coverage (cross-coverage)
│       │   ├── SPI_golden.sv    # Golden reference model
│       │   ├── SPI_assertions.sv # SVA: protocol checks
│       │   ├── SPI_env.sv       # UVM Environment
│       │   ├── SPI_test.sv      # UVM Test
│       │   ├── top.sv           # Top-level testbench
│       │   ├── SPI_shared_pkg.sv # Shared enums/types
│       │   ├── SPI_config.sv    # Configuration object
│       │   ├── src_files.list   # Compilation file list
│       │   ├── run.do           # Simulation script
│       │   └── wave.do          # Waveform configuration
│       ├── Documentation/
│       │   ├── SPI_verification.pdf
│       │   └── Verification_Plan_SPI_SLAVE.xlsx
│       └── Reports/
│           ├── assertions_coverage_report.txt     # 100% assertion coverage
│           ├── code_coverage_report.txt           # Code coverage results
│           ├── functional_coverage_report.txt     # Functional coverage results
│           └── spi_slave_assertions_coverage_report.txt
│
├── Wrapper/                     # Integrated SPI + RAM UVM testbench
│   ├── SPI_slave.sv / RAM.sv    # DUTs
│   ├── SPI_wrapper.sv           # Wrapper module
│   ├── SPI_wrapper_golden.sv    # Wrapper golden model
│   ├── wrapper_if.sv            # Unified interface
│   ├── wrapper_sequence_item.sv # Combined transaction item
│   ├── wrapper_sequence.sv      # Integration sequences
│   ├── wrapper_agent.sv         # Wrapper agent
│   ├── wrapper_driver.sv        # Driver for wrapper
│   ├── wrapper_monitor.sv       # Monitor
│   ├── wrapper_scoreboard.sv    # Integration scoreboard
│   ├── wrapper_assertions.sv    # SVA for wrapper
│   ├── wrapper_env.sv           # Full integration environment
│   ├── wrapper_test.sv          # Integration test
│   ├── top.sv                   # Wrapper top with multiple interfaces
│   ├── run.do                   # Simulation script
│   └── wave.do                  # Waveform configuration
│
└── Bassel_Mahmoud_Project_2.pdf  # Full project report
```

---

## 🧩 Design Units

### 1. RAM
A synchronous 8-bit RAM controlled via a 10-bit command bus:

| `din[9:8]` | Operation       |
|-----------|-----------------|
| `2'b00`   | Write Address   |
| `2'b01`   | Write Data      |
| `2'b10`   | Read Address    |
| `2'b11`   | Read Data       |

- Clock-synchronous with active-low reset (`rst_n`)
- `rx_valid` gates all commands
- `tx_valid` asserted only on read data output

### 2. SPI Slave
A full-duplex SPI Slave implementing a custom 5-state FSM:

| State       | Description                         |
|-------------|-------------------------------------|
| `IDLE`      | Waiting for SS_n low                |
| `CHK_CMD`   | Sampling first 3 MOSI bits (command)|
| `WRITE`     | Receiving 8-bit write data          |
| `READ_ADD`  | Receiving 8-bit read address        |
| `READ_DATA` | Shifting out MISO data              |

- Supports 4 operations: Write Address, Write Data, Read Address, Read Data
- Serial-to-parallel and parallel-to-serial conversion
- MISO output on read data operations

### 3. Wrapper (Integration)
Connects SPI Slave output (`rx_data`, `rx_valid`) directly to RAM input (`din`, `rx_valid`), forming an SPI-controlled memory system. A unified UVM environment drives the wrapper interface and monitors all three internal interfaces simultaneously.

---

## 🔬 UVM Testbench Architecture

Each sub-project follows the standard UVM layered architecture:

```
UVM Test
  └── UVM Environment
        ├── Agent
        │     ├── Sequencer
        │     ├── Driver        ──→ DUT Interface
        │     └── Monitor       ←── DUT Interface
        ├── Scoreboard          (Golden model comparison)
        └── Coverage Collector  (Functional coverage groups)
```

### Verification Features

| Feature                  | RAM | SPI | Wrapper |
|--------------------------|-----|-----|---------|
| Constrained-random stimulus | ✅ | ✅ | ✅ |
| Self-checking scoreboard    | ✅ | ✅ | ✅ |
| Golden reference model      | ✅ | ✅ | ✅ |
| Functional coverage         | ✅ | ✅ | ✅ |
| SVA assertions              | ✅ | ✅ | ✅ |
| Multiple test sequences     | ✅ | ✅ | ✅ |
| UVM config DB               | ✅ | ✅ | ✅ |

---

## 📊 Coverage Results (SPI Slave)

| Coverage Type        | Result   |
|----------------------|----------|
| Assertion Coverage   | **100%** |
| Functional Coverage  | See `functional_coverage_report.txt` |
| Code Coverage        | See `code_coverage_report.txt` |

---

## 🚀 Running Simulations

All sub-projects use **ModelSim / QuestaSim**. To simulate:

### RAM
```tcl
cd RAM/Codes
vsim -do run.do
```

### SPI Slave
```tcl
cd SPI_Slave/Code/Code
vsim -do run.do
```

### Wrapper
```tcl
cd Wrapper
vsim -do run.do
```

The `run.do` scripts handle:
- Library creation (`vlib work`)
- Compilation with coverage flags (`vlog -f src_files.list +cover`)
- Simulation launch with UVM (`vsim ... -uvmcontrol=all`)
- Coverage database save

---

## 🛠 Requirements

- **Simulator:** ModelSim / QuestaSim (with UVM support)
- **Language:** SystemVerilog (IEEE 1800-2012 or later)
- **Methodology:** UVM 1.2

---

## 👤 Author

**Bassel Mahmoud**  
Digital Verification Engineer  
Project 2 — UVM-Based Functional Verification

---

## 📄 License

This project is for academic and educational purposes.