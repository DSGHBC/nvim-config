-- ~/.config/nvim/lua/plugins/pathfinder.lua
return {
    "HawkinsT/pathfinder.nvim",
    version = "*", -- 使用稳定版，建议加上[reference:6]
    event = "VeryLazy", -- 懒加载，提升启动速度[reference:8][reference:9]
    config = function()
        require("nvim-surround").setup({
            -- 在这里可以放你的个性化配置，留空则使用默认值
        })
    end,
}
