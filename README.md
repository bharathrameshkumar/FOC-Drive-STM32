# FOC-Drive-STM32

**Field-Oriented Control (FOC) for BLDC Motors on STM32**

## Overview
A refresher project implementing FOC for BLDC motor control on the STM32F103RB Nucleo board. This project includes Clarke/Park transforms, PI controllers, PWM generation, and real-time debugging.

## Hardware
- STM32F103RB Nucleo
- Raspberry Pi Pico 2 W (for signal generation)
- BLDC Motor (optional, for real-world testing)

## Software
- STM32CubeIDE
- Python (for scripts and debugging)

## Setup
1. Clone this repository.
2. Open the project in STM32CubeIDE.
3. Build and flash to the STM32 board.

## Usage
- Monitor UART output for real-time debugging.
- Use an oscilloscope to verify PWM outputs.

## License
This project is licensed under the MIT License.
