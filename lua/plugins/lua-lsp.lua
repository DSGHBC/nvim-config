-- Lua LSP 配置 - 启用 LÖVE (love2d) 框架的类型支持
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              runtime = {
                -- LÖVE 使用 LuaJIT
                version = "LuaJIT",
              },
              workspace = {
                -- 设为 "Apply" 让 LuaLS 自动应用第三方库注解（如 love2d）
                -- 设为 false 禁用自动检测（LazyVim 默认值）
                checkThirdParty = "Apply",
              },
              -- 或者如果不想启用全局 checkThirdParty，可以显式指定 love2d 库路径：
              -- library = {
              --   vim.fn.expand("~/.local/share/nvim/mason/packages/lua-language-server/libexec/meta/3rd/love2d/library"),
              -- },
            },
          },
        },
      },
    },
  },
}
