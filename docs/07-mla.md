# L7：MLA（Multi-head Latent Attention）

## 目标

实现 DeepSeek 的 MLA，理解它如何把 KV cache 压缩一个数量级，同时保持 full attention 的表达力。

## 前置

L4（attention）、L6（RoPE）。

## 问题

标准 MHA 的 KV cache 大小：

```
2 × layers × heads × d_head × seq_len × batch × bytes
```

长上下文时 KV cache 会超过权重本身。MLA 的思路：**不缓存展开后的 K/V，只缓存一个低秩 latent**。

## 结构

记输入 `x_t ∈ R^{d_model}`，`d_c = kv_lora_rank`（V3 为 512）。

### KV 压缩

```
c_t^KV = W^DKV x_t                 // [d_c]，要缓存的东西
k_t^C  = W^UK c_t^KV               // k_nope，[heads × d_nope]
v_t^C  = W^UV c_t^KV               // v，     [heads × d_v]
```

### Decoupled RoPE

RoPE 不能直接作用在压缩后的 latent 上（会破坏低秩结构），所以单独留一路：

```
k_t^R = RoPE( W^KR x_t )           // [d_rope]，所有 head 共享
```

### Query

```
c_t^Q = W^DQ x_t                   // [q_lora_rank]
q_t^C = W^UQ c_t^Q                 // q_nope
q_t^R = RoPE( W^QR c_t^Q )         // q_rope
```

### 每个 head 的 attention

```
q = concat(q_nope, q_rope)         // [d_nope + d_rope]
k = concat(k_nope, k_rope)
score = q · k / sqrt(d_nope + d_rope)
o = Σ softmax(score) · v
```

输出再过 `W^O`。

> 工程实现里通常对 `c^Q`、`c^KV` 各加一个 RMSNorm（DeepSeek 的 `q_a_layernorm` / `kv_a_layernorm`）。

## 缓存什么

推理时只存：

- `c_t^KV`：`[d_c]`（512）
- `k_t^R`：`[d_rope]`（64）

对比 MHA 每层每 token 存 `2 × heads × d_head`，MLA 的压缩率可达 **90%+**。

decode 时把 `c^KV` 上投影成 `k_nope / v`，或做矩阵吸收（把 `W^UK` 吸进 `W^UQ`），二者数学等价、性能取舍不同。

## 验收

- 小配置下（`heads=4, d_nope=8, d_rope=4, d_c=16`），MLA 与等价 MHA 的**前向输出**在随机权重对齐后一致
- KV cache 只存 `(c^KV, k_rope)` 时，逐 token 推理与整段前向数值一致
- gradcheck 通过：`W^DKV / W^UK / W^UV / W^DQ / W^UQ / W^QR / W^O`
- 能量化：同一配置下 MLA 与 MHA 的 cache 字节数

## 思考题

1. 为什么 RoPE 要 decoupled，而不能直接对 `c^KV` 做旋转？
2. 只缓存 latent、每次上投影，和缓存展开后的 K/V，分别省了什么、多算了什么？
3. 矩阵吸收改变了计算顺序，为什么数学上等价？它对 decode 的 memory-bound 特性有什么影响？

## 参考

DeepSeek-V2 / V3 技术报告中的 MLA 章节。
