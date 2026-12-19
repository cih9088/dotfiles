local M = {}

local utils = require("utils")

function M.setup()
  local mason = utils.safe_require("mason")
  local mason_tool_installer = utils.safe_require("mason-tool-installer")

  if mason then
    mason.setup({
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })
  end

  if mason_tool_installer then
    mason_tool_installer.setup({
      ensure_installed = {
        -- python
        "basedpyright",
        "ruff",
        "black",
        "isort",
        "debugpy",

        -- go
        "gopls",
        "goimports",
        "golines",
        "delve",

        -- rust
        "rust-analyzer",

        -- c/c++, rust
        "clangd",
        "codelldb",

        -- cmake
        "cmake-language-server",
        "cmakelang",

        -- zig
        "zls",

        -- shell
        "bash-language-server",
        "shellcheck",
        "shfmt",
        "bash-debug-adapter",

        -- lua
        "lua-language-server",
        "stylua",

        -- vimscript
        "vim-language-server",

        -- javascript / typescript
        "typescript-language-server",
        "eslint-lsp",
        "js-debug-adapter",

        -- web
        "html-lsp",
        "css-lsp",
        "tailwindcss-language-server",
        "emmet-language-server",
        "prettierd",

        -- json
        "json-lsp",

        -- yaml
        "yaml-language-server",
        "yamlfmt",

        -- toml
        "taplo",

        -- ansible
        "ansible-language-server",
        "ansible-lint",

        -- helm
        "helm-ls",

        -- terraform
        "terraform-ls",

        -- tree-sitter
        "tree-sitter-cli",
      },
    })
  end

end

return M
