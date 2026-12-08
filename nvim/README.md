# Neovim 配置

一套面向 C++ / 高性能计算的极简配置，依赖 Neovim 0.11+。

## 安装

```bash
# 备份已有配置
[ -e ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak

# 把本目录链接过去
ln -s "$(pwd)" ~/.config/nvim

nvim
```

首次启动会自动 clone `lazy.nvim` 并安装插件。随后执行 `:checkhealth` 检查 LSP 与剪贴板。

> `init.lua` 会先尝试 `source ~/.vimrc`（如果存在），保留你原有的基础设置。

## 插件

| 插件 | 用途 |
|---|---|
| lazy.nvim | 插件管理 |
| nvim-treesitter | 语法高亮 / 缩进 |
| telescope.nvim | 模糊查找 |
| nvim-cmp | 补全 |
| conform.nvim | 保存时 clang-format |
| nvim-dap + dap-ui | 调试 |
| gitsigns.nvim | git 标记 |
| which-key.nvim | 键位提示 |
| toggleterm.nvim | 常驻终端 |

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

## 格式化的 clang-format

默认使用 Xcode 自带路径：

```
/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang-format
```

若你用 Homebrew 安装（`brew install clang-format`），删掉 `lua/plugins.lua` 里 `formatters.clang_format.command` 那一行即可。
