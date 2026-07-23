`timescale 1ns/1ps

module async_fifo #(
    parameter int DATA_WIDTH = 32,
    parameter int DEPTH      = 64,
    parameter int AFULL_TH   = 4,
    parameter int AEMPTY_TH  = 4,
    parameter int ADDR_WIDTH = $clog2(DEPTH),
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
)(
    // Write clock domain
    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic                  full,
    output logic                  almost_full,

    // Read clock domain
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  empty,
    output logic                  almost_empty
);

    initial begin
        assert (DEPTH > 1) else $fatal(1, "DEPTH must be greater than 1");
        assert ((DEPTH & (DEPTH - 1)) == 0) else $fatal(1, "DEPTH must be power of two");
        assert (AFULL_TH >= 0 && AFULL_TH <= DEPTH) else $fatal(1, "AFULL_TH out of range");
        assert (AEMPTY_TH >= 0 && AEMPTY_TH <= DEPTH) else $fatal(1, "AEMPTY_TH out of range");
    end

    logic [ADDR_WIDTH-1:0] waddr;
    logic [ADDR_WIDTH-1:0] raddr;
    logic [PTR_WIDTH-1:0]  wbin;
    logic [PTR_WIDTH-1:0]  rbin;
    logic [PTR_WIDTH-1:0]  wgray;
    logic [PTR_WIDTH-1:0]  rgray;
    logic [PTR_WIDTH-1:0]  wq2_rgray;
    logic [PTR_WIDTH-1:0]  rq2_wgray;
    logic                  wr_fire;
    logic                  rd_fire;

    // Synchronize read pointer Gray code into write clock domain.
    sync_2ff #(
        .WIDTH(PTR_WIDTH)
    ) u_sync_rptr_to_wclk (
        .clk   (wr_clk),
        .rst_n (wr_rst_n),
        .din   (rgray),
        .dout  (wq2_rgray)
    );

    // Synchronize write pointer Gray code into read clock domain.
    sync_2ff #(
        .WIDTH(PTR_WIDTH)
    ) u_sync_wptr_to_rclk (
        .clk   (rd_clk),
        .rst_n (rd_rst_n),
        .din   (wgray),
        .dout  (rq2_wgray)
    );

    wptr_full #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .PTR_WIDTH  (PTR_WIDTH),
        .DEPTH      (DEPTH),
        .AFULL_TH   (AFULL_TH)
    ) u_wptr_full (
        .wr_clk       (wr_clk),
        .wr_rst_n     (wr_rst_n),
        .wr_en        (wr_en),
        .wq2_rgray    (wq2_rgray),
        .waddr        (waddr),
        .wbin         (wbin),
        .wgray        (wgray),
        .wr_fire      (wr_fire),
        .full         (full),
        .almost_full  (almost_full)
    );

    rptr_empty #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .PTR_WIDTH  (PTR_WIDTH),
        .AEMPTY_TH  (AEMPTY_TH)
    ) u_rptr_empty (
        .rd_clk        (rd_clk),
        .rd_rst_n      (rd_rst_n),
        .rd_en         (rd_en),
        .rq2_wgray     (rq2_wgray),
        .raddr         (raddr),
        .rbin          (rbin),
        .rgray         (rgray),
        .rd_fire       (rd_fire),
        .empty         (empty),
        .almost_empty  (almost_empty)
    );

    fifo_mem #(
        .DATA_WIDTH (DATA_WIDTH),
        .DEPTH      (DEPTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_fifo_mem (
        .wr_clk   (wr_clk),
        .wr_en    (wr_fire),
        .wr_addr  (waddr),
        .wr_data  (wr_data),
        .rd_clk   (rd_clk),
        .rd_rst_n (rd_rst_n),
        .rd_en    (rd_fire),
        .rd_addr  (raddr),
        .rd_data  (rd_data)
    );

endmodule : async_fifo
