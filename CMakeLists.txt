cmake_minimum_required(VERSION 3.24)

# larp-mod: in-game mod menu for larp (Windows x64).
project(larp_mod VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT WIN32 OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "larp-mod builds only for Windows x64")
endif()

# Internal switches the core expects.
set(VISE_BUILD_CORE ON CACHE BOOL "" FORCE)
set(VISE_BUILD_ADAPTERS ON CACHE BOOL "" FORCE)
set(VISE_BUILD_HOSTS OFF CACHE BOOL "" FORCE)
set(VISE_ENABLE_IMGUI_OVERLAY ON CACHE BOOL "" FORCE)

add_subdirectory(sdk)
add_subdirectory(core)
add_subdirectory(adapters)
add_subdirectory(plugins)
