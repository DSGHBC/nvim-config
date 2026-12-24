-- ~/.config/nvim/lua/plugins/no-neck-pain.lua
return {
    "shortcuts/no-neck-pain.nvim",
    version = "*", -- 使用稳定版[reference:2]
    keys = {
        { "<leader>z", ":NoNeckPain<CR>", desc = "Toggle Zen Mode" } -- 可选：设置快捷键[reference:4]
    },
    opts = function()
        -- no-neck-pain 默认 width=100，终端列数 <= 100 时不会创建侧边 buffer
        -- 按当前终端宽度留出两侧空间，最大 100 列
        return {
            width = math.min(100, math.max(20, vim.o.columns - 40)),
        }
    end,
}
