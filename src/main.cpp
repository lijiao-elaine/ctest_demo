#include <iostream>
#include "mylib/math_operations.h"
#include "mylib/string_operations.h"

int main() {
    std::cout << "=== Math Operations ===" << std::endl;
    std::cout << "2 + 3 = " << mylib::MathOperations::add(2, 3) << std::endl;
    std::cout << "5 - 2 = " << mylib::MathOperations::subtract(5, 2) << std::endl;
    std::cout << "4 * 6 = " << mylib::MathOperations::multiply(4, 6) << std::endl;
    
    try {
        std::cout << "8 / 2 = " << mylib::MathOperations::divide(8, 2) << std::endl;
        //std::cout << "8 / 0 = " << mylib::MathOperations::divide(8, 0) << std::endl;
    } catch (const std::invalid_argument& e) {
        std::cerr << "Error: " << e.what() << std::endl;
    }

    std::cout << "\n=== String Operations ===" << std::endl;
    std::cout << "Concatenate 'Hello' and 'World': " 
              << mylib::StringOperations::concatenate("Hello", "World") << std::endl;
    std::cout << "'radar' is palindrome: " 
              << (mylib::StringOperations::isPalindrome("radar") ? "Yes" : "No") << std::endl;
    std::cout << "'hello' is palindrome: " 
              << (mylib::StringOperations::isPalindrome("hello") ? "Yes" : "No") << std::endl;
    std::cout << "'A man, a plan, a canal, Panama' is palindrome: " 
              << (mylib::StringOperations::isPalindrome("A man, a plan, a canal, Panama") ? "Yes" : "No") << std::endl;

    return 0;
}    