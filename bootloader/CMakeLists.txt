cmake_minimum_required(VERSION 3.19)
cmake_policy(VERSION 3.19)

set(MBED_APP_JSON_PATH mbed_app.json5)
set(UPLOAD_METHOD NONE CACHE STRING "" FORCE)

if(MBED_TARGET STREQUAL "CAJU")
    set(CUSTOM_TARGETS_JSON_PATH ../mbed-os-caju/custom_targets.json)
    add_subdirectory(../mbed-os-caju/TARGET_CAJU ${CMAKE_CURRENT_BINARY_DIR}/mbed-os-caju/TARGET_CAJU)
endif()

include(../mbed-os/tools/cmake/app.cmake)

project(mbed-mcuboot-bootloader
	LANGUAGES C CXX ASM)


add_subdirectory(../mbed-os ${CMAKE_CURRENT_BINARY_DIR}/mbed-os)

set(MCUBOOT_SIGNING_KEY "${CMAKE_CURRENT_SOURCE_DIR}/keys/signing-keys.pem" CACHE FILEPATH "MCUboot signing key")

set(MBED_MCUBOOT_BOOTLOADER_SOURCES
	secondary_bd.cpp
)

# Compile mcuboot sources
add_subdirectory(../mcuboot/boot/bootutil ${CMAKE_CURRENT_BINARY_DIR}/mcuboot/bootutil)
add_subdirectory(../mcuboot/boot/mbed ${CMAKE_CURRENT_BINARY_DIR}/mcuboot/mbed)

add_executable(${CMAKE_PROJECT_NAME} ${MBED_MCUBOOT_BOOTLOADER_SOURCES})
target_link_libraries(${CMAKE_PROJECT_NAME}
	mbed-baremetal
	mbed-storage
	mbed-mcuboot)
mbed_set_post_build(${CMAKE_PROJECT_NAME})