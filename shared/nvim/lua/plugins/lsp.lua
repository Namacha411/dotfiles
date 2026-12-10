return {
  {
    "mason-org/mason.nvim",
    build = ":MasonUpdate",
    cmd = { "Mason", "MasonUpdate", "MasonLog", "MasonInstall", "MasonUninstall", "MasonUninstallAll" },
    config = true,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    -- mason のレジストリ読み込みで ~85ms かかるので最初の描画後に回す。
    -- vim.lsp.enable() は既に開いているバッファにも attach する
    event = "VeryLazy",
    dependencies = {
      "neovim/nvim-lspconfig",
    },
    config = true,
  },
}
