#include "mylib/string_operations.h"
#include <algorithm>
#include <cctype>

namespace mylib {

std::string StringOperations::concatenate(const std::string& a, const std::string& b) {
    return a + b;
}

bool StringOperations::isPalindrome(const std::string& str) {
    std::string processed;
    for (char c : str) {
        if (std::isalnum(c)) {
            processed += std::tolower(c);
        }
    }
    std::string reversed = processed;
    std::reverse(reversed.begin(), reversed.end());
    return processed == reversed;
}

} // namespace mylib    