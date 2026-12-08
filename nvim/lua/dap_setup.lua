local dap = require("dap")
local dapui = require("dapui")

require("nvim-dap-virtual-text").setup()
dapui.setup()

local lldb = vim.fn.exepath("lldb-dap")
if lldb == "" then
  lldb = "/Applications/Xcode.app/Contents/Developer/usr/bin/lldb-dap"
end

dap.adapters.lldb = { type = "executable", command = lldb, name = "lldb" }

dap.configurations.cpp = {
  {
    name = "Launch",
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("可执行文件: ", vim.fn.getcwd() .. "/build/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
}
dap.configurations.c = dap.configurations.cpp

dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

local map = vim.keymap.set
map("n", "<F9>", dap.toggle_breakpoint, { desc = "断点" })
map("n", "<F10>", dap.step_over, { desc = "单步跳过" })
map("n", "<F11>", dap.step_into, { desc = "单步进入" })
map("n", "<F12>", dap.step_out, { desc = "单步跳出" })
map("n", "<leader>dc", dap.continue, { desc = "继续" })
map("n", "<leader>du", dapui.toggle, { desc = "DAP UI" })
map("n", "<leader>dr", dap.restart, { desc = "重启" })
