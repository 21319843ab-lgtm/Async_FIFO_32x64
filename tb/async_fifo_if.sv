`timescale 1ns/1ps

interface async_fifo_if #(parameter int DATA_WIDTH = 32) ();
    logic                  wr_clk;
    logic                  wr_rst_n;
    logic                  wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic                  full;
    logic                  almost_full;

    logic                  rd_clk;
    logic                  rd_rst_n;
    logic                  rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic                  empty;
    logic                  almost_empty;

    modport dut (
        input  wr_clk, wr_rst_n, wr_en, wr_data, rd_clk, rd_rst_n, rd_en,
        output full, almost_full, rd_data, empty, almost_empty
    );

    modport tb (
        output wr_clk, wr_rst_n, wr_en, wr_data, rd_clk, rd_rst_n, rd_en,
        input  full, almost_full, rd_data, empty, almost_empty
    );
endinterface : async_fifo_if
