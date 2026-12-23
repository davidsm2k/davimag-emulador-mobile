cmake_minimum_required(VERSION 3.20)
project(davimag_zelda3 C OBJC)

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

# Core zelda3 (submodulo em native/cores/zelda3)
set(ZELDA ${CMAKE_CURRENT_SOURCE_DIR}/../cores/zelda3)

file(GLOB ZELDA_SRC CONFIGURE_DEPENDS
  ${ZELDA}/src/*.c
  ${ZELDA}/snes/*.c
)
# Excluir o caminho OpenGL desktop (usamos renderer SDL/Metal no iOS)
list(REMOVE_ITEM ZELDA_SRC
  ${ZELDA}/src/opengl.c
  ${ZELDA}/src/glsl_shader.c
)

set(OPUS ${ZELDA}/third_party/opus-1.3.1-stripped/opus_decoder_amalgam.c)

add_executable(davimag_zelda3 MACOSX_BUNDLE
  ${ZELDA_SRC}
  ${OPUS}
  ${CMAKE_CURRENT_SOURCE_DIR}/gl_stub.c
  ${CMAKE_CURRENT_SOURCE_DIR}/ios_glue.m
)

target_include_directories(davimag_zelda3 PRIVATE ${ZELDA} ${ZELDA}/src)
target_compile_definitions(davimag_zelda3 PRIVATE SYSTEM_VOLUME_MIXER_AVAILABLE=0)
target_link_libraries(davimag_zelda3 PRIVATE
  SDL2::SDL2main SDL2::SDL2-static "-framework Foundation")

# zelda3.ini empacotado como recurso (config, nao-copyrightado)
target_sources(davimag_zelda3 PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/zelda3.ini)
set_source_files_properties(${CMAKE_CURRENT_SOURCE_DIR}/zelda3.ini
  PROPERTIES MACOSX_PACKAGE_LOCATION Resources)

set_target_properties(davimag_zelda3 PROPERTIES
  MACOSX_BUNDLE_GUI_IDENTIFIER com.davimag.zelda3
  MACOSX_BUNDLE_BUNDLE_NAME "DavimagZelda3"
  MACOSX_BUNDLE_BUNDLE_VERSION "1"
  MACOSX_BUNDLE_SHORT_VERSION_STRING "0.1"
  MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in
  XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO"
  XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED "NO"
  XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
)
