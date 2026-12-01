`timescale 1ns / 1ps

module crosswalk_fsm (
    input  wire       clk,
    input  wire       rst,
    input  wire       ped_req,
    input  wire       timer_done,
    output reg  [1:0] current_state,
    output reg        timer_clr,
    output reg  [3:0] limit_sec,
    output reg  [2:0] car_lights,   
    output reg        walk_led,
    output reg        dont_walk_solid,
    output reg        dont_walk_flash
);

    localparam S_CAR_GREEN       = 2'b00;
    localparam S_CAR_YELLOW      = 2'b01;
    localparam S_WALK            = 2'b10;
    localparam S_FLASH_DONT_WALK = 2'b11;

    localparam T_YELLOW = 4'd3;
    localparam T_WALK   = 4'd5;
    localparam T_FLASH  = 4'd4;

    reg [1:0] next_state;

    always @(posedge clk) begin
        if (rst) begin
            current_state <= S_CAR_GREEN;
        end else begin
            current_state <= next_state;
        end
    end

    always @(*) begin

        next_state      = current_state;
        timer_clr       = 1'b0;
        limit_sec       = 4'd0;
        car_lights      = 3'b001;
        walk_led        = 1'b0;
        dont_walk_solid = 1'b1;
        dont_walk_flash = 1'b0;

        case (current_state)
            S_CAR_GREEN: begin
                car_lights      = 3'b001;
                walk_led        = 1'b0;
                dont_walk_solid = 1'b1;
                dont_walk_flash = 1'b0;
                limit_sec       = 4'd0;

                if (ped_req) begin
                    next_state = S_CAR_YELLOW;
                    timer_clr  = 1'b1;
                end else begin
                    next_state = S_CAR_GREEN;
                end
            end

            S_CAR_YELLOW: begin
                car_lights      = 3'b010;
                walk_led        = 1'b0;
                dont_walk_solid = 1'b1;
                dont_walk_flash = 1'b0;
                limit_sec       = T_YELLOW;

                if (timer_done) begin
                    next_state = S_WALK;
                    timer_clr  = 1'b1;
                end else begin
                    next_state = S_CAR_YELLOW;
                end
            end

            S_WALK: begin
                car_lights      = 3'b100;
                walk_led        = 1'b1;  
                dont_walk_solid = 1'b0;
                dont_walk_flash = 1'b0;
                limit_sec       = T_WALK;

                if (timer_done) begin
                    next_state = S_FLASH_DONT_WALK;
                    timer_clr  = 1'b1;
                end else begin
                    next_state = S_WALK;
                end
            end

            S_FLASH_DONT_WALK: begin
                car_lights      = 3'b100;
                walk_led        = 1'b0;
                dont_walk_solid = 1'b0;
                dont_walk_flash = 1'b1; 
                limit_sec       = T_FLASH;

                if (timer_done) begin
                    next_state = S_CAR_GREEN;
                    timer_clr  = 1'b1;
                end else begin
                    next_state = S_FLASH_DONT_WALK;
                end
            end

            default: begin
                next_state      = S_CAR_GREEN;
                timer_clr       = 1'b1;
                limit_sec       = 4'd0;
                car_lights      = 3'b001;
                walk_led        = 1'b0;
                dont_walk_solid = 1'b1;
                dont_walk_flash = 1'b0;
            end
        endcase
    end
endmodule