local opt = vim.opt

opt.autowrite = true          -- Enable auto write
opt.clipboard = "unnamedplus" -- Sync with system clipboard
opt.completeopt = {
  "fuzzy",
  "popup",
  "menuone",
  "noselect",
  "preview"
}
opt.conceallevel = 2           -- Hide * markup for bold and italic, but not markers with substitutions
opt.confirm = true             -- Confirm to save changes before exiting modified buffer
opt.cursorline = true          -- Enable highlighting of the current line
opt.expandtab = true           -- Use spaces instead of tabs
opt.formatoptions = "jcroqlnt" -- tcqj
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"
opt.ignorecase = true     -- Ignore case
opt.inccommand =
"nosplit"                 -- preview incremental substitute
opt.laststatus = 3        -- global statusline
opt.list = true           -- Show some invisible characters (tabs...
opt.number = true         -- Print line number
opt.pumheight = 10        -- Maximum number of entries in a popup
opt.relativenumber = true -- Relative line numbers
opt.scrolloff = 4         -- Lines of context
opt.sessionoptions = {    -- https://neovim.io/doc/user/options.html#'sessionoptions'
  "blank",
  "buffers",
  "curdir",
  "folds",
  "globals",
  "help",
  -- "localoptions",
  "options",
  -- "skiprtp",
  "resize",
  -- "sesdir",
  "tabpages",
  "terminal",
  "winpos",
  "winsize",
  -- "slash",
  -- "unix",
}
opt.shadafile = 'NONE'
opt.shiftround = true    -- Round indent
opt.shiftwidth = 2       -- Size of an indent
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.showmode = false     -- Dont show mode since we have a statusline
opt.sidescrolloff = 8    -- Columns of context
opt.signcolumn =
"yes"                    -- Always show the signcolumn, otherwise it would shift the text each time
opt.smartcase = true     -- Don't ignore case with capitals
opt.smartindent = true   -- Insert indents automatically
opt.spelllang = { "en" }
opt.splitbelow = true    -- Put new windows below current
opt.splitkeep = "screen"
opt.splitright = true    -- Put new windows right of current
opt.tabstop = 2          -- Number of spaces tabs count for
opt.termguicolors = true -- True color support
opt.timeoutlen = 300
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200               -- Save swap file and trigger CursorHold
opt.virtualedit = "block"          -- Allow cursor to move where there is no text in visual block mode
opt.wildmode = "longest:full,full" -- Command-line completion mode
opt.winminwidth = 5                -- Minimum window width
opt.wrap = false                   -- Disable line wrap
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = "⸱",
  -- fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}
opt.list = true

opt.swapfile = false
opt.backup = false
opt.autoread = true
opt.hidden = true

opt.smoothscroll = true

vim.cmd.colorscheme("tokyonight")

if vim.fn.has("win32") == 1 then
  opt.shell = "nu"
  opt.shellcmdflag = "-c"
  opt.shellredir = "out+err> %s"
  opt.shellpipe = "out+err> %s"
  opt.shellquote = ""
  opt.shellxquote = ""
end

if vim.fn.has("win32") == 1 then
  -- provider の自動検出 (provider#clipboard#Executable) は Windows だと ~40ms かかるので明示する
  vim.g.clipboard = {
    name = 'win32yank',
    copy = {
      ['+'] = 'win32yank.exe -i --crlf',
      ['*'] = 'win32yank.exe -i --crlf',
    },
    paste = {
      ['+'] = 'win32yank.exe -o --lf',
      ['*'] = 'win32yank.exe -o --lf',
    },
    cache_enabled = 0,
  }
elseif vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = 'WslClipboard',
    copy = {
      ['+'] = 'win32yank.exe -i --crlf',
      ['*'] = 'win32yank.exe -i --crlf',
    },
    paste = {
      ['+'] = 'win32yank.exe -o --lf',
      ['*'] = 'win32yank.exe -o --lf',
    },
    cache_enabled = 0,
  }
elseif vim.fn.has("win32") == 0 and vim.env.DISPLAY == nil and vim.env.WAYLAND_DISPLAY == nil then
  -- Headless Linux (e.g. ssh): write via OSC 52; herdr-app never allows clipboard reads
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52 (write only)",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = paste,
      ["*"] = paste,
    },
  }
end
