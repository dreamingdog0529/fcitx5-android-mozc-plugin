cmake_minimum_required(VERSION 3.18)

project(fcitx5-android-plugin-mozkey VERSION ${VERSION_NAME})

# For reproducible build
add_link_options("LINKER:--hash-style=gnu,--build-id=none")

# prefab dependency
find_package(fcitx5 REQUIRED CONFIG)
get_target_property(FCITX5_CMAKE_MODULES fcitx5::cmake INTERFACE_INCLUDE_DIRECTORIES)
set(CMAKE_MODULE_PATH ${FCITX5_CMAKE_MODULES} ${CMAKE_MODULE_PATH})

find_package(ECM MODULE)
find_package(Fcitx5Core MODULE)

include("${FCITX_INSTALL_CMAKECONFIG_DIR}/Fcitx5Utils/Fcitx5CompilerSettings.cmake")

# Prebuilt mozkey engine library (bazel-built from the mozkey sources).
add_library(mozc_engine SHARED IMPORTED)
set_target_properties(mozc_engine PROPERTIES
    IMPORTED_LOCATION "${CMAKE_CURRENT_SOURCE_DIR}/../jniLibs/${ANDROID_ABI}/libmozc_engine.so")

add_fcitx5_addon(mozkey mozc.cpp)
target_compile_definitions(mozkey PRIVATE
    MOZC_PLUGIN_DATA_DIR="mozkey"
    MOZC_PLUGIN_LOG_CATEGORY="fcitx-mozkey"
    MOZC_PLUGIN_STATE_PROPERTY="mozkeyState"
    MOZC_PLUGIN_LIVE_CONVERSION=1)
target_link_libraries(mozkey Fcitx5::Core Fcitx5::Config)
target_include_directories(mozkey PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
install(TARGETS mozkey DESTINATION "${CMAKE_INSTALL_LIBDIR}/fcitx5")

configure_file(mozkey-addon.conf.in mozkey-addon.conf)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/mozkey-addon.conf"
        RENAME mozkey.conf
        DESTINATION "${FCITX_INSTALL_PKGDATADIR}/addon"
        COMPONENT config)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/mozkey.conf"
        DESTINATION "${FCITX_INSTALL_PKGDATADIR}/inputmethod"
        COMPONENT config)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/prebuilt/mozc.data"
        DESTINATION "${FCITX_INSTALL_DATADIR}/mozkey"
        COMPONENT prebuilt-assets)
