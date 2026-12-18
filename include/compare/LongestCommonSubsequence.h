#pragma once

#include "compare/Diff.h"

class LongestCommonSubsequence {
    std::vector<std::string> splitWords(const std::string& str);
    std::vector<Diff> stringDiffutil(const std::vector<std::string>& words1, const std::vector<std::string>& words2);
public:
    // The word-level LCS table has (words1 + 1) * (words2 + 1) cells; refuse anything larger (~40 MB).
    static constexpr std::size_t max_table_cells = 10'000'000;

    // Throws std::length_error when the inputs would need more than max_table_cells.
    std::vector<Diff> stringDiff(const std::string& str1, const std::string& str2);
};
