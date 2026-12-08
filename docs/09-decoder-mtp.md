# L9：完整 decoder + MTP

## 目标

把 MLA、MoE、RMSNorm 组装成一个 decoder block 和完整模型，并实现多 token 预测（MTP）。

## 前置

L4–L8。

## Decoder block（pre-norm）

```cpp
h = x + MLA( RMSNorm(x) )
out = h + MoE( RMSNorm(h) )
```

要点：

- pre-norm：归一化在子层之前，残差直通，训练更稳
- 最后一层后做一次 final norm
- 输出头 `lm_head`：`logits = h @ W_vocab`，通常与 embedding 共享权重

## 完整模型

```cpp
x = Embedding(tokens)
for layer in layers:
    x = Block(x)
x = RMSNorm(x)
logits = lm_head(x)
```

## MTP（Multi-Token Prediction）

标准 LM 只预测下一个 token。MTP 在每个深度 `k` 额外预测 `t+k+1`：

1. 取主干第 `k-1` 深度的隐状态 `h_i^{k-1}`
2. 与 token `i+k` 的 embedding 结合（concat 或相加）
3. 过 RMSNorm + 投影，得到一个 transformer block
4. 用**共享的** `lm_head` 预测 `t+k+1`

训练时总 loss：

```
L = L_main + λ_1 L_mtp1 + λ_2 L_mtp2 + ...
```

推理时可以丢掉 MTP 模块，只用主干；也可以用 MTP 做投机解码的 draft。

## 验收

- 前向 shape：`[B, T] -> [B, T, vocab]`
- 因果性：改 `x[t]` 不影响 `<t` 位置的 logits
- MTP 分支的 loss 能反向传到主干
- 参数量统计与配置一致（打印每层参数量）

## 思考题

1. 为什么 pre-norm 比 post-norm 更容易训练深层网络？
2. MTP 为什么能提升数据效率？推理时为什么可以丢掉它？
3. `lm_head` 与 embedding 共享权重有什么好处和风险？
4. 如果要在 L11 做 KV cache，哪些中间量必须保留，哪些可以丢？
