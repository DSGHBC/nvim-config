-- 本机私有配置（不进仓库，没有也不报错）
pcall(require, "config.local")

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
-- -- 设置 scrolloff 为 999，让当前行始终在窗口中间
-- vim.opt.scrolloff = 999
