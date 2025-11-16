#!/bin/bash

# Create project structure
mkdir -p firmware/stm32/{Core,Drivers,FOC}
mkdir -p firmware/pico/src
mkdir -p firmware/bbb/src
mkdir -p tests
mkdir -p docs
mkdir -p .github/workflows

# Create empty files
touch firmware/stm32/CMakeLists.txt
touch firmware/pico/CMakeLists.txt
touch tests/CMakeLists.txt
touch docs/design_notes.md
touch docs/README.md
touch CMakeLists.txt
touch .gitignore

# Initialize Git
git init

# Create .gitignore
cat > .gitignore <<EOL
# Build outputs
build/
cmake-build-*/

# IDE-specific files
.idea/
.vscode/
*.swp
*.swo

# STM32CubeMX
*.ioc.bak
*.mxproject.bak

# Platform-specific files
Thumbs.db
.DS_Store
EOL

# Create root CMakeLists.txt
cat > CMakeLists.txt <<EOL
cmake_minimum_required(VERSION 3.10)
project(FOC-Drive-STM32)

# Enable C++ standard
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Add subdirectories
add_subdirectory(firmware/stm32)
add_subdirectory(firmware/pico)
add_subdirectory(tests)
EOL

# Create GitHub Actions workflow
cat > .github/workflows/build_and_test.yml <<EOL
name: Build and Test

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Install CMake
        run: sudo apt-get install cmake

      - name: Build STM32 Firmware
        run: |
          mkdir -p build/stm32
          cd build/stm32
          cmake ../../firmware/stm32
          make

      - name: Build Pico Firmware
        run: |
          mkdir -p build/pico
          cd build/pico
          cmake ../../firmware/pico
          make

      - name: Run Unit Tests
        run: |
          mkdir -p build/tests
          cd build/tests
          cmake ../../tests
          make
          ctest --output-on-failure
EOL

echo "Project structure created successfully!"
echo "Next steps:"
echo "1. Add your STM32CubeMX-generated code to firmware/stm32/"
echo "2. Add your Pico code to firmware/pico/src/"
echo "3. Add your BBB code to firmware/bbb/src/"
echo "4. Update CMakeLists.txt files for each subdirectory."
echo "5. Push to GitHub and enable GitHub Actions."
