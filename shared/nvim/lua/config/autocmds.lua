local function augroup(name)
  return vim.api.nvim_create_augroup("lazy_nvim_" .. name, { clear = true })
end

-- Highlight on yank / put (vim.hl.on_yank は 0.13 で非推奨)
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- 外部変更（LLM による編集など）の扱い。0.13 では 'autoread' がファイル監視で即時に働く
-- 未保存の変更と衝突してもディスク側を採用する（元の内容は u で戻せる）
vim.api.nvim_create_autocmd("FileChangedShell", {
  group = augroup("external_change"),
  callback = function(ev)
    if vim.v.fcs_reason == "deleted" then
      -- reload できないのでバッファは残し、通知だけする
      vim.schedule(function()
        vim.notify("外部で削除されました: " .. vim.fn.fnamemodify(ev.file, ":~:."), vim.log.levels.WARN)
      end)
      return
    end
    vim.v.fcs_choice = "reload"
  end,
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = augroup("external_change_notify"),
  callback = function(ev)
    vim.notify("外部変更を再読み込み: " .. vim.fn.fnamemodify(ev.file, ":~:."), vim.log.levels.INFO)
  end,
})

-- resize splits if window got resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", {}),
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  pattern = "*",
  callback = function()
    local function get_session_path()
      local session_base = vim.fn.stdpath('cache') .. '/sessions'
      local initial_cwd = vim.fn.getcwd()
      local project_name = initial_cwd:gsub('[/\\:]', '_'):gsub('^_+', '')
      local session_dir = session_base .. '/' .. project_name
      vim.fn.mkdir(session_dir, 'p')
      return session_dir .. '/session.vim'
    end

    local function save()
      local session_path = get_session_path()
      vim.api.nvim_command('mksession! ' .. vim.fn.fnameescape(session_path))
    end

    save()
  end,
})
