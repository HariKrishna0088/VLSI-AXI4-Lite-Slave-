//=============================================================================
// Module: axi4_lite_slave
// Description: AXI4-Lite Slave Interface with Register Bank
// Author: Daggolu Hari Krishna
//
// Implements the AMBA AXI4-Lite slave protocol with:
//   - Write Address Channel (AW)
//   - Write Data Channel (W)
//   - Write Response Channel (B)
//   - Read Address Channel (AR)
//   - Read Data Channel (R)
//
// Features:
//   - 4 memory-mapped 32-bit registers
//   - Full AXI4-Lite handshaking (VALID/READY)
//   - Write strobes (byte-enable) support
//   - Proper response signals (OKAY/SLVERR)
//   - Synthesizable RTL
//
// Register Map:
//   Base + 0x00 : REG0 (R/W) — Control register
//   Base + 0x04 : REG1 (R/W) — Status register
//   Base + 0x08 : REG2 (R/W) — Data register 0
//   Base + 0x0C : REG3 (R/W) — Data register 1
//=============================================================================

module axi4_lite_slave #(
    parameter ADDR_WIDTH = 4,   // Address width (4 = 16 bytes = 4 registers)
    parameter DATA_WIDTH = 32   // AXI data width
)(
    // Global signals
    input  wire                    aclk,
    input  wire                    aresetn,

    // Write Address Channel (AW)
    input  wire [ADDR_WIDTH-1:0]   s_axi_awaddr,
    input  wire                    s_axi_awvalid,
    output reg                     s_axi_awready,

    // Write Data Channel (W)
    input  wire [DATA_WIDTH-1:0]   s_axi_wdata,
    input  wire [DATA_WIDTH/8-1:0] s_axi_wstrb,    // Byte strobes
    input  wire                    s_axi_wvalid,
    output reg                     s_axi_wready,

    // Write Response Channel (B)
    output reg  [1:0]              s_axi_bresp,
    output reg                     s_axi_bvalid,
    input  wire                    s_axi_bready,

    // Read Address Channel (AR)
    input  wire [ADDR_WIDTH-1:0]   s_axi_araddr,
    input  wire                    s_axi_arvalid,
    output reg                     s_axi_arready,

    // Read Data Channel (R)
    output reg  [DATA_WIDTH-1:0]   s_axi_rdata,
    output reg  [1:0]              s_axi_rresp,
    output reg                     s_axi_rvalid,
    input  wire                    s_axi_rready,

    // User register outputs (directly accessible)
    output wire [DATA_WIDTH-1:0]   reg0_out,
    output wire [DATA_WIDTH-1:0]   reg1_out,
    output wire [DATA_WIDTH-1:0]   reg2_out,
    output wire [DATA_WIDTH-1:0]   reg3_out
);

    // ==================== Response Codes ====================
    localparam [1:0] RESP_OKAY   = 2'b00;
    localparam [1:0] RESP_SLVERR = 2'b10;

    // ==================== Register Bank ====================
    reg [DATA_WIDTH-1:0] registers [0:3];

    assign reg0_out = registers[0];
    assign reg1_out = registers[1];
    assign reg2_out = registers[2];
    assign reg3_out = registers[3];

    // ==================== Internal Signals ====================
    reg [ADDR_WIDTH-1:0] aw_addr_latched;
    reg [ADDR_WIDTH-1:0] ar_addr_latched;
    reg aw_addr_received;
    reg w_data_received;

    // ==================== Write Address Channel ====================
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axi_awready   <= 1'b0;
            aw_addr_latched <= {ADDR_WIDTH{1'b0}};
            aw_addr_received <= 1'b0;
        end else begin
            if (!aw_addr_received && s_axi_awvalid && !s_axi_awready) begin
                s_axi_awready   <= 1'b1;
                aw_addr_latched <= s_axi_awaddr;
                aw_addr_received <= 1'b1;
            end else begin
                s_axi_awready <= 1'b0;
            end

            // Clear when write response is accepted
            if (s_axi_bvalid && s_axi_bready) begin
                aw_addr_received <= 1'b0;
            end
        end
    end

    // ==================== Write Data Channel ====================
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axi_wready   <= 1'b0;
            w_data_received <= 1'b0;
        end else begin
            if (!w_data_received && s_axi_wvalid && !s_axi_wready) begin
                s_axi_wready    <= 1'b1;
                w_data_received <= 1'b1;
            end else begin
                s_axi_wready <= 1'b0;
            end

            if (s_axi_bvalid && s_axi_bready) begin
                w_data_received <= 1'b0;
            end
        end
    end

    // ==================== Register Write Logic ====================
    wire [1:0] wr_reg_index = aw_addr_latched[3:2]; // Word-aligned index

    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            registers[0] <= 32'd0;
            registers[1] <= 32'd0;
            registers[2] <= 32'd0;
            registers[3] <= 32'd0;
        end else if (s_axi_wready && s_axi_wvalid) begin
            // Apply byte strobes
            if (s_axi_wstrb[0]) registers[wr_reg_index][7:0]   <= s_axi_wdata[7:0];
            if (s_axi_wstrb[1]) registers[wr_reg_index][15:8]  <= s_axi_wdata[15:8];
            if (s_axi_wstrb[2]) registers[wr_reg_index][23:16] <= s_axi_wdata[23:16];
            if (s_axi_wstrb[3]) registers[wr_reg_index][31:24] <= s_axi_wdata[31:24];
        end
    end

    // ==================== Write Response Channel ====================
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axi_bvalid <= 1'b0;
            s_axi_bresp  <= RESP_OKAY;
        end else begin
            if (aw_addr_received && w_data_received && !s_axi_bvalid) begin
                s_axi_bvalid <= 1'b1;
                s_axi_bresp  <= RESP_OKAY;
            end else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end
        end
    end

    // ==================== Read Address Channel ====================
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axi_arready   <= 1'b0;
            ar_addr_latched <= {ADDR_WIDTH{1'b0}};
        end else begin
            if (s_axi_arvalid && !s_axi_arready && !s_axi_rvalid) begin
                s_axi_arready   <= 1'b1;
                ar_addr_latched <= s_axi_araddr;
            end else begin
                s_axi_arready <= 1'b0;
            end
        end
    end

    // ==================== Read Data Channel ====================
    wire [1:0] rd_reg_index = ar_addr_latched[3:2];

    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axi_rdata  <= {DATA_WIDTH{1'b0}};
            s_axi_rresp  <= RESP_OKAY;
            s_axi_rvalid <= 1'b0;
        end else begin
            if (s_axi_arready && s_axi_arvalid && !s_axi_rvalid) begin
                s_axi_rdata  <= registers[rd_reg_index];
                s_axi_rresp  <= RESP_OKAY;
                s_axi_rvalid <= 1'b1;
            end else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
        end
    end

endmodule
