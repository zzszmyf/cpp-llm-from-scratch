# Neovim 配置

面向 C++ / 高性能计算的极简配置，Neovim 0.11+。

## 安装

```bash
cd cpp-llm-from-scratch
[ -e ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak
ln -s "$(pwd)/nvim" ~/.config/nvim
nvim
```

首次启动会自动安装 `lazy.nvim` 与插件。`:checkhealth` 检查 LSP。

> `init.lua` 会先尝试 `source ~/.vimrc`（如果存在），保留你的基础设置。

## 插件

见 [nvim/README.md](../nvim/README.md) 的完整表格。核心是：

- `clangd`：跳转定义、悬浮类型、实时诊断
- `nvim-cmp`：补全
- `nvim-dap` + `lldb-dap`：断点、单步、查看变量
- `conform.nvim`：保存时 clang-format
- `telescope.nvim`：跨文件搜索

## 键位

| 键 | 动作 |
|---|---|
| `<F5>` / `<F6>` | 编译并运行 / 仅编译 |
| `<F7>` / `<F8>` | 打开 / 关闭 quickfix |
| `<F9>` | 断点 |
| `<F10>` / `<F11>` / `<F12>` | 跳过 / 进入 / 跳出 |
| `gd` / `K` | 跳转定义 / 悬浮文档 |
| `<leader>gr` | 查找引用 |
| `<leader>ff` / `<leader>fg` | 找文件 / 全局搜索 |
| `<leader>tt` | 终端 |
| `<leader>dc` / `<leader>du` | 继续 / DAP UI |

## 头文件找不到怎么办

确保仓库根目录有 `compile_flags.txt`（随仓库提供），并且 nvim 打开的是这个仓库里的文件。改完后在 nvim 里执行 `:LspRestart`。

如果仍然报 `matmul.h file not found`，用下面这条命令检查 clangd 实际用的工作目录和编译参数：

```bash
clangd --check=src/matmul.cpp
```

## 为什么调试器值得装

学反向传播时，能停下来看 `dL/dW` 的每个元素，比 `printf` 强太多。在 `backward()` 里打断点，用 `<F10>` 单步，右侧 DAP UI 直接看变量。
