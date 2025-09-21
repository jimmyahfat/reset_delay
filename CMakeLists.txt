
cmake_minimum_required(VERSION 3.0)

project(reset_delay)
find_package(verilator)

add_executable(testbench tb/reset_delay_tb.cpp)
verilate(testbench SOURCES rtl/reset_delay.v)

