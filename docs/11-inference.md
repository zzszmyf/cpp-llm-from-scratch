# L11：推理阶段与 KV cache

## 目标

实现自回归推理：prefill + decode，KV cache，采样。并验证 cache 路径与整段前向数值一致。

## 前置

L7（MLA）、L9（完整模型）。

## 两个阶段

| 阶段 | 输入 | 并行度 | 瓶颈 |
|---|---|---|---|
| prefill | 整段 prompt | 高（一次算完） | 计算 |
| decode | 每次 1 个 token | 低（逐 token） | 显存带宽 |

prefill 等价于训练时的前向（无梯度）。decode 天生串行：第 `t+1` 个 token 要先采样出来。

## KV cache

decoder-only 的推理是：

```
x_{t+1} ~ p(· | x_1..x_t)
```

没有 cache 时，每步都要重算前 `t` 个 token 的 K/V，总复杂度 O(T³)。cache 把历史 K/V 存下来，每步只算新 token。

对 MLA，**只缓存**：

- `c_t^KV`：低秩 latent
- `k_t^R`：decoupled RoPE key

decode 时用 `c^KV` 上投影出 `k_nope / v`，与历史拼接。

## 位置偏移

RoPE 的 `cos/sin` 按绝对位置取。第 `t` 步用 `cos/sin[t]`；历史 `k` 已经旋转过，不需要重算。

## 采样

- **greedy**：`argmax`
- **temperature**：`logits / T`
- **top-k**：只在前 k 个里采样
- **top-p / nucleus**：累积概率到 p 为止

softmax 前先减最大值，避免溢出。

## 验收

1. **cache 等价性**：对同一段序列，
   - 路径 A：整段前向一次
   - 路径 B：prefill + 逐 token decode
   两者每个位置的 logits 最大误差 < `1e-5`。
2. 关闭 cache（每步重算）结果一致，但明显更慢。
3. 采样器在 `T→0` 时退化为 greedy。
4. 打印每步耗时，观察 decode 的 token/s 基本恒定（不随上下文爆炸）。

## 思考题

1. 为什么 prefill 是 compute-bound，decode 是 memory-bound？
2. KV cache 让单步从 O(T²) 降到 O(T)，但总复杂度还是 O(T²)。省的是什么？
3. MLA 只缓存 latent，decode 每步多做了哪些计算？值得吗？
4. 投机解码（speculative decoding）如何用并行算力换串行步数？

## 参考

本仓库 [12-profiling](12-profiling.md) 里的 roofline 分析。
