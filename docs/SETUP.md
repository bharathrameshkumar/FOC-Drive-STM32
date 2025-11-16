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

