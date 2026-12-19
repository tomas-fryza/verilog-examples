// -----------------------------------------------------------
//! @brief Simple LED blinker (SystemVerilog)
//! @version 1.1
//! @copyright (c) 2026 Tomas Fryza, MIT license
//!
//! A 25-bit counter divides the input clock to generate
//! visible blinking on the onboard LEDs.
//
//  See also:
//    https://github.com/damdoy/ice40_ultraplus_examples/blob/master/leds/leds.v
//    https://www.youtube.com/watch?v=FcFbFTbngrw
//
//  Usage:
//    Simulation                : make sim SRC=blink.sv
//    Synthesis + Place & Route : make compile SRC=blink.sv
//    Program FPGA              : make download SRC=blink.sv
//    Generate PDF schematics   : make schematic SRC=blink.sv
//    Clean build files         : make clean
// -----------------------------------------------------------

`timescale 1 ns/1 ps

module blink (
    input wire clk,
    output wire led_0,
    output wire led_1,
    output wire led_2);

    logic [24:0] counter = '0;

    always_ff @(posedge clk) begin
        counter <= counter + 1'b1;
    end

    assign led_0 = counter[24];
    assign led_1 = counter[23];
    assign led_2 = counter[22];

endmodule
