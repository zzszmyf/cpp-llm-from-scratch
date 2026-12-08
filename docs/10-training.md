# L10：训练阶段

## 目标

把模型真正训起来：数据、loss、优化器、学习率调度、梯度累积、稳定性。重点不是规模，而是闭环正确。

## 前置

L3、L9。

## 数据

- 分词：先用字符级或小 BPE，避免依赖外部 tokenizer
- 样本：`x = tokens[i..i+T]`，`y = tokens[i+1..i+T+1]`（错位一位）
- packing：把短样本拼满 `T`，减少 padding
- 训练/验证切分，别在验证集上过拟合

## Loss

主 loss：逐 token 交叉熵。

```
L = mean over valid tokens of CE(logits[:, :-1], tokens[:, 1:])
```

有 MTP 时加权求和：

```
L = L_main + λ * L_mtp
```

忽略 padding 位置的 loss。

## 优化配置

- **AdamW**：`lr=3e-4`（小模型可更大），`betas=(0.9, 0.95)`，`weight_decay=0.1`
- **warmup + cosine**：前 1–5% warmup，之后余弦衰减
- **梯度裁剪**：`global_norm > 1.0` 时按比例缩放
- **梯度累积**：`accum_steps` 个小 batch 合成一个大 batch，模拟大 batch

## 训练循环

```cpp
for step in range(max_steps):
    zero_grad()
    for _ in range(accum_steps):
        batch = next(loader)
        loss = model(batch).loss
        loss.backward()          // 梯度累加
    clip_grad_norm(1.0)
    optimizer.step()
    scheduler.step()
    if step % log_every == 0:
        print(step, loss, lr)
```

## 验收

- 在极小语料上过拟合：训练 loss 显著下降并接近 0
- 验证 loss 先降后升时，能指出是过拟合还是学习率问题
- 关掉梯度裁剪，观察是否出现 loss spike
- 梯度累积 `k` 步与直接大 batch 的梯度数值接近

## 思考题

1. 为什么 decoder-only 训练要错位一位，且用 causal mask？
2. warmup 在防止什么？
3. AdamW 的 weight decay 和 L2 正则有什么区别？
4. 梯度累积时，loss 要不要除以 `accum_steps`？为什么？
5. 训练的并行度来自哪里？和 RNN 的本质区别是什么？
