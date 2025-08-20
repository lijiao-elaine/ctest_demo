cmake_minimum_required(VERSION 3.10)

# 添加集成测试可执行文件
add_executable(integration_tests
    integration_tests.cpp
)

# 为 Debug 构建设置特定的编译定义
#target_compile_definitions(integration_tests PUBLIC $<$<CONFIG:Debug>:DEBUG_MODE>)
 
# 链接测试库和被测库
target_link_libraries(integration_tests 
    gtest
    gtest_main
    pthread
    mylib
)
 
target_compile_definitions(integration_tests
    PRIVATE PROJECT_ROOT="${PROJECT_SOURCE_DIR}"  # 项目根目录
)

# 添加测试
add_test(
    NAME integration_tests
    #COMMAND $<TARGET_FILE:integration_tests> 
    COMMAND ${CMAKE_INSTALL_PREFIX}/bin/integration_tests  # 安装后的集成测试程序
    --gtest_output=xml:${TEST_RESULTS_DIR}/integration_tests.xml
)
set_tests_properties(integration_tests PROPERTIES
    TEST_PREFIX "integration:"
    LABELS "integration test"
)

# 确保测试结果目录存在
file(MAKE_DIRECTORY ${CMAKE_BINARY_DIR}/test-results)

# 设置输出目录
set_target_properties(integration_tests PROPERTIES
    CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

install(TARGETS integration_tests  RUNTIME DESTINATION bin)

