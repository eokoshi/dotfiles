-- Options
vim.opt_local.wrap = true
vim.opt_local.expandtab = true
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.linebreak = true -- Wrap lines at convenient points
-- vim.opt_local.showbreak = "> "

local map = vim.keymap.set
map("n", "j", "gj", { buffer = true }) --- move by visual lines
map("n", "k", "gk", { buffer = true })
map("n", "<CR>", function()
	local line = vim.api.nvim_get_current_line()
	if line:find("%[ %]") then
		line = line:gsub("%[ %]", "[x]", 1)
	else
		line = line:gsub("%[x%]", "[ ]", 1)
	end
	vim.api.nvim_set_current_line(line)
end, { desc = "Toggle checkbox" })
