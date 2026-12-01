`timescale 1ns / 1ps

module tb_crosswalk;
    reg clk;
    reg rst;
    reg ped_req;
    reg timer_done;

    wire [1:0] current_state;
    wire timer_clr;
    wire [3:0] limit_sec;
    wire [2:0] car_lights;
    wire walk_led;
    wire dont_walk_solid;
    wire dont_walk_flash;

    integer errors = 0;
    integer vector_count = 0;

    // Instantiate FSM directly for fast, exact unit simulation
    crosswalk_fsm uut (
        .clk(clk),
        .rst(rst),
        .ped_req(ped_req),
        .timer_done(timer_done),
        .current_state(current_state),
        .timer_clr(timer_clr),
        .limit_sec(limit_sec),
        .car_lights(car_lights),
        .walk_led(walk_led),
        .dont_walk_solid(dont_walk_solid),
        .dont_walk_flash(dont_walk_flash)
    );

    // 10ns clock (100 MHz)
    always #5 clk = ~clk;

    task check_vector(
        input [1:0] exp_state,
        input [2:0] exp_car,
        input exp_walk,
        input exp_dw_solid,
        input exp_dw_flash,
        input [127:0] test_name
    );
        begin
            vector_count = vector_count + 1;
            #1; // Sample shortly after clock edge
            if (current_state !== exp_state || 
                car_lights !== exp_car || 
                walk_led !== exp_walk || 
                dont_walk_solid !== exp_dw_solid || 
                dont_walk_flash !== exp_dw_flash) begin
                $display("[FAIL] Vector %0d: %s | State: %b, Car: %b, Walk: %b, DW: %b/%b", 
                         vector_count, test_name, current_state, car_lights, walk_led, dont_walk_solid, dont_walk_flash);
                errors = errors + 1;
            end else begin
                $display("[PASS] Vector %0d: %s", vector_count, test_name);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        ped_req = 0;
        timer_done = 0;

        // -----------------------------------------------------------------
        // Vector 1: Synchronous Reset Assertion
        // -----------------------------------------------------------------
        @(posedge clk);
        rst = 1;
        @(posedge clk);
        check_vector(2'b00, 3'b001, 1'b0, 1'b1, 1'b0, "Vector 1: Reset to S_CAR_GREEN");

        // -----------------------------------------------------------------
        // Vector 2: Stay in CAR_GREEN with no pedestrian input
        // -----------------------------------------------------------------
        rst = 0;
        ped_req = 0;
        @(posedge clk);
        check_vector(2'b00, 3'b001, 1'b0, 1'b1, 1'b0, "Vector 2: S_CAR_GREEN Idle");

        // -----------------------------------------------------------------
        // Vector 3: Pedestrian press triggers transition to CAR_YELLOW
        // -----------------------------------------------------------------
        ped_req = 1;
        @(posedge clk);
        ped_req = 0;
        check_vector(2'b01, 3'b010, 1'b0, 1'b1, 1'b0, "Vector 3: Transition to S_CAR_YELLOW");

        // -----------------------------------------------------------------
        // Vector 4: CAR_YELLOW holds while timer_done is 0
        // -----------------------------------------------------------------
        timer_done = 0;
        @(posedge clk);
        check_vector(2'b01, 3'b010, 1'b0, 1'b1, 1'b0, "Vector 4: Hold in S_CAR_YELLOW");

        // -----------------------------------------------------------------
        // Vector 5: Timer expiry triggers transition to S_WALK
        // -----------------------------------------------------------------
        timer_done = 1;
        @(posedge clk);
        timer_done = 0;
        check_vector(2'b10, 3'b100, 1'b1, 1'b0, 1'b0, "Vector 5: Transition to S_WALK");

        // -----------------------------------------------------------------
        // Vector 6: S_WALK holds while timer_done is 0
        // -----------------------------------------------------------------
        timer_done = 0;
        @(posedge clk);
        check_vector(2'b10, 3'b100, 1'b1, 1'b0, 1'b0, "Vector 6: Hold in S_WALK");

        // -----------------------------------------------------------------
        // Vector 7: Timer expiry triggers transition to S_FLASH_DONT_WALK
        // -----------------------------------------------------------------
        timer_done = 1;
        @(posedge clk);
        timer_done = 0;
        check_vector(2'b11, 3'b100, 1'b0, 1'b0, 1'b1, "Vector 7: Transition to S_FLASH_DONT_WALK");

        // -----------------------------------------------------------------
        // Vector 8: Flash state completes and returns to S_CAR_GREEN
        // -----------------------------------------------------------------
        timer_done = 1;
        @(posedge clk);
        timer_done = 0;
        check_vector(2'b00, 3'b001, 1'b0, 1'b1, 1'b0, "Vector 8: Loop back to S_CAR_GREEN");

        // -----------------------------------------------------------------
        // Final Summary
        // -----------------------------------------------------------------
        $display("--------------------------------------------------");
        if (errors == 0) begin
            $display("ALL %0d TEST VECTORS PASSED SUCCESSFULLY!", vector_count);
        end else begin
            $display("TEST FAILED WITH %0d ERROR(S).", errors);
        end
        $display("--------------------------------------------------");
        $finish;
    end
endmodule
