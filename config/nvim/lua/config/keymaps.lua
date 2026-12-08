-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Focus the Snacks explorer window (opens it if closed)
map("n", "<leader>o", function()
  local pickers = Snacks.picker.get({ source = "explorer" })
  if #pickers > 0 then
    pickers[1]:focus("list")
  else
    Snacks.explorer.open()
  end
end, { desc = "Explorer focus" })

-- VS Code shortcuts, as aliases of the keys that already do the job.
-- <C-w> is left alone: it is Vim's window prefix and LazyVim's splits rely on it.
local vscode_shortcuts = {
  { "<C-p>", "<leader><space>", "Find files" },
  { "<C-S-p>", "<leader>sC", "Command palette" },
  { "<C-f>", "/", "Search in file" },
  { "<C-S-f>", "<leader>/", "Search in files" },
  { "<C-b>", "<leader>e", "Toggle explorer" },
  { "<C-S-e>", "<leader>o", "Focus explorer" },
  { "<C-S-o>", "<leader>ss", "Go to symbol" },
  { "<C-.>", "<leader>ca", "Code action" },
  { "<F2>", "<leader>cr", "Rename symbol" },
  { "<F12>", "gd", "Go to definition" },
  { "<S-F12>", "gr", "Go to references" },
  { "<C-/>", "gcc", "Toggle comment" },
  { "<C-z>", "u", "Undo" },
  { "<C-S-z>", "<C-r>", "Redo" },
  { "<C-a>", "ggVG", "Select all" },
}

for _, shortcut in ipairs(vscode_shortcuts) do
  local vscode_keys, nvim_keys, desc = unpack(shortcut)
  map("n", vscode_keys, nvim_keys, { remap = true, desc = desc })
  map("i", vscode_keys, "<esc>" .. nvim_keys, { remap = true, desc = desc })
end

map("x", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
map("x", "<C-c>", '"+y', { desc = "Copy" })
map("x", "<C-x>", '"+d', { desc = "Cut" })

map({ "n", "i", "x" }, "<M-Down>", "<M-j>", { remap = true, desc = "Move line down" })
map({ "n", "i", "x" }, "<M-Up>", "<M-k>", { remap = true, desc = "Move line up" })
map({ "n", "i" }, "<M-S-Down>", "<cmd>copy .<cr>", { desc = "Copy line down" })
map({ "n", "i" }, "<M-S-Up>", "<cmd>copy -1<cr>", { desc = "Copy line up" })

map({ "n", "t" }, "<C-`>", "<C-_>", { remap = true, desc = "Toggle terminal" })
