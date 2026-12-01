`timescale 1ns / 1ps

module crosswalk_top (
    input  wire clk,      
    input  wire btnC,     
    input  wire btnU,        
    output wire [2:0] led_car, 
    output wire led_walk,   
    output wire led_dont_walk
);
    wire ped_pulse;
    wire timer_done;
    wire timer_clr;
    wire [3:0] limit_sec;
    wire [1:0] state;
    wire [2:0] car_signals;
    wire walk_signal;
    wire dont_walk_solid;
    wire dont_walk_flash;
    wire flash_clk;

    debouncer #(
        .CLK_FREQ(100_000_000),
        .DEBOUNCE_MS(10)
    ) u_debouncer (
        .clk(clk),
        .rst(btnC),
        .btn_in(btnU),
        .btn_pulse(ped_pulse)
    );

    timer #(
        .CLK_FREQ(100_000_000)
    ) u_timer (
        .clk(clk),
        .rst(btnC),
        .timer_clr(timer_clr),
        .limit_sec(limit_sec),
        .timer_done(timer_done),
        .flash_clk(flash_clk)
    );

    crosswalk_fsm u_fsm (
        .clk(clk),
        .rst(btnC),
        .ped_req(ped_pulse),
        .timer_done(timer_done),
        .current_state(state),
        .timer_clr(timer_clr),
        .limit_sec(limit_sec),
        .car_lights(car_signals),
        .walk_led(walk_signal),
        .dont_walk_solid(dont_walk_solid),
        .dont_walk_flash(dont_walk_flash)
    );

    assign led_car = car_signals;
    assign led_walk = walk_signal;
    assign led_dont_walk = dont_walk_solid | (dont_walk_flash & flash_clk);

endmodule
