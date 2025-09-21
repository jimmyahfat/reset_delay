
// ----------------------------------------------------------------------------
// Header and copyrights
// ----------------------------------------------------------------------------
//
// This module takes in and outputs an asynchronous reset.
// The output reset will be asserted asynchronously (as soon as the input reset
// is asserted) and deasserted synchronous to the input clk_in after a delay.
// The delay is specified at elaboration and in seconds. The 'delayed' output
// reset is useful for blocks such as processors with deep pipelines that need
// stable clocks to properly come out of reset.

module reset_delay #(
    parameter integer RESET_POLARITY = 1,           // 1 - active high reset, 0 - active low reset
    parameter integer CLK_IN_FREQ_HZ = 100_000_000, // Input clock frequency in Hz
    parameter real    DELAY_SEC      = 0.10         // Delay in seconds
) (
    input wire clk_in,      // Input clock signal
    input wire reset,       // Reset signal
    output reg reset_out    // Output clock signal
);

    function integer max(integer lhs, rhs);
        max = lhs > rhs ? lhs : rhs;
    endfunction

    localparam integer COUNTER_MAX   = integer'(DELAY_SEC * CLK_IN_FREQ_HZ);
    localparam integer COUNTER_WIDTH = max($clog2(COUNTER_MAX), 1);

    // synopsys translate_off
    initial assert(RESET_POLARITY == 0 || RESET_POLARITY == 1);
    initial assert(COUNTER_MAX >= 0);
    // synopsys translate_on

    reg [COUNTER_WIDTH-1:0] counter;
    
    // Different logic depending on RESET_POLARITY. Active high?
    generate if (RESET_POLARITY == 1)
        always @(posedge clk_in or posedge reset) begin
            if (reset == 1'b1) begin
                counter <= 0;
                reset_out <= 1'b1;
            end else if (counter == ($bits(counter))'(COUNTER_MAX)) begin
                reset_out <= 1'b0;
            end else if (reset_out == 1'b1) begin
                counter <= counter + 1;
            end
        end
    endgenerate

    // Different logic depending on RESET_POLARITY. Active low?
    generate if (RESET_POLARITY == 0)
        always @(posedge clk_in or negedge reset) begin
            if (reset == 1'b0) begin
                counter <= 0;
                reset_out <= 1'b0;
            end else if (counter == ($bits(counter))'(COUNTER_MAX)) begin
                reset_out <= 1'b0;
            end else if (reset_out == 1'b0) begin
                counter <= counter + 1;
            end
        end
    endgenerate

endmodule
