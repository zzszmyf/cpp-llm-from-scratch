#include "matmul.h"

#include <stdexcept>

// TODO(L1): 朴素三重循环，最内层是 k。
Matrix matmul_ijk(const Matrix& A, const Matrix& B) {
    (void)A;
    (void)B;
    throw std::logic_error("TODO(L1): 实现 matmul_ijk");
}

// TODO(L1): 交换循环顺序，让最内层是 j。
Matrix matmul_ikj(const Matrix& A, const Matrix& B) {
    (void)A;
    (void)B;
    throw std::logic_error("TODO(L1): 实现 matmul_ikj");
}

// TODO(L1): 对 i/j/k 分块，提高 cache 命中率。
Matrix matmul_blocked(const Matrix& A, const Matrix& B, int block) {
    (void)A;
    (void)B;
    (void)block;
    throw std::logic_error("TODO(L1): 实现 matmul_blocked");
}

// TODO(L1): 调用 cblas_sgemm（行主序，注意 leading dimension）。
Matrix matmul_blas(const Matrix& A, const Matrix& B) {
    (void)A;
    (void)B;
    throw std::logic_error("TODO(L1): 实现 matmul_blas");
}
