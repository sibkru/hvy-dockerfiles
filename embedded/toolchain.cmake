set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)

set(APPROVED_GCC_VERSION "14.3.1")

set(TOOLCHAIN_PATH "/opt/arm-gnu-toolchain/bin")

set(USE_SCCACHE "OFF")

set(CMAKE_C_COMPILER ${TOOLCHAIN_PATH}/arm-none-eabi-gcc)
set(CMAKE_CXX_COMPILER ${TOOLCHAIN_PATH}/arm-none-eabi-g++)
set(CMAKE_ASM_COMPILER ${TOOLCHAIN_PATH}/arm-none-eabi-gcc)
set(CMAKE_OBJCOPY ${TOOLCHAIN_PATH}/arm-none-eabi-objcopy)
set(CMAKE_SIZE ${TOOLCHAIN_PATH}/arm-none-eabi-size)

execute_process(
    COMMAND ${CMAKE_C_COMPILER} -dumpversion
    OUTPUT_VARIABLE GCC_VERSION
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

if(NOT GCC_VERSION VERSION_EQUAL APPROVED_GCC_VERSION)
  message(WARNING "Compiler version ${GCC_VERSION} does not match approved version ${APPROVED_GCC_VERSION}")
endif()

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
