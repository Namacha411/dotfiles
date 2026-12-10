return {
  "MeanderingProgrammer/render-markdown.nvim",
  -- `ft` で遅延読み込みすると lazy.nvim が FileType を全グループ分再発火し、
  -- ftplugin の二重実行と旧 syntax/markdown.vim(+html/css) の読み込みで ~140ms 無駄になる。
  -- FileType より前の BufReadPre で読み込んでおく（ft は .md 以外の markdown 用の保険）
  event = { "BufReadPre *.md", "BufNewFile *.md" },
  ft = { "markdown" },
  opts = {
    latex = { enabled = false },
    completions = { blink = { enabled = true } },
    anti_conceal = { enabled = false },
    -- anti_concealをOFFにしたため、フェンス行(```)が完全な空行に見えてしまう。
    -- 境界線バーを表示して位置がわかるようにする。
    code = { border = "thin" },
    -- HTMLコメントも同じ理由で行ごと消えるため、常に生テキストのまま表示する。
    html = { comment = { conceal = false } },
  },
}
