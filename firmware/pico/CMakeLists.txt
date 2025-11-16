cmake_minimum_required(VERSION 3.13)

# Pull in Pico SDK (must be before project)
include($ENV{PICO_SDK_PATH}/external/pico_sdk_import.cmake)

project(Pico_FOC C CXX ASM)

pico_sdk_init()

# Add your source files
add_executable(${PROJECT_NAME}
    src/main.c
)

# Link libraries
target_link_libraries(${PROJECT_NAME}
    pico_stdlib
    hardware_pwm
    hardware_adc
    hardware_i2c
)

# Enable USB output, disable UART output
pico_enable_stdio_usb(${PROJECT_NAME} 1)
pico_enable_stdio_uart(${PROJECT_NAME} 0)

# Create map/bin/hex files
pico_add_extra_outputs(${PROJECT_NAME})
