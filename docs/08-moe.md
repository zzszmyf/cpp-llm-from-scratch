# L8：DeepSeekMoE

## 目标

实现细粒度 MoE（Mixture of Experts）：路由、top-k、shared expert，以及无辅助损失的负载均衡。

## 前置

L3（MLP）、L5（SwiGLU）。

## 结构

```
y = Σ_{i ∈ TopK(s)} g_i · Expert_i(x)  +  SharedExpert(x)
```

- **routed experts**：数量多、单个小（细粒度）
- **shared expert**：少量、始终激活，负责通用知识
- **router**：`s = x @ W_g`，取 top-k

## 路由细节（V3 风格）

1. `scores = sigmoid(x @ W_g)`（V2 用 softmax；V3 用 sigmoid + top-k 归一化）
2. 取 top-k 专家
3. 选中专家的分数归一化得到 `g_i`
4. 可选 **group routing**：先按节点分组，每组取 top-k，再在组内选，限制跨节点通信

## 无辅助损失负载均衡

传统做法加 aux loss 让专家负载均匀，但会干扰主目标。V3 用**偏置**：

```
score_for_select = score + b_i
```

`b_i` 只影响 top-k 选择，不进入最终权重。每步根据专家负载更新：

- 负载过高 → `b_i -= γ`
- 负载过低 → `b_i += γ`

这样把“均衡”从 loss 里拿掉，不污染梯度。

## 反向

- 只有**被选中**的专家收到梯度；未选中的专家梯度为 0
- `g_i` 对 router 的梯度只流经被选中的项
- shared expert 始终有梯度
- top-k 的**选择**不可导（离散），但**权重**可导

## 验收

- 单 token 前向：输出等于 `Σ g_i Expert_i(x) + Shared(x)`
- 梯度检查：未被选中的专家参数梯度为 0
- 路由统计：打印每个专家被选中的次数，观察是否均衡
- 打开/关闭 bias 更新，对比负载分布

## 思考题

1. 为什么 MoE 在 **batch=1 的 decode** 能省权重读取，但在大 batch 训练时省不了？（提示：专家并集）
2. 为什么 shared expert 能缓解“路由塌缩”？
3. 细粒度专家（多而小）相比粗粒度（少而大）的优势是什么？代价是什么？
4. 无辅助损失的 bias 更新，为什么不会把主 loss 带偏？

## 参考

DeepSeekMoE（2024）、DeepSeek-V3 技术报告的 MoE 与 aux-loss-free 章节。
