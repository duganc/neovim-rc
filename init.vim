" ------------
" Plugins
" ------------
call plug#begin()

Plug 'tpope/vim-sensible'
Plug 'blueyed/vim-diminactive' " Dim inactive splits
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}
Plug 'rust-lang/rust.vim'
Plug 'neovim/nvim-lspconfig'
Plug 'williamboman/mason.nvim'
Plug 'williamboman/mason-lspconfig.nvim'
Plug 'nvimtools/none-ls.nvim'
Plug 'navarasu/onedark.nvim' " Theme
Plug 'm-demare/hlargs.nvim'
Plug 'folke/snacks.nvim' " Quick picker
Plug 'smoka7/hop.nvim', {'tag': '*'} " Navigation
Plug 'jackMort/ChatGPT.nvim',
Plug 'MunifTanjim/nui.nvim'
Plug 'nvim-lua/plenary.nvim'
Plug 'folke/trouble.nvim'  " Optional
Plug 'nvim-telescope/telescope.nvim'
Plug 'nvim-lua/plenary.nvim'

" Completion / Snippits
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'
Plug 'hrsh7th/cmp-cmdline'
Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-vsnip'
Plug 'hrsh7th/vim-vsnip'

Plug 'olimorris/codecompanion.nvim'

call plug#end()

" Show line numbers
set number
set cursorline

" Recommended for avante
set laststatus=3

" Needed for rust.vim
syntax enable
filetype plugin indent on

" -----
"  Lua
" -----
lua << EOF
vim.loader.enable()
require('lspconfig')
require('hlargs').setup()
require('hop').setup( { keys = 'etovxqpdygfblzhckisuran' })
require('snacks').setup({
  picker = {},
  explorer = {}
})
--[[
require('avante').setup({
	source = true,
	opts = {
		provider = "openai",
		openai = {
		      endpoint = "https://api.openai.com/v1",
		      model = "gpt-4.1-nano",
		      timeout = 30000, -- Timeout in milliseconds, increase this for reasoning models
		      temperature = 0.2,
		      max_completion_tokens = 8192, -- Increase this to include reasoning tokens (for reasoning models)
		      --reasoning_effort = "medium", -- low|medium|high, only used for reasoning models
		},
	}
})
require('avante_lib').load()
]]--
require('chatgpt').setup({
  api_key_cmd = "powershell -File C:\\Users\\cmsdu\\api\\api_key.ps1",
  openai_params = {
    model = "gpt-4.1-nano",
    frequency_penalty = 0,
    presence_penalty = 0,
    max_tokens = 4095,
    temperature = 0.2,
    top_p = 0.1,
    n = 1,
  }
}
  )

-- Setup codecompanion
print("=== CodeCompanion Setup Starting ===")

require("codecompanion").setup({
  adapters = {
    http = {
      openai = function()
        print("=== Loading OpenAI Adapter ===")
        local adapter = require("codecompanion.adapters").extend("openai", {
          env = {
            api_key = "cmd:powershell -NoProfile -ExecutionPolicy Bypass -File C:\\Users\\cmsdu\\api\\api_key.ps1",
          },
          schema = {
            model = {
              default = "gpt-4o",
            },
          },
        })
        print("=== OpenAI Adapter Loaded ===")
        return adapter
      end,
    },
  },
  strategies = {
    chat = {
      adapter = "openai",  -- Use simple string reference
      roles = {
        llm = "ChatGPT",
        user = "You",
      },
      keymaps = {
        send = {
          modes = {
            i = { "<C-CR>", "<C-s>" },
          },
        },
      },
    },
    inline = {
      adapter = "openai",  -- Use simple string reference
    },
    agent = {
      adapter = "openai",
    },
  },
  display = {
    chat = {
      window = {
        layout = "vertical",
      },
    },
  },
  opts = {
    log_level = "DEBUG",  -- Enable debug logging
  },
})

print("=== CodeCompanion Setup Complete ===")
print("Chat adapter: openai")
print("Inline adapter: openai")

EOF

"  --------------
" Completion Lua
"  --------------
lua <<EOF
  -- Set up nvim-cmp.
  local cmp = require'cmp'

  cmp.setup({
    snippet = {
      -- REQUIRED - you must specify a snippet engine
      expand = function(args)
        vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
        -- require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
        -- require('snippy').expand_snippet(args.body) -- For `snippy` users.
        -- vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
        -- vim.snippet.expand(args.body) -- For native neovim snippets (Neovim v0.10+)

        -- For `mini.snippets` users:
        -- local insert = MiniSnippets.config.expand.insert or MiniSnippets.default_insert
        -- insert({ body = args.body }) -- Insert at cursor
        -- cmp.resubscribe({ "TextChangedI", "TextChangedP" })
        -- require("cmp.config").set_onetime({ sources = {} })
      end,
    },
    window = {
      -- completion = cmp.config.window.bordered(),
      -- documentation = cmp.config.window.bordered(),
    },
    mapping = cmp.mapping.preset.insert({
      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-Space>'] = cmp.mapping.complete(),
      ['<C-e>'] = cmp.mapping.abort(),
      ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
    }),
    sources = cmp.config.sources({
      { name = 'nvim_lsp' },
      { name = 'vsnip' }, -- For vsnip users.
      -- { name = 'luasnip' }, -- For luasnip users.
      -- { name = 'ultisnips' }, -- For ultisnips users.
      -- { name = 'snippy' }, -- For snippy users.
    }, {
      { name = 'buffer' },
    })
  })

  -- Use buffer source for `/` and `?` (if you enabled `native_menu`, this won't work anymore).
  cmp.setup.cmdline({ '/', '?' }, {
    mapping = cmp.mapping.preset.cmdline(),
    sources = {
      { name = 'buffer' }
    }
  })

  -- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
  cmp.setup.cmdline(':', {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources({
      { name = 'path' }
    }, {
      { name = 'cmdline' }
    }),
    matching = { disallow_symbol_nonprefix_matching = false }
  })

  -- Set up lspconfig.
  local capabilities = require('cmp_nvim_lsp').default_capabilities()

  require('lspconfig').rust_analyzer.setup({
    capabilities = capabilities
  })

-- Setup treesitter with YAML parser
require('nvim-treesitter.configs').setup({
  ensure_installed = { "yaml", "markdown", "markdown_inline" },
  highlight = {
    enable = true,
  },
})

-- null-ls for formatters/linters
local null_ls = require("null-ls")
null_ls.setup({
  sources = {
    null_ls.builtins.formatting.prettier,
    null_ls.builtins.diagnostics.eslint_d,
    null_ls.builtins.code_actions.eslint_d,
  },
})

-- Format on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.ts", "*.tsx", "*.js", "*.jsx" },
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

require("codecompanion").setup({
  opts = {
    log_level = "DEBUG", -- or "TRACE"
  }
})

EOF



" ----------------
"  Plugin Configs
" ----------------
let g:onedark_config = {
    \ 'style': 'deep',
\}
colorscheme onedark

" Autoformat rust
let g:rustfmt_autosave = 1

" Disable syntax highlighting on inactive windows
let g:diminactive_use_syntax = 1

" -----------
"  Terminal
"  ----------

function! ToggleTerminal()
    " Check if a terminal buffer is already open
    let i = 1
    let n = bufnr('$') " Get the last buffer number
    let terminal_buf = -1
    while i <= n
        if getbufvar(i, '&buftype') == 'terminal'
            let terminal_buf = i
            break
        endif
        let i += 1
    endwhile

    " If a terminal buffer was found, switch to it
    if terminal_buf != -1
        execute 'buffer' terminal_buf
    else
        " No terminal buffer found, so create a new one
        execute 'terminal'
    endif
endfunction


" ------------
" Key Mappings
" ------------

" Set the leader key
let mapleader = " "

" Convenience
nnoremap <silent> <Leader>E :?error[<CR>
xnoremap * y/\V<C-R>=escape(@", '/\')<CR><CR>
xnoremap # y?\V<C-R>=escape(@", '?\')<CR><CR>

" rust-analyzer
nnoremap <silent> K  :lua vim.lsp.buf.hover()<CR>
nnoremap <silent> <Leader>rn :lua vim.lsp.buf.rename()<CR>
nnoremap <silent> <Leader>ca :lua vim.lsp.buf.code_action()<CR>
nnoremap <silent> <Leader>f  :lua vim.lsp.buf.format({ async = true })<CR>
nnoremap <silent> <Leader>k :lua vim.diagnostic.open_float(nil, {focus=false})<CR>

" Tab through diagnostics
nnoremap <silent> [d :lua vim.diagnostic.goto_prev()<CR>
nnoremap <silent> ]d :lua vim.diagnostic.goto_next()<CR>

" Buffer navigation
nnoremap <Leader>b <C-^>
nnoremap <silent> <Leader>t :call ToggleTerminal()<CR>

" Terminal Mappings
" Use escape to leave insert mode
tnoremap <Esc> <C-\><C-n>

" Hop Keybindings
nnoremap <silent> <Leader>w :lua require('hop').hint_words()<CR>
nnoremap <silent> <Leader>l :lua require('hop').hint_lines()<CR>
nnoremap <silent> <Leader>c :lua require('hop').hint_char1()<CR>
vnoremap <silent> <Leader>w :lua require('hop').hint_words()<CR>

" Keybindings for Snacks
" Top Pickers & Explorer
nnoremap <silent> <leader><space> :lua Snacks.picker.smart()<CR>
nnoremap <silent> <leader>, :lua Snacks.picker.buffers()<CR>
nnoremap <silent> <leader>/ :lua Snacks.picker.grep()<CR>
nnoremap <silent> <leader>: :lua Snacks.picker.command_history()<CR>
nnoremap <silent> <leader>n :lua Snacks.picker.notifications()<CR>
nnoremap <silent> <leader>e :lua Snacks.explorer()<CR>

" Find commands
nnoremap <silent> <leader>fb :lua Snacks.picker.buffers()<CR>
nnoremap <silent> <leader>fc :lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })<CR>
nnoremap <silent> <leader>ff :lua Snacks.picker.files()<CR>
nnoremap <silent> <leader>fg :lua Snacks.picker.git_files()<CR>
nnoremap <silent> <leader>fp :lua Snacks.picker.projects()<CR>
nnoremap <silent> <leader>fr :lua Snacks.picker.recent()<CR>

" Search commands
nnoremap <silent> <leader>sd :lua Snacks.picker.diagnostics()<CR>
nnoremap <silent> <leader>sD :lua Snacks.picker.diagnostics_buffer()<CR>

" Git commands
nnoremap <silent> <leader>gb :lua Snacks.picker.git_branches()<CR>
nnoremap <silent> <leader>gl :lua Snacks.picker.git_log()<CR>
nnoremap <silent> <leader>gL :lua Snacks.picker.git_log_line()<CR>
nnoremap <silent> <leader>gs :lua Snacks.picker.git_status()<CR>
nnoremap <silent> <leader>gS :lua Snacks.picker.git_stash()<CR>
nnoremap <silent> <leader>gd :lua Snacks.picker.git_diff()<CR>
nnoremap <silent> <leader>gf :lua Snacks.picker.git_log_file()<CR>

" Grep and search commands
nnoremap <silent> <leader>sb :lua Snacks.picker.lines()<CR>
nnoremap <silent> <leader>sB :lua Snacks.picker.grep_buffers()<CR>
nnoremap <silent> <leader>sg :lua Snacks.picker.grep()<CR>
xnoremap <silent> <leader>sw :<C-U>lua Snacks.picker.grep_word()<CR>

" LSP commands
nnoremap <silent> gd :lua Snacks.picker.lsp_definitions()<CR>
nnoremap <silent> gD :lua Snacks.picker.lsp_declarations()<CR>
nnoremap <silent> gr :lua Snacks.picker.lsp_references()<CR>
nnoremap <silent> gI :lua Snacks.picker.lsp_implementations()<CR>
nnoremap <silent> gy :lua Snacks.picker.lsp_type_definitions()<CR>
nnoremap <silent> <leader>ss :lua Snacks.picker.lsp_symbols()<CR>
nnoremap <silent> <leader>sS :lua Snacks.picker.lsp_workspace_symbols()<CR>

" ChatGPT
nnoremap <silent> <Leader>a :ChatGPT<CR>

" codecompanion
nnoremap <C-a> <cmd>CodeCompanionActions<CR>
vnoremap <C-a> <cmd>CodeCompanionActions<CR>
nnoremap <Leader>a <cmd>CodeCompanionChat Toggle<CR>
vnoremap <Leader>a <cmd>CodeCompanionChat Toggle<CR>
vnoremap <LocalLeader>a <cmd>CodeCompanionChat Add<CR>

" Command abbreviation
cabbrev cc CodeCompanion
