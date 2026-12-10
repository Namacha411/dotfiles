-- `nvim <dir>` で起動したときだけ起動時に読み込む（ファイルを開くだけの起動では読み込まない）
local function argv_is_dir()
  return vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1
end

return {
  'stevearc/oil.nvim',
  main = "oil",
  lazy = not argv_is_dir(),
  cmd = "Oil",
  init = function()
    -- Nvim 0.13 の組み込みディレクトリブラウザ (:h dir) は oil と二重に描画するので無効化
    vim.g.loaded_nvim_dir_plugin = 1
    if not argv_is_dir() then
      -- 起動後に `:e <dir>` したときに oil を読み込む（oil の setup が現在のバッファを乗っ取る）
      local group = vim.api.nvim_create_augroup("oil_lazy_hijack", {})
      vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        callback = function(ev)
          if ev.file ~= "" and vim.fn.isdirectory(ev.file) == 1 then
            vim.api.nvim_del_augroup_by_id(group)
            require("lazy").load({ plugins = { "oil.nvim" } })
          end
        end,
      })
    end
  end,
  opts = {
    -- Id is automatically added at the beginning, and name at the end
    -- See :help oil-columns
    columns = {
      -- "icon",
      -- "permissions",
      -- "size",
      -- "mtime",
    },
    -- Set to true to watch the filesystem for changes and reload oil
    watch_for_changes = true,
    -- Keymaps in oil buffer. Can be any value that `vim.keymap.set` accepts OR a table of keymap
    -- options with a `callback` (e.g. { callback = function() ... end, desc = "", mode = "n" })
    -- Additionally, if it is a string that matches "actions.<name>",
    -- it will use the mapping at require("oil.actions").<name>
    -- Set to `false` to remove a keymap
    -- See :help oil-actions for a list of all available actions
    keymaps = {
      ["g?"] = { "actions.show_help", mode = "n" },
      ["<CR>"] = "actions.select",
      -- ["<C-s>"] = { "actions.select", opts = { vertical = true } },
      -- ["<C-h>"] = { "actions.select", opts = { horizontal = true } },
      -- ["<C-t>"] = { "actions.select", opts = { tab = true } },
      -- ["<C-p>"] = "actions.preview",
      -- ["<C-c>"] = { "actions.close", mode = "n" },
      -- ["<C-l>"] = "actions.refresh",
      ["-"] = { "actions.parent", mode = "n" },
      ["_"] = { "actions.open_cwd", mode = "n" },
      ["`"] = { "actions.cd", mode = "n" },
      ["g~"] = { "actions.cd", opts = { scope = "tab" }, mode = "n" },
      ["gs"] = { "actions.change_sort", mode = "n" },
      ["gx"] = "actions.open_external",
      ["g."] = { "actions.toggle_hidden", mode = "n" },
      ["g\\"] = { "actions.toggle_trash", mode = "n" },
    },
    -- Set to false to disable all of the above keymaps
    use_default_keymaps = true,
    view_options = {
      -- Show files and directories that start with "."
      show_hidden = true,
    },
  },
}
