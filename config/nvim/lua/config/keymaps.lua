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

-- VS Code for Mac shortcuts, as aliases of the keys that already do the job.
-- Rex keeps some of these Cmd keys for itself: config/rex/init.lua hands them
-- over while Neovim is in the foreground.
local vscode_shortcuts = {
  { "<D-s>", "<C-s>", "Save file" },
  { "<D-p>", "<leader><space>", "Find files" },
  { "<D-S-p>", "<leader>sC", "Command palette" },
  { "<D-f>", "/", "Search in file" },
  { "<D-S-f>", "<leader>/", "Search in files" },
  { "<D-b>", "<leader>e", "Toggle explorer" },
  { "<D-S-e>", "<leader>o", "Focus explorer" },
  { "<D-S-o>", "<leader>ss", "Go to symbol" },
  { "<D-w>", "<leader>bd", "Close buffer" },
  { "<D-.>", "<leader>ca", "Code action" },
  { "<F2>", "<leader>cr", "Rename symbol" },
  { "<F12>", "gd", "Go to definition" },
  { "<S-F12>", "gr", "Go to references" },
  { "<D-/>", "gcc", "Toggle comment" },
  { "<D-z>", "u", "Undo" },
  { "<D-S-z>", "<C-r>", "Redo" },
  { "<D-a>", "ggVG", "Select all" },
}

for _, shortcut in ipairs(vscode_shortcuts) do
  local vscode_keys, nvim_keys, desc = unpack(shortcut)
  map("n", vscode_keys, nvim_keys, { remap = true, desc = desc })
  map("i", vscode_keys, "<esc>" .. nvim_keys, { remap = true, desc = desc })
end

map("x", "<D-/>", "gc", { remap = true, desc = "Toggle comment" })
map("x", "<D-c>", '"+y', { desc = "Copy" })
map("x", "<D-x>", '"+d', { desc = "Cut" })

map({ "n", "i", "x" }, "<M-Down>", "<M-j>", { remap = true, desc = "Move line down" })
map({ "n", "i", "x" }, "<M-Up>", "<M-k>", { remap = true, desc = "Move line up" })
map({ "n", "i" }, "<M-S-Down>", "<cmd>copy .<cr>", { desc = "Copy line down" })
map({ "n", "i" }, "<M-S-Up>", "<cmd>copy -1<cr>", { desc = "Copy line up" })

map({ "n", "t" }, "<C-`>", "<C-/>", { remap = true, desc = "Toggle terminal" })
