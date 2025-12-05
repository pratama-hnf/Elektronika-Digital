// ============================================================================
// File: greenhouse_fsm.v
// Project: Sistem Kendali Digital Lingkungan Greenhouse Tropis
// Author: Hanif Raditya Pratama (2042241065)
// Institution: Institut Teknologi Sepuluh Nopember
// Date: December 2025
// Description: 7-state FSM untuk kontrol otomatis greenhouse
// ============================================================================

`timescale 1ns / 1ps

module greenhouse_fsm(
    input wire clk,              // Clock signal (100 MHz)
    input wire rst,              // Reset (active high)
    
    // ========== 6 SENSOR INPUTS ==========
    input wire S1,               // Sensor Suhu (1 = T > 32°C)
    input wire S2,               // Sensor RH (1 = RH < 60%)
    input wire S3,               // Sensor Cahaya (1 = L < 500 lux)
    input wire S4,               // Sensor Kelembapan Tanah (1 = SM < 40%)
    input wire S5,               // Sensor CO₂ (1 = CO₂ < 400 ppm)
    input wire S6,               // Sensor Gas Berbahaya (1 = G > 50 ppm)
    
    // ========== STATE OUTPUT (3-bit encoding) ==========
    output reg [2:0] state_out,  // Q2 Q1 Q0
    
    // ========== 6 ACTUATOR OUTPUTS ==========
    output reg A1,               // Kipas Ventilasi
    output reg A2,               // Irigasi/Pompa Air
    output reg A3,               // Lampu LED Grow Light
    output reg A4,               // Valve Injeksi CO₂
    output reg A5,               // Aktuator Ventilasi Jendela/Atap
    output reg A6,               // Fogger/Humidifier
    
    // ========== DEBUG OUTPUTS ==========
    output wire [5:0] sensor_bus,
    output wire all_normal,
    output wire gas_emergency
);

// ============================================================================
// STATE ENCODING (3-bit D Flip-Flop register)
// ============================================================================
localparam [2:0] q0_NORMAL        = 3'b000;  // Normal - semua parameter aman
localparam [2:0] q1_HOT           = 3'b001;  // Panas - kipas & ventilasi ON
localparam [2:0] q2_DRY_AIR       = 3'b010;  // Kering udara - fogger ON
localparam [2:0] q3_DRY_SOIL      = 3'b011;  // Kering tanah - irigasi ON
localparam [2:0] q4_LOW_LIGHT     = 3'b100;  // Kurang cahaya - lampu ON
localparam [2:0] q5_LOW_CO2       = 3'b101;  // Kurang CO₂ - valve CO₂ ON
localparam [2:0] q6_EMERGENCY_GAS = 3'b110;  // Darurat gas - ventilasi maksimum

// ============================================================================
// INTERNAL SIGNALS
// ============================================================================
reg [2:0] current_state, next_state;

// ============================================================================
// SENSOR BUS (Concatenate all sensors)
// ============================================================================
assign sensor_bus = {S1, S2, S3, S4, S5, S6};

// ============================================================================
// COMBINATIONAL LOGIC: Status Evaluators
// ============================================================================
// Semua sensor normal (parallel check)
assign all_normal = ~(S1 | S2 | S3 | S4 | S5 | S6);

// Gas emergency override (prioritas tertinggi)
assign gas_emergency = S6;

// ============================================================================
// SEQUENTIAL LOGIC: State Register (D Flip-Flop behavior)
// ============================================================================
always @(posedge clk or posedge rst) begin
    if (rst) begin
        current_state <= q0_NORMAL;
    end else begin
        current_state <= next_state;
    end
end

// ============================================================================
// COMBINATIONAL LOGIC: Next State Logic (FSM Transitions)
// Prioritas: S6 > S1 > S2 > S4 > S3 > S5
// ============================================================================
always @(*) begin
    // Default: hold state
    next_state = current_state;
    
    // Prioritas transisi berdasarkan urutan sensor
    if (S6) begin
        // Gas berbahaya terdeteksi - EMERGENCY OVERRIDE!
        next_state = q6_EMERGENCY_GAS;
    end
    else if (S1) begin
        // Suhu tinggi
        next_state = q1_HOT;
    end
    else if (S2) begin
        // Kelembapan udara rendah
        next_state = q2_DRY_AIR;
    end
    else if (S4) begin
        // Kelembapan tanah rendah
        next_state = q3_DRY_SOIL;
    end
    else if (S3) begin
        // Intensitas cahaya rendah
        next_state = q4_LOW_LIGHT;
    end
    else if (S5) begin
        // CO₂ rendah
        next_state = q5_LOW_CO2;
    end
    else begin
        // Semua sensor normal
        next_state = q0_NORMAL;
    end
end

// ============================================================================
// COMBINATIONAL LOGIC: Output Logic (Actuator Control)
// Model Moore: Output hanya bergantung pada state
// ============================================================================
always @(*) begin
    // Default: all OFF
    A1 = 1'b0;  // Kipas
    A2 = 1'b0;  // Irigasi
    A3 = 1'b0;  // Lampu LED
    A4 = 1'b0;  // Valve CO₂
    A5 = 1'b0;  // Ventilasi
    A6 = 1'b0;  // Fogger
    
    case (current_state)
        q0_NORMAL: begin
            // Semua aktuator OFF - kondisi optimal
            // Output tetap default (semua 0)
        end
        
        q1_HOT: begin
            // Panas - aktifkan pendinginan
            A1 = 1'b1;  // Kipas ON untuk sirkulasi
            A5 = 1'b1;  // Ventilasi ON untuk buang panas
        end
        
        q2_DRY_AIR: begin
            // Udara kering - aktifkan humidifier
            A6 = 1'b1;  // Fogger ON untuk tingkatkan kelembapan
        end
        
        q3_DRY_SOIL: begin
            // Tanah kering - aktifkan irigasi
            A2 = 1'b1;  // Pompa air ON untuk penyiraman
        end
        
        q4_LOW_LIGHT: begin
            // Cahaya kurang - aktifkan lampu tambahan
            A3 = 1'b1;  // LED Grow Light ON
        end
        
        q5_LOW_CO2: begin
            // CO₂ rendah - aktifkan injeksi CO₂
            A4 = 1'b1;  // Valve CO₂ ON
        end
        
        q6_EMERGENCY_GAS: begin
            // DARURAT GAS - ventilasi maksimum!
            A1 = 1'b1;  // Kipas ON maksimum
            A5 = 1'b1;  // Ventilasi ON penuh
            A6 = 1'b1;  // Fogger ON (bantu encerkan gas)
        end
        
        default: begin
            // Failsafe: all OFF
        end
    endcase
end

// ============================================================================
// OUTPUT ASSIGNMENT: State to output port
// ============================================================================
always @(*) begin
    state_out = current_state;
end

endmodule

// ============================================================================
// END OF greenhouse_fsm.v
// ============================================================================