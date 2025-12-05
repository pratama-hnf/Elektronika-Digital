// ============================================================================
// File: greenhouse_fsm_tb.v
// Purpose: Comprehensive Testbench untuk FSM Greenhouse Control
// Target: Icarus Verilog (iverilog) + GTKWave
// Author: Hanif Raditya Pratama (2042241065)
// Date: December 2025
// ============================================================================

`timescale 1ns / 1ps

module greenhouse_fsm_tb;

// ============================================================================
// Testbench Signals
// ============================================================================
reg clk;
reg rst;

// 6 Sensor Inputs
reg S1, S2, S3, S4, S5, S6;

// 3-bit State Output
wire [2:0] state_out;

// 6 Actuator Outputs
wire A1, A2, A3, A4, A5, A6;

// Debug signals
wire [5:0] sensor_bus;
wire all_normal, gas_emergency;

// State name for display
reg [127:0] state_name;

// Test counters
integer test_count = 0;
integer pass_count = 0;
integer fail_count = 0;

// ============================================================================
// Instantiate Unit Under Test (UUT)
// ============================================================================
greenhouse_fsm uut (
    .clk(clk),
    .rst(rst),
    .S1(S1),
    .S2(S2),
    .S3(S3),
    .S4(S4),
    .S5(S5),
    .S6(S6),
    .state_out(state_out),
    .A1(A1),
    .A2(A2),
    .A3(A3),
    .A4(A4),
    .A5(A5),
    .A6(A6),
    .sensor_bus(sensor_bus),
    .all_normal(all_normal),
    .gas_emergency(gas_emergency)
);

// ============================================================================
// Clock Generation (100 MHz = 10ns period)
// ============================================================================
always begin
    clk = 1'b0;
    #5;  // 5ns LOW
    clk = 1'b1;
    #5;  // 5ns HIGH
end

// ============================================================================
// State Name Display
// ============================================================================
always @(*) begin
    case (state_out)
        3'b000: state_name = "q0_NORMAL";
        3'b001: state_name = "q1_HOT";
        3'b010: state_name = "q2_DRY_AIR";
        3'b011: state_name = "q3_DRY_SOIL";
        3'b100: state_name = "q4_LOW_LIGHT";
        3'b101: state_name = "q5_LOW_CO2";
        3'b110: state_name = "q6_EMERGENCY";
        default: state_name = "UNKNOWN";
    endcase
end

// ============================================================================
// Test Procedure Tasks
// ============================================================================
task reset_system;
begin
    rst = 1'b1;
    S1 = 1'b0;
    S2 = 1'b0;
    S3 = 1'b0;
    S4 = 1'b0;
    S5 = 1'b0;
    S6 = 1'b0;
    #20;
    rst = 1'b0;
    #20;
end
endtask

task set_sensors;
    input s1, s2, s3, s4, s5, s6;
begin
    S1 = s1;
    S2 = s2;
    S3 = s3;
    S4 = s4;
    S5 = s5;
    S6 = s6;
end
endtask

task check_state;
    input [2:0] expected_state;
    input [127:0] test_desc;
begin
    test_count = test_count + 1;
    if (state_out == expected_state) begin
        pass_count = pass_count + 1;
        $display(" ✓ PASS: %s (Expected=%b, Got=%b)", test_desc, expected_state, state_out);
    end else begin
        fail_count = fail_count + 1;
        $display(" ✗ FAIL: %s (Expected=%b, Got=%b)", test_desc, expected_state, state_out);
    end
end
endtask

task check_actuator;
    input expected_output;
    input actual_output;
    input [127:0] actuator_name;
begin
    test_count = test_count + 1;
    if (actual_output == expected_output) begin
        pass_count = pass_count + 1;
        $display(" ✓ PASS: %s (Expected=%b, Got=%b)", actuator_name, expected_output, actual_output);
    end else begin
        fail_count = fail_count + 1;
        $display(" ✗ FAIL: %s (Expected=%b, Got=%b)", actuator_name, expected_output, actual_output);
    end
end
endtask

// ============================================================================
// Main Test Stimulus
// ============================================================================
initial begin
    // VCD file for GTKWave
    $dumpfile("greenhouse_simulation.vcd");
    $dumpvars(0, greenhouse_fsm_tb);
    
    $display("════════════════════════════════════════════════════════════════");
    $display(" FSM GREENHOUSE CONTROL - COMPREHENSIVE TESTBENCH");
    $display(" Digital Control System Validation");
    $display("════════════════════════════════════════════════════════════════");
    $display("");
    
    // ======================================================================
    // RESET PHASE
    // ======================================================================
    $display("═══ INITIALIZATION ═══");
    reset_system();
    $display("System reset complete at t=%0t ns", $time);
    $display("");
    
    // ======================================================================
    // TEST CASE 1: Normal Operation (All Sensors Normal)
    // ======================================================================
    $display("═══ TEST CASE 1: NORMAL OPERATION ═══");
    $display("Input: S1=0 S2=0 S3=0 S4=0 S5=0 S6=0 (all normal)");
    $display("Expected: State=q0_NORMAL, All actuators OFF");
    
    set_sensors(0, 0, 0, 0, 0, 0);
    #50;
    
    $display("Result @ t=%0t ns:", $time);
    $display(" State: %s (%b)", state_name, state_out);
    $display(" Actuators: A1=%b A2=%b A3=%b A4=%b A5=%b A6=%b", A1, A2, A3, A4, A5, A6);
    check_state(3'b000, "State should be NORMAL");
    check_actuator(0, A1, "Kipas should be OFF");
    check_actuator(0, A6, "Fogger should be OFF");
    $display("");
    
    // ======================================================================
    // TEST CASE 2: Temperature Abnormal (Hot)
    // ======================================================================
    $display("═══ TEST CASE 2: TEMPERATURE ABNORMAL (HOT) ═══");
    $display("Input: S1=1 (Suhu tinggi)");
    $display("Expected: State=q1_HOT, Kipas & Ventilasi ON");
    
    set_sensors(1, 0, 0, 0, 0, 0);
    #50;
    
    $display("Result @ t=%0t ns:", $time);
    $display(" State: %s (%b)", state_name, state_out);
    $display(" Actuators: A1=%b A2=%b A3=%b A4=%b A5=%b A6=%b", A1, A2, A3, A4, A5, A6);
    check_state(3'b001, "State should be HOT");
    check_actuator(1, A1, "Kipas should be ON");
    check_actuator(1, A5, "Ventilasi should be ON");
    check_actuator(0, A2, "Irigasi should be OFF");
    $display("");
    
    // ======================================================================
    // TEST CASE 3: Humidity Low (Dry Air)
    // ======================================================================
    $display("═══ TEST CASE 3: HUMIDITY LOW (DRY AIR) ═══");
    reset_system();
    set_sensors(0, 1, 0, 0, 0, 0);
    #50;
    
    $display("Result @ t=%0t ns:", $time);
    check_state(3'b010, "State should be DRY_AIR");
    check_actuator(1, A6, "Fogger should be ON");
    check_actuator(0, A1, "Kipas should be OFF");
    $display("");
    
    // ======================================================================
    // TEST CASE 4: Low Light
    // ======================================================================
    $display("═══ TEST CASE 4: LOW LIGHT ═══");
    reset_system();
    set_sensors(0, 0, 1, 0, 0, 0);
    #50;
    
    check_state(3'b100, "State should be LOW_LIGHT");
    check_actuator(1, A3, "LED Grow Light should be ON");
    $display("");
    
    // ======================================================================
    // TEST CASE 5: Dry Soil
    // ======================================================================
    $display("═══ TEST CASE 5: DRY SOIL ═══");
    reset_system();
    set_sensors(0, 0, 0, 1, 0, 0);
    #50;
    
    check_state(3'b011, "State should be DRY_SOIL");
    check_actuator(1, A2, "Irigasi should be ON");
    $display("");
    
    // ======================================================================
    // TEST CASE 6: Low CO2
    // ======================================================================
    $display("═══ TEST CASE 6: LOW CO2 ═══");
    reset_system();
    set_sensors(0, 0, 0, 0, 1, 0);
    #50;
    
    check_state(3'b101, "State should be LOW_CO2");
    check_actuator(1, A4, "Valve CO2 should be ON");
    $display("");
    
    // ======================================================================
    // TEST CASE 7: Priority Test (S1 vs S2)
    // ======================================================================
    $display("═══ TEST CASE 7: PRIORITY TEST (S1 > S2) ═══");
    $display("Input: S1=1 S2=1 (both active)");
    $display("Expected: S1 wins (HOT state)");
    
    reset_system();
    set_sensors(1, 1, 0, 0, 0, 0);
    #50;
    
    check_state(3'b001, "S1 priority: should be HOT, not DRY_AIR");
    $display("");
    
    // ======================================================================
    // TEST CASE 8: EMERGENCY GAS (Priority Override)
    // ======================================================================
    $display("═══ TEST CASE 8: EMERGENCY GAS (S6 OVERRIDE) ═══");
    $display("Input: S1=1 S2=1 S3=1 S4=1 S5=1 S6=1 (all active)");
    $display("Expected: S6 overrides all → EMERGENCY state");
    
    reset_system();
    set_sensors(1, 1, 1, 1, 1, 1);
    #50;
    
    $display("Result @ t=%0t ns:", $time);
    $display(" State: %s (%b)", state_name, state_out);
    $display(" Gas Emergency Flag: %b", gas_emergency);
    $display(" Actuators: A1=%b A2=%b A3=%b A4=%b A5=%b A6=%b", A1, A2, A3, A4, A5, A6);
    check_state(3'b110, "State should be EMERGENCY (S6 override)");
    check_actuator(1, A1, "Emergency: Kipas should be ON");
    check_actuator(1, A5, "Emergency: Ventilasi should be ON");
    check_actuator(1, A6, "Emergency: Fogger should be ON");
    $display("");
    
    // ======================================================================
    // TEST CASE 9: Gas Only (Non-Hot Emergency)
    // ======================================================================
    $display("═══ TEST CASE 9: GAS ONLY ═══");
    reset_system();
    set_sensors(0, 0, 0, 0, 0, 1);
    #50;
    
    check_state(3'b110, "State should be EMERGENCY");
    check_actuator(1, gas_emergency, "Gas emergency flag should be HIGH");
    $display("");
    
    // ======================================================================
    // TEST CASE 10: Return to Normal
    // ======================================================================
    $display("═══ TEST CASE 10: RETURN TO NORMAL ═══");
    set_sensors(0, 0, 0, 0, 0, 0);
    #50;
    
    $display("Result @ t=%0t ns:", $time);
    check_state(3'b000, "Should return to NORMAL");
    check_actuator(0, A1, "All actuators should be OFF");
    check_actuator(0, A6, "All actuators should be OFF");
    $display("");
    
    // ======================================================================
    // TEST SUMMARY
    // ======================================================================
    
    $display("════════════════════════════════════════════════════════════════");
    $display(" TEST SUMMARY REPORT");
    $display("════════════════════════════════════════════════════════════════");
    $display(" Total Tests: %0d", test_count);
    $display(" Passed: %0d", pass_count);
    $display(" Failed: %0d", fail_count);
    $display(" Success Rate: %0.1f%%", (100.0 * pass_count) / test_count);
    
    $display("════════════════════════════════════════════════════════════════");
    
    if (fail_count == 0) begin
        $display("");
        $display("✓✓✓ ALL TESTS PASSED ✓✓✓");
        $display("");
    end else begin
        $display("");
        $display("✗✗✗ SOME TESTS FAILED - REVIEW DESIGN ✗✗✗");
        $display("");
    end
    
    // End simulation
    #50;
    $display("Simulation complete at t=%0t ns", $time);
    $display("VCD file saved: greenhouse_simulation.vcd");
    $finish;
end

endmodule

// ============================================================================
// END OF greenhouse_fsm_tb.v
// ============================================================================