// Build: c++ -std=c++17 -O3 -Wall -Wextra -Wpedantic 259706_01.cpp -o 259706_01
// Run:   ./259706_01 N
#include <charconv>
#include <cstdint>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <string_view>
#include <vector>

namespace {

// Little-endian base-10^9 limbs keep the calculation exact without
// external libraries. A limb times a uint32_t factor fits in uint64_t.
constexpr std::uint64_t base = 1000000000;
using Integer = std::vector<std::uint32_t>;

void multiply(Integer& value, std::uint32_t factor) {
    std::uint64_t carry = 0;
    for (auto& limb : value) {
        const std::uint64_t product = std::uint64_t{limb} * factor + carry;
        limb = static_cast<std::uint32_t>(product % base);
        carry = product / base;
    }
    while (carry != 0) {
        value.push_back(static_cast<std::uint32_t>(carry % base));
        carry /= base;
    }
}

void print(const Integer& value) {
    std::cout << value.back();
    for (auto limb = value.rbegin() + 1; limb != value.rend(); ++limb) {
        std::cout << std::setw(9) << std::setfill('0') << *limb;
    }
}

}  // namespace

int main(int argc, char* argv[]) {
    std::uint32_t limit = 0;
    if (argc == 2) {
        const std::string_view input(argv[1]);
        const auto parsed = std::from_chars(input.data(), input.data() + input.size(), limit);
        if (parsed.ec != std::errc{} || parsed.ptr != input.data() + input.size()) {
            limit = 0;
        }
    }
    if (limit == 0) {
        std::cerr << "Usage: " << argv[0] << " N (positive 32-bit unsigned integer)\n";
        return EXIT_FAILURE;
    }

    // For n >= 4, a(n) = ((n-1)!/3) * floor((n-1)/2) * floor((n-2)/2).
    // At n=4 the scaled factorial is 3!/3 = 2.
    Integer scaled_factorial{2};
    for (std::uint32_t n = 1; ; ++n) {
        if (n != 1) {
            std::cout << ", ";
        }
        if (n < 4) {
            std::cout << '0';
        } else {
            Integer term = scaled_factorial;
            multiply(term, (n - 1) / 2);
            multiply(term, (n - 2) / 2);
            print(term);
        }
        if (n == limit) {
            break;
        }
        if (n >= 4) {
            multiply(scaled_factorial, n);
        }
    }
    std::cout << '\n';
    return std::cout ? EXIT_SUCCESS : EXIT_FAILURE;
}
