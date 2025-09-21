
# Simulating the code

Prerequisites:

Verilator 4.038 2020-07-11 rev v4.036-114-g0cd4a57ad
cmake version 3.0+

Instructions to run the testbench:

```
cmake -B build      # Create a build/ directory
cmake --build build # verilate the verilog and compile the generated c++
build/testbench     # run the testbench
```
