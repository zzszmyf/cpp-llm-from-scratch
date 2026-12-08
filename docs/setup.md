# 环境搭建

## 必需

- macOS（Apple Silicon）
- Apple clang（Xcode Command Line Tools）
- GNU make
- Accelerate framework（系统自带）

```bash
xcode-select --install      # 如果还没装
clang++ --version           # 应显示 Apple clang
make --version
```

## 可选（性能学习）

```bash
brew install hyperfine      # 基准测试
brew install llvm           # llvm-mca / clang-tidy
brew install clang-format   # 若不想用 Xcode 自带的
```

## 构建与运行

```bash
git clone https://github.com/zzszmyf/cpp-llm-from-scratch.git
cd cpp-llm-from-scratch
make
make run
make clean
```

## 编辑器

仓库自带一套 Neovim 配置，见 [Neovim 配置](nvim.md)。不想用也可以，任何编辑器 + `make` 都能完成课程。

## 项目结构

```
include/   头文件
src/       实现（练习写在这里）
tests/     测试
docs/      课程文档
nvim/      Neovim 配置
```

## 编辑器与 LSP

仓库根目录的 `compile_flags.txt` 提供 clangd 使用的编译参数：

```
-std=c++17
-O2
-Wall
-Wextra
-Iinclude
```

clangd 以它所在目录为基准解析 `-Iinclude`。没有这个文件时，clangd 的 fallback 会以 `src/` 为工作目录，`-Iinclude` 被解析成 `src/include`，于是报 `matmul.h file not found`。

## 编译选项说明

- `-O2`：优化，性能课会对比 `-O0/-O2/-O3`
- `-g`：保留调试符号，供 lldb 使用
- `-std=c++17`：语言标准
- `-Wall -Wextra`：打开警告
- `-Iinclude`：头文件搜索路径
- `-framework Accelerate`：链接 BLAS

## 验证工具链

```bash
cd cpp-llm-from-scratch
make run
```

L1 未完成时，harness 会打印 `[TODO] ...` 并以非零码退出，这是预期的。
