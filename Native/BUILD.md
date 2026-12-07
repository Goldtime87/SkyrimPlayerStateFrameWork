# Native Bridge Build Instructions

Requirements: CMake 3.21+, C++23 compatible compiler, Visual Studio and vcpkg.

From the Native directory, run:

    git clone https://github.com/alandtse/CommonLibSSE-NG.git lib/commonlibsse-ng
    git -C lib/commonlibsse-ng checkout 39f9d07a6ffabea8fb559eee87ab7d27cd463e8a
    git -C lib/commonlibsse-ng submodule update --init --recursive

Use CMakeLists.txt and the supplied vcpkg triplet to configure the native bridge build.
