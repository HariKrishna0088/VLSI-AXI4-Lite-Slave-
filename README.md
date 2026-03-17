<p align="center">
  <img src="https://img.shields.io/badge/Language-Verilog-blue?style=for-the-badge" alt="Verilog"/>
  <img src="https://img.shields.io/badge/Protocol-AXI4--Lite-darkred?style=for-the-badge" alt="AXI4-Lite"/>
  <img src="https://img.shields.io/badge/Standard-ARM%20AMBA-green?style=for-the-badge" alt="AMBA"/>
  <img src="https://img.shields.io/badge/Must_Know-SoC_Design-critical?style=for-the-badge" alt="SoC"/>
</p>

# 🔌 AXI4-Lite Slave Interface — Verilog HDL

> A synthesizable AXI4-Lite slave implementing the ARM AMBA bus protocol with 5-channel handshaking, memory-mapped register bank, byte-strobe support, and comprehensive testbench — **the #1 most asked VLSI IP in SoC design interviews**.

---

## 🔍 Overview

**AXI4-Lite** is the industry-standard on-chip bus interface used in **every modern ARM-based SoC**. It is a simplified version of AXI4, designed for simple memory-mapped register access — the backbone of peripheral integration in chip design (Xilinx Vivado, Synopsys, Cadence).

### Key Highlights
- 🏭 **ARM AMBA Standard** — Industry's most-used on-chip bus protocol
- 📡 **5-Channel Design** — AW, W, B (write) + AR, R (read)
- 🤝 **Full Handshaking** — VALID/READY protocol on all channels
- 🔧 **Byte Strobes** — Per-byte write enable (WSTRB)
- 📋 **4 Registers** — Memory-mapped register bank with direct output ports
- ✅ **14 Test Cases** — Writes, reads, byte strobes, overwrites
- 📊 **VCD Waveform** — Full AXI protocol timing visualization

---

## 🏗️ Architecture

```
           AXI4-Lite Bus Master
                │
    ┌───────────┼───────────────────────────────┐
    │           │   AXI4-LITE SLAVE             │
    │   ┌───────┴───────┐                       │
    │   │ Write Address │  AW Channel           │
    │   │ (AWADDR,      │──────────┐            │
    │   │  AWVALID,     │          │            │
    │   │  AWREADY)     │          ▼            │
    │   └───────────────┘    ┌──────────┐       │
    │   ┌───────────────┐    │ Register │       │
    │   │ Write Data    │    │ Bank     │       │
    │   │ (WDATA, WSTRB,│───►│          │       │
    │   │  WVALID,      │    │ REG0     │───────┤──► reg0_out
    │   │  WREADY)      │    │ REG1     │───────┤──► reg1_out
    │   └───────────────┘    │ REG2     │───────┤──► reg2_out
    │   ┌───────────────┐    │ REG3     │───────┤──► reg3_out
    │   │ Write Response│◄───│          │       │
    │   │ (BRESP,       │    └──────────┘       │
    │   │  BVALID,      │          ▲            │
    │   │  BREADY)      │          │            │
    │   └───────────────┘          │            │
    │   ┌───────────────┐    ┌─────┴──────┐    │
    │   │ Read Address  │    │ Read Data   │    │
    │   │ (ARADDR,      │───►│ (RDATA,     │    │
    │   │  ARVALID,     │    │  RRESP,     │    │
    │   │  ARREADY)     │    │  RVALID,    │    │
    │   └───────────────┘    │  RREADY)    │    │
    │                        └────────────┘    │
    └──────────────────────────────────────────┘
```

---

## 📋 Register Map

| Address | Register | Access | Description |
|:-------:|:--------:|:------:|:------------|
| `0x00` | REG0 | R/W | Control Register |
| `0x04` | REG1 | R/W | Status Register |
| `0x08` | REG2 | R/W | Data Register 0 |
| `0x0C` | REG3 | R/W | Data Register 1 |

---

## 📡 AXI4-Lite Handshake Protocol

```
              VALID ────────────┐  ┌────────── Transfer
                                │  │           occurs here
                                ▼  ▼
         ┌──────────────────────┐  ┌──────
VALID    │                      │  │
         ┘                      └──┘

         ┌──────┐
READY    │      │
         ┘      └──────────────────────────

              ↑
              │
         Both HIGH = Handshake complete
```

---

## 📁 File Structure

```
VLSI-AXI4-Lite-Slave/
├── src/
│   └── axi4_lite_slave.v       # AXI4-Lite Slave module
├── testbench/
│   └── axi4_lite_slave_tb.v    # Comprehensive testbench
├── docs/
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 Simulation Guide

```bash
iverilog -o axi_sim src/axi4_lite_slave.v testbench/axi4_lite_slave_tb.v
vvp axi_sim
gtkwave axi4_lite_slave_tb.vcd
```

### Expected Output

```
================================================================
   AXI4-LITE SLAVE INTERFACE TESTBENCH
   Author: Daggolu Hari Krishna
================================================================

--- Verify Reset Values ---
[PASS] Test 1: REG0 reset value      | Value=0x00000000
...
--- Write Transactions ---
[PASS] Test 5: Write REG0            | Value=0xdeadbeef
...
--- Byte Strobe Tests ---
[PASS] Test 13: Byte strobe [0]      | Value=0xdeadbeff
...
================================================================
  TEST SUMMARY: 14 PASSED, 0 FAILED out of 14 tests
================================================================
  >>> ALL TESTS PASSED! <<<
```

---

## 💡 Why This Matters for Your Career

> **Every VLSI design interview for SoC companies (Qualcomm, Intel, AMD, Samsung, Texas Instruments, Broadcom) asks about AXI protocol.** Having a working implementation on GitHub demonstrates practical understanding beyond textbook knowledge.

### Where AXI4-Lite is Used
- 🏭 **Xilinx Vivado Custom IP** — Every custom peripheral uses AXI4-Lite
- 🔧 **SoC Register Access** — CPU ↔ Peripheral communication
- 📊 **Control/Status Registers** — Configuration interfaces for IP cores
- 🔌 **FPGA System Integration** — Connecting custom logic to ARM/MicroBlaze processors

---

## 👨‍💻 Author

**Daggolu Hari Krishna** — B.Tech ECE | JNTUA College of Engineering, Kalikiri

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?style=flat-square&logo=linkedin)](https://linkedin.com/in/harikrishnadaggolu)
[![GitHub](https://img.shields.io/badge/GitHub-HariKrishna0088-black?style=flat-square&logo=github)](https://github.com/HariKrishna0088)

---

<p align="center">⭐ Star this repo if you found it useful! ⭐</p>
