-- ~/.config/nvim/lua/plugins/pathfinder.lua
return {
    "HawkinsT/pathfinder.nvim",
    version = "*", -- 使用稳定版，建议加上[reference:6]
    event = "VeryLazy", -- 懒加载，提升启动速度[reference:8][reference:9]
    -- 无需 setup，Pathfinder 开箱即用
}
