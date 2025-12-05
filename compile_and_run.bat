@echo off
REM ==============================================================================
REM File: compile_and_run.bat
REM Purpose: Compile dan simulate Verilog dengan Icarus Verilog (Windows)
REM Usage: Double-click or run dari command prompt
REM ==============================================================================

setlocal enabledelayedexpansion

cls

echo.
echo ══════════════════════════════════════════════════════════════
echo   FSM GREENHOUSE CONTROL - VERILOG SIMULATION (Windows)
echo   Digital Control System for Tropical Greenhouse
echo   Icarus Verilog + GTKWave
echo ══════════════════════════════════════════════════════════════
echo.

REM Check if iverilog exists
where iverilog >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ ERROR: iverilog tidak terinstall atau tidak ada di PATH!
    echo.
    echo Installation instructions:
    echo   1. Download Icarus Verilog dari: http://bleyer.org/icarus/
    echo   2. Run installer (pilih "Add to PATH" saat instalasi)
    echo   3. Reboot system
    echo.
    echo Atau gunakan Scoop Package Manager:
    echo   scoop install iverilog gtkwave
    echo.
    pause
    exit /b 1
)

echo ╔════════════════════════════════════════════════════════════╗
echo ║  STEP 1: COMPILING VERILOG FILES                           ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo Compiling:
echo   - greenhouse_fsm.v (Main module)
echo   - greenhouse_fsm_tb.v (Testbench)
echo.

iverilog -o greenhouse_sim.vvp greenhouse_fsm.v greenhouse_fsm_tb.v

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ✗ COMPILATION FAILED!
    echo   Please check syntax errors in Verilog files
    echo.
    pause
    exit /b 1
)

echo ✓ Compilation successful!
echo   Output: greenhouse_sim.vvp (compiled binary)
echo.

echo ╔════════════════════════════════════════════════════════════╗
echo ║  STEP 2: RUNNING SIMULATION                                ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

vvp greenhouse_sim.vvp

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ✗ SIMULATION FAILED!
    pause
    exit /b 1
)

echo.
echo ✓ Simulation completed successfully!
echo.

REM Check if VCD file was created
if exist greenhouse_simulation.vcd (
    echo ╔════════════════════════════════════════════════════════════╗
    echo ║  STEP 3: WAVEFORM ANALYSIS                                 ║
    echo ╚════════════════════════════════════════════════════════════╝
    echo.
    echo ✓ VCD file generated: greenhouse_simulation.vcd
    echo.
    
    REM Try to open GTKWave if available
    where gtkwave >nul 2>nul
    if %ERRORLEVEL% EQU 0 (
        echo Opening GTKWave for waveform visualization...
        echo.
        start gtkwave greenhouse_simulation.vcd
        
        echo.
        echo ╔════════════════════════════════════════════════════════════╗
        echo ║  GTKWave USAGE TIPS:                                       ║
        echo ╚════════════════════════════════════════════════════════════╝
        echo.
        echo   1. Left panel: Expand modules/signals
        echo   2. Double-click signals to add to waveform view
        echo   3. Use zoom controls to inspect timing
        echo   4. Right-click for signal properties
        echo.
        echo   Recommended signals to trace:
        echo     - clk                (Clock signal)
        echo     - rst                (Reset signal)
        echo     - S1, S2, S3, S4, S5, S6 (Sensor inputs)
        echo     - state_out[2:0]     (FSM state)
        echo     - A1, A2, A3, A4, A5, A6 (Actuator outputs)
        echo.
    ) else (
        echo ⚠️  GTKWave not found. You can view waveforms later with:
        echo   gtkwave greenhouse_simulation.vcd
        echo.
    )
) else (
    echo ⚠️  WARNING: VCD file not generated!
)

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║  SIMULATION SUMMARY                                        ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo Files Generated:
echo   ✓ greenhouse_sim.vvp        - Compiled binary
echo   ✓ greenhouse_simulation.vcd  - Waveform data
echo.
echo Next Steps:
echo   1. Review console output above for test results
echo   2. Open waveforms in GTKWave (if installed)
echo   3. To re-run simulation: double-click this script again
echo   4. To clean up: delete .vvp and .vcd files
echo.
echo ═══════════════════════════════════════════════════════════
echo   Simulation Complete!
echo ═══════════════════════════════════════════════════════════
echo.

pause