cmake_minimum_required(VERSION 3.10)
project(CppDemo)

set(CMAKE_CXX_STANDARD 11)

# 设置编译选项
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Debug)
endif()

set(CMAKE_CXX_FLAGS "-Wall -Wextra")
set(CMAKE_CXX_FLAGS_DEBUG "-g")
set(CMAKE_CXX_FLAGS_RELEASE "-O3")

# 设置项目目录结构
set(INCLUDE_DIR ${CMAKE_SOURCE_DIR}/include)
set(SRC_DIR ${CMAKE_SOURCE_DIR}/src)
set(UNIT_TEST_DIR ${CMAKE_SOURCE_DIR}/test/unit)
set(INTEGRATION_TEST_DIR ${CMAKE_SOURCE_DIR}/test/integration)
set(BIN_DIR ${CMAKE_SOURCE_DIR}/bin)
set(LIB_DIR ${CMAKE_SOURCE_DIR}/lib)
set(TEST_RESULTS_DIR ${CMAKE_BINARY_DIR}/test-results)
set(CMAKE_INSTALL_PREFIX "/home/lijiao/work/cpp_demo")
set(CMAKE_INSTALL_RPATH ${CMAKE_INSTALL_PREFIX}/lib)
set(CMAKE_BUILD_WITH_INSTALL_RPATH ON)  # 构建时使用安装RPATH
set(CMAKE_PREFIX_PATH ${CMAKE_INSTALL_PREFIX}/lib)
file(MAKE_DIRECTORY ${TEST_RESULTS_DIR})

# 添加头文件搜索路径
include_directories(${INCLUDE_DIR})

# 添加子目录
add_subdirectory(src)
#add_subdirectory(test)

# 配置测试
enable_testing()

# Enable CTest
include(CTest)
include(GoogleTest)

set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} "${CMAKE_SOURCE_DIR}/cmake/")

# 配置测试结果输出格式为Allure兼容格式
set(GTEST_OUTPUT_FORMAT "xml:${CMAKE_BINARY_DIR}/test-results/")
# 配置CTest输出格式（如果需要）
set(CTEST_OUTPUT_ON_FAILURE ON)

if(BUILD_TESTING)
  option(ENABLE_UNIT_TESTS "Enable unit tests" ON)
  option(ENABLE_INTEGRATION_TESTS "Enable integration tests" ON)
  set(CTEST_OUTPUT_ON_FAILURE ON)
  add_subdirectory(test)
endif()

# 设置输出目录
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${BIN_DIR})
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${LIB_DIR})
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${LIB_DIR})

# 查找bash
find_program(BASH_EXECUTABLE NAMES bash REQUIRED)

# 配置Allure报告
find_program(ALLURE_COMMAND allure)
if(ALLURE_COMMAND)
    message(STATUS "Found Allure: ${ALLURE_COMMAND}")
    add_custom_target(allure-report
        COMMAND ${CMAKE_COMMAND} -E make_directory ${TEST_RESULTS_DIR}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/allure-results
        COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/allure-report
        COMMAND ${BIN_DIR}/unit_tests --gtest_output="xml:${TEST_RESULTS_DIR}/unit_tests.xml"
        COMMAND ${BIN_DIR}/integration_tests --gtest_output="xml:${TEST_RESULTS_DIR}/integration_tests.xml"
        COMMAND ${ALLURE_COMMAND} generate ${TEST_RESULTS_DIR} -o ${CMAKE_BINARY_DIR}/allure-report --clean
        COMMAND ${ALLURE_COMMAND} open ${CMAKE_BINARY_DIR}/allure-report
        DEPENDS unit_tests integration_tests
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        COMMENT "Generate and open Allure test report"
    )
else()
    message(WARNING "Allure not found. Allure report generation will be disabled.")
    # 添加一个不使用Allure的测试目标
    add_custom_target(run-tests
        COMMAND ${BIN_DIR}/unit_tests
        COMMAND ${BIN_DIR}/integration_tests
        DEPENDS unit_tests integration_tests
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        COMMENT "Run all tests without Allure report"
    )
endif()

# 添加覆盖率测试支持
option(ENABLE_COVERAGE "Enable coverage reporting" OFF)
if(ENABLE_COVERAGE)
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} --coverage -fprofile-arcs -ftest-coverage")
    find_program(LCOV_COMMAND lcov)
    find_program(GENHTML_COMMAND genhtml)
    if(LCOV_COMMAND AND GENHTML_COMMAND)
        add_custom_target(coverage
            COMMAND ${LCOV_COMMAND} --directory . --capture --output-file coverage.info
            COMMAND ${LCOV_COMMAND} --remove coverage.info '/usr/*' '${CMAKE_SOURCE_DIR}/test/*' --output-file coverage.info.cleaned
            COMMAND ${GENHTML_COMMAND} -o coverage-report coverage.info.cleaned
            COMMAND ${CMAKE_COMMAND} -E remove coverage.info coverage.info.cleaned
            WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
            COMMENT "Generate code coverage report"
        )
    else()
        message(WARNING "lcov or genhtml not found. Coverage reporting will be disabled.")
    endif()
endif()    