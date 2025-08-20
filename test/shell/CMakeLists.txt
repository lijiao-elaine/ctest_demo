cmake_minimum_required(VERSION 3.10)

include(CTest)

# 定义测试结果文件路径
set(SHELL_TEST_REPORT "${TEST_RESULTS_DIR}/shell_tests.xml")

# 添加shell测试到CTest
add_test(
    NAME shell_test
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh 
        \$<TARGET_FILE:myapp>  # 传递myapp可执行文件路径
        ${SHELL_TEST_REPORT}   # 传递报告输出路径
)

# 设置测试标签
set_tests_properties(shell_test
    PROPERTIES
        LABELS "shell;integration"  # 测试标签
        TIMEOUT 30                  # 超时设置
)

# 修复：使用ALL确保在构建时执行，不依赖特定目标
add_custom_command(
    OUTPUT ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh.chmod
    COMMAND chmod +x ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh
    COMMAND touch ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh.chmod
    MAIN_DEPENDENCY ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh
    COMMENT "设置shell_test.sh可执行权限"
)

# 创建一个伪目标确保权限设置命令执行
add_custom_target(
    shell_test_permissions ALL
    DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/shell_test.sh.chmod
)