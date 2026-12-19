vim.opt.number = true
vim.opt.relativenumber = false
vim.g.mapleader = " "
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25

vim.keymap.set("n", "<leader>e", ":Lexplore<CR>", { desc = "Toggle file sidebar" })
