`timescale 1ns/1ps

`ifndef ASYNC_FIFO_PKG_SV
`define ASYNC_FIFO_PKG_SV

package async_fifo_pkg;
    parameter int DEFAULT_DATA_WIDTH = 32;
    parameter int DEFAULT_DEPTH      = 64;
    parameter int DEFAULT_AFULL_TH   = 4;
    parameter int DEFAULT_AEMPTY_TH  = 4;
endpackage : async_fifo_pkg

`endif
