local M = {}

function M.build(run)
  local file = vim.api.nvim_buf_get_name(0)
  local dir  = vim.fn.fnamemodify(file, ":p:h")
  local root = (vim.fn.fnamemodify(dir, ":t") == "src")
               and vim.fn.fnamemodify(dir, ":h") or dir
  local out  = root .. "/build/" .. vim.fn.fnamemodify(file, ":t:r")
  vim.fn.mkdir(root .. "/build", "p")

  vim.bo.makeprg = table.concat({
    "clang++", "-O2", "-g", "-std=c++17", "-Wall", "-Wextra",
    "-I" .. vim.fn.shellescape(root .. "/include"),
    vim.fn.shellescape(file),
    "-framework", "Accelerate",
    "-o", vim.fn.shellescape(out),
  }, " ")

  vim.cmd("silent make")
  if vim.v.shell_error ~= 0 then
    vim.cmd("copen")
    vim.notify("编译失败：:cnext / :cprev 跳错误", vim.log.levels.ERROR)
    return
  end
  if run then
    vim.cmd("!" .. vim.fn.shellescape(out))
  end
end

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp" },
    callback = function(ev)
      vim.keymap.set("n", "<F5>", function() M.build(true) end,
        { buffer = ev.buf, desc = "编译并运行" })
      vim.keymap.set("n", "<F6>", function() M.build(false) end,
        { buffer = ev.buf, desc = "仅编译" })
    end,
  })
  vim.keymap.set("n", "<F7>", "<cmd>copen<CR>",  { desc = "quickfix" })
  vim.keymap.set("n", "<F8>", "<cmd>cclose<CR>", { desc = "关闭 quickfix" })
end

return M
