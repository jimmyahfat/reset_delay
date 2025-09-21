module reset_delay #(
    parameter integer INPUT_CLOCK_FREQ = 125000000, // Default input clock frequency (100MHz)
    parameter integer OUTPUT_CLOCK_FREQ = 10,        // Default output clock frequency (1Hz)
    parameter integer DELAY = 1        // Default output clock frequency (1Hz)
)(
    input wire clk_in,   // Input clock signal
    input wire reset,    // Reset signal
    output reg reset_out   // Output clock signal
);

wire clk_out;

clock_spacer #(
    .INPUT_CLOCK_FREQ(INPUT_CLOCK_FREQ), // Default input clock frequency (100MHz)
    .OUTPUT_CLOCK_FREQ(OUTPUT_CLOCK_FREQ)        // Default output clock frequency (1Hz)
)clock_spacer0(
    .clk_in(clk_in),   // Input clock signal
    .reset(reset),    // Reset signal
    .clk_out(clk_out)   // Output clock signal
);


    // Calculate the divider value based on the input and output clock frequencies
    localparam integer DIVIDER = DELAY * OUTPUT_CLOCK_FREQ;

    reg [$clog2(DIVIDER)-1:0] counter; // Counter size based on the divider value

    // Determine reset condition based on the RESET_ACTIVE_HIGH parameter
    // Counter logic
    always @(posedge clk_out) begin
        if (reset) begin
            counter <= 0;
            reset_out <= 1;
        end else begin
            reset_out <= 1;
            if (counter == DIVIDER - 1) begin
                reset_out <= 0; // Toggle the output clock
            end else begin
                counter <= counter + 1;
            end
        end
    end

endmodule
