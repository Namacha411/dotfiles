-- yazi init.lua (Windows)
-- Linked to %APPDATA%\yazi\config\init.lua by scripts/setup.ps1

-- ファイル一覧に git の状態を表示する (yazi.toml の fetcher 登録とセット)
require("git"):setup {
	order = 1500,
}
