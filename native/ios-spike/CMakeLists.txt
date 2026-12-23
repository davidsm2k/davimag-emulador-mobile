cmake_minimum_required(VERSION 3.20)
project(davimag_ios_spike C)

include(FetchContent)

set(SDL_SHARED OFF CACHE BOOL "" FORCE)
set(SDL_STATIC ON CACHE BOOL "" FORCE)
set(SDL_TEST OFF CACHE BOOL "" FORCE)

FetchContent_Declare(
  SDL2
  GIT_REPOSITORY https://github.com/libsdl-org/SDL.git
  GIT_TAG release-2.30.9
)
FetchContent_MakeAvailable(SDL2)

add_executable(davimag_ios_spike MACOSX_BUNDLE main.c)
target_link_libraries(davimag_ios_spike PRIVATE SDL2::SDL2main SDL2::SDL2-static)

set_target_properties(davimag_ios_spike PROPERTIES
  MACOSX_BUNDLE_GUI_IDENTIFIER com.davimag.spike
  MACOSX_BUNDLE_BUNDLE_NAME "DavimagSpike"
  MACOSX_BUNDLE_BUNDLE_VERSION "1"
  MACOSX_BUNDLE_SHORT_VERSION_STRING "0.1"
  XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO"
  XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED "NO"
  XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
)
