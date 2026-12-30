-- My LSP Configuration
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          before_init = function(_, new_config)
            local schemas = vim.tbl_deep_extend(
              "force",
              new_config.settings.yaml.schemas or {},
              require("schemastore").yaml.schemas()
            )

            -- SchemaStore maps every `cluster.yaml`/`cluster.yml` to the RKE
            -- cluster schema, which rejects normal Kubernetes fields.
            local rke_schema =
              "https://raw.githubusercontent.com/dcermak/vscode-rke-cluster-config/main/schemas/cluster.yml.json"
            schemas[rke_schema] = nil

            -- Validate Kubernetes manifests, including CRDs from the CRD catalog.
            schemas["kubernetes"] = {
              "**/kubernetes/*.yaml",
              "**/kubernetes/*.yml",
              "**/k8s/*.yaml",
              "**/k8s/*.yml",
              "*.k8s.yaml",
              "*.k8s.yml",
            }

            new_config.settings.yaml.schemas = schemas
          end,
        },
        jdtls = {
          settings = {
            java = {
              saveActions = {
                organizeImports = true,
                saveTheDocument = true,
                actions = {
                  source = {
                    removeUnusedPrivateMembers = true,
                    sortMembers = true,
                    addOverrideAnnotation = true,
                    useBlocks = true,
                    convertIterableLoop = true,
                    qualifyThis = true,
                  },
                },
              },
              cleanup = {
                enableDirtyState = true,
              },
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      format_on_save = {
        lsp_fallback = true,
      },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = { "slint_lsp" },
    },
  },
}
