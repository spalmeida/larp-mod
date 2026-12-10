add_library(vise_adapter_xinput1_4 SHARED
    proxy.cpp
    xinput1_4.def
)

set_target_properties(vise_adapter_xinput1_4 PROPERTIES
    OUTPUT_NAME "xinput1_4"
    PREFIX ""
    SUFFIX ".dll"
)

target_compile_features(vise_adapter_xinput1_4 PRIVATE cxx_std_20)

if(MSVC)
    target_compile_options(vise_adapter_xinput1_4 PRIVATE /W4 /permissive- /utf-8)
else()
    target_compile_options(vise_adapter_xinput1_4 PRIVATE -Wall -Wextra -Wpedantic)
endif()
