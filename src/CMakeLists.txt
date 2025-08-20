cmake_minimum_required(VERSION 3.10)

# 添加子目录
add_subdirectory(mylib)

# 添加可执行文件目标
add_executable(myapp
    ${SRC_DIR}/main.cpp
)


# 指定库的搜索路径
link_directories(${CMAKE_INSTALL_PREFIX}/lib)

# 链接库
target_link_libraries(myapp  mylib)    

# 设置输出目录
set_target_properties(myapp PROPERTIES
    CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS myapp 
        RUNTIME DESTINATION bin)
