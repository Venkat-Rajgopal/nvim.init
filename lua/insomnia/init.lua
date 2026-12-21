require("insomnia.options") -- vim.opt settings
require("insomnia.remap") -- <leader> mappings
require("insomnia.icons") -- Nerd Font or plain-text icons, :Icons
require("insomnia.markdown") -- Markdown globals (must be set before vim-markdown loads)
require("insomnia.lazy") -- plugin setup
require("insomnia.find").setup() -- reopening a file in a removed project restores it
require("insomnia.theme").load() -- last chosen colorscheme
require("insomnia.lsp") -- LSP configuration
