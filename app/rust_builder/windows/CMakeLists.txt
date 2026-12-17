# The Flutter tooling requires that developers have a version of Visual Studio
# installed that includes CMake 3.14 or later. You should not increase this
# version, as doing so will cause the plugin to fail to compile for some
# customers of the plugin.
cmake_minimum_required(VERSION 3.14)

# Project-level configuration.
set(PROJECT_NAME "musesync_audio")
project(${PROJECT_NAME} LANGUAGES CXX)

if(DEFINED ENV{AHANGBAN_PREBUILT_NATIVE})
  set(musesync_audio_cargokit_lib "$ENV{AHANGBAN_PREBUILT_NATIVE}")
  if(NOT EXISTS "${musesync_audio_cargokit_lib}")
    message(FATAL_ERROR "Ahangban native library not found: ${musesync_audio_cargokit_lib}")
  endif()
else()
  include("../cargokit/cmake/cargokit.cmake")
  apply_cargokit(${PROJECT_NAME} ../../../../../../rust musesync_audio "")
endif()

# List of absolute paths to libraries that should be bundled with the plugin.
# This list could contain prebuilt libraries, or libraries created by an
# external build triggered from this build file.
set(musesync_audio_bundled_libraries
  "${${PROJECT_NAME}_cargokit_lib}"
  PARENT_SCOPE
)
