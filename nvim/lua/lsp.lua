local M = {}

function M.setup()
  vim.lsp.config("clangd", {
    cmd = {
      "clangd",
      "--background-index",
      "--clang-tidy",
      "--completion-style=detailed",
      "--header-insertion=iwyu",
    },
    filetypes = { "c", "cpp" },
    root_markers = { "compile_commands.json", ".clangd", "Makefile", "CMakeLists.txt", ".git" },
    init_options = {
      fallbackFlags = { "-std=c++17", "-Iinclude", "-Wall", "-Wextra" },
    },
  })
  vim.lsp.enable("clangd")

  vim.diagnostic.config({
    virtual_text = { spacing = 2, prefix = "●" },
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
  })

  local map = vim.keymap.set
  map("n", "gd", vim.lsp.buf.definition, { desc = "跳转定义" })
  map("n", "gD", vim.lsp.buf.declaration, { desc = "跳转声明" })
  map("n", "K", vim.lsp.buf.hover, { desc = "悬浮文档" })
  map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "重命名" })
  map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "代码操作" })
  map("n", "<leader>gr", vim.lsp.buf.references, { desc = "查找引用" })
  map("n", "<leader>e", vim.diagnostic.open_float, { desc = "当前行诊断" })
  map("n", "[d", vim.diagnostic.goto_prev, { desc = "上一条诊断" })
  map("n", "]d", vim.diagnostic.goto_next, { desc = "下一条诊断" })
end

return M
