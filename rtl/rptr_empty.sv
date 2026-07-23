`timescale 1ns/1ps

module rptr_empty #(
    parameter int ADDR_WIDTH = 6,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1,
    parameter int AEMPTY_TH  = 4
)(
    input  logic                 rd_clk,
    input  logic                 rd_rst_n,
    input  logic                 rd_en,
    input  logic [PTR_WIDTH-1:0] rq2_wgray,

    output logic [ADDR_WIDTH-1:0] raddr,
    output logic [PTR_WIDTH-1:0]  rbin,
    output logic [PTR_WIDTH-1:0]  rgray,
    output logic                  rd_fire,
    output logic                  empty,
    output logic                  almost_empty
);

    localparam logic [PTR_WIDTH-1:0] AEMPTY_LEVEL = PTR_WIDTH'(AEMPTY_TH);

    logic [PTR_WIDTH-1:0] rbin_next;
    logic [PTR_WIDTH-1:0] rgray_next;
    logic [PTR_WIDTH-1:0] wbin_sync_r;
    logic [PTR_WIDTH-1:0] used_r_next;
    logic                 empty_next;
    logic                 almost_empty_next;

    assign rd_fire    = rd_en && !empty;
    assign rbin_next  = rbin + {{(PTR_WIDTH-1){1'b0}}, rd_fire};
    assign rgray_next = bin2gray(rbin_next);
    assign raddr      = rbin[ADDR_WIDTH-1:0];

    assign wbin_sync_r = gray2bin(rq2_wgray);
    assign used_r_next = wbin_sync_r - rbin_next;

    assign empty_next = (rgray_next == rq2_wgray);
    assign almost_empty_next = (used_r_next <= AEMPTY_LEVEL);

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rbin         <= '0;
            rgray        <= '0;
            empty        <= 1'b1;
            almost_empty <= 1'b1;
        end else begin
            rbin         <= rbin_next;
            rgray        <= rgray_next;
            empty        <= empty_next;
            almost_empty <= almost_empty_next;
        end
    end

    function automatic logic [PTR_WIDTH-1:0] bin2gray(input logic [PTR_WIDTH-1:0] bin);
        bin2gray = (bin >> 1) ^ bin;
    endfunction

    function automatic logic [PTR_WIDTH-1:0] gray2bin(input logic [PTR_WIDTH-1:0] gray);
        logic [PTR_WIDTH-1:0] bin;
        bin[PTR_WIDTH-1] = gray[PTR_WIDTH-1];
        for (int i = PTR_WIDTH-2; i >= 0; i--) begin
            bin[i] = bin[i+1] ^ gray[i];
        end
        return bin;
    endfunction

endmodule : rptr_empty
