local lsp_utils = require("utils.lsp")

return {
	root_dir = function(bufnr, callback)
		-- Mirror tsgo's default: exclude Deno projects
		local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
		local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
		local lock_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock", ".git" }
		local project_root = vim.fs.root(bufnr, lock_markers)

		if deno_lock_root and (not project_root or #deno_lock_root > #project_root) then
			return
		end
		if deno_root and (not project_root or #deno_root >= #project_root) then
			return
		end

		-- Only enable tsgo for repos using TypeScript 7 (ts_ls handles everything else)
		if not (project_root and lsp_utils.is_ts_go_repo(project_root)) then
			return
		end

		return callback(project_root)
	end,
	single_file_support = false,
}
