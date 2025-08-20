#!/bin/bash
# 带XML报告输出的shell测试脚本
# 用法: ./shell_test.sh <myapp路径> <报告输出路径>

# 检查参数
if [ $# -ne 2 ]; then
    echo "用法: $0 <myapp路径> <报告输出路径>"
    exit 1
fi

MYAPP_PATH="$1"
REPORT_PATH="$2"
TEST_SUITE_NAME="ShellTest"
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# 验证myapp是否存在且可执行
if [ ! -x "$MYAPP_PATH" ]; then
    echo "错误: $MYAPP_PATH 不是可执行文件"
    exit 1
fi

# 初始化XML报告
cat > "$REPORT_PATH" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<testsuites tests="0" failures="0" errors="0" time="0.0">
  <testsuite name="$TEST_SUITE_NAME" tests="0" failures="0" errors="0" time="0.0">
EOF

# 测试执行函数
run_test() {
    local test_name="$1"
    local test_command="$2"
    local expected_output="$3"
    local start_time=$(date +%s.%N)
    local test_result="passed"
    local failure_message=""
    
    TESTS_TOTAL=$((TESTS_TOTAL + 1))
    
    # 执行测试
    output=$(eval "$test_command" 2>&1)
    exit_code=$?
    
    # 检查结果
    if [ $exit_code -ne 0 ] || [[ "$output" != *"$expected_output"* ]]; then
        test_result="failed"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        failure_message="预期输出包含: '$expected_output', 实际输出: '$output', 退出码: $exit_code"
    else
        TESTS_PASSED=$((TESTS_PASSED + 1))
    fi
    
    # 计算耗时
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)
    
    # 添加测试结果到XML
    cat >> "$REPORT_PATH" << EOF
    <testcase name="$test_name" classname="$TEST_SUITE_NAME" time="$duration">
EOF
    if [ "$test_result" = "failed" ]; then
        cat >> "$REPORT_PATH" << EOF
        <failure message="$failure_message">$output</failure>
EOF
    fi
    cat >> "$REPORT_PATH" << EOF
    </testcase>
EOF
}

# 测试用例
run_test \
    "BasicAdditionTest" \
    "$MYAPP_PATH add 2 3" \
    "2 + 3 = 5"

run_test \
    "HelpOptionTest" \
    "$MYAPP_PATH --help" \
    "Usage:"

run_test \
    "VersionOptionTest" \
    "$MYAPP_PATH --version" \
    "Version"

run_test \
    "DivisionByZeroTest" \
    "$MYAPP_PATH divide 5 0" \
    "Error: Division by zero"

# 完成XML报告
total_time=$(echo "$(date +%s.%N) - $(head -n 1 "$REPORT_PATH" | grep -oP '(?<=time=")[^"]+')" | bc)
sed -i "s#<testsuites tests=\"0\" failures=\"0\" errors=\"0\" time=\"0.0\">#<testsuites tests=\"$TESTS_TOTAL\" failures=\"$TESTS_FAILED\" errors=\"0\" time=\"$total_time\">#" "$REPORT_PATH"
sed -i "s#<testsuite name=\"$TEST_SUITE_NAME\" tests=\"0\" failures=\"0\" errors=\"0\" time=\"0.0\">#<testsuite name=\"$TEST_SUITE_NAME\" tests=\"$TESTS_TOTAL\" failures=\"$TESTS_FAILED\" errors=\"0\" time=\"$total_time\">#" "$REPORT_PATH"

cat >> "$REPORT_PATH" << EOF
  </testsuite>
</testsuites>
EOF

# 输出测试摘要
echo "测试完成: 总测试数=$TESTS_TOTAL, 通过=$TESTS_PASSED, 失败=$TESTS_FAILED"

# 返回总体结果
if [ $TESTS_FAILED -eq 0 ]; then
    exit 0
else
    exit 1
fi