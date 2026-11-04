// A259707 with the additional first row T(1,0) = 1.
// Build: c++ -std=c++17 -O3 -Wall -Wextra -Wpedantic 259707_01.cpp -o 259707_01
// Run:   ./259707_01 N  (writes b259707.txt in the current directory)
#include <array>
#include <cerrno>
#include <charconv>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <system_error>
#include <utility>
#include <vector>

#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>

namespace {

constexpr char output_path[] = "b259707.txt";
// A row contains at most (n-1)! permutations. 20! fits in uint64_t.
constexpr int max_n = 21;
using Permutation = std::array<int, max_n>;
using Histogram = std::vector<std::vector<std::uint64_t>>;

void enumerate(const Permutation& permutation, int n, int crossings, Histogram& rows) {
    ++rows.at(n).at(crossings);
    if (n + 1 == static_cast<int>(rows.size())) {
        return;
    }

    std::array<int, max_n + 1> position{};
    for (int j = 0; j < n; ++j) {
        position[permutation[j]] = j;
    }

    // Gap g is immediately before position g, with g=n at the end.
    // For a chord with endpoints at lo and hi, the new label is inside
    // its interval exactly when lo < g <= hi. The chord (n,n+1)
    // crosses it if exactly one of its endpoints is inside that interval.
    std::array<int, max_n + 1> difference{};
    int extra = 0;
    for (int i = (n % 2 == 0 ? 2 : 1); i + 1 < n; i += 2) {
        int lo = position[i];
        int hi = position[i + 1];
        if (lo > hi) {
            std::swap(lo, hi);
        }
        const bool inside = lo < position[n] && position[n] < hi;
        extra += inside;
        const int change = inside ? -1 : 1;
        difference[lo + 1] += change;
        difference[hi + 1] -= change;
    }

    // Deleting n+1 recovers the unique parent. Moving n+1 from right
    // to left visits every insertion gap while keeping label 1 first.
    // At the end gap the new label lies outside every existing chord.
    Permutation child = permutation;
    child[n] = n + 1;
    for (int gap = n; gap >= 1; --gap) {
        enumerate(child, n + 1, crossings + extra, rows);
        extra -= difference[gap];
        std::swap(child[gap], child[gap - 1]);
    }
}

std::string calculate(int limit) {
    Histogram rows(limit + 1);
    for (int n = 1; n <= limit; ++n) {
        // Same-parity chords form two matchings. The odd labels in
        // ascending order followed by the even labels attain this bound.
        const int max_crossings = (n - 2) * (n - 2) / 4;
        rows[n].resize(max_crossings + 1);
    }
    enumerate(Permutation{1}, 1, 0, rows);

    std::ostringstream result;
    int index = 1;
    for (int n = 1; n <= limit; ++n) {
        for (const std::uint64_t count : rows[n]) {
            result << index++ << ' ' << count << '\n';
        }
    }
    if (!result) {
        throw std::runtime_error("cannot format b-file");
    }
    return result.str();
}

class OutputLock {
public:
    OutputLock() {
        fd_ = open("b259707.txt.lock", O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC, 0666);
        if (fd_ < 0) {
            throw std::system_error(errno, std::generic_category(), "open b259707.txt.lock");
        }
        if (flock(fd_, LOCK_EX | LOCK_NB) != 0) {
            const int error = errno;
            close(fd_);
            throw std::system_error(error, std::generic_category(), "lock b259707.txt");
        }
    }

    ~OutputLock() { close(fd_); }
    OutputLock(const OutputLock&) = delete;
    OutputLock& operator=(const OutputLock&) = delete;

private:
    int fd_;
};

bool needs_update(const std::string& result) {
    const auto status = std::filesystem::symlink_status(output_path);
    if (!std::filesystem::exists(status)) {
        return true;
    }
    if (!std::filesystem::is_regular_file(status)) {
        throw std::runtime_error("b259707.txt is not a regular file");
    }
    std::ifstream existing(output_path, std::ios::binary);
    if (!existing) {
        throw std::runtime_error("cannot read b259707.txt");
    }

    // Compare only the requested prefix. A longer file with a matching
    // prefix is preserved, including when the user reruns with a smaller N.
    for (std::size_t i = 0; i < result.size(); ++i) {
        const int next = existing.get();
        if (existing.bad()) {
            throw std::runtime_error("cannot read b259707.txt");
        }
        if (existing.eof()) {
            if (i == 0 || result[i - 1] == '\n') {
                return true;
            }
            throw std::runtime_error("b259707.txt ends in an incomplete line");
        }
        if (!existing || next != result[i]) {
            throw std::runtime_error("b259707.txt differs from the calculated prefix");
        }
    }
    return false;
}

void save(const std::string& result) {
    char temporary[] = "b259707.txt.tmp.XXXXXX";
    const int fd = mkstemp(temporary);
    if (fd < 0) {
        throw std::system_error(errno, std::generic_category(), "create temporary b-file");
    }
    FILE* file = fdopen(fd, "wb");
    if (file == nullptr) {
        const int error = errno;
        close(fd);
        unlink(temporary);
        throw std::system_error(error, std::generic_category(), "open temporary b-file");
    }

    const bool written = std::fwrite(result.data(), 1, result.size(), file) == result.size()
        && std::fflush(file) == 0 && fsync(fd) == 0;
    const bool closed = std::fclose(file) == 0;
    if (!written || !closed || std::rename(temporary, output_path) != 0) {
        unlink(temporary);
        throw std::runtime_error("could not publish b259707.txt");
    }
}

}  // namespace

int main(int argc, char* argv[]) {
    int limit = 0;
    if (argc == 2) {
        const std::string_view input(argv[1]);
        const auto parsed = std::from_chars(input.data(), input.data() + input.size(), limit);
        if (parsed.ec != std::errc{} || parsed.ptr != input.data() + input.size()) {
            limit = 0;
        }
    }
    if (limit < 1 || limit > max_n) {
        std::cerr << "Usage: " << argv[0] << " N (1 <= N <= " << max_n << ")\n";
        return EXIT_FAILURE;
    }

    try {
        const OutputLock lock;
        std::cerr << "Calculating rows 1 through " << limit << '\n';
        const std::string result = calculate(limit);
        if (needs_update(result)) {
            save(result);
            std::cerr << "Saved " << output_path << '\n';
        } else {
            std::cerr << "Kept existing " << output_path << " (requested prefix matches)\n";
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return EXIT_FAILURE;
    }
}
