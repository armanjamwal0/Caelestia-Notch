cmake_minimum_required(VERSION 3.21)
project(CaelestiaNotch LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
find_package(Qt6 REQUIRED COMPONENTS Quick Qml DBus)
qt_standard_project_setup(REQUIRES 6.6)
qt_add_qml_module(notchcore URI NotchCore VERSION 1.0
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/NotchCore"
    SOURCES native/packagewatch.cpp native/packagewatch.hpp
            native/downloads.cpp native/downloads.hpp
            native/wavyline.hpp native/wavyline.cpp native/visualiserbars.cpp native/visualiserbars.hpp)
target_include_directories(notchcore PRIVATE native)
target_link_libraries(notchcore PRIVATE Qt6::Quick Qt6::DBus)
find_package(Qt6 REQUIRED COMPONENTS ShaderTools)
file(GLOB blobs CONFIGURE_DEPENDS native/blob*.cpp native/blob*.hpp)
target_sources(notchcore PRIVATE ${blobs})
qt_add_shaders(notchcore "blob_shaders"
    BATCHABLE OPTIMIZED NOHLSL NOMSL GLSL "300es,330"
    PREFIX "/" BASE native FILES native/shaders/blob.frag native/shaders/blob.vert)
set_target_properties(notchcoreplugin PROPERTIES BUILD_WITH_INSTALL_RPATH TRUE INSTALL_RPATH "$ORIGIN/..")
