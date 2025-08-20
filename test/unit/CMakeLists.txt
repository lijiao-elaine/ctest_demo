cmake_minimum_required(VERSION 3.10)

# 添加单元测试可执行文件
add_executable(unit_tests
    unit_tests.cpp
)

# 为 Debug 构建设置特定的编译定义
#target_compile_definitions(unit_tests PUBLIC $<$<CONFIG:Debug>:DEBUG_MODE>)


# 链接测试库和被测库
target_link_libraries(unit_tests 
    gtest
    gtest_main
    pthread
    mylib
)

# 添加测试
add_test(
    NAME unit_tests
    #COMMAND $<TARGET_FILE:unit_tests>
    COMMAND ${CMAKE_INSTALL_PREFIX}/bin/unit_tests  # 安装后的集成测试程序
    --gtest_output=xml:${TEST_RESULTS_DIR}/unit_tests.xml 
)
set_tests_properties(unit_tests PROPERTIES
    TEST_PREFIX "unit:"
    LABELS "unit test"
)

# 确保测试结果目录存在
file(MAKE_DIRECTORY ${CMAKE_BINARY_DIR}/test-results)

# 设置输出目录
set_target_properties(unit_tests PROPERTIES
    CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS unit_tests RUNTIME DESTINATION bin)
