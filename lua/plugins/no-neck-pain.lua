-- ~/.config/nvim/lua/plugins/no-neck-pain.lua
return {
    "shortcuts/no-neck-pain.nvim",
    version = "*", -- 使用稳定版[reference:2]
    keys = {
        { "<leader>z", ":NoNeckPain<CR>", desc = "Toggle Zen Mode" } -- 可选：设置快捷键[reference:4]
    },
    opts = {
        -- 在这里放你的个性化配置，例如：
        -- width = 100, -- 设置主编辑区的宽度
    },
}
