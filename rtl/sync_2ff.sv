`timescale 1ns/1ps

module sync_2ff #(
    parameter int WIDTH = 1
)(
    input  logic             clk,
    input  logic             rst_n,
    input  logic [WIDTH-1:0] din,
    output logic [WIDTH-1:0] dout
);

    logic [WIDTH-1:0] q1;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q1   <= '0;
            dout <= '0;
        end else begin
            q1   <= din;
            dout <= q1;
        end
    end

endmodule : sync_2ff
