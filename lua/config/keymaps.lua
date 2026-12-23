-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 终端模式下，双击 <Esc> 退出到普通模式（单击仍透传给终端内程序）
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- 项目符号跳转（ctags）：<leader>sy 搜索项目 tags，<leader>sY 搜索当前 buffer
-- 光标停在函数名上时也可直接用 <C-]> 跳定义、C/C++ 里 g] 列出所有匹配、<C-t> 返回
-- 注意：用之前需要 ctags 在 PATH 里且项目根目录已生成 .ctags（安装脚本会处理）
vim.keymap.set("n", "<leader>sy", LazyVim.pick("tags"), { desc = "Project Tags" })
vim.keymap.set("n", "<leader>sY", LazyVim.pick("btags"), { desc = "Buffer Tags" })
