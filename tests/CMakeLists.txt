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
