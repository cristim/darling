cmake_minimum_required(VERSION 3.16)
project(m68kslice C CXX ASM)
enable_testing()
add_subdirectory(src/startup/mldr/emu/m68k m68k)
