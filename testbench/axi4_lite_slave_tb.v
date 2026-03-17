//=============================================================================
// Testbench: axi4_lite_slave_tb
// Description: Comprehensive testbench for AXI4-Lite Slave Interface
// Author: Daggolu Hari Krishna
//
// Tests write transactions, read-back verification, byte strobes,
// and sequential register access.
//=============================================================================

`timescale 1ns / 1ps

module axi4_lite_slave_tb;

    parameter ADDR_WIDTH = 4;
    parameter DATA_WIDTH = 32;
    parameter CLK_PERIOD = 10;

    reg                     aclk;
    reg                     aresetn;

    // Write Address
    reg  [ADDR_WIDTH-1:0]   s_axi_awaddr;
    reg                     s_axi_awvalid;
    wire                    s_axi_awready;

    // Write Data
    reg  [DATA_WIDTH-1:0]   s_axi_wdata;
    reg  [DATA_WIDTH/8-1:0] s_axi_wstrb;
    reg                     s_axi_wvalid;
    wire                    s_axi_wready;

    // Write Response
    wire [1:0]              s_axi_bresp;
    wire                    s_axi_bvalid;
    reg                     s_axi_bready;

    // Read Address
    reg  [ADDR_WIDTH-1:0]   s_axi_araddr;
    reg                     s_axi_arvalid;
    wire                    s_axi_arready;

    // Read Data
    wire [DATA_WIDTH-1:0]   s_axi_rdata;
    wire [1:0]              s_axi_rresp;
    wire                    s_axi_rvalid;
    reg                     s_axi_rready;

    // Register outputs
    wire [DATA_WIDTH-1:0]   reg0_out, reg1_out, reg2_out, reg3_out;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    // DUT instantiation
    axi4_lite_slave #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) uut (
        .aclk          (aclk),
        .aresetn       (aresetn),
        .s_axi_awaddr  (s_axi_awaddr),
        .s_axi_awvalid (s_axi_awvalid),
        .s_axi_awready (s_axi_awready),
        .s_axi_wdata   (s_axi_wdata),
        .s_axi_wstrb   (s_axi_wstrb),
        .s_axi_wvalid  (s_axi_wvalid),
        .s_axi_wready  (s_axi_wready),
        .s_axi_bresp   (s_axi_bresp),
        .s_axi_bvalid  (s_axi_bvalid),
        .s_axi_bready  (s_axi_bready),
        .s_axi_araddr  (s_axi_araddr),
        .s_axi_arvalid (s_axi_arvalid),
        .s_axi_arready (s_axi_arready),
        .s_axi_rdata   (s_axi_rdata),
        .s_axi_rresp   (s_axi_rresp),
        .s_axi_rvalid  (s_axi_rvalid),
        .s_axi_rready  (s_axi_rready),
        .reg0_out      (reg0_out),
        .reg1_out      (reg1_out),
        .reg2_out      (reg2_out),
        .reg3_out      (reg3_out)
    );

    // Clock
    initial aclk = 0;
    always #(CLK_PERIOD / 2) aclk = ~aclk;

    // ==================== AXI Write Task ====================
    task axi_write;
        input [ADDR_WIDTH-1:0] addr;
        input [DATA_WIDTH-1:0] data;
        input [3:0] strb;
    begin
        // Drive write address and data simultaneously
        @(posedge aclk);
        s_axi_awaddr  = addr;
        s_axi_awvalid = 1'b1;
        s_axi_wdata   = data;
        s_axi_wstrb   = strb;
        s_axi_wvalid  = 1'b1;
        s_axi_bready  = 1'b1;

        // Wait for address handshake
        wait(s_axi_awready);
        @(posedge aclk);
        s_axi_awvalid = 1'b0;

        // Wait for data handshake
        wait(s_axi_wready);
        @(posedge aclk);
        s_axi_wvalid = 1'b0;

        // Wait for write response
        wait(s_axi_bvalid);
        @(posedge aclk);
        s_axi_bready = 1'b0;

        @(posedge aclk);
    end
    endtask

    // ==================== AXI Read Task ====================
    task axi_read;
        input  [ADDR_WIDTH-1:0] addr;
        output [DATA_WIDTH-1:0] data;
    begin
        @(posedge aclk);
        s_axi_araddr  = addr;
        s_axi_arvalid = 1'b1;
        s_axi_rready  = 1'b1;

        // Wait for address handshake
        wait(s_axi_arready);
        @(posedge aclk);
        s_axi_arvalid = 1'b0;

        // Wait for read data
        wait(s_axi_rvalid);
        data = s_axi_rdata;
        @(posedge aclk);
        s_axi_rready = 1'b0;

        @(posedge aclk);
    end
    endtask

    // ==================== Check Task ====================
    task check;
        input [159:0] test_name;
        input [DATA_WIDTH-1:0] actual;
        input [DATA_WIDTH-1:0] expected;
    begin
        test_num = test_num + 1;
        if (actual === expected) begin
            $display("[PASS] Test %0d: %s | Value=0x%08h", test_num, test_name, actual);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Test %0d: %s | Got=0x%08h, Expected=0x%08h",
                     test_num, test_name, actual, expected);
            fail_count = fail_count + 1;
        end
    end
    endtask

    // ==================== Main Test ====================
    reg [DATA_WIDTH-1:0] read_data;

    initial begin
        $dumpfile("axi4_lite_slave_tb.vcd");
        $dumpvars(0, axi4_lite_slave_tb);

        $display("================================================================");
        $display("   AXI4-LITE SLAVE INTERFACE TESTBENCH");
        $display("   Author: Daggolu Hari Krishna");
        $display("================================================================");
        $display("");

        // Initialize
        aresetn       = 1'b0;
        s_axi_awaddr  = 0;
        s_axi_awvalid = 1'b0;
        s_axi_wdata   = 0;
        s_axi_wstrb   = 4'b0000;
        s_axi_wvalid  = 1'b0;
        s_axi_bready  = 1'b0;
        s_axi_araddr  = 0;
        s_axi_arvalid = 1'b0;
        s_axi_rready  = 1'b0;

        // Reset
        #(CLK_PERIOD * 5);
        aresetn = 1'b1;
        #(CLK_PERIOD * 3);

        // ---- Test: Register Reset Values ----
        $display("--- Verify Reset Values ---");
        check("REG0 reset value     ", reg0_out, 32'h0);
        check("REG1 reset value     ", reg1_out, 32'h0);
        check("REG2 reset value     ", reg2_out, 32'h0);
        check("REG3 reset value     ", reg3_out, 32'h0);

        // ---- Test: Write to all registers ----
        $display("");
        $display("--- Write Transactions ---");
        axi_write(4'h0, 32'hDEADBEEF, 4'b1111);
        check("Write REG0           ", reg0_out, 32'hDEADBEEF);

        axi_write(4'h4, 32'hCAFEBABE, 4'b1111);
        check("Write REG1           ", reg1_out, 32'hCAFEBABE);

        axi_write(4'h8, 32'h12345678, 4'b1111);
        check("Write REG2           ", reg2_out, 32'h12345678);

        axi_write(4'hC, 32'hABCD1234, 4'b1111);
        check("Write REG3           ", reg3_out, 32'hABCD1234);

        // ---- Test: Read back all registers ----
        $display("");
        $display("--- Read Transactions ---");
        axi_read(4'h0, read_data);
        check("Read REG0            ", read_data, 32'hDEADBEEF);

        axi_read(4'h4, read_data);
        check("Read REG1            ", read_data, 32'hCAFEBABE);

        axi_read(4'h8, read_data);
        check("Read REG2            ", read_data, 32'h12345678);

        axi_read(4'hC, read_data);
        check("Read REG3            ", read_data, 32'hABCD1234);

        // ---- Test: Byte strobes ----
        $display("");
        $display("--- Byte Strobe Tests ---");
        // Write only lower byte of REG0
        axi_write(4'h0, 32'h000000FF, 4'b0001);
        check("Byte strobe [0]      ", reg0_out, 32'hDEADBEFF);

        // Write only upper byte
        axi_write(4'h0, 32'hAA000000, 4'b1000);
        check("Byte strobe [3]      ", reg0_out, 32'hAAADBEFF);

        // ---- Test: Overwrite ----
        $display("");
        $display("--- Overwrite Test ---");
        axi_write(4'h0, 32'h11111111, 4'b1111);
        check("Overwrite REG0       ", reg0_out, 32'h11111111);

        axi_read(4'h0, read_data);
        check("Read-back overwrite  ", read_data, 32'h11111111);

        // Summary
        $display("");
        $display("================================================================");
        $display("  TEST SUMMARY: %0d PASSED, %0d FAILED out of %0d tests",
                 pass_count, fail_count, test_num);
        $display("================================================================");
        if (fail_count == 0)
            $display("  >>> ALL TESTS PASSED! <<<");
        else
            $display("  >>> SOME TESTS FAILED! <<<");
        $display("");
        $finish;
    end

    // Watchdog
    initial begin
        #50000;
        $display("[TIMEOUT]");
        $finish;
    end

endmodule
