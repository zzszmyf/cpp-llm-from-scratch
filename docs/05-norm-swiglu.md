# L5：RMSNorm 与 SwiGLU

## 目标

实现 DeepSeek / LLaMA 系的两个基础模块，并亲手推它们的反向。

## 前置

L2、L3。

## RMSNorm

前向（逐 token，沿 hidden 维）：

```
r = 1 / sqrt( mean(x²) + eps )
y = g ⊙ x ⊙ r
```

没有均值中心化，也没有 bias。比 LayerNorm 少一次 reduce。

反向：

```
dx = r ⊙ [ g ⊙ dy − (r² / N) ⊙ x ⊙ Σ(g ⊙ x ⊙ dy) ]
dg = r ⊙ x ⊙ dy
```

推导提示：对 `r` 求导会产生 `−r³ x_k / N`，再对 `k` 求和。

## SwiGLU

DeepSeek 的 FFN：

```
FFN(x) = ( Swish(x W_gate) ⊙ (x W_up) ) W_down
Swish(z) = z ⊙ sigmoid(z)
```

三个投影：`W_gate`、`W_up`、`W_down`。中间维度通常是 `d_model` 的 2–4 倍（DeepSeek 用 MoE 细化，见 L8）。

反向：

- `d(W_down)` 是普通 matmul 反向
- 对 `Swish`：`d/dz [z·σ(z)] = σ(z) + z·σ(z)(1−σ(z)) = σ(z)(1 + z(1−σ(z)))`
- 逐元素乘法的反向照 L2

## 验收

- RMSNorm 的 `dx / dg` 通过 gradcheck
- SwiGLU 的 `dW_gate / dW_up / dW_down` 通过 gradcheck
- 能解释 RMSNorm 相比 LayerNorm 省了什么
- 能解释 SwiGLU 相比 ReLU-FFN 多了一个门控，参数量与计算量如何变化

## 思考题

1. 为什么 RMSNorm 不需要减均值？这对梯度有什么影响？
2. `eps` 放在 `sqrt` 里面还是外面？数值上有什么区别？
3. SwiGLU 的三个矩阵，哪个参数量最大？在 MoE 里如何被切分？
