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
