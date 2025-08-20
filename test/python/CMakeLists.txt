# 检查Python是否可用
find_package(Python3 COMPONENTS Interpreter REQUIRED)

# 定义测试报告路径
set(PYTHON_TEST_REPORT "${TEST_RESULTS_DIR}/python_test.xml")

# 添加Python测试到CTest
add_test(
    NAME python_test
    COMMAND ${Python3_EXECUTABLE} 
        ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py 
        $<TARGET_FILE:myapp>  # 传递myapp可执行文件路径
        ${PYTHON_TEST_REPORT}  # 传递报告输出路径
)

# 配置测试属性
set_tests_properties(python_test PROPERTIES
    LABELS "python;integration"  # 测试标签，便于分类执行
    TIMEOUT 60                   # 超时设置
)

# 确保测试脚本有可执行权限
add_custom_command(
    OUTPUT ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py.chmod
    COMMAND chmod +x ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py
    COMMAND touch ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py.chmod
    MAIN_DEPENDENCY ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py
    COMMENT "设置Python测试脚本可执行权限"
)

# 创建伪目标确保权限设置命令执行
add_custom_target(
    python_test_permissions ALL
    DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/test_myapp.py.chmod
)