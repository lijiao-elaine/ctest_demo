cmake_minimum_required(VERSION 3.10)

# 添加库目标
add_library(mylib SHARED
    math_operations.cpp
    string_operations.cpp
)


# 设置输出目录
set_target_properties(mylib PROPERTIES
    CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
)

install(TARGETS mylib 
        LIBRARY DESTINATION lib  # Linux/macOS动态库
        RUNTIME DESTINATION lib)  # Windows动态库（dll）