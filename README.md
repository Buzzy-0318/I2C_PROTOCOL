# I²C Protocol Implementation in SystemVerilog

## Overview

This project presents a synthesizable Register Transfer Level (RTL) implementation of the **Inter-Integrated Circuit (I²C)** protocol using **SystemVerilog**. The design demonstrates the fundamental operation of I²C communication through a parameterized **Single Master – Single Slave** architecture supporting byte-level data transfer.

The implementation focuses on understanding the I²C protocol, finite state machine (FSM) design, serial communication, open-drain bus operation, and RTL verification. The project follows a modular hardware design methodology by separating the **control path (FSM)** from the **datapath**, making the design scalable and easy to understand.

---

# Project Objectives

- Implement the I²C protocol in synthesizable SystemVerilog.
- Design a parameterized I²C Master controller.
- Design a compatible I²C Slave.
- Understand open-drain bus communication.
- Implement START and STOP conditions.
- Perform address-based slave selection.
- Support ACK/NACK detection.
- Develop a self-checking verification environment.

---

# Features

- Parameterized Data Width
- Parameterized Slave Address Width
- Configurable Clock Divider
- Single Master Architecture
- Single Slave Architecture
- Open-Drain SDA Implementation
- Synchronous SCL Generation
- START Condition Generation
- STOP Condition Generation
- Address Transmission
- Read / Write Bit Support
- ACK/NACK Detection
- FSM-Based Controller
- Modular Datapath Design
- Self-Checking SystemVerilog Testbench

---

# Protocol Overview

The Inter-Integrated Circuit (I²C) protocol is a synchronous serial communication protocol developed by Philips (now NXP). It uses only two communication lines:

| Signal | Description |
|---------|-------------|
| SDA | Serial Data Line |
| SCL | Serial Clock Line |

Unlike SPI, I²C uses **device addressing** instead of dedicated chip-select lines, allowing multiple devices to share the same communication bus.

---

# Transaction Format

A standard write transaction implemented in this project follows the sequence:

```
START

↓

7-bit Slave Address

↓

R/W Bit

↓

ACK

↓

8-bit Data

↓

ACK

↓

STOP
```

---

# Master Architecture

The I²C Master is responsible for initiating communication and generating the serial clock.

### Major Components

- Finite State Machine (FSM)
- Clock Divider
- Address Register
- Transmit Shift Register
- Receive Shift Register
- Bit Counter
- SDA Open-Drain Driver
- ACK Detection Logic

---

# Master FSM

```
                 start

                   │

                   ▼

             +-----------+
             |   IDLE    |
             +-----------+
                   │
                   ▼
             +-----------+
             |  START    |
             +-----------+
                   │
                   ▼
             +-----------+
             | ADDRESS   |
             +-----------+
                   │
                   ▼
             +---------------+
             | ADDRESS_ACK   |
             +---------------+
                   │
                   ▼
             +-----------+
             |   DATA    |
             +-----------+
                   │
                   ▼
             +-----------+
             | DATA_ACK  |
             +-----------+
                   │
                   ▼
             +-----------+
             |   STOP    |
             +-----------+
                   │
                   ▼
             +-----------+
             |   DONE    |
             +-----------+
                   │
                   ▼
             +-----------+
             |   IDLE    |
             +-----------+
```

---

# Slave Architecture

The Slave monitors the shared bus and responds when its configured address matches the address transmitted by the Master.

The Slave performs:

- Address Detection
- ACK Generation
- Data Reception
- Data Transmission
- Transaction Completion

---

# Open-Drain Bus

Unlike UART or SPI, I²C uses an open-drain communication scheme.

```
             Pull-Up
                |
                |
SDA -----------------------------
      |                    |
   Master               Slave
```

Devices **never drive the line HIGH**.

They either:

- Pull SDA LOW
- Release SDA (High-Impedance)

The pull-up resistor returns the line to logic HIGH.

---

# Parameterization

The design can be configured using the following parameters:

```systemverilog
parameter DATA_WIDTH = 8;
parameter ADDR_WIDTH = 7;
parameter CLOCK_DIV  = 250;
```

---

# Verification

A self-checking SystemVerilog testbench verifies the design.

### Testbench Features

- Clock Generation
- Reset Generation
- Slave Bus Model
- Open-Drain SDA Modeling
- ACK Generation
- NACK Generation
- Automatic Write Transactions
- PASS/FAIL Reporting
- Waveform Generation

---

# Simulation Flow

```
Reset

↓

Generate START

↓

Transmit Address

↓

Receive ACK

↓

Transmit Data

↓

Receive ACK

↓

Generate STOP

↓

Transaction Complete
```

---


# Tools Used

| Category | Tool |
|----------|------|
| HDL | SystemVerilog |
| Simulator | Icarus Verilog |
| Waveform Viewer | GTKWave |
| Online IDE | EDA Playground |

---

# Learning Outcomes

This project demonstrates practical understanding of:

- I²C Bus Protocol
- Serial Communication
- Open-Drain Interfaces
- Finite State Machine Design
- Shift Register Design
- Clock Divider Implementation
- RTL Design Methodology
- Controller-Datapath Separation
- Self-Checking Verification
- Digital Hardware Debugging

---

# Future Enhancements

Potential improvements include:

- Multi-byte Data Transfer
- Repeated START Support
- Multiple Slave Support
- Clock Stretching
- Multi-Master Arbitration
- 10-bit Addressing
- Burst Read/Write Transactions
- FIFO-Based Buffers
- SystemVerilog Assertions (SVA)
- UVM Verification Environment

---

# Author

**Katta Karthikeya**

B.Tech – Electronics and Communication Engineering

PDPM Indian Institute of Information Technology, Design and Manufacturing (IIITDM), Jabalpur

---

## Note

This project was developed as part of an RTL Design Handbook to gain practical experience in implementing industry-standard communication protocols using synthesizable SystemVerilog RTL and modern digital verification techniques.
