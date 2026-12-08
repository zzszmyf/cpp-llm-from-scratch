#pragma once
#include <cstddef>
#include <vector>

// 行主序矩阵：data[i * cols + j]
struct Matrix {
    int rows = 0;
    int cols = 0;
    std::vector<float> data;

    Matrix() = default;
    Matrix(int r, int c)
        : rows(r), cols(c), data(static_cast<size_t>(r) * c, 0.0f) {}

    float& at(int i, int j) { return data[static_cast<size_t>(i) * cols + j]; }
    float at(int i, int j) const {
        return data[static_cast<size_t>(i) * cols + j];
    }
    float* row(int i) { return data.data() + static_cast<size_t>(i) * cols; }
    const float* row(int i) const {
        return data.data() + static_cast<size_t>(i) * cols;
    }
};
