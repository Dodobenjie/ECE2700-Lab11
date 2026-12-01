`timescale 1ns / 1ps

module debouncer #(
    parameter CLK_FREQ = 100_000_000,
    parameter DEBOUNCE_MS = 10
)(
    input  wire clk,
    input  wire rst,
    input  wire btn_in,
    output reg  btn_pulse
);
    localparam COUNT_MAX = (CLK_FREQ / 1000) * DEBOUNCE_MS;
    localparam WIDTH = $clog2(COUNT_MAX);

    reg [WIDTH-1:0] counter;
    reg btn_sync_0, btn_sync_1;
    reg btn_state;
    reg btn_state_d;

    // 2-stage synchronizer to prevent metastability
    always @(posedge clk) begin
        if (rst) begin
            btn_sync_0 <= 1'b0;
            btn_sync_1 <= 1'b0;
        end else begin
            btn_sync_0 <= btn_in;
            btn_sync_1 <= btn_sync_0;
        end
    end

    // Counter-based filter & pulse generator
    always @(posedge clk) begin
        if (rst) begin
            counter     <= {WIDTH{1'b0}};
            btn_state   <= 1'b0;
            btn_state_d <= 1'b0;
            btn_pulse   <= 1'b0;
        end else begin
            if (btn_sync_1 != btn_state) begin
                counter <= counter + 1'b1;
                if (counter >= COUNT_MAX - 1) begin
                    btn_state <= btn_sync_1;
                    counter   <= {WIDTH{1'b0}};
                end
            end else begin
                counter <= {WIDTH{1'b0}};
            end

            btn_state_d <= btn_state;
            // Rising-edge detection produces a 1-cycle pulse
            btn_pulse   <= btn_state & ~btn_state_d;
        end
    end
endmodule