
add_library(vise_sdk INTERFACE)
add_library(vise::sdk ALIAS vise_sdk)
set_target_properties(vise_sdk PROPERTIES EXPORT_NAME sdk)
target_include_directories(vise_sdk INTERFACE
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>"
    "$<INSTALL_INTERFACE:include>"
)

add_library(vise_sdk_cpp INTERFACE)
add_library(vise::sdk_cpp ALIAS vise_sdk_cpp)
set_target_properties(vise_sdk_cpp PROPERTIES EXPORT_NAME sdk_cpp)
target_link_libraries(vise_sdk_cpp INTERFACE vise::sdk)
target_compile_features(vise_sdk_cpp INTERFACE cxx_std_20)

add_library(vise_luau_host_api INTERFACE)
add_library(vise::luau_host_api ALIAS vise_luau_host_api)
set_target_properties(vise_luau_host_api PROPERTIES EXPORT_NAME luau_host_api)
target_include_directories(vise_luau_host_api INTERFACE
    "$<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/plugins/luau/include>"
    "$<INSTALL_INTERFACE:include>"
)
target_link_libraries(vise_luau_host_api INTERFACE vise::sdk)

