-- Hand folding over to lua/config/folds.lua, which combines these sources with
-- "{{{" / "}}}" markers. Without this, both of these overwrite 'foldexpr'.
return {
	{
		"nvim-treesitter/nvim-treesitter",
		opts = { folds = { enable = false } },
	},
	{
		"neovim/nvim-lspconfig",
		opts = { folds = { enabled = false } },
	},
}
