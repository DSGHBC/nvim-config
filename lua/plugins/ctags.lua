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

      -- LazyVim 自带的 mini.ai 默认把 g] 映射成文本对象移动（Move to right around），
      -- 会盖掉 Vim 原本的 tag 选择。这里只在 C/C++ buffer 里恢复成列出所有 tag 匹配。
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
        callback = function()
          vim.keymap.set("n", "g]", function()
            local word = vim.fn.expand("<cword>")
            if word == "" then
              vim.notify("No identifier under cursor", vim.log.levels.INFO)
              return
            end
            local ok, err = pcall(vim.cmd.tselect, { args = { word } })
            if not ok then
              vim.notify((tostring(err):gsub("^Vim\\(.-\\):", "")), vim.log.levels.INFO)
            end
          end, { buffer = true, desc = "List tag matches" })
        end,
      })
    end,
  },
}
