local lsp_utils = require("utils.lsp")

return {
	root_dir = function(bufnr, callback)
		local root = vim.fs.root(bufnr, { "biome.json", "biome.jsonc" })

		-- Only enable biome for repos that opt into it
		if not (root and lsp_utils.is_biome_repo(root)) then
			return
		end

		return callback(root)
	end,
	single_file_support = false,
}
