`timescale 1ns/1ps

module wptr_full #(
    parameter int ADDR_WIDTH = 6,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1,
    parameter int DEPTH      = 64,
    parameter int AFULL_TH   = 4
)(
    input  logic                 wr_clk,
    input  logic                 wr_rst_n,
    input  logic                 wr_en,
    input  logic [PTR_WIDTH-1:0] wq2_rgray,

    output logic [ADDR_WIDTH-1:0] waddr,
    output logic [PTR_WIDTH-1:0]  wbin,
    output logic [PTR_WIDTH-1:0]  wgray,
    output logic                  wr_fire,
    output logic                  full,
    output logic                  almost_full
);

    localparam logic [PTR_WIDTH-1:0] AFULL_LEVEL = PTR_WIDTH'(DEPTH - AFULL_TH);

    logic [PTR_WIDTH-1:0] wbin_next;
    logic [PTR_WIDTH-1:0] wgray_next;
    logic [PTR_WIDTH-1:0] rbin_sync_w;
    logic [PTR_WIDTH-1:0] used_w_next;
    logic                 full_next;
    logic                 almost_full_next;

    assign wr_fire    = wr_en && !full;
    assign wbin_next  = wbin + {{(PTR_WIDTH-1){1'b0}}, wr_fire};
    assign wgray_next = bin2gray(wbin_next);
    assign waddr      = wbin[ADDR_WIDTH-1:0];

    assign rbin_sync_w = gray2bin(wq2_rgray);
    assign used_w_next = wbin_next - rbin_sync_w;

    assign full_next = (wgray_next == {~wq2_rgray[PTR_WIDTH-1:PTR_WIDTH-2],
                                        wq2_rgray[PTR_WIDTH-3:0]});

    assign almost_full_next = (used_w_next >= AFULL_LEVEL);

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wbin        <= '0;
            wgray       <= '0;
            full        <= 1'b0;
            almost_full <= 1'b0;
        end else begin
            wbin        <= wbin_next;
            wgray       <= wgray_next;
            full        <= full_next;
            almost_full <= almost_full_next;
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

endmodule : wptr_full
