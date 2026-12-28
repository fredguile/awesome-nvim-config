return {
	{
		"lewis6991/hover.nvim",
		config = function()
			local hover = require("hover")

			hover.config({
				-- Providers are registered from this list (the old `init` + `require` approach is deprecated).
				providers = {
					"hover.providers.lsp",
					-- "hover.providers.gh",
					-- "hover.providers.gh_user",
					-- "hover.providers.jira",
					-- "hover.providers.dap",
					"hover.providers.fold_preview",
					"hover.providers.diagnostic",
					"hover.providers.man",
					-- "hover.providers.dictionary",
				},
				preview_opts = {
					border = "single",
				},
				-- Whether the contents of a currently open hover window should be moved
				-- to a :h preview-window when pressing the hover keymap.
				preview_window = false,
				title = true,
			})

			-- Setup keymaps
			-- NOTE: always pass an opts table; `select()` indexes `opts` without defaulting it.
			vim.keymap.set("n", "gK", function()
				hover.select({})
			end, { desc = "hover.nvim (select)" })
			vim.keymap.set("n", "<C-p>", function()
				hover.switch("previous", {})
			end, { desc = "hover.nvim (previous source)" })
			vim.keymap.set("n", "<C-n>", function()
				hover.switch("next", {})
			end, { desc = "hover.nvim (next source)" })

			-- Map `K` to pressing once will open hover, pressing twice will put focus on open hover buffer
			-- @see - https://github.com/lewis6991/hover.nvim/issues/49#issuecomment-2073860825
			vim.keymap.set("n", "K", function()
				local hover_win = vim.b.hover_preview
				if hover_win and vim.api.nvim_win_is_valid(hover_win) then
					hover.enter()
				else
					hover.open()
				end
			end, { desc = "hover.nvim" })
		end,
	},
}
