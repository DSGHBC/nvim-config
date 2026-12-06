return {
  {
    "willothy/flatten.nvim",
    -- 必须在启动早期加载，才能拦截终端里的嵌套 nvim
    lazy = false,
    priority = 1001,
    -- 有 opts 表 lazy.nvim 会自动调用 setup()，等价于 config = true
    opts = {},
  },
}
