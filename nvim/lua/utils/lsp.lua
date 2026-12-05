local M = {}

local function is_repo_match(path, repos)
	local resolved = vim.fn.resolve(path)
	for _, repo in ipairs(repos) do
		if resolved == vim.fn.resolve(repo) then
			return true
		end
	end
	return false
end

-- Repos that use TypeScript 7 (ts_go) instead of the standard ts_ls
M.TS_GO_REPOS = {
	vim.fn.expand("~/Repos/switch-tracker-api"),
}

function M.is_ts_go_repo(path)
	return is_repo_match(path, M.TS_GO_REPOS)
end

-- Repos that use biome instead of the standard prettier/eslint tooling
M.BIOME_REPOS = {
	vim.fn.expand("~/Repos/switch-tracker-api"),
	vim.fn.expand("~/Repos/ts-fsm"),
}

function M.is_biome_repo(path)
	return is_repo_match(path, M.BIOME_REPOS)
end

return M
