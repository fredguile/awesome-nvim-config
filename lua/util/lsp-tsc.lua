-- TypeScript / JavaScript LSP via the native TypeScript 7 compiler (`tsc --lsp`).
--
-- Builds on nvim-lspconfig's `tsc` config (lsp/tsc.lua), which prefers the
-- project's `node_modules/.bin/tsc` when it is TypeScript 7+ and otherwise
-- falls back to `tsc` on $PATH (Mason's `tsc` package; Mason prepends its bin
-- dir to $PATH). The only customisation is to never attach to special,
-- non-file buffers such as diff views or terminals.
--
-- Supersedes the deprecated `tsgo` (@typescript/native-preview) server.

local M = {}

local ignored_buffer_patterns = {
	"^diffview://",
	"^fugitive://",
	"^gitsigns://",
	"^term://",
	"/%.git/",
}

---@param bufnr integer
---@return boolean
local function is_ignored_buffer(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	for _, pattern in ipairs(ignored_buffer_patterns) do
		if name:match(pattern) then
			return true
		end
	end
	return false
end

function M.setup()
	local upstream_root_dir = vim.lsp.config.tsc.root_dir

	vim.lsp.config("tsc", {
		root_dir = function(bufnr, on_dir)
			if is_ignored_buffer(bufnr) then
				return
			end
			if type(upstream_root_dir) == "function" then
				return upstream_root_dir(bufnr, on_dir)
			end
			on_dir(vim.fs.root(bufnr, { "package.json", ".git" }) or vim.fn.getcwd())
		end,
	})

	-- Enabled explicitly (not only via mason-lspconfig's automatic_enable) so a
	-- project-local TypeScript 7 works even when Mason's `tsc` isn't installed.
	vim.lsp.enable("tsc")
end

return M
