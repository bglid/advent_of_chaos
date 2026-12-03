cmake_minimum_required(VERSION 3.16)
project(AoC LANGUAGES CXX)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(aoc_day2 sol.cpp graph.cpp)
target_compile_options(aoc_day2 PRIVATE -Wall -Wextra -Wpedantic)
