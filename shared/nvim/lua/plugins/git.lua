return {
	"lewis6991/gitsigns.nvim",
	-- 読み込みに ~75ms (Windows の git 起動込み) かかるので最初の描画後に回す。
	-- setup 時に開いているバッファへ attach するので、起動時に開いたファイルにも効く
	event = "VeryLazy",
	main = "gitsigns",
	opts = {
		signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
		numhl = true, -- Toggle with `:Gitsigns toggle_numhl`
		current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
		current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
	},
}
