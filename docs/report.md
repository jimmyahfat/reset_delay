
# Code review

- Comments are out of sync with the code. For example, there is a comment talking about reset polarity but that has not been actually implemented.
- The clock_spacer module has not been declared so the code will fail to compile.
- It seems that the clk_spacer's job is to output a clk of different frequency. That can be implemented with just a counter or a PLL, however, design adds complexity that is not needed.
  We can just generate a delay based on the input clock with a counter.
- Besides the main issue with clk_spacer is that the output clk will depend on the reset. i.e: when reset is asserted, no clk_out will be generated and this is not going to drive the following always block.
- There is a typo in the always block RTL such that the reset_out will be loop stuck in a loop.
- In general, we have used a synchronous reset, but FPGAs will also support asynchronous resets. It a good idea to use asynchronous resets here specially with the 'problem' mentioned above.

Possible a bad practice: it is important to 'sanitise' parameters.
For example, it is possible that the DIVIDER actually evaluates to 0 when the user provides a DELAY=0 or to negative values.
The code will not behave as we intend in these case both in simulation, or on hardware.

# Methodology

Similar to setup and hold violations with clock and data ports on a Flipflop, there are recovery times and removal times with reset and data.

Recovery means a reset must be asserted *N* cycles before a clock edge (synonymous to setup time).
Removal means a reset must be stable *N* cycles after a clock edge (synonymous to hold times).

In general, it is a good idea to avoid a high fan out of a reset signal and to only reset control logic (such as tready and tvalid). Normally, datapath does not really need to be put into reset as the associated tvalid will mean the data is 'invalid' anyway. This applies to both FPGA and ASIC code.


It doesn't really matter whether we ***assert*** a reset synchronously or asynchronously. However, it is very important to ***deassert*** a reset synchronously to avoid any metastability issues.


To decide whether logic should be driven with a synchronous or an asynchronous reset, it is important to know that most FPGA primitives such as DSPs, BRAMs only have a synchronous reset. Therefore, if we just use asynchronous reset everwhere, the synthesis tool might not infer the primitives we intended.

Furthermore, in the fpga world, in general, all logic will always have a known 'power on' state. This will of course depend on the primitive mapped such as FDCE or FDRE but all primitives will be either reset to 1'b0 or 1'b1.

We cannot have certainty about this in the ASIC world, so I think most ASIC primitives will have an asynchronous reset.
The logic will be held in reset, and it will only be put out of reset once the clock is stable.

Finally, I also like to hold a block in reset for more than one clock cycle to make sure logic has been properly put in reset.


There seems to be a 'disconnect' between reset methodologies when designing FPGA and ASIC. But it is always possible to write code that support both by making sure a module supports both a synchronous and an asynchronous reset. At the toplevel, we should tie one of the resets based on the target and the synthesis tool should be able to optimise logic away.

```
always_ff @(posedge clk or negedge aresetn) begin
    if (aresetn == 1'b0) begin
        // synchronous reset
    end else if (sresetn == 1'b0) begin
        // asynchronous reset
    end else begin
        // code
    end
end
```

In the worst case, common blocks such as DSPs or RAMs can be isolated in a module hierarchy which can be 'hot plug' replaced at elaboration time and make it a flow problem.

For example, use the FPGA version of a block RAM with vivado.
And use the ASIC version of a RAM with dc.

Looking at UG949 Vivado design methodology (Pg49 - 51), vivado recommends using synchronous resets.



# Risks

Not sure about risks.