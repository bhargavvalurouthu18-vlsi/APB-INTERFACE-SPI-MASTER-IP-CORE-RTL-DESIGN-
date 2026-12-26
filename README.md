# APB Interface SPI Master IP Core RTL Design

## 1. Project Overview

This project focuses on the RTL design and implementation of an SPI Master IP Core integrated with an AMBA APB3 slave interface using Verilog HDL.

The APB3 interface allows a processor to configure and control the SPI Master through memory-mapped registers. The SPI Master handles serial data transmission and reception with external SPI peripherals.
```mermaid
flowchart TD
    A[Processor] --> B[AXI / AHB Bus]
    B --> C[AXI-to-APB Bridge]
    C --> D[APB3 Slave Interface]
    D --> E[APB SPI Controller]
    E --> F[Serial Clock Generator]
    E --> G[SPI Shift Register]
    E --> H[Slave Select Control]
    F --> I[SPI Peripheral]
    G <--> I
    H --> I
        H --> I
```

## 2. Project Features

- APB3 slave interface.
- SPI Master implementation.
- 8-bit serial data transfer.
- Run, Wait and Stop operating modes.
- Programmable serial clock generation.
- SPI slave selection control.
- Memory-mapped SPI configuration and status registers.
- Modular RTL architecture.

## 3. RTL Module Description

The design consists of the following Verilog modules:

| Module Name | Description |
|---|---|
| `serial_clk` | Serial clock generation. |
| `spi_shift_reg` | Serial data shifting for SPI communication. |
| `apb_slave_interface` | APB3 slave interface handling. |
| `apb_slave_select_control` | SPI slave selection control. |
| `apb_spi_controller` | Top-level SPI Master controller integration. |

## 4. Register Description

The SPI Master uses the following registers:

- **CR1** – Control Register 1
- **CR2** – Control Register 2
- **SR** – Status Register
- **BR** – Baud Rate Register
- **DR** – Data Register

These registers are used for SPI configuration, communication control, status monitoring and data handling.

## 5. Design and Verification Tools

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Notepad++ | RTL code development |
| ModelSim | Functional simulation and verification |
| Lint | RTL checking and analysis |
| Synopsys Design Compiler | Logic synthesis |
| TCL | Synthesis flow scripting |

## 6. Implementation Flow

1. RTL design using Verilog HDL.
2. Functional simulation using ModelSim.
3. RTL lint checking.
4. Logic synthesis using Synopsys Design Compiler.
5. TCL scripting for synthesis flow execution.
6. Generation and review of the final synthesized schematic.

**Note:** The synthesis TCL scripts and final schematic were generated and maintained on the institution's server.

## 7. Project Directory Structure

```text
APB-INTERFACE-SPI-MASTER-IP-CORE
│
├── RTL
│   ├── serial_clk
│   ├── spi_shift_reg
│   ├── apb_slave_interface
│   ├── apb_slave_select_control
│   └── apb_spi_controller
│
├── SIM
│
├── TB
│
└── README.md
```

## 8. Project Status

RTL design, functional simulation, lint checking and synthesis activities were carried out as part of this project.
