-- A modern go neovim plugin based on treesitter, nvim-lsp and dap debugger.
-- https://github.com/ray-x/go.nvim

return {
	"ray-x/go.nvim",
	version = "*",
	dependencies = {
		"ray-x/guihua.lua",
		"neovim/nvim-lspconfig",
		"nvim-treesitter/nvim-treesitter",
	},
	lazy = false,
	opts = {
		-- go.nvim enables inlay hints *globally* (every language) at startup when this is on.
		-- Keep them off; toggle per buffer with <leader>th or <leader>uh (lspconfig.lua).
		lsp_inlay_hints = { enable = false },
	},
	config = function(lp, opts)
		require("go").setup(opts)
		local format_sync_grp = vim.api.nvim_create_augroup("GoFormat", {})
		vim.api.nvim_create_autocmd("BufWritePre", {
			pattern = "*.go",
			callback = function()
				require("go.format").goimports()
			end,
			group = format_sync_grp,
		})
	end,
	event = { "CmdlineEnter" },
	ft = { "go", "gomod" },
	build = ':lua require("go.install").update_all_sync()',
}
