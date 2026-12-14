return {
  -- Install Gruvbox
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    opts = {
      contrast = "medium",
      transparent_mode = false,
    },
  },

  -- Set Gruvbox as LazyVim's default theme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },
}
