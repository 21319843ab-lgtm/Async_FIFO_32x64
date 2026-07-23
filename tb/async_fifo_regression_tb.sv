`timescale 1ns/1ps

module async_fifo_regression_tb;
    localparam int DATA_WIDTH = 32;
    localparam int DEPTH      = 64;
    localparam int AFULL_TH   = 4;
    localparam int AEMPTY_TH  = 4;
    localparam int MAX_REF    = 200000;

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
        .AFULL_TH   (AFULL_TH),
        .AEMPTY_TH  (AEMPTY_TH)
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

    // Use unrelated clock periods and offset the read clock to avoid same-time sampling races in the TB model.
    initial begin
        wr_clk = 1'b0;
        forever #5 wr_clk = ~wr_clk;      // 100 MHz
    end

    initial begin
        rd_clk = 1'b0;
        #3;
        forever #7 rd_clk = ~rd_clk;      // ~71.4 MHz, phase shifted
    end

    logic [DATA_WIDTH-1:0] ref_mem [0:MAX_REF-1];
    integer ref_wr_idx;
    integer ref_rd_idx;
    integer ref_count;
    integer errors;
    integer accepted_wr_count;
    integer accepted_rd_count;
    logic [DATA_WIDTH-1:0] data_seq;

    // Manual functional coverage bits. These are intentionally simple so the TB works in Icarus Verilog.
    bit cov_initial_reset;
    bit cov_mid_reset;
    bit cov_basic_order;
    bit cov_full_assert;
    bit cov_empty_assert;
    bit cov_almost_full_assert;
    bit cov_almost_empty_assert;
    bit cov_write_blocked_by_full;
    bit cov_read_blocked_by_empty;
    bit cov_full_release_after_read;
    bit cov_empty_release_after_write;
    bit cov_write_pointer_wrap;
    bit cov_read_pointer_wrap;
    bit cov_overlapped_rw_enable;
    bit cov_random_stress;
    bit cov_data_integrity;

    logic full_seen;
    logic empty_seen;

    task automatic clear_ref_model;
        begin
            ref_wr_idx = 0;
            ref_rd_idx = 0;
            ref_count  = 0;
        end
    endtask

    task automatic check(input string name, input logic cond);
        begin
            if (!cond) begin
                errors = errors + 1;
                $display("[%0t] ERROR: %s", $time, name);
            end else begin
                $display("[%0t] PASS : %s", $time, name);
            end
        end
    endtask

    task automatic ref_push(input logic [DATA_WIDTH-1:0] data);
        begin
            if (ref_count >= MAX_REF) begin
                errors = errors + 1;
                $display("[%0t] ERROR: Reference model overflow", $time);
            end else begin
                ref_mem[ref_wr_idx] = data;
                ref_wr_idx = ref_wr_idx + 1;
                ref_count  = ref_count + 1;
            end
        end
    endtask

    task automatic ref_pop(output logic [DATA_WIDTH-1:0] data);
        begin
            if (ref_count <= 0) begin
                errors = errors + 1;
                data = 'x;
                $display("[%0t] ERROR: DUT read fired while reference model is empty", $time);
            end else begin
                data = ref_mem[ref_rd_idx];
                ref_rd_idx = ref_rd_idx + 1;
                ref_count  = ref_count - 1;
            end
        end
    endtask

    // Write-domain monitor and reference-model push.
    always @(posedge wr_clk) begin
        if (wr_rst_n) begin
            if (wr_en && full) begin
                cov_write_blocked_by_full = 1'b1;
            end

            if (wr_en && !full) begin
                ref_push(wr_data);
                accepted_wr_count = accepted_wr_count + 1;
                if (accepted_wr_count >= DEPTH) begin
                    cov_write_pointer_wrap = 1'b1;
                end
            end

            if (wr_en && rd_en) begin
                cov_overlapped_rw_enable = 1'b1;
            end

            #1;
            if (full) begin
                cov_full_assert = 1'b1;
                full_seen = 1'b1;
            end
            if (almost_full) begin
                cov_almost_full_assert = 1'b1;
            end
            if (full_seen && !full) begin
                cov_full_release_after_read = 1'b1;
            end
        end
    end

    // Read-domain monitor, scoreboard pop, and data check.
    always @(posedge rd_clk) begin
        logic [DATA_WIDTH-1:0] exp_data;
        if (rd_rst_n) begin
            if (rd_en && empty) begin
                cov_read_blocked_by_empty = 1'b1;
            end

            if (rd_en && !empty) begin
                ref_pop(exp_data);
                accepted_rd_count = accepted_rd_count + 1;
                if (accepted_rd_count >= DEPTH) begin
                    cov_read_pointer_wrap = 1'b1;
                end
                #1;
                if (rd_data !== exp_data) begin
                    errors = errors + 1;
                    $display("[%0t] ERROR: Data mismatch, exp=0x%08x got=0x%08x", $time, exp_data, rd_data);
                end
            end else begin
                #1;
            end

            if (empty) begin
                cov_empty_assert = 1'b1;
                empty_seen = 1'b1;
            end
            if (almost_empty) begin
                cov_almost_empty_assert = 1'b1;
            end
            if (empty_seen && !empty) begin
                cov_empty_release_after_write = 1'b1;
            end
        end
    end

    task automatic apply_reset(input bit is_mid_reset);
        begin
            wr_en    = 1'b0;
            rd_en    = 1'b0;
            wr_data  = '0;
            wr_rst_n = 1'b0;
            rd_rst_n = 1'b0;
            clear_ref_model();
            repeat (4) @(posedge wr_clk);
            repeat (3) @(posedge rd_clk);
            wr_rst_n = 1'b1;
            rd_rst_n = 1'b1;
            repeat (4) @(posedge wr_clk);
            repeat (4) @(posedge rd_clk);
            if (is_mid_reset) begin
                cov_mid_reset = 1'b1;
            end else begin
                cov_initial_reset = 1'b1;
            end
            check("reset leaves full low", full === 1'b0);
            check("reset leaves empty high", empty === 1'b1);
            check("reset leaves almost_full low", almost_full === 1'b0);
            check("reset leaves almost_empty high", almost_empty === 1'b1);
        end
    endtask

    task automatic idle_cycles(input integer wr_cycles, input integer rd_cycles);
        fork
            begin
                repeat (wr_cycles) @(posedge wr_clk);
            end
            begin
                repeat (rd_cycles) @(posedge rd_clk);
            end
        join
    endtask

    task automatic write_cycles(input integer cycles);
        integer i;
        begin
            for (i = 0; i < cycles; i = i + 1) begin
                @(negedge wr_clk);
                wr_en   = 1'b1;
                wr_data = data_seq;
                data_seq = data_seq + 32'h1;
            end
            @(negedge wr_clk);
            wr_en = 1'b0;
        end
    endtask

    task automatic read_cycles(input integer cycles);
        integer i;
        begin
            for (i = 0; i < cycles; i = i + 1) begin
                @(negedge rd_clk);
                rd_en = 1'b1;
            end
            @(negedge rd_clk);
            rd_en = 1'b0;
        end
    endtask

    task automatic wait_until_not_empty;
        integer i;
        begin
            for (i = 0; i < 40 && empty; i = i + 1) begin
                @(posedge rd_clk);
            end
            check("empty deasserts after write pointer synchronization", empty === 1'b0);
        end
    endtask

    task automatic wait_until_not_full;
        integer i;
        begin
            for (i = 0; i < 40 && full; i = i + 1) begin
                @(posedge wr_clk);
            end
            check("full deasserts after read pointer synchronization", full === 1'b0);
        end
    endtask

    task automatic test_basic_order;
        integer err_start;
        begin
            $display("\n==== TEST basic_order ====");
            apply_reset(1'b0);
            err_start = errors;
            write_cycles(16);
            wait_until_not_empty();
            read_cycles(16);
            idle_cycles(8, 8);
            check("basic_order reference count returns to zero", ref_count == 0);
            check("basic_order has no new errors", errors == err_start);
            if (errors == err_start) begin
                cov_basic_order = 1'b1;
            end
        end
    endtask

    task automatic test_full_and_overflow_protection;
        integer wr_start;
        begin
            $display("\n==== TEST full_and_overflow_protection ====");
            apply_reset(1'b1);
            wr_start = accepted_wr_count;
            write_cycles(DEPTH + 12);
            idle_cycles(8, 4);
            check("only DEPTH writes accepted before full", (accepted_wr_count - wr_start) == DEPTH);
            check("full asserted after filling FIFO", full === 1'b1);
            check("almost_full asserted near full", almost_full === 1'b1);
        end
    endtask

    task automatic test_full_release_and_empty;
        begin
            $display("\n==== TEST full_release_and_empty ====");
            // Continue from a full FIFO left by the previous test.
            wait_until_not_empty();
            read_cycles(8);
            wait_until_not_full();
            read_cycles(DEPTH + 12);
            idle_cycles(8, 8);
            check("FIFO drains to reference count zero", ref_count == 0);
            check("empty asserted after draining FIFO", empty === 1'b1);
            check("almost_empty asserted near empty", almost_empty === 1'b1);
        end
    endtask

    task automatic test_underflow_protection;
        integer rd_start;
        begin
            $display("\n==== TEST underflow_protection ====");
            rd_start = accepted_rd_count;
            read_cycles(12);
            idle_cycles(4, 4);
            check("no reads accepted while empty", (accepted_rd_count - rd_start) == 0);
            check("empty remains asserted during underflow attempts", empty === 1'b1);
        end
    endtask

    task automatic test_overlapped_read_write;
        integer i;
        begin
            $display("\n==== TEST overlapped_read_write ====");
            apply_reset(1'b1);
            write_cycles(24);
            wait_until_not_empty();
            fork
                begin
                    for (i = 0; i < 80; i = i + 1) begin
                        @(negedge wr_clk);
                        wr_en   = 1'b1;
                        wr_data = data_seq;
                        data_seq = data_seq + 32'h1;
                    end
                    @(negedge wr_clk);
                    wr_en = 1'b0;
                end
                begin
                    for (i = 0; i < 80; i = i + 1) begin
                        @(negedge rd_clk);
                        rd_en = 1'b1;
                    end
                    @(negedge rd_clk);
                    rd_en = 1'b0;
                end
            join
            read_cycles(DEPTH + 20);
            idle_cycles(8, 8);
            check("overlapped_read_write drains cleanly", ref_count == 0);
        end
    endtask

    task automatic test_mid_reset;
        begin
            $display("\n==== TEST mid_reset ====");
            apply_reset(1'b1);
            write_cycles(10);
            wait_until_not_empty();
            @(negedge wr_clk);
            wr_en = 1'b1;
            wr_data = 32'hDEAD_BEEF;
            @(negedge rd_clk);
            rd_en = 1'b1;
            apply_reset(1'b1);
            check("mid reset full low", full === 1'b0);
            check("mid reset empty high", empty === 1'b1);
        end
    endtask

    task automatic test_random_stress;
        integer i;
        begin
            $display("\n==== TEST random_stress ====");
            apply_reset(1'b1);
            fork
                begin
                    for (i = 0; i < 1200; i = i + 1) begin
                        @(negedge wr_clk);
                        wr_en = (($urandom % 100) < 68);
                        wr_data = data_seq;
                        if (wr_en) begin
                            data_seq = data_seq + 32'h1;
                        end
                    end
                    @(negedge wr_clk);
                    wr_en = 1'b0;
                end
                begin
                    for (i = 0; i < 1500; i = i + 1) begin
                        @(negedge rd_clk);
                        rd_en = (($urandom % 100) < 72);
                    end
                    @(negedge rd_clk);
                    rd_en = 1'b0;
                end
            join
            read_cycles(DEPTH + 200);
            idle_cycles(10, 10);
            check("random_stress drains cleanly", ref_count == 0);
            cov_random_stress = 1'b1;
        end
    endtask

    task automatic report_functional_coverage;
        integer hit;
        integer total;
        begin
            total = 16;
            hit = 0;
            if (cov_initial_reset)              hit = hit + 1; else $display("COV MISS: initial_reset");
            if (cov_mid_reset)                  hit = hit + 1; else $display("COV MISS: mid_reset");
            if (cov_basic_order)                hit = hit + 1; else $display("COV MISS: basic_order");
            if (cov_full_assert)                hit = hit + 1; else $display("COV MISS: full_assert");
            if (cov_empty_assert)               hit = hit + 1; else $display("COV MISS: empty_assert");
            if (cov_almost_full_assert)         hit = hit + 1; else $display("COV MISS: almost_full_assert");
            if (cov_almost_empty_assert)        hit = hit + 1; else $display("COV MISS: almost_empty_assert");
            if (cov_write_blocked_by_full)      hit = hit + 1; else $display("COV MISS: write_blocked_by_full");
            if (cov_read_blocked_by_empty)      hit = hit + 1; else $display("COV MISS: read_blocked_by_empty");
            if (cov_full_release_after_read)    hit = hit + 1; else $display("COV MISS: full_release_after_read");
            if (cov_empty_release_after_write)  hit = hit + 1; else $display("COV MISS: empty_release_after_write");
            if (cov_write_pointer_wrap)         hit = hit + 1; else $display("COV MISS: write_pointer_wrap");
            if (cov_read_pointer_wrap)          hit = hit + 1; else $display("COV MISS: read_pointer_wrap");
            if (cov_overlapped_rw_enable)       hit = hit + 1; else $display("COV MISS: overlapped_rw_enable");
            if (cov_random_stress)              hit = hit + 1; else $display("COV MISS: random_stress");
            if (cov_data_integrity)             hit = hit + 1; else $display("COV MISS: data_integrity");

            $display("\nFUNCTIONAL_COVERAGE: %0d / %0d", hit, total);
            if (hit != total) begin
                errors = errors + 1;
                $display("FUNCTIONAL_COVERAGE_RESULT: FAIL");
            end else begin
                $display("FUNCTIONAL_COVERAGE_RESULT: PASS");
            end
        end
    endtask

    initial begin
        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;
        wr_en    = 1'b0;
        rd_en    = 1'b0;
        wr_data  = '0;
        data_seq = 32'hA500_0000;
        errors   = 0;
        accepted_wr_count = 0;
        accepted_rd_count = 0;
        clear_ref_model();

        cov_initial_reset = 0;
        cov_mid_reset = 0;
        cov_basic_order = 0;
        cov_full_assert = 0;
        cov_empty_assert = 0;
        cov_almost_full_assert = 0;
        cov_almost_empty_assert = 0;
        cov_write_blocked_by_full = 0;
        cov_read_blocked_by_empty = 0;
        cov_full_release_after_read = 0;
        cov_empty_release_after_write = 0;
        cov_write_pointer_wrap = 0;
        cov_read_pointer_wrap = 0;
        cov_overlapped_rw_enable = 0;
        cov_random_stress = 0;
        cov_data_integrity = 0;
        full_seen = 0;
        empty_seen = 0;

        test_basic_order();
        test_full_and_overflow_protection();
        test_full_release_and_empty();
        test_underflow_protection();
        test_overlapped_read_write();
        test_mid_reset();
        test_random_stress();

        idle_cycles(10, 10);
        if (errors == 0) begin
            cov_data_integrity = 1'b1;
        end
        report_functional_coverage();

        if (errors == 0) begin
            $display("\nASYNC_FIFO_REGRESSION_PASS");
            $finish;
        end else begin
            $display("\nASYNC_FIFO_REGRESSION_FAIL errors=%0d", errors);
            $fatal(1);
        end
    end

    initial begin
        $dumpfile("async_fifo_regression.vcd");
        $dumpvars(0, async_fifo_regression_tb);
    end

endmodule : async_fifo_regression_tb
