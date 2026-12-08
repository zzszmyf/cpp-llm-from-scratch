# 路线图

每一课都有明确的**产出**和**验收标准**。跑通再往下，不要跳。

| 课 | 主题 | 产出 | 验收 |
|---|---|---|---|
| L0 | 工具链 | 能编译并运行 `make run` | 看到 harness 输出 |
| L1 | 矩阵乘与内存布局 | `matmul_ijk / ikj / blocked / blas` | 小矩阵对拍 + GFLOPS 表 |
| L2 | Tensor 与反向传播 | tape autograd 或逐层 backward | gradcheck < 1e-6 |
| L3 | MLP 训练闭环 | 手写 SGD / Adam | loss 单调下降 |
| L4 | Attention | scaled dot-product 前向 + 反向 | 与朴素实现数值一致 |
| L5 | RMSNorm / SwiGLU | 前向 + 反向 | gradcheck 通过 |
| L6 | RoPE | 旋转位置编码 + 位置偏移 | 相对位置性质成立 |
| L7 | MLA | KV 低秩压缩 + decoupled RoPE | 与 MHA 在小配置下等价 |
| L8 | MoE | 路由 / top-k / shared expert | 梯度只流向被选专家 |
| L9 | 完整 decoder + MTP | 模型组装 | 前向 shape 正确 |
| L10 | 训练 | 小语料过拟合 | loss 明显下降 |
| L11 | 推理 | prefill / decode / KV cache | cache 与整段前向数值一致 |
| L12 | 性能 | roofline 分析 + 优化 | 能解释瓶颈并量化提升 |

## 建议节奏

- L1–L3：2–3 周（地基）
- L4–L6：2 周（attention 与位置编码）
- L7–L9：3–4 周（DeepSeek 的核心）
- L10–L12：2 周（闭环与性能）

## 每课的固定结构

1. **目标**：这一课要建立什么直觉
2. **前置**：依赖哪一课
3. **任务**：具体写什么
4. **验收**：怎么判断写对了
5. **思考题**：为什么这样设计
