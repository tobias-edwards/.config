local lsp_utils = require("utils.lsp")

return {
	root_dir = function(bufnr, callback)
		-- Disable ts_ls for Deno projects where Deno LSP should be used instead
		local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
		if deno_root ~= nil then
			return
		end

		local ts_root = vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json", "package.json" })

		-- Disable ts_ls for repos that use tsgo instead
		if ts_root and lsp_utils.is_ts_go_repo(ts_root) then
			return
		end

		return callback(ts_root)
	end,
	single_file_support = false,
}
