cmake_minimum_required(VERSION 3.22)

project(FOC-Drive-Multi-Platform 
    VERSION 1.0.0
    LANGUAGES C CXX ASM
)

# Set C/C++ standards
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Export compile commands for IDE
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Options
option(BUILD_STM32 "Build STM32 firmware" ON)
option(BUILD_PICO "Build Raspberry Pi Pico firmware" ON)
option(BUILD_BBB "Build BeagleBone Black firmware" ON)
option(BUILD_TESTS "Build unit tests" ON)

# Add subdirectories conditionally
if(BUILD_STM32)
    add_subdirectory(firmware/stm32)
endif()

if(BUILD_PICO)
    add_subdirectory(firmware/pico)
endif()

if(BUILD_BBB)
    add_subdirectory(firmware/bbb)
endif()

if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()
