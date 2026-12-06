-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 光标距离屏幕顶部/底部至少保留 10 行
vim.opt.scrolloff = 15
-- 光标距离屏幕左/右侧至少保留 10 列
vim.opt.sidescrolloff = 5

-- 终端模式下按键等待时间(ms)：让双击 <Esc> 退出终端模式响应更快
vim.opt.ttimeoutlen = 50

-- : 模式忽略大小写
vim.opt.wildignorecase = true

-- vim.opt.tags:append("./tags;/")
vim.opt.tags:append("./.ctags;/")
vim.opt.tags:append("./.tags.sys;/")

vim.opt.complete:append("t")
-- 全屏移动
-- vim.opt.virtualedit = "all"
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = {"c", "cpp"},
--   callback = function() 
--     vim.bo.omnifunc = "ccomplete#Complete"
--   end,
-- })
