# cpp-llm-from-scratch

从零用 C++ 实现一个 LLM，按 DeepSeek V3 系架构（MLA + DeepSeekMoE + MTP）组织课程，边写边吃透**前向传播、反向传播、训练阶段与推理阶段**。

> 本仓库是学习项目，不是生产级框架，也不是 DeepSeek 官方实现。DeepSeek-V4.1 的具体细节以其官方发布为准；本课程以公开的 V3 系组件为骨架，配置可替换。

## 课程路线

| 课 | 主题 | 你会亲手写出 |
|---|---|---|
| L0 | 工具链与项目结构 | clang + Accelerate |
| L1 | 矩阵乘与内存布局 | `matmul_ijk / ikj / blocked`，与 BLAS 对拍 |
| L2 | Tensor 与反向传播 | tape autograd 或逐层手写 backward |
| L3 | MLP 训练闭环 | 手写 SGD / Adam |
| L4 | Attention | scaled dot-product 前向与反向 |
| L5 | RMSNorm / SwiGLU | 归一化与激活的梯度 |
| L6 | RoPE | 旋转位置编码 |
| L7 | MLA | KV 低秩压缩 + decoupled RoPE |
| L8 | MoE | 路由、top-k、shared expert |
| L9 | 完整 decoder + MTP | 模型组装与多 token 预测 |
| L10 | 训练 | 梯度累积、loss 曲线 |
| L11 | 推理 | prefill / decode / KV cache |
| L12 | 性能 | memory-bound 剖析与优化 |

## 环境

- macOS（Apple Silicon）
- Apple clang 21+
- Accelerate framework（系统自带，用于 BLAS）
- 可选：`hyperfine`（基准测试）、`llvm`（`llvm-mca`）

## 快速开始

```bash
make          # 构建
make run      # 运行当前练习
make clean
```

L1 的验收：补全 `src/matmul.cpp` 里的四个函数，直到 `make run` 全部通过。

## 目录结构

```
include/   头文件（矩阵、算子）
src/       实现（练习写在这里）
tests/     测试
docs/      课程文档
nvim/      Neovim 配置（可直接复用）
```

## 文档

- [课程总览](docs/index.md)
- [路线图](docs/roadmap.md)
- [为什么用 C++](docs/00-why-cpp.md)
- [环境搭建](docs/setup.md)
- [L1：矩阵乘与内存布局](docs/01-matmul.md)
- [Neovim 配置](docs/nvim.md)

## 许可证

[MIT](LICENSE)
