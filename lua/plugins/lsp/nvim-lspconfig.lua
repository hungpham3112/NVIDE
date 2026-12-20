return {
    "https://github.com/neovim/nvim-lspconfig.git",
    lazy = false,
    dependencies = { "https://github.com/Saghen/blink.cmp.git" },
    config = function()
        local capabilities = require('blink.cmp').get_lsp_capabilities()

        local on_attach = function(client, bufnr)
            local opts = { noremap = true, silent = true, buffer = bufnr }

            -- Go-to features
            vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)      -- Go to definition
            vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)     -- Go to declaration
            vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)  -- Go to implementation
            vim.keymap.set('n', 'gt', vim.lsp.buf.type_definition, opts) -- Go to type definition
            -- vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)      -- Find references
            -- Find references (like VSCode "Find all references")
            vim.keymap.set("n", "gr", "<cmd>Telescope lsp_references<cr>", { noremap = true })
            vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts) -- Hover docs

            -- Rename + Code actions
            vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
            vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)

            -- Diagnostics
            vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, opts)
            vim.keymap.set('n', ']d', vim.diagnostic.goto_next, opts)
            vim.keymap.set('n', '<leader>o', vim.diagnostic.open_float, opts)
            vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts)

            -- Auto-format on save
            if client:supports_method("textDocument/formatting") then
                vim.api.nvim_create_autocmd("BufWritePre", {
                    buffer = bufnr,
                    callback = function()
                        vim.lsp.buf.format({ bufnr = bufnr, timeout_ms = 1000 })
                    end
                })
            end

            if client:supports_method("textDocument/inlayHint") then
                vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
            end
        end


        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                local bufnr = args.buf
                on_attach(client, bufnr)

                -- merge capabilities (nếu server chưa có)
                client.server_capabilities = vim.tbl_deep_extend(
                    "force",
                    client.server_capabilities,
                    capabilities
                )
            end,
        })

        -- ============ --
        -- lua_ls setup  --
        -- ============ --

        vim.lsp.config('lua_ls', {
            capabilities = capabilities,
            settings = {
                Lua = {
                    diagnostics = {
                        globals = { 'vim' }
                    }
                }
            }
        })
        vim.lsp.enable('lua_ls')

        -- ============ --
        -- clangd setup  --
        -- ============ --

        -- Add C++ filetype associations
        vim.filetype.add({
            extension = {
                tpp = "cpp",
                inl = "cpp",
                ipp = "cpp",
            }
        })

        local function get_binary_path(binary)
            local handle = io.popen("which " .. binary .. " 2>/dev/null")
            if not handle then return "" end
            local result = handle:read("*a")
            handle:close()
            return result:gsub("%s+", "")
        end

        local compiler_names = {
            "c++", "g++", "clang++", "clang", "gcc",
            "aarch64-linux-gnu-g++", "aarch64-linux-gnu-gcc"
        }
        local valid_drivers = {
            "/usr/bin/c++", "/usr/bin/g++", "/usr/bin/clang*", "/usr/bin/gcc*",
            "/usr/bin/aarch64-linux-gnu-*"
        }

        for _, name in ipairs(compiler_names) do
            local path = get_binary_path(name)
            if path ~= "" and not path:match("^/usr/bin") then
                table.insert(valid_drivers, path)
            end
        end

        vim.lsp.config("clangd", {
            capabilities = capabilities,

            cmd = function(dispatchers, config)
                local cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--query-driver=" .. table.concat(valid_drivers, ","),
                }

                -- Detect the Arduino project
                local root = vim.fs.root(vim.fn.getcwd(), "sketch.yaml")

                if root then
                    for _, dir in ipairs({ root, root .. "/build" }) do
                        if vim.fn.filereadable(dir .. "/compile_commands.json") == 1 then
                            table.insert(cmd, "--compile-commands-dir=" .. dir)
                            break
                        end
                    end
                end

                return vim.lsp.rpc.start(cmd, dispatchers)
            end,
        })

        vim.lsp.enable('clangd')

        -- ========== --
        -- Java setup --
        -- ========== --

        vim.lsp.config('jdtls', {
            capabilities = capabilities,
        })

        vim.lsp.enable('jdtls')

        -- ============= --
        -- Arduino setup --
        -- ============= --
        vim.lsp.config("arduino_language_server", {
            -- Restrict LSP capabilities to avoid protocol incompatibilities with Arduino Language Server v0.7.7.
            -- Remember to remove it in the future.
            capabilities = {
                textDocument = {
                    completion = {
                        completionItem = {
                            insertReplaceSupport = false,
                        },
                    },
                    semanticTokens = vim.NIL,
                },
                workspace = {
                    semanticTokens = vim.NIL,
                },
            },
        })

        vim.lsp.enable("arduino_language_server")
    end
}
