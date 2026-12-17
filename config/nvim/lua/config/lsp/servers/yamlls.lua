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

local kubernetes = utils.safe_require("kubernetes")
if kubernetes then
  -- only generate the schema if the files don't already exists.
  -- run `:KubernetesGenerateSchema` manually to generate the schema if needed.
  kubernetes.setup({ schema_generate_always = false })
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
    if bufname == "" then return end

    local filepath = vim.fn.fnamemodify(bufname, ":p")
    -- look for first 10 lines only
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 10, false)

    for _, line in ipairs(lines) do
      if line:sub(1, #"apiVersion") == "apiVersion" then
        local key = "kubernetes"

        if kubernetes then
          key = kubernetes.yamlls_schema()
        end

        local existing = client.config.settings.yaml.schemas[key]
        local updated = false
        if existing then
          if not vim.tbl_contains(existing, filepath) then
            table.insert(existing, filepath)
            updated = true
          end
        else
          client.config.settings.yaml.schemas[key] = { filepath }
          updated = true
        end

        if updated then
          client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
        end
        break
      end
    end
  end,
}
