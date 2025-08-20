#include <gtest/gtest.h>
#include "mylib/math_operations.h"
#include "mylib/string_operations.h"

// 数学运算单元测试
TEST(MathOperationsTest, Add) {
    EXPECT_EQ(mylib::MathOperations::add(2, 3), 5);
    EXPECT_EQ(mylib::MathOperations::add(-2, 3), 1);
    EXPECT_EQ(mylib::MathOperations::add(0, 0), 0);
}

TEST(MathOperationsTest, Subtract) {
    EXPECT_EQ(mylib::MathOperations::subtract(5, 3), 2);
    EXPECT_EQ(mylib::MathOperations::subtract(5, -3), 8);
    EXPECT_EQ(mylib::MathOperations::subtract(0, 0), 0);
}

TEST(MathOperationsTest, Multiply) {
    EXPECT_EQ(mylib::MathOperations::multiply(2, 3), 6);
    EXPECT_EQ(mylib::MathOperations::multiply(-2, 3), -6);
    EXPECT_EQ(mylib::MathOperations::multiply(0, 5), 0);
}

TEST(MathOperationsTest, Divide) {
    EXPECT_DOUBLE_EQ(mylib::MathOperations::divide(6, 3), 2.0);
    EXPECT_DOUBLE_EQ(mylib::MathOperations::divide(-6, 3), -2.0);
    EXPECT_DOUBLE_EQ(mylib::MathOperations::divide(5, 2), 2.5);
    
    // 测试除零异常
    EXPECT_THROW(mylib::MathOperations::divide(5, 0), std::invalid_argument);
}

// 字符串操作单元测试
TEST(StringOperationsTest, Concatenate) {
    EXPECT_EQ(mylib::StringOperations::concatenate("Hello", "World"), "HelloWorld");
    EXPECT_EQ(mylib::StringOperations::concatenate("", "Test"), "Test");
    EXPECT_EQ(mylib::StringOperations::concatenate("Test", ""), "Test");
    EXPECT_EQ(mylib::StringOperations::concatenate("", ""), "");
}

TEST(StringOperationsTest, IsPalindrome) {
    EXPECT_TRUE(mylib::StringOperations::isPalindrome("radar"));
    EXPECT_TRUE(mylib::StringOperations::isPalindrome("Radar"));
    EXPECT_TRUE(mylib::StringOperations::isPalindrome("A man, a plan, a canal, Panama"));
    EXPECT_FALSE(mylib::StringOperations::isPalindrome("hello"));
    EXPECT_FALSE(mylib::StringOperations::isPalindrome("not a palindrome"));
    EXPECT_TRUE(mylib::StringOperations::isPalindrome(""));
    EXPECT_TRUE(mylib::StringOperations::isPalindrome(" "));
    EXPECT_TRUE(mylib::StringOperations::isPalindrome("   "));
}

int main(int argc, char **argv) {
    ::testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}    