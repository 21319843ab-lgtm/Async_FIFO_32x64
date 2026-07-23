`timescale 1ns/1ps

module async_fifo_smoke_tb;
    localparam int DATA_WIDTH = 32;
    localparam int DEPTH      = 64;

    logic                  wr_clk;
    logic                  rd_clk;
    logic                  wr_rst_n;
    logic                  rd_rst_n;
    logic                  wr_en;
    logic                  rd_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic [DATA_WIDTH-1:0] rd_data;
    logic                  full;
    logic                  empty;
    logic                  almost_full;
    logic                  almost_empty;

    async_fifo #(
        .DATA_WIDTH (DATA_WIDTH),
        .DEPTH      (DEPTH),
        .AFULL_TH   (4),
        .AEMPTY_TH  (4)
    ) dut (
        .wr_clk       (wr_clk),
        .wr_rst_n     (wr_rst_n),
        .wr_en        (wr_en),
        .wr_data      (wr_data),
        .full         (full),
        .almost_full  (almost_full),
        .rd_clk       (rd_clk),
        .rd_rst_n     (rd_rst_n),
        .rd_en        (rd_en),
        .rd_data      (rd_data),
        .empty        (empty),
        .almost_empty (almost_empty)
    );

    initial begin
        wr_clk = 1'b0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 1'b0;
        forever #7 rd_clk = ~rd_clk;
    end

    initial begin
        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;
        wr_en    = 1'b0;
        rd_en    = 1'b0;
        wr_data  = '0;

        repeat (5) @(posedge wr_clk);
        wr_rst_n = 1'b1;
        rd_rst_n = 1'b1;

        repeat (4) @(posedge wr_clk);

        for (int i = 0; i < 16; i++) begin
            @(posedge wr_clk);
            wr_en   <= 1'b1;
            wr_data <= 32'hA5A5_0000 + i;
        end
        @(posedge wr_clk);
        wr_en <= 1'b0;

        repeat (10) @(posedge rd_clk);

        for (int i = 0; i < 16; i++) begin
            @(posedge rd_clk);
            rd_en <= 1'b1;
        end
        @(posedge rd_clk);
        rd_en <= 1'b0;

        repeat (20) @(posedge rd_clk);
        $finish;
    end

endmodule : async_fifo_smoke_tb
