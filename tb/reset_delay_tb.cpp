#include <iostream>
#include <memory>

#include "Vreset_delay.h"
#include "verilated.h"

// Very simple verilator testbench.
// Testbench waits for 100 clk,
//                 then asserts the reset
//                 wait for 100 more clks
//                 deasserts the reset and wait until the output reset is deasserted
int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = std::make_unique<Vreset_delay>();

    int cyclecnt = 0;

    dut->clk_in = 0;
    dut->reset = 0;
    dut->eval();
    std::cout << "reset = 0" << std::endl;
    std::cout << "It is important that reset_out = 0" << std::endl;

    cyclecnt = 0;
    while (cyclecnt++ < 100) {
        dut->clk_in = 1;
        dut->eval();
        dut->clk_in = 0;
        dut->eval();
        assert(!dut->reset_out);
    }


    dut->reset = 1;
    dut->eval();
    assert(dut->reset_out);
    std::cout << "reset = 1" << std::endl;
    std::cout << "It is important that reset_out = 1 because I have the block has an asynchronous reset" << std::endl;

    cyclecnt = 0;
    while (cyclecnt++ < 100) {
        dut->clk_in = 1;
        dut->eval();
        dut->clk_in = 0;
        dut->eval();
        assert(dut->reset_out);
    }

    dut->reset = 0;
    dut->eval();
    assert(dut->reset_out);
    std::cout << "reset = 0" << std::endl;
    std::cout << "At this time, it is important for reset_out = 1 because the block will deassert the reset synchronously" << std::endl;
    std::cout << "Waiting for reset_out = 0" << std::endl;

    while (dut->reset_out == 1) {
        dut->clk_in = 1;
        dut->eval();
        dut->clk_in = 0;
        dut->eval();
    }

    cyclecnt = 0;
    while (!Verilated::gotFinish() && cyclecnt++ < 100) {
        dut->clk_in = 1;
        dut->eval();
        dut->clk_in = 0;
        dut->eval();
    }

    std::cout << "Done" << std::endl;

    // call final() to complete any final tasks
    dut->final();

}

