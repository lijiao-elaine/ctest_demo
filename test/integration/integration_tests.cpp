#include <gtest/gtest.h>
#include <memory>
#include <string>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include "mylib/math_operations.h"
#include "mylib/string_operations.h"

// 动态库集成测试
TEST(DynamicLibraryIntegrationTest, MathOperations) {
    // 测试动态库中的数学运算
    EXPECT_EQ(mylib::MathOperations::add(10, 20), 30);
    EXPECT_EQ(mylib::MathOperations::subtract(20, 10), 10);
    EXPECT_EQ(mylib::MathOperations::multiply(5, 6), 30);
    EXPECT_DOUBLE_EQ(mylib::MathOperations::divide(10, 4), 2.5);
}

TEST(DynamicLibraryIntegrationTest, StringOperations) {
    // 测试动态库中的字符串运算
    EXPECT_EQ(mylib::StringOperations::concatenate("Integration", "Test"), "IntegrationTest");
    EXPECT_TRUE(mylib::StringOperations::isPalindrome("Madam"));
    EXPECT_FALSE(mylib::StringOperations::isPalindrome("Testing"));
}

// 可执行文件集成测试
class ExecutableTest : public ::testing::Test {
protected:
    std::string executeCommand(const std::string& cmd) {
        std::array<char, 128> buffer;
        std::string result;
        std::unique_ptr<FILE, decltype(&pclose)> pipe(popen(cmd.c_str(), "r"), pclose);
        if (!pipe) {
            throw std::runtime_error("popen() failed!");
        }
        while (fgets(buffer.data(), buffer.size(), pipe.get()) != nullptr) {
            result += buffer.data();
        }
        return result;
    }
};

TEST_F(ExecutableTest, ApplicationOutput) {
    // 假设可执行文件名为myapp，位于与构建目录同级的bin目录中
    //std::string output = executeCommand("./../../src/myapp"); // ./../../src/myapp
    std::string myapp_path = std::string(PROJECT_ROOT) + "/bin/myapp";
    std::string output = executeCommand(myapp_path);
    
    // 验证输出中包含预期的结果
    EXPECT_NE(output.find("2 + 3 = 5"), std::string::npos);
    EXPECT_NE(output.find("5 - 2 = 3"), std::string::npos);
    EXPECT_NE(output.find("4 * 6 = 24"), std::string::npos);
    EXPECT_NE(output.find("8 / 2 = 4"), std::string::npos);
    //EXPECT_NE(output.find("Error: Division by zero"), std::string::npos);
    
    EXPECT_NE(output.find("Concatenate 'Hello' and 'World': HelloWorld"), std::string::npos);
    EXPECT_NE(output.find("'radar' is palindrome: Yes"), std::string::npos);
    EXPECT_NE(output.find("'hello' is palindrome: No"), std::string::npos);
    EXPECT_NE(output.find("'A man, a plan, a canal, Panama' is palindrome: Yes"), std::string::npos);
}

int main(int argc, char **argv) {
    ::testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}    