# L4：Attention

## 目标

实现 scaled dot-product attention 的前向与反向，理解 causal mask、多头、以及 O(T²) 的来源。

## 前置

L2、L3。

## 前向

单头：

```cpp
S = Q @ Kᵀ / sqrt(d)          // [T, T]
S = S + mask                   // 上三角为 -inf
P = softmax_rows(S)            // [T, T]
O = P @ V                      // [T, d]
```

多头：把 `d_model` 切成 `h` 份，每份独立做上面的运算，再拼回来乘 `W_o`。

```cpp
Q = X @ W_q    // [T, h*d_head]
K = X @ W_k
V = X @ W_v
O = concat(head_1..head_h) @ W_o
```

## Causal mask

位置 `t` 只能看 `≤ t`。训练时一次性算完整条序列，靠 mask 保证因果性：

```
mask[i][j] = (j > i) ? -INF : 0
```

这正是 decoder-only transformer **训练可并行**的关键：串行约束被编码成一个上三角遮罩。

## 反向

设 `dO` 已知：

```cpp
dP = dO @ Vᵀ
dS = P ⊙ (dP − rowsum(dP ⊙ P))     // softmax 的雅可比
dQ = dS @ K / sqrt(d)
dK = dSᵀ @ Q / sqrt(d)
dV = Pᵀ @ dO
```

再通过 `W_q / W_k / W_v` 的反向传到 `X`。

## 验收

- 单头 attention 的 `dQ / dK / dV` 通过 gradcheck
- causal mask 生效：位置 0 的输出与后续 token 无关（改后面的 token，前面的输出不变）
- 多头输出 shape 正确
- 能解释 `P` 的内存是 `T×T`，所以 attention 是 O(T²) 显存与计算

## 思考题

1. 为什么除以 `sqrt(d)`？不除会怎样？
2. softmax 的雅可比为什么是 `P ⊙ (dP − rowsum(dP ⊙ P))`？
3. 训练时 `P` 是 `T×T`；推理 decode 时 `P` 是什么 shape？为什么不需要 `T×T`？
4. 因果 mask 用 `-INF` 而不是 0，为什么？
