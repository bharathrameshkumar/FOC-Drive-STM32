#!/bin/bash

set -e  # Exit on error

echo "=== STM32 + Pico + BBB Project Setup ==="
echo ""

# Project name
PROJECT_NAME="FOC-Drive-Multi-Platform"

# Create project structure
echo "Creating project structure..."
mkdir -p firmware/stm32/{Core/{Inc,Src},Drivers,FOC/{Inc,Src}}
mkdir -p firmware/pico/{src,include}
mkdir -p firmware/bbb/{src,include}
mkdir -p tests/{unit,integration,mocks}
mkdir -p docs/{images,datasheets}
mkdir -p tools/{scripts,configs}
mkdir -p .vscode
mkdir -p .github/workflows
mkdir -p cmake

# Create CMake toolchain files
echo "Creating CMake toolchain files..."

# STM32 Toolchain
cat > cmake/stm32-toolchain.cmake <<'EOL'
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)

# Specify the cross compiler
set(CMAKE_C_COMPILER arm-none-eabi-gcc)
set(CMAKE_CXX_COMPILER arm-none-eabi-g++)
set(CMAKE_ASM_COMPILER arm-none-eabi-gcc)
set(CMAKE_AR arm-none-eabi-ar)
set(CMAKE_OBJCOPY arm-none-eabi-objcopy)
set(CMAKE_OBJDUMP arm-none-eabi-objdump)
set(CMAKE_SIZE arm-none-eabi-size)

# Processor specific flags
set(CPU_FLAGS "-mcpu=cortex-m3 -mthumb -mfloat-abi=soft")

set(CMAKE_C_FLAGS_INIT "${CPU_FLAGS} -fdata-sections -ffunction-sections -Wall")
set(CMAKE_CXX_FLAGS_INIT "${CPU_FLAGS} -fdata-sections -ffunction-sections -Wall")
set(CMAKE_EXE_LINKER_FLAGS_INIT "${CPU_FLAGS} -specs=nano.specs -specs=nosys.specs -Wl,--gc-sections")

# Search for programs in the build host directories
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
EOL

# Root CMakeLists.txt
cat > CMakeLists.txt <<'EOL'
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
EOL

# STM32 CMakeLists.txt
cat > firmware/stm32/CMakeLists.txt <<'EOL'
cmake_minimum_required(VERSION 3.22)

# Must be set before project()
set(CMAKE_TOOLCHAIN_FILE ${CMAKE_SOURCE_DIR}/cmake/stm32-toolchain.cmake)

project(STM32_FOC C ASM)

# MCU Configuration
set(MCU_FAMILY STM32F1xx)
set(MCU_MODEL STM32F103xB)
set(MCU_LINKER_SCRIPT ${CMAKE_CURRENT_SOURCE_DIR}/STM32F103RBTx_FLASH.ld)

# Sources (to be populated after CubeMX generation)
file(GLOB_RECURSE SOURCES
    "Core/Src/*.c"
    "Core/Startup/*.s"
    "FOC/Src/*.c"
)

# Includes
include_directories(
    Core/Inc
    FOC/Inc
    Drivers/${MCU_FAMILY}_HAL_Driver/Inc
    Drivers/${MCU_FAMILY}_HAL_Driver/Inc/Legacy
    Drivers/CMSIS/Device/ST/${MCU_FAMILY}/Include
    Drivers/CMSIS/Include
)

# Defines
add_definitions(
    -D${MCU_MODEL}
    -DUSE_HAL_DRIVER
)

# Compiler options
add_compile_options(
    -Wall
    -Wextra
    -Wpedantic
    -fdata-sections
    -ffunction-sections
    $<$<CONFIG:Debug>:-Og -g3>
    $<$<CONFIG:Release>:-O2>
)

# Create executable
add_executable(${PROJECT_NAME}.elf ${SOURCES})

# Linker options
target_link_options(${PROJECT_NAME}.elf PRIVATE
    -T${MCU_LINKER_SCRIPT}
    -Wl,-Map=${PROJECT_NAME}.map,--cref
    -Wl,--gc-sections
    -Wl,--print-memory-usage
)

# Post-build commands
add_custom_command(TARGET ${PROJECT_NAME}.elf POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${PROJECT_NAME}.elf> ${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}.elf> ${PROJECT_NAME}.bin
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${PROJECT_NAME}.elf>
    COMMENT "Building HEX and BIN files"
)
EOL

# Pico CMakeLists.txt
cat > firmware/pico/CMakeLists.txt <<'EOL'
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
EOL

# Tests CMakeLists.txt with Unity
cat > tests/CMakeLists.txt <<'EOL'
cmake_minimum_required(VERSION 3.10)

project(FOC_Tests C)

# Download Unity if not present
include(FetchContent)
FetchContent_Declare(
    unity
    GIT_REPOSITORY https://github.com/ThrowTheSwitch/Unity.git
    GIT_TAG v2.5.2
)
FetchContent_MakeAvailable(unity)

# Include Unity
include_directories(${unity_SOURCE_DIR}/src)

# Test files
set(TEST_SOURCES
    unit/test_main.c
    unit/test_foc_calculations.c
)

# Create test executable
add_executable(run_tests
    ${TEST_SOURCES}
    ${unity_SOURCE_DIR}/src/unity.c
)

# Add tests
enable_testing()
add_test(NAME FOC_Unit_Tests COMMAND run_tests)
EOL

# Sample test file
cat > tests/unit/test_main.c <<'EOL'
#include "unity.h"

void setUp(void) {
    // Set up before each test
}

void tearDown(void) {
    // Clean up after each test
}

void test_example(void) {
    TEST_ASSERT_EQUAL(1, 1);
}

int main(void) {
    UNITY_BEGIN();
    RUN_TEST(test_example);
    return UNITY_END();
}
EOL

# Create placeholder for FOC calculations test
touch tests/unit/test_foc_calculations.c

# .gitignore
cat > .gitignore <<'EOL'
# Build outputs
build/
cmake-build-*/
*.elf
*.hex
*.bin
*.map
*.o
*.d

# IDE-specific
.idea/
.vscode/*
!.vscode/settings.json
!.vscode/tasks.json
!.vscode/launch.json
!.vscode/extensions.json
*.swp
*.swo
*~

# STM32CubeMX
*.ioc.bak
*.mxproject.bak
.mxproject

# Pico SDK
pico-sdk/

# OS specific
Thumbs.db
.DS_Store

# Logs
*.log

# Python cache (if using Python scripts)
__pycache__/
*.pyc
EOL

# VSCode settings
cat > .vscode/settings.json <<'EOL'
{
    "cmake.configureOnOpen": false,
    "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools",
    "files.associations": {
        "*.h": "c",
        "*.c": "c"
    },
    "C_Cpp.default.compilerPath": "/usr/bin/arm-none-eabi-gcc",
    "C_Cpp.default.intelliSenseMode": "gcc-arm",
    "editor.formatOnSave": true,
    "editor.rulers": [80, 120]
}
EOL

# VSCode tasks
cat > .vscode/tasks.json <<'EOL'
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Build STM32",
            "type": "shell",
            "command": "cmake --build build/stm32",
            "group": {
                "kind": "build",
                "isDefault": true
            },
            "problemMatcher": ["$gcc"]
        },
        {
            "label": "Clean Build",
            "type": "shell",
            "command": "rm -rf build && mkdir -p build/stm32",
            "group": "build"
        },
        {
            "label": "Flash STM32",
            "type": "shell",
            "command": "st-flash write build/stm32/STM32_FOC.bin 0x8000000",
            "group": "build",
            "problemMatcher": []
        }
    ]
}
EOL

# VSCode launch config (for debugging)
cat > .vscode/launch.json <<'EOL'
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Debug STM32 (OpenOCD)",
            "type": "cppdbg",
            "request": "launch",
            "program": "${workspaceFolder}/build/stm32/STM32_FOC.elf",
            "args": [],
            "stopAtEntry": true,
            "cwd": "${workspaceFolder}",
            "environment": [],
            "externalConsole": false,
            "MIMode": "gdb",
            "miDebuggerPath": "/usr/bin/arm-none-eabi-gdb",
            "setupCommands": [
                {
                    "description": "Enable pretty-printing for gdb",
                    "text": "-enable-pretty-printing",
                    "ignoreFailures": true
                }
            ],
            "miDebuggerServerAddress": "localhost:3333"
        }
    ]
}
EOL

# Enhanced GitHub Actions with proper toolchain
cat > .github/workflows/build_and_test.yml <<'EOL'
name: Build and Test

on: [push, pull_request]

jobs:
  build-stm32:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install ARM Toolchain
        run: |
          sudo apt-get update
          sudo apt-get install -y gcc-arm-none-eabi binutils-arm-none-eabi cmake
      
      - name: Build STM32 Firmware
        run: |
          mkdir -p build/stm32
          cd build/stm32
          cmake -DCMAKE_BUILD_TYPE=Release ../../firmware/stm32
          make
      
      - name: Upload STM32 Artifacts
        uses: actions/upload-artifact@v3
        with:
          name: stm32-firmware
          path: |
            build/stm32/*.hex
            build/stm32/*.bin

  build-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install Dependencies
        run: |
          sudo apt-get update
          sudo apt-get install -y cmake gcc g++
      
      - name: Build and Run Tests
        run: |
          mkdir -p build/tests
          cd build/tests
          cmake ../../tests
          make
          ctest --output-on-failure --verbose

  build-pico:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Install Pico SDK
        run: |
          sudo apt-get update
          sudo apt-get install -y cmake gcc-arm-none-eabi libnewlib-arm-none-eabi build-essential
          git clone https://github.com/raspberrypi/pico-sdk.git --depth 1
          cd pico-sdk
          git submodule update --init
      
      - name: Build Pico Firmware
        run: |
          export PICO_SDK_PATH=${{ github.workspace }}/pico-sdk
          mkdir -p build/pico
          cd build/pico
          cmake ../../firmware/pico
          make
EOL

# README.md
cat > README.md <<'EOL'
# FOC Drive - Multi-Platform Motor Control

Embedded firmware for Field-Oriented Control (FOC) of BLDC motors across multiple platforms.

## 🎯 Project Overview

This project implements FOC algorithms for motor control on:
- **STM32F103RB** (Nucleo board) - Primary controller
- **Raspberry Pi Pico 2 W** - Secondary/test platform
- **BeagleBone Black** - Data logging & monitoring

## 🛠️ Hardware Requirements

- STM32F103RB Nucleo Board
- Raspberry Pi Pico 2 W
- BeagleBone Black
- ST-Link V2 (for STM32 flashing/debugging)
- USB cables

## 📋 Prerequisites

### Ubuntu/Linux
```bash
# ARM Toolchain
sudo apt-get install gcc-arm-none-eabi binutils-arm-none-eabi gdb-multiarch

# Build tools
sudo apt-get install cmake make ninja-build

# Flash tools
sudo apt-get install stlink-tools openocd

# Pico SDK dependencies
sudo apt-get install git cmake gcc-arm-none-eabi libnewlib-arm-none-eabi build-essential
```

### macOS
```bash
brew install cmake
brew install --cask gcc-arm-embedded
brew install stlink
brew install openocd
```

### Pico SDK Setup
```bash
git clone https://github.com/raspberrypi/pico-sdk.git
cd pico-sdk
git submodule update --init
export PICO_SDK_PATH=/path/to/pico-sdk
```

## 🚀 Quick Start

### 1. Clone and Setup
```bash
git clone <your-repo-url>
cd FOC-Drive-Multi-Platform
```

### 2. Generate STM32 Base Project
- Open STM32CubeMX
- Load `firmware/stm32/STM32F103RB.ioc` (create new if not exists)
- Configure peripherals (TIM for PWM, ADC for current sensing)
- Generate code into `firmware/stm32/`

### 3. Build STM32
```bash
mkdir -p build/stm32 && cd build/stm32
cmake -DCMAKE_TOOLCHAIN_FILE=../../cmake/stm32-toolchain.cmake ../../firmware/stm32
make -j$(nproc)
```

### 4. Flash STM32
```bash
st-flash write STM32_FOC.bin 0x8000000
# OR use OpenOCD
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c "program STM32_FOC.elf verify reset exit"
```

### 5. Build Pico
```bash
export PICO_SDK_PATH=/path/to/pico-sdk
mkdir -p build/pico && cd build/pico
cmake ../../firmware/pico
make
# Flash by copying .uf2 file to Pico in bootloader mode
```

### 6. Run Tests
```bash
mkdir -p build/tests && cd build/tests
cmake ../../tests
make
ctest --output-on-failure
```

## 📁 Project Structure

```
├── firmware/
│   ├── stm32/          # STM32 firmware
│   ├── pico/           # Pico firmware
│   └── bbb/            # BeagleBone Black
├── tests/              # Unit tests
├── docs/               # Documentation
├── tools/              # Helper scripts
├── cmake/              # CMake toolchains
└── .github/workflows/  # CI/CD
```

## 🔧 Development Workflow

1. Create feature branch
2. Make changes
3. Build locally: `cmake --build build/stm32`
4. Run tests: `ctest`
5. Push - CI runs automatically
6. Create pull request

## 📝 VSCode Integration

Open folder in VSCode. Extensions recommended:
- C/C++ (Microsoft)
- CMake Tools
- Cortex-Debug

Build tasks available:
- `Ctrl+Shift+B`: Build STM32
- `F5`: Debug with OpenOCD

## 🐛 Debugging

### STM32 with OpenOCD
```bash
# Terminal 1
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg

# Terminal 2
arm-none-eabi-gdb build/stm32/STM32_FOC.elf
(gdb) target remote :3333
(gdb) load
(gdb) continue
```

## 📊 Testing

```bash
# Run all tests
ctest

# Run specific test
./build/tests/run_tests
```

## 📚 Documentation

See `docs/` folder for:
- Design notes
- Hardware schematics
- Algorithm details
- Datasheets

## 🤝 Contributing

1. Fork the repo
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create Pull Request

## 📄 License

MIT License - see LICENSE file

## ✨ Author

Embedded Software Engineer | Chennai → Munich
FOC & Motor Control Specialist
EOL

# Setup instructions
cat > docs/SETUP.md <<'EOL'
# Detailed Setup Instructions

## First Time Setup

### 1. Toolchain Installation

[Installation instructions here...]

### 2. STM32CubeMX Project Setup

1. Create new project for STM32F103RB
2. Configure clock tree (72MHz)
3. Enable peripherals:
   - TIM1: PWM generation (3 channels for 3-phase)
   - ADC1: Current sensing
   - UART2: Debug output
4. Generate code

### 3. Development Environment

[VSCode setup, debugging configuration...]

## Troubleshooting

### Build Issues
- Ensure ARM toolchain is in PATH
- Check CMake version >= 3.22

### Flash Issues
- ST-Link drivers installed?
- Board connected and powered?

EOL

# Initialize Git
echo "Initializing Git repository..."
git init
git add .
git commit -m "Initial project setup with toolchain and CI/CD"

echo ""
echo "✅ Project structure created successfully!"
echo ""
echo "📋 Next Steps:"
echo "1. Install ARM toolchain: sudo apt-get install gcc-arm-none-eabi"
echo "2. Install STM32CubeMX and generate base project to firmware/stm32/"
echo "3. Setup Pico SDK: export PICO_SDK_PATH=/path/to/pico-sdk"
echo "4. Create GitHub repository and push:"
echo "   git remote add origin <your-repo-url>"
echo "   git push -u origin main"
echo ""
echo "5. Start coding in:"
echo "   - firmware/stm32/FOC/Src/  (FOC algorithms)"
echo "   - firmware/stm32/Core/Src/ (Main application)"
echo ""
echo "🔨 Build commands:"
echo "   STM32:  mkdir -p build/stm32 && cd build/stm32 && cmake -DCMAKE_TOOLCHAIN_FILE=../../cmake/stm32-toolchain.cmake ../../firmware/stm32 && make"
echo "   Tests:  mkdir -p build/tests && cd build/tests && cmake ../../tests && make && ctest"
echo ""
echo "🚀 You've got this! One step at a time."