-- 用 universal-ctags 建立项目符号索引，配合 vim-gutentags 自动更新
-- 跳转：<C-]> 跳到定义（tag 栈），g] 列出所有匹配，<C-t> 返回
return {
  {
    "ludovicchabant/vim-gutentags",
    config = function()
      -- 与 options.lua 里的 vim.opt.tags 对应
      -- 注意：不要把 --c++-kinds 等选项放进 extra_args。
      -- 本机 shell 是 PowerShell，gutentags 在 Windows 下会用 pwsh 调
      -- update_tags.cmd，带 "=" 的 -O 参数会被拆坏；这些选项统一放到
      -- ~/.ctags.d/cxx.ctags 里，由 universal-ctags 自己读取。
      vim.g.gutentags_ctags_tagfile = ".ctags"
      vim.g.gutentags_add_default_project_roots = 0
      vim.g.gutentags_project_root = {
        ".git",
        "CMakeLists.txt",
        "Makefile",
        "compile_commands.json",
        "configure.ac",
      }
      vim.g.gutentags_ctags_exclude = {
        ".git",
        "build",
        "out",
        "cmake-build-*",
        "node_modules",
      }
    end,
  },
}
