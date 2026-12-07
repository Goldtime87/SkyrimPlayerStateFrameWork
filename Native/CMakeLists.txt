cmake_minimum_required(VERSION 3.21)

project(
    PSFSKSEBridge
    LANGUAGES CXX
    VERSION 1.0.0
)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# CommonLibSSE-NG is consumed directly as a subdirectory dependency.
set(BUILD_TESTS OFF CACHE BOOL "Disable CommonLib tests" FORCE)

add_subdirectory(
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/commonlibsse-ng
    CommonLibSSE
    EXCLUDE_FROM_ALL
)
include(${CMAKE_CURRENT_SOURCE_DIR}/lib/commonlibsse-ng/cmake/CommonLibSSE.cmake)
# PSF SKSE bridge plugin.
add_commonlibsse_plugin(
    PSFSKSEBridge
    NAME "PSF SKSE Bridge"
    AUTHOR "Goldtime87"
    EMAIL ""
    VERSION ${PROJECT_VERSION}
    MINIMUM_SKSE_VERSION 0
    SOURCES
        src/main.cpp
)
target_precompile_headers(
    PSFSKSEBridge
    PRIVATE
        src/pch.h
)