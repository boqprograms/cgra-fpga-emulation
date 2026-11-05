#include <iostream>
#include <fstream>
#include <string>
#include <sstream>
#include <vector>
#include <cstdint>

// Extract the value of a named field from a line.
// Looks for "fieldName=<binary_string>" and returns the binary string.
// Returns empty string if not found.
static std::string extractField(const std::string& line, const std::string& fieldName) {
    // Search for "fieldName="
    std::string key = fieldName + "=";
    size_t pos = line.find(key);
    if (pos == std::string::npos) {
        return "";
    }
    pos += key.size();

    // Read until whitespace or end of string
    size_t end = pos;
    while (end < line.size() && !std::isspace((unsigned char)line[end])) {
        ++end;
    }
    return line.substr(pos, end - pos);
}

// Find the LAST occurrence of "result=" in the line (the output result field,
// not any intermediate ones that might share the name inside PACKET_IN section).
// The output result appears after the last "|" separator.
static std::string extractOutputResult(const std::string& line) {
    // Find the last '|' character
    size_t lastPipe = line.rfind('|');
    if (lastPipe == std::string::npos) {
        // Fall back to first occurrence
        return extractField(line, "result");
    }

    // Search only in the substring after the last pipe
    std::string afterPipe = line.substr(lastPipe);
    std::string key = "result=";
    size_t pos = afterPipe.find(key);
    if (pos == std::string::npos) {
        // Try searching the whole line as fallback
        return extractField(line, "result");
    }
    pos += key.size();

    size_t end = pos;
    while (end < afterPipe.size() && !std::isspace((unsigned char)afterPipe[end])) {
        ++end;
    }
    return afterPipe.substr(pos, end - pos);
}

// Convert a binary string to uint32_t (handles up to 32 bits).
static uint32_t binToUint(const std::string& binStr) {
    uint32_t val = 0;
    for (char c : binStr) {
        val = (val << 1) | (c == '1' ? 1u : 0u);
    }
    return val;
}

// Mask off the 2 LSBs for FP16 comparison.
static uint32_t maskFP16(uint32_t val) {
    return val & ~0x3u;  // clear bits [1:0]
}

int main() {
    const std::string goldenFile   = "pe_goldenbrick.txt";
    const std::string testbenchFile = "pe_testbench.txt";

    std::ifstream golden(goldenFile);
    std::ifstream testbench(testbenchFile);

    if (!golden.is_open()) {
        std::cerr << "ERROR: Cannot open " << goldenFile << "\n";
        return 1;
    }
    if (!testbench.is_open()) {
        std::cerr << "ERROR: Cannot open " << testbenchFile << "\n";
        return 1;
    }

    std::string goldenLine, testbenchLine;
    int lineNumber = 0;
    int mismatchCount = 0;

    while (true) {
        bool gotGolden    = static_cast<bool>(std::getline(golden,    goldenLine));
        bool gotTestbench = static_cast<bool>(std::getline(testbench, testbenchLine));

        if (!gotGolden && !gotTestbench) break;  // Both exhausted — done.

        ++lineNumber;

        if (!gotGolden || !gotTestbench) {
            std::cerr << "WARNING: Files have different numbers of lines. "
                      << "Stopping at line " << lineNumber << ".\n";
            break;
        }

        // Skip blank lines and informational header lines
        auto shouldSkip = [](const std::string& s) {
            return s.empty() || s.find("CONFIG PACKET:") != std::string::npos;
        };
        if (shouldSkip(goldenLine) && shouldSkip(testbenchLine)) continue;
        if (shouldSkip(goldenLine) || shouldSkip(testbenchLine)) {
            // One side has a skippable line but the other doesn't — skip both to stay in sync
            continue;
        }

        std::string goldenResult    = extractOutputResult(goldenLine);
        std::string testbenchResult = extractOutputResult(testbenchLine);

        if (goldenResult.empty()) {
            std::cerr << "WARNING: Could not find 'result' field in golden line "
                      << lineNumber << ". Skipping.\n";
            continue;
        }
        if (testbenchResult.empty()) {
            std::cerr << "WARNING: Could not find 'result' field in testbench line "
                      << lineNumber << ". Skipping.\n";
            continue;
        }

        uint32_t goldenVal    = maskFP16(binToUint(goldenResult));
        uint32_t testbenchVal = maskFP16(binToUint(testbenchResult));

        if (goldenVal != testbenchVal) {
            ++mismatchCount;
            std::cout << "MISMATCH at line " << lineNumber << ":\n"
                      << "  Golden    result = " << goldenResult
                      << " (0x" << std::hex << binToUint(goldenResult) << std::dec
                      << ", masked=0x" << std::hex << goldenVal << std::dec << ")\n"
                      << "  Testbench result = " << testbenchResult
                      << " (0x" << std::hex << binToUint(testbenchResult) << std::dec
                      << ", masked=0x" << std::hex << testbenchVal << std::dec << ")\n";
        }
    }

    std::cout << "\n=== Summary ===\n";
    std::cout << "Lines checked : " << lineNumber << "\n";
    std::cout << "Mismatches    : " << mismatchCount << "\n";

    return (mismatchCount > 0) ? 1 : 0;
}



