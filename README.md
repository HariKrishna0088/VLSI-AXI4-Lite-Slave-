<p align="center">
  <img src="https://img.shields.io/badge/Language-Verilog-blue?style=for-the-badge" alt="Verilog"/>
  <img src="https://img.shields.io/badge/Protocol-AXI4--Lite-darkred?style=for-the-badge" alt="AXI4-Lite"/>
  <img src="https://img.shields.io/badge/Standard-ARM%20AMBA-green?style=for-the-badge" alt="AMBA"/>
  <img src="https://img.shields.io/badge/Must_Know-SoC_Design-critical?style=for-the-badge" alt="SoC"/>
</p>

# ðŸ”Œ AXI4-Lite Slave Interface â€” Verilog HDL

> A synthesizable AXI4-Lite slave implementing the ARM AMBA bus protocol with 5-channel handshaking, memory-mapped register bank, byte-strobe support, and comprehensive testbench â€” **the #1 most asked VLSI IP in SoC design interviews**.

---

## ðŸ” Overview

**AXI4-Lite** is the industry-standard on-chip bus interface used in **every modern ARM-based SoC**. It is a simplified version of AXI4, designed for simple memory-mapped register access â€” the backbone of peripheral integration in chip design (Xilinx Vivado, Synopsys, Cadence).

### Key Highlights
- ðŸ­ **ARM AMBA Standard** â€” Industry's most-used on-chip bus protocol
- ðŸ“¡ **5-Channel Design** â€” AW, W, B (write) + AR, R (read)
- ðŸ¤ **Full Handshaking** â€” VALID/READY protocol on all channels
- ðŸ”§ **Byte Strobes** â€” Per-byte write enable (WSTRB)
- ðŸ“‹ **4 Registers** â€” Memory-mapped register bank with direct output ports
- âœ… **14 Test Cases** â€” Writes, reads, byte strobes, overwrites
- ðŸ“Š **VCD Waveform** â€” Full AXI protocol timing visualization

---

## ðŸ—ï¸ Architecture

```
           AXI4-Lite Bus Master
                â”‚
    â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”¼â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
    â”‚           â”‚   AXI4-LITE SLAVE             â”‚
    â”‚   â”Œâ”€â”€â”€â”€â”€â”€â”€â”´â”€â”€â”€â”€â”€â”€â”€â”                       â”‚
    â”‚   â”‚ Write Address â”‚  AW Channel           â”‚
    â”‚   â”‚ (AWADDR,      â”‚â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”            â”‚
    â”‚   â”‚  AWVALID,     â”‚          â”‚            â”‚
    â”‚   â”‚  AWREADY)     â”‚          â–¼            â”‚
    â”‚   â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜    â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”       â”‚
    â”‚   â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”    â”‚ Register â”‚       â”‚
    â”‚   â”‚ Write Data    â”‚    â”‚ Bank     â”‚       â”‚
    â”‚   â”‚ (WDATA, WSTRB,â”‚â”€â”€â”€â–ºâ”‚          â”‚       â”‚
    â”‚   â”‚  WVALID,      â”‚    â”‚ REG0     â”‚â”€â”€â”€â”€â”€â”€â”€â”¤â”€â”€â–º reg0_out
    â”‚   â”‚  WREADY)      â”‚    â”‚ REG1     â”‚â”€â”€â”€â”€â”€â”€â”€â”¤â”€â”€â–º reg1_out
    â”‚   â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜    â”‚ REG2     â”‚â”€â”€â”€â”€â”€â”€â”€â”¤â”€â”€â–º reg2_out
    â”‚   â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”    â”‚ REG3     â”‚â”€â”€â”€â”€â”€â”€â”€â”¤â”€â”€â–º reg3_out
    â”‚   â”‚ Write Responseâ”‚â—„â”€â”€â”€â”‚          â”‚       â”‚
    â”‚   â”‚ (BRESP,       â”‚    â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜       â”‚
    â”‚   â”‚  BVALID,      â”‚          â–²            â”‚
    â”‚   â”‚  BREADY)      â”‚          â”‚            â”‚
    â”‚   â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜          â”‚            â”‚
    â”‚   â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”    â”Œâ”€â”€â”€â”€â”€â”´â”€â”€â”€â”€â”€â”€â”    â”‚
    â”‚   â”‚ Read Address  â”‚    â”‚ Read Data   â”‚    â”‚
    â”‚   â”‚ (ARADDR,      â”‚â”€â”€â”€â–ºâ”‚ (RDATA,     â”‚    â”‚
    â”‚   â”‚  ARVALID,     â”‚    â”‚  RRESP,     â”‚    â”‚
    â”‚   â”‚  ARREADY)     â”‚    â”‚  RVALID,    â”‚    â”‚
    â”‚   â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜    â”‚  RREADY)    â”‚    â”‚
    â”‚                        â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜    â”‚
    â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
```

---

## ðŸ“‹ Register Map

| Address | Register | Access | Description |
|:-------:|:--------:|:------:|:------------|
| `0x00` | REG0 | R/W | Control Register |
| `0x04` | REG1 | R/W | Status Register |
| `0x08` | REG2 | R/W | Data Register 0 |
| `0x0C` | REG3 | R/W | Data Register 1 |

---

## ðŸ“¡ AXI4-Lite Handshake Protocol

```
              VALID â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”  â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ Transfer
                                â”‚  â”‚           occurs here
                                â–¼  â–¼
         â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”  â”Œâ”€â”€â”€â”€â”€â”€
VALID    â”‚                      â”‚  â”‚
         â”˜                      â””â”€â”€â”˜

         â”Œâ”€â”€â”€â”€â”€â”€â”
READY    â”‚      â”‚
         â”˜      â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              â†‘
              â”‚
         Both HIGH = Handshake complete
```

---

## ðŸ“ File Structure

```
VLSI-AXI4-Lite-Slave/
â”œâ”€â”€ src/
â”‚   â””â”€â”€ axi4_lite_slave.v       # AXI4-Lite Slave module
â”œâ”€â”€ testbench/
â”‚   â””â”€â”€ axi4_lite_slave_tb.v    # Comprehensive testbench
â”œâ”€â”€ docs/
â”œâ”€â”€ .gitignore
â”œâ”€â”€ LICENSE
â””â”€â”€ README.md
```

---

## ðŸš€ Simulation Guide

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

## ðŸ’¡ Why This Matters for Your Career

> **Every VLSI design interview for SoC companies (Qualcomm, Intel, AMD, Samsung, Texas Instruments, Broadcom) asks about AXI protocol.** Having a working implementation on GitHub demonstrates practical understanding beyond textbook knowledge.

### Where AXI4-Lite is Used
- ðŸ­ **Xilinx Vivado Custom IP** â€” Every custom peripheral uses AXI4-Lite
- ðŸ”§ **SoC Register Access** â€” CPU â†” Peripheral communication
- ðŸ“Š **Control/Status Registers** â€” Configuration interfaces for IP cores
- ðŸ”Œ **FPGA System Integration** â€” Connecting custom logic to ARM/MicroBlaze processors

---

## ðŸ‘¨â€ðŸ’» Author

**Daggolu Hari Krishna** â€” B.Tech ECE | JNTUA College of Engineering, Kalikiri

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/contacthari88/)
[![GitHub](https://img.shields.io/badge/GitHub-HariKrishna0088-black?style=flat-square&logo=github)](https://github.com/HariKrishna0088)

---

<p align="center">â­ Star this repo if you found it useful! â­</p>
