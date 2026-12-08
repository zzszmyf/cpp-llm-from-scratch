#pragma once
#include "matrix.h"

// L1：同一个矩阵乘法，四种写法。B 的列数必须等于 A 的行数。
Matrix matmul_ijk(const Matrix& A, const Matrix& B);
Matrix matmul_ikj(const Matrix& A, const Matrix& B);
Matrix matmul_blocked(const Matrix& A, const Matrix& B, int block = 32);
Matrix matmul_blas(const Matrix& A, const Matrix& B);
