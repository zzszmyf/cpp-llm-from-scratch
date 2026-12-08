# cpp-llm-from-scratch

从零用 C++ 实现一个 LLM。课程以 DeepSeek V3 系架构为骨架（MLA + DeepSeekMoE + MTP），重点不是“跑通”，而是把**前向、反向、训练、推理**每一层的数学与内存都亲手写一遍。

## 你会得到什么

- 一个不依赖任何深度学习框架的 C++ 实现
- 对反向传播的扎实理解：每一层自己推梯度，并用数值梯度校验
- 对性能的直觉：为什么 decode 是 memory-bound，为什么循环顺序能差 10 倍
- 一套可直接用的 Neovim C++ 配置

## 从这里开始

1. [为什么用 C++](00-why-cpp.md)
2. [环境搭建](setup.md)
3. [课程路线图](roadmap.md)
4. [L1：矩阵乘与内存布局](01-matmul.md)
5. [Neovim 配置](nvim.md)

## 课程列表

| 课 | 主题 | 文档 |
|---|---|---|
| L0 | 工具链与项目结构 | [setup](setup.md) |
| L1 | 矩阵乘与内存布局 | [01-matmul](01-matmul.md) |
| L2 | Tensor 与反向传播 | [02-autograd](02-autograd.md) |
| L3 | MLP 训练闭环 | [03-mlp-training](03-mlp-training.md) |
| L4 | Attention | [04-attention](04-attention.md) |
| L5 | RMSNorm / SwiGLU | [05-norm-swiglu](05-norm-swiglu.md) |
| L6 | RoPE | [06-rope](06-rope.md) |
| L7 | MLA | [07-mla](07-mla.md) |
| L8 | DeepSeekMoE | [08-moe](08-moe.md) |
| L9 | 完整 decoder + MTP | [09-decoder-mtp](09-decoder-mtp.md) |
| L10 | 训练阶段 | [10-training](10-training.md) |
| L11 | 推理阶段与 KV cache | [11-inference](11-inference.md) |
| L12 | 性能剖析 | [12-profiling](12-profiling.md) |

> 本仓库按公开的 V3 系组件组织。DeepSeek-V4.1 的具体结构以其官方发布为准，配置和模块可替换。
