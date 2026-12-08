return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  -- Same key that opens the explorer, see config/keymaps.lua
                  ["<c-b>"] = "close",
                },
              },
            },
          },
        },
      },
    },
  },
}
