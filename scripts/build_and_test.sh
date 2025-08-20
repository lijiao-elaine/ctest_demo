#! /bin/bash

# 项目构建和测试脚本

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# 项目根目录
PROJECT_ROOT=$(dirname "$(realpath "$0")")/..
BUILD_DIR="$PROJECT_ROOT/build"
BIN_DIR="$PROJECT_ROOT/bin"
TEST_RESULTS_DIR="$BUILD_DIR/test-results"
CTEST_RESULTS_DIR="$BUILD_DIR/Testing"
ALLURE_REPORT_DIR="$BUILD_DIR/allure-report"

# 函数：打印错误信息并退出
function error_exit {
    echo -e "${RED}错误: $1${NC}" >&2
    #exit 1
}

# 函数：打印成功信息
function print_success {
    echo -e "${GREEN}$1${NC}"
}

# 函数：打印提示信息
function print_info {
    echo -e "${YELLOW}$1${NC}"
}

# 检查依赖
function check_dependencies {
    print_info "检查依赖..."
    command -v cmake >/dev/null 2>&1 || error_exit "需要安装CMake"
    command -v make >/dev/null 2>&1 || error_exit "需要安装make"
    command -v g++ >/dev/null 2>&1 || error_exit "需要安装g++"
    command -v ctest >/dev/null 2>&1 || error_exit "需要安装ctest"
    
    # 检查Allure是否安装
    if command -v allure >/dev/null 2>&1; then
        HAS_ALLURE=true
    else
        HAS_ALLURE=false
        print_info "未找到Allure，测试报告将以XML格式生成"
    fi
    
    print_success "依赖检查完成"
}

# 清理构建目录
function clean_build {
    print_info "清理构建目录..."
    if [ -d "$BUILD_DIR" ]; then
        rm -rf "$BUILD_DIR"/*
    else
        mkdir -p "$BUILD_DIR"
    fi
    print_success "构建目录清理完成"
}

# 构建项目
function build_project {
    print_info "构建项目..."
    cd "$BUILD_DIR" || error_exit "无法进入构建目录"
    
    cmake -DCMAKE_BUILD_TYPE=Debug .. || error_exit "CMake配置失败"
    make -j$(nproc) || error_exit "构建失败"
    make install || error_exit "install失败"

    # 验证安装结果
    if [ ! -d "${PROJECT_ROOT}/bin" ] || [ ! -d "${PROJECT_ROOT}/lib" ]; then
        error_exit "安装目录未创建，请检查CMake配置"
    fi

    print_success "项目构建完成"
}

# 运行单元测试
function run_unit_tests {
    print_info "运行单元测试..."
    cd "$BUILD_DIR/test/unit/" || error_exit "无法进入bin目录"
    
    mkdir -p "$TEST_RESULTS_DIR"
    
    #"./unit_tests" || error_exit "单元测试失败"
    ctest -L unit -VV --output-on-failure  || error_exit "单元测试执行失败"
    
    print_success "单元测试完成"
}

# 运行集成测试
function run_integration_tests {
    print_info "运行集成测试..."
    cd "$BUILD_DIR/test/integration/" || error_exit "无法进入构建目录"
    
    #"./integration_tests" || error_exit "集成测试失败"
    ctest -L integration -VV --output-on-failure  || error_exit "集成测试执行失败"
    
    print_success "集成测试完成"
}

# 运行shell脚本的用例测试
function run_shell_tests {
    print_info "运行shell用例测试..."
    cd "$BUILD_DIR" || error_exit "无法进入构建目录"
    
    ctest -L shell -VV --output-on-failure  || error_exit "shell测试执行失败"
    print_success "shell用例测试完成"
}

# 运行python脚本的用例测试
function run_python_tests {
    print_info "运行python用例测试..."
    cd "$BUILD_DIR" || error_exit "无法进入构建目录"
    
    ctest -L python -VV --output-on-failure  || error_exit "python测试执行失败"
    print_success "python用例测试完成"
}

# 运行ctest测试
# 运行所有测试
function run_ctest_tests {
    print_info "运行所有测试..."
    cd "$BUILD_DIR" || error_exit "无法进入构建目录"
    
    # 检查测试程序是否存在
    if [ ! -f "$BIN_DIR/unit_tests" ]; then
        error_exit "单元测试程序不存在: $BIN_DIR/unit_tests"
    fi
    if [ ! -f "$BIN_DIR/integration_tests" ]; then
        error_exit "集成测试程序不存在: $BIN_DIR/integration_tests"
    fi
    print_info "测试程序存在，开始执行..."
    
    # 执行CTest并保存详细日志 > ctest_log.txt 2>&1 cat ctest_log.txt
    ctest -VV --output-on-failure  || error_exit "测试执行失败"
    
    # 检查报告文件（允许一定的延迟，避免文件未写完）
    sleep 1
    if [ ! -f "$TEST_RESULTS_DIR/unit_tests.xml" ]; then
        error_exit "未找到单元测试报告: $TEST_RESULTS_DIR/unit_tests.xml"
    fi
    if [ ! -f "$TEST_RESULTS_DIR/integration_tests.xml" ]; then
        error_exit "未找到集成测试报告: $TEST_RESULTS_DIR/integration_tests.xml"
    fi
    if [ ! -f "$TEST_RESULTS_DIR/shell_tests.xml" ]; then
        error_exit "未找到shell测试报告: $TEST_RESULTS_DIR/shell_tests.xml"
    fi
    if [ ! -f "$TEST_RESULTS_DIR/python_test.xml" ]; then
        error_exit "未找到python测试报告: $TEST_RESULTS_DIR/python_test.xml"
    fi
    
    # 验证报告内容
    unit_count=$(grep -c "<testcase" "$TEST_RESULTS_DIR/unit_tests.xml")
    integration_count=$(grep -c "<testcase" "$TEST_RESULTS_DIR/integration_tests.xml")
    shell_count=$(grep -c "<testcase" "$TEST_RESULTS_DIR/shell_tests.xml")
    python_count=$(grep -c "<testcase" "$TEST_RESULTS_DIR/python_test.xml")
    if [ $unit_count -eq 0 ] || [ $integration_count -eq 0 || [ $shell_count -eq 0|| [ $python_count -eq 0]; then
        print_info "警告：部分报告中未找到测试用例"
        print_info "单元测试用例数: $unit_count"
        print_info "集成测试用例数: $integration_count"
        print_info "shell测试用例数: $shell_count"
        print_info "python测试用例数: $python_count"
    else
        print_info "单元测试用例数: $unit_count"
        print_info "集成测试用例数: $integration_count"
        print_info "shell测试用例数: $shell_count"
        print_info "python测试用例数: $python_count"
    fi
    
    print_success "所有测试完成"
}

# 生成Allure报告
function generate_allure_report {
    if ! $HAS_ALLURE; then
        print_info "Allure未安装，测试结果保存在: $TEST_RESULTS_DIR"
        return
    fi
    
    print_info "生成Allure报告..."
    cd "$BUILD_DIR" || error_exit "无法进入构建目录"
    
    #生成Allure报告
    allure generate "$TEST_RESULTS_DIR" -o "$ALLURE_REPORT_DIR" --clean || error_exit "Allure报告生成失败"
    print_success "Allure报告生成完成"
    
    print_info "打开Allure报告..."
    allure open "$ALLURE_REPORT_DIR" || print_info "无法自动打开报告，请手动打开: $ALLURE_REPORT_DIR/index.html"
}

# 主函数
function main {
    check_dependencies
    
    while getopts "chbtr" opt; do
        case $opt in
            c)
                clean_build
                exit 0
                ;;
            h)
                echo "用法: $0 [选项]"
                echo "选项:"
                echo "  -c        清理构建目录"
                echo "  -b        仅构建项目"
                echo "  -t        仅运行测试"
                echo "  -r        仅生成报告"
                echo "  -h        显示此帮助信息"
                exit 0
                ;;
            b)
                clean_build
                build_project
                exit 0
                ;;
            t)
                #run_unit_tests
                #run_integration_tests
                #run_shell_tests
                #run_python_tests
                run_ctest_tests
                exit 0
                ;;
            r)
                generate_allure_report
                exit 0
                ;;
            \?)
                echo "无效选项: -$OPTARG" >&2
                exit 1
                ;;
        esac
    done
    
    # 默认执行完整流程
    clean_build
    build_project
    run_unit_tests
    run_integration_tests
    run_shell_tests
    run_python_tests
    #run_ctest_tests
    generate_allure_report
    
    print_success "项目构建和测试完成!"
}

# 执行主函数
main "$@"