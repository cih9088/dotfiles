local utils = require("utils")

local function get_schemas()
  local schemastore = utils.safe_require({ "schemastore", ignore = true })
  local schemas = {
    ["https://schemastore.org/kustomization.json"] = "kustomization.{yml,yaml}",
    ["https://raw.githubusercontent.com/compose-spec/compose-go/master/schema/compose-spec.json"] = "docker-compose*.{yml,yaml}",
    ["https://schemastore.org/github-workflow"] = ".github/workflows/*",
    ["https://schemastore.org/github-action"] = ".github/action.{yml,yaml}",
  }

  if schemastore then
    schemas = schemastore.yaml.schemas()
  end
  return schemas
end

return {
  settings = {
    yaml = {
      schemaStore = {
        enable = false,
        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
        url = "",
      },
      schemas = get_schemas(),
    },
  },
  on_attach = function(client, bufnr)
    local bufname = vim.api.nvim_buf_get_name(bufnr)
    local filepath = vim.fn.fnamemodify(bufname, ":p")
    local ctr = 0

    for line in utils.iter_lines_from(filepath) do
      -- look for first 10 lines only
      if not line or ctr > 10 then
        break
      end

      if line:sub(1, #"apiVersion") == "apiVersion" then
        local key = "kubernetes"

        local kubernetes = utils.safe_require("kubernetes")
        if kubernetes then
          key = kubernetes.yamlls_schema()
        end

        local existing = client.config.settings.yaml.schemas[key]
        if existing then
          existing = existing:sub(2):sub(1, -2)
          client.config.settings.yaml.schemas[key] = "{" .. existing .. "," .. filepath .. "}"
        else
          client.config.settings.yaml.schemas[key] = "{" .. filepath .. "}"
          vim.cmd([[
                augroup kubernetesYamlls
                  autocmd!
                  autocmd FileType yaml LspRestart yamlls
                augroup END
              ]])
        end
        break
      end

      ctr = ctr + 1
    end
  end,
}
