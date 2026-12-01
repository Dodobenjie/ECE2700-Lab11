`timescale 1ns / 1ps

module timer #(
    parameter CLK_FREQ = 100_000_000
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       timer_clr,
    input  wire [3:0] limit_sec,
    output reg        timer_done,
    output reg        flash_clk
);
    localparam ONE_SEC_COUNT   = CLK_FREQ;
    localparam HALF_SEC_COUNT  = CLK_FREQ / 4;

    reg [26:0] sec_divider;
    reg [26:0] flash_divider;
    reg [3:0]  sec_count;

    always @(posedge clk) begin
        if (rst || timer_clr) begin
            sec_divider   <= 27'd0;
            flash_divider <= 27'd0;
            sec_count     <= 4'd0;
            timer_done    <= 1'b0;
            flash_clk     <= 1'b0;
        end else begin

            if (flash_divider >= HALF_SEC_COUNT - 1) begin
                flash_divider <= 27'd0;
                flash_clk     <= ~flash_clk;
            end else begin
                flash_divider <= flash_divider + 1'b1;
            end

            if (sec_divider >= ONE_SEC_COUNT - 1) begin
                sec_divider <= 27'd0;
                if (sec_count + 1'b1 >= limit_sec) begin
                    timer_done <= 1'b1;
                end else begin
                    sec_count  <= sec_count + 1'b1;
                    timer_done <= 1'b0;
                end
            end else begin
                timer_done <= 1'b0;
                sec_divider <= sec_divider + 1'b1;
            end
        end
    end
endmodule
