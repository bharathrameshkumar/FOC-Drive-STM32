cmake_minimum_required(VERSION 3.10)
project(FOC-Drive-STM32)

# Enable C++ standard
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Add subdirectories
add_subdirectory(firmware/stm32)
add_subdirectory(firmware/pico)
add_subdirectory(tests)
