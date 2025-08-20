#ifndef STRING_OPERATIONS_H
#define STRING_OPERATIONS_H

#include <string>

namespace mylib {

class StringOperations {
public:
    static std::string concatenate(const std::string& a, const std::string& b);
    static bool isPalindrome(const std::string& str);
};

} // namespace mylib

#endif // STRING_OPERATIONS_H    