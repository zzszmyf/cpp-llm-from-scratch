#include "matmul.h"

#include <cmath>
#include <cstdio>
#include <exception>

static int g_fail = 0;

static void check(bool ok, const char* name) {
    std::printf("[%s] %s\n", ok ? " OK " : "FAIL", name);
    if (!ok) ++g_fail;
}

static void test_small() {
    Matrix A(2, 3), B(3, 2);
    const float av[] = {1, 2, 3, 4, 5, 6};
    const float bv[] = {7, 8, 9, 10, 11, 12};
    for (int i = 0; i < 6; ++i) A.data[i] = av[i];
    for (int i = 0; i < 6; ++i) B.data[i] = bv[i];

    auto verify = [&](const Matrix& C, const char* name) {
        check(C.rows == 2 && C.cols == 2, name);
        if (C.rows != 2 || C.cols != 2) return;
        check(std::fabs(C.at(0, 0) - 58) < 1e-4f, "  C[0][0] == 58");
        check(std::fabs(C.at(0, 1) - 64) < 1e-4f, "  C[0][1] == 64");
        check(std::fabs(C.at(1, 0) - 139) < 1e-4f, "  C[1][0] == 139");
        check(std::fabs(C.at(1, 1) - 154) < 1e-4f, "  C[1][1] == 154");
    };

    verify(matmul_ijk(A, B), "matmul_ijk");
    verify(matmul_ikj(A, B), "matmul_ikj");
    verify(matmul_blocked(A, B), "matmul_blocked");
    verify(matmul_blas(A, B), "matmul_blas");
}

int main() {
    try {
        test_small();
    } catch (const std::exception& e) {
        std::printf("[TODO] %s\n", e.what());
        return 2;
    }
    std::printf("%s\n", g_fail ? "有失败用例" : "全部通过");
    return g_fail ? 1 : 0;
}
