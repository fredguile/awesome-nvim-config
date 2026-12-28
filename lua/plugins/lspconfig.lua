-- LSP configuration.
--
-- LazyVim (lazyvim.plugins.lsp) owns `config`: for every entry in `opts.servers` it calls
-- `vim.lsp.config(name, settings)`, installs it through Mason, enables it (mason-lspconfig
-- `automatic_enable`), applies `opts.diagnostics` and sets the per-server `keys`.
-- Only extend `opts` here. Do NOT override `config`: mason-lspconfig v2 has no `handlers`,
-- so the old kickstart-style setup silently ignored every per-server setting.
--
-- Completion capabilities are registered by blink.cmp itself (`vim.lsp.config("*")`).
return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			-- Useful status updates for LSP.
			{ "j-hui/fidget.nvim", opts = {} },
		},
		opts = {
			-- See :help vim.diagnostic.Opts (merged with LazyVim's defaults)
			diagnostics = {
				virtual_text = false,
				underline = { severity = vim.diagnostic.severity.ERROR },
				float = { border = "rounded", source = "if_many" },
			},
			-- LazyVim won't auto-enable them per buffer; toggle with <leader>th (below) or <leader>uh.
			-- NOTE: go.nvim (lsp_inlay_hints.enable, on by default) enables them globally at startup.
			inlay_hints = { enabled = false },
			servers = {
				-- Applies to every server.
				["*"] = {
					-- stylua: ignore
					keys = {
						-- `K` / `gK` belong to hover.nvim (lua/plugins/editor-hover.lua).
						{ "K", false },
						{ "gK", false },
						-- LazyVim's `gr` (nowait references) would shadow the `gr*` maps below.
						{ "gr", false },

						{ "grn", vim.lsp.buf.rename, desc = "LSP: [R]e[n]ame", has = "rename" },
						{ "gca", vim.lsp.buf.code_action, desc = "LSP: [G]oto Code [A]ction", mode = { "n", "x" }, has = "codeAction" },
						{ "grr", function() require("telescope.builtin").lsp_references() end, desc = "LSP: [G]oto [R]eferences" },
						{ "gri", function() require("telescope.builtin").lsp_implementations() end, desc = "LSP: [G]oto [I]mplementation" },
						{ "grd", function() require("telescope.builtin").lsp_definitions() end, desc = "LSP: [G]oto [D]efinition" },
						-- WARN: This is not Goto Definition, this is Goto Declaration.
						{ "grD", vim.lsp.buf.declaration, desc = "LSP: [G]oto [D]eclaration" },
						{ "grt", function() require("telescope.builtin").lsp_type_definitions() end, desc = "LSP: [G]oto [T]ype Definition" },
						{ "gO", function() require("telescope.builtin").lsp_document_symbols() end, desc = "LSP: Open Document Symbols" },
						{ "gW", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, desc = "LSP: Open Workspace Symbols" },
						{
							"<leader>th",
							function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end,
							desc = "LSP: [T]oggle Inlay [H]ints",
							has = "inlayHint",
						},
					},
				},

				-- Per-server overrides (:help lspconfig-all). Servers listed here are installed by Mason.
				gopls = {},
				rust_analyzer = {},
				-- `filetypes` are Neovim filetype names, not extensions (`.gql`/`.htm` are detected as
				-- graphql/html; `.vm` is mapped to html in lua/config/options.lua).
				graphql = {
					-- Only .graphql/.gql files (the default also attaches to JSX/TSX).
					filetypes = { "graphql" },
				},
				html = {},
				lua_ls = {
					settings = {
						Lua = {
							completion = { callSnippet = "Replace" },
							-- diagnostics = { disable = { "missing-fields" } },
						},
					},
				},

				-- TypeScript: `tsc` (TypeScript 7 native LSP) is the only TS server. It is configured and
				-- enabled by lua/util/lsp-tsc.lua (see `setup.tsc` below); never also start these.
				tsc = {},
				tsgo = { enabled = false },
				ts_ls = { enabled = false },
			},
			setup = {
				-- Returning true tells LazyVim this server is fully handled here.
				tsc = function()
					require("util.lsp-tsc").setup()
					return true
				end,
			},
		},
	},
	{
		-- Tools Mason should install that aren't servers listed above (merged with LazyVim's list).
		"mason-org/mason.nvim",
		opts = {
			ensure_installed = {
				"stylua", -- Lua formatter
				"prettier", -- CSS/HTML/JSON/YAML/Markdown formatter
				"eslint_d", -- JS/TS/JSX/TSX linting/formatting
				"tsc", -- TypeScript 7 native compiler with built-in LSP (lua/util/lsp-tsc.lua)
				"google-java-format", -- Java formatter
				"ruff", -- Python formatter + linter (basedpyright is a server: lua/plugins/lsp-python.lua)
			},
		},
	},
}
