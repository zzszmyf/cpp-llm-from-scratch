# L12：性能剖析

## 目标

用 roofline 模型判断一个 kernel 是 compute-bound 还是 memory-bound，并用工具验证，而不是靠猜。

## 核心概念

```
算术强度 = FLOPs / Bytes
```

和硬件的 `峰值算力 / 峰值带宽` 比：

- 算术强度 < 拐点 → **memory-bound**
- 算术强度 > 拐点 → **compute-bound**

Apple Silicon 的 CPU/GPU 拐点不同；先测出你机器的实际带宽与算力，再算。

## decode 为什么是 memory-bound

batch=1 时，每生成 1 个 token 要把**全部有效权重**从内存读一遍：

```
算术强度 ≈ 2 × 参数量 / (参数量 × 字节数) ≈ 2 / bytes_per_param
```

FP32 下约 0.5 FLOP/Byte，远低于拐点。所以 decode 的 token/s 上限 ≈ `带宽 / 权重字节数`。

## 工具

| 目的 | 工具 |
|---|---|
| 墙钟基准 | `hyperfine --warmup 3 './build/bench'` |
| 采样剖析 | `sample <pid> 5 -file /tmp/prof.txt` |
| 系统级追踪 | `xcrun xctrace record --template 'CPU Counters'` |
| 内存错误 | `-fsanitize=address,undefined` |
| 向量化诊断 | `-Rpass=loop-vectorize -Rpass-missed=loop-vectorize` |
| 汇编 | `xcrun llvm-objdump -d --no-show-raw-insn ./build/bench` |
| 静态吞吐分析 | `llvm-mca`（`brew install llvm`） |

> `perf`、`valgrind`、`cachegrind` 在 Apple Silicon 上不可用。

## 实验清单

1. **循环顺序**：`ijk` vs `ikj` vs `blocked`，测 GFLOPS，解释差异。
2. **块大小**：`block = 8/16/32/64/128`，找最优，和 cache 容量对照。
3. **SIMD**：手动 4/8 路展开，或用 `-Rpass` 看编译器是否自动向量化。
4. **多线程**：按行切分，`std::thread`，测扩展比。
5. **decode 模拟**：矩阵 × 向量，测达到的带宽占峰值多少。
6. **量化影响**：FP32 vs 模拟 FP16/INT8 的字节数，验证 memory-bound 下的线性加速。

## 验收

- 能给出你机器上 matmul 的 GFLOPS 与 decode 的 GB/s
- 能解释每次优化带来的提升来自哪里（cache / 向量化 / 并行）
- 能画出（或写出）一个 kernel 的 roofline 位置
- 能预测“把权重减半，decode 会快多少”，并用实验验证

## 思考题

1. 为什么 batch 增大能提高算术强度？到什么程度会重新变成 compute-bound？
2. 长上下文时，KV cache 的读取会在什么时候超过权重？
3. 为什么量化对 decode 的收益远大于 prefill？
4. 如果只能改一处，你会先优化权重读取还是 KV cache？取决于什么？
