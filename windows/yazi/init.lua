-- yazi init.lua (Windows)
-- Linked to %APPDATA%\yazi\config\init.lua by scripts/setup.ps1

-- MIME 判定を file(1) ではなく拡張子データベースで行う (高速化)
require("mime-ext"):setup()

-- ファイル一覧に git の状態を表示する (yazi.toml の fetcher 登録とセット)
require("git"):setup {
	order = 1500,
}
