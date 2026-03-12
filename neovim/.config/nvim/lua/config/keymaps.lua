local map = vim.keymap.set

-- Join lines without moving cursor
map("n", "J", "mzJ`z")

-- Paste without losing register
map("x", "<leader>pp", '"_dP', { desc = "Paste without overwriting register" })

-- Search and replace current word
map("n", "<leader>xr", ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>", { desc = "Replace current word" })

-- Make file executable
map("n", "<leader>mx", "<cmd>!chmod +x %<CR>", { desc = "Make file executable" })

-- Go: insert error check
map("n", "<leader>pn", "iif err != nil {<CR> return err<CR>}<Esc>kk", { desc = "Go: if err != nil" })
