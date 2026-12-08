# L1：矩阵乘与内存布局

## 目标

亲手体会“同样的数学，循环顺序不同，速度差 10 倍”，建立行主序的内存直觉。这是后面所有 kernel 的地基。

## 前置

- 完成 [环境搭建](setup.md)，`make` 能编译
- 知道矩阵乘的定义：`C[i][j] = Σ_k A[i][k] * B[k][j]`

## 背景：行主序

`Matrix` 用一个连续的 `std::vector<float>` 存数据：

```
data[i * cols + j]  ==  A[i][j]
```

所以：

- 同一行的元素**连续**（cache 友好）
- 同一列的元素**跨 `cols` 步**（容易 cache miss）

## 任务

### 1. `matmul_ijk`

```cpp
for (int i = 0; i < M; ++i)
  for (int j = 0; j < N; ++j)
    for (int k = 0; k < K; ++k)
      C.at(i, j) += A.at(i, k) * B.at(k, j);
```

观察：最内层访问 `B[k][j]`，`k` 每加一，地址跳 `B.cols` 个 float。

### 2. `matmul_ikj`

```cpp
for (int i = 0; i < M; ++i)
  for (int k = 0; k < K; ++k) {
    float a = A.at(i, k);          // 提到内层之外
    for (int j = 0; j < N; ++j)
      C.at(i, j) += a * B.at(k, j); // B 的第 k 行连续
  }
```

### 3. `matmul_blocked`

对 `i / j / k` 都按 `block`（先试 32）分块，让三个矩阵的工作集都能放进 cache。

### 4. `matmul_blas`

```cpp
#include <Accelerate/Accelerate.h>

cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans,
            M, N, K,
            1.0f, A.data.data(), A.cols,
            B.data.data(), B.cols,
            0.0f, C.data.data(), C.cols);
```

注意 `lda/ldb/ldc` 是 **leading dimension**，行主序下就是 `cols`。

## 验收

1. `A = [[1,2,3],[4,5,6]]`，`B = [[7,8],[9,10],[11,12]]`

   ```
   C = [[ 58,  64],
        [139, 154]]
   ```

   四个版本都要通过。

2. `N = 512` 随机矩阵：四个版本与 `matmul_ijk` 的最大绝对误差 < `1e-4`。

3. 基准输出（每个版本跑 5 次取中位数）：

   ```
   name      time(ms)   GFLOPS
   ijk       ...
   ikj       ...
   blocked   ...
   blas      ...
   ```

   `GFLOPS = 2*N^3 / time_seconds / 1e9`。

## 思考题

1. 为什么 `ikj` 比 `ijk` 快？从 cache line 和循环不变量两个角度解释。
2. `blocked` 为什么可能再快一档？块大小取多大合适？和 L1/L2 cache 容量什么关系？
3. BLAS 为什么能快一个数量级？它做了哪些你还没做的事（分块、向量化、多线程、寄存器 blocking）？

## 提示

- 计时前先 `warmup` 一次，避免把缺页算进去。
- 防止编译器把结果优化掉：把 `C.at(0,0)` 累加进一个 `volatile` 变量或打印出来。
- 不要加 `-ffast-math`，它会改变浮点结果，干扰对拍。
