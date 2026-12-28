-- Treesitter (nvim-treesitter `main` branch).
--
-- LazyVim (lazyvim.plugins.treesitter) owns `build` and `config`: it installs the parsers in
-- `ensure_installed` and starts highlighting, indent and folds per filetype. Only extend its
-- `opts` here. Do NOT override `config`: the old `require("nvim-treesitter.configs").setup()`
-- API is gone on `main`, and replacing LazyVim's config disables all of the above.
return {
	{
		"nvim-treesitter/nvim-treesitter",
		opts = {
			-- Merged with LazyVim's list (opts_extend). Only languages it doesn't already install.
			ensure_installed = {
				"go",
				"gomod",
				"gosum",
				"gowork",
				"graphql",
				"java",
				"rust",
			},
			highlight = { disable = { "vim", "vimdoc" } },
			indent = { disable = { "ruby", "vim", "vimdoc" } },
		},
	},
	{
		-- Selection text objects (`af`/`if`, `ac`/`ic`, `aa`/`ia`, ...) come from LazyVim's mini.ai,
		-- which uses these treesitter queries. Here we only add moves and parameter swap.
		"nvim-treesitter/nvim-treesitter-textobjects",
		opts = {
			move = {
				-- LazyVim extension: buffer-local maps, only where textobjects queries exist.
				-- Adds to LazyVim's defaults (`]f`/`[f` function, `]c`/`[c` class, `]a`/`[a` parameter).
				keys = {
					goto_next_start = { ["]m"] = "@function.outer" },
					goto_next_end = { ["]M"] = "@function.outer" },
					goto_previous_start = { ["[m"] = "@function.outer" },
					goto_previous_end = { ["[M"] = "@function.outer" },
				},
			},
		},
		keys = {
			{
				"<leader>c>",
				function()
					require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
				end,
				desc = "Swap Next Parameter",
			},
			{
				"<leader>c<",
				function()
					require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
				end,
				desc = "Swap Previous Parameter",
			},
		},
	},
}
