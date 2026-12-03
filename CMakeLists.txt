cmake_minimum_required(VERSION 3.19)
cmake_policy(VERSION 3.19)

set(MBED_APP_JSON_PATH mbed_app.json5)
set(UPLOAD_METHOD NONE CACHE STRING "" FORCE)

if(MBED_TARGET STREQUAL "CAJU")
    set(CUSTOM_TARGETS_JSON_PATH mbed-os-caju/custom_targets.json)
    add_subdirectory(mbed-os-caju/TARGET_CAJU)
endif()

include(mbed-os/tools/cmake/app.cmake)

project(mbed-template-fw
    VERSION 1.0.0
    LANGUAGES C CXX ASM)

add_subdirectory(mbed-os)

# Define a chave RSA-2048 antes do mcuboot para que as macros de assinatura a utilizem
set(MCUBOOT_SIGNING_KEY "${CMAKE_CURRENT_SOURCE_DIR}/bootloader/keys/signing-keys.pem" CACHE FILEPATH "MCUboot signing key")

add_subdirectory(mcuboot/boot/bootutil)
add_subdirectory(mcuboot/boot/mbed)

set(TARGET_CONTROLLER ${MBED_TARGET})

add_subdirectory(app)
add_subdirectory(lib)

include_directories(${APP_HDRS} ${LIB_HDRS} ${MODULES_HDRS})

add_executable(${PROJECT_NAME}
  ${APP_SRCS}
  ${LIB_SRCS}
  ${MODULES_SRCS}
  bootloader/secondary_bd.cpp
)

target_link_libraries(${PROJECT_NAME}
  mbed-os
  mbed-netsocket
  mbed-storage
  mbed-mcuboot
)

mbed_set_post_build(${PROJECT_NAME})
mcuboot_generate_initial_image(${PROJECT_NAME})
mcuboot_generate_update_image(${PROJECT_NAME})

mbed_finalize_build()