-- Rex claims these shortcuts by default. While Neovim is in the foreground it
-- gets them instead, for the VS Code style keymaps in config/nvim.
local rex_actions_by_shortcut = {
  ["cmd+p"] = "pane.go_to",
  ["shift+cmd+p"] = "client.palette.toggle",
  ["cmd+f"] = "client.find.open",
  ["cmd+/"] = "client.sidebar.toggle",
  ["cmd+."] = "client.sidebar.activity.toggle",
  ["cmd+w"] = "client.close",
}

local function neovim_is_in_foreground()
  local processes = rex.block.call("com.superlogical.terminal", "process", {})
  return processes ~= nil and processes.foreground ~= nil and processes.foreground.name == "nvim"
end

for shortcut, rex_action in pairs(rex_actions_by_shortcut) do
  rex.bind(shortcut, function()
    if neovim_is_in_foreground() then
      return false
    end
    rex.client.perform({ action = rex_action })
    return true
  end)
end
