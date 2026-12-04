local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.notify_once("lazy not installed, installing...", vim.log.levels.WARN)
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--single-branch",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end
vim.opt.runtimepath:prepend(lazypath)

local ok, lazy = pcall(require, "lazy")
if not ok then
	vim.notify("lazy not installed...", vim.log.levels.WARN)
	return
end
local Utils = require("shawn.utils")

local pluginSpec = {
	{ "folke/lazy.nvim" },
	{
		"pwntester/octo.nvim",
		cmd = "Octo",
		opts = {
			-- or "fzf-lua" or "snacks" or "default"
			picker = "snacks",
			-- bare Octo command opens picker of commands
			enable_builtin = true,
		},
		keys = {
			{
				"<leader>op",
				"<CMD>Octo pr list<CR>",
				desc = "List GitHub PullRequests",
			},
			{
				"<leader>os",
				function()
					require("octo.utils").create_base_search_command({ include_current_repo = true })
				end,
				desc = "Search GitHub",
			},
		},
		dependencies = {
			"nvim-lua/plenary.nvim",
			-- "nvim-telescope/telescope.nvim",
			-- OR "ibhagwan/fzf-lua",
			"folke/snacks.nvim",
			"nvim-tree/nvim-web-devicons", -- optional if file_panel.icons is a function
		},
	},
	{
		"wojciech-kulik/xcodebuild.nvim",
		ft = "swift",
		dependencies = {
			-- "nvim-telescope/telescope.nvim",
			"folke/snacks.nvim",
			"MunifTanjim/nui.nvim",
		},
		config = function()
			require("xcodebuild").setup({})
		end,
	},
	{
		"folke/lazydev.nvim",
		ft = "lua",
	},

	{
		"tpope/vim-fugitive",
		config = function()
			vim.api.nvim_create_user_command("Gpull", function()
				vim.cmd("Git pull --rebase")
			end, {
				desc = "Git pull with rebase",
			})
		end,
	},
	{
		"mfussenegger/nvim-ansible",
	},
	{
		"dstein64/vim-startuptime",
		cmd = "StartupTime",
	},
	{ "nvim-lua/plenary.nvim" },
	{ "nvim-lua/popup.nvim" },
	{
		"obsidian-nvim/obsidian.nvim",
		ft = "markdown",
		enabled = Utils.get_system_config().system_name ~= Utils.system_names.work_laptop,
		version = "*",
		config = function()
			require("shawn.obsidian")
		end,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		-- dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" }, -- if you use the mini.nvim suite
		-- dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" }, -- if you use standalone mini plugins
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" }, -- if you prefer nvim-web-devicons
		event = "VeryLazy",
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			presets = "obsidian",
			-- Render in all modes. This prevents all animation from flickering when entering / exiting insert mode
			render_modes = true,
		},
	},
	{
		"MagicDuck/grug-far.nvim",
		cmd = { "GrugFar", "GrugFarWithin" },
		config = function()
			require("grug-far").setup({
				folding = {
					-- whether to enable folding
					enabled = false,

					-- sets foldlevel, folds with higher level will be closed.
					-- result matche lines for each file have fold level 1
					-- set it to 0 if you would like to have the results initially collapsed
					-- See :h foldlevel
					foldlevel = 1,

					-- visual indicator of folds, see :h foldcolumn
					-- set to '0' to disable
					foldcolumn = "1",

					-- whether to include file path in the fold, by default, only lines under the file path are included
					include_file_path = false,
				},
			})
		end,
	},
	{ "xuhdev/vim-latex-live-preview", ft = { "tex", "plaintex" } },
	{
		"kevinhwang91/nvim-ufo",
		dependencies = "kevinhwang91/promise-async",
		event = "VeryLazy",
		config = function()
			require("shawn.ufo")
		end,
	},
	{
		"lewis6991/gitsigns.nvim",
		event = "VeryLazy",
	},
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = "VeryLazy",
		opts = {
			signs = false, -- show icons in the signs column
			sign_priority = 8, -- sign priority
			-- keywords recognized as todo comments
			keywords = {
				FIX = {
					icon = " ", -- icon used for the sign, and in search results
					color = "error", -- can be a hex color, or a named color (see below)
					alt = { "FIXME", "BUG", "FIXIT", "ISSUE" }, -- a set of other keywords that all map to this FIX keywords
					-- signs = false, -- configure signs for some keywords individually
				},
				TODO = { icon = " ", color = "info" },
				HACK = { icon = " ", color = "warning" },
				WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
				PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
				NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
				TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
			},
			gui_style = {
				fg = "NONE", -- The gui style to use for the fg highlight group.
				bg = "BOLD", -- The gui style to use for the bg highlight group.
			},
			merge_keywords = true, -- when true, custom keywords will be merged with the defaults
			-- highlighting of the line containing the todo comment
			-- * before: highlights before the keyword (typically comment characters)
			-- * keyword: highlights of the keyword
			-- * after: highlights after the keyword (todo text)
			highlight = {
				multiline = true, -- enable multine todo comments
				multiline_pattern = "^.", -- lua pattern to match the next multiline from the start of the matched keyword
				multiline_context = 10, -- extra lines that will be re-evaluated when changing a line
				before = "", -- "fg" or "bg" or empty
				keyword = "wide", -- "fg", "bg", "wide", "wide_bg", "wide_fg" or empty. (wide and wide_bg is the same as bg, but will also highlight surrounding characters, wide_fg acts accordingly but with fg)
				after = "fg", -- "fg" or "bg" or empty
				pattern = [[.*<(KEYWORDS)\s*:]], -- pattern or table of patterns, used for highlighting (vim regex)
				comments_only = true, -- uses treesitter to match keywords in comments only
				max_line_len = 400, -- ignore lines longer than this
				exclude = {}, -- list of file types to exclude highlighting
			},
			-- list of named colors where we try to extract the guifg from the
			-- list of highlight groups or use the hex color if hl not found as a fallback
			colors = {
				error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
				warning = { "DiagnosticWarn", "WarningMsg", "#FBBF24" },
				info = { "DiagnosticInfo", "#2563EB" },
				hint = { "DiagnosticHint", "#10B981" },
				default = { "Identifier", "#7C3AED" },
				test = { "Identifier", "#FF00FF" },
			},
			search = {
				command = "rg",
				args = {
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
				},
				-- regex that will be used to match keywords.
				-- don't replace the (KEYWORDS) placeholder
				pattern = [[\b(KEYWORDS):]], -- ripgrep regex
				-- pattern = [[\b(KEYWORDS)\b]], -- match without the extra colon. You'll likely get false positives
			},
		},
	},

	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		branch = "main",
		lazy = false,
		config = function()
			require("shawn.tree-sitter")
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		event = "VeryLazy",
		config = function()
			require("shawn.ts-context")
		end,
	},
	-- {
	--    "anuvyklack/hydra.nvim",
	--    config = function()
	--       require("shawn.hydra")
	--    end,
	-- },
	{
		"norcalli/nvim-colorizer.lua",
		config = function()
			require("shawn.colorizer")
		end,
	},
	{
		"sindrets/diffview.nvim",
	},
	-- {
	--    "akinsho/git-conflict.nvim",
	--    version = "v2.1.0",
	--    config = function()
	--       require("shawn.git-conflict")
	--    end,
	-- },
	{
		"folke/tokyonight.nvim",
		branch = "main",
		config = function()
			require("shawn.tokyo-knight")
		end,
	},
	{
		"echasnovski/mini.indentscope",
		config = function()
			require("shawn.indentscope")
		end,
	},
	{
		"Bekaboo/dropbar.nvim",
		dependencies = { "neovim/nvim-lspconfig" },
		config = function()
			require("shawn.dropbar")
		end,
	},
	{
		"meain/vim-jsontogo",
		ft = "go",
	},

	{
		"j-morano/buffer_manager.nvim",
		config = function()
			require("shawn.buffer_manager")
		end,
	},
	{
		{
			"mfussenegger/nvim-dap",
			config = function()
				require("shawn.dap")
			end,
			event = "VeryLazy",
		},
		{
			"rcarriga/nvim-dap-ui",
			dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
			event = "VeryLazy",
		},
		"leoluz/nvim-dap-go",
		"theHamsta/nvim-dap-virtual-text",
	},

	{
		"aserowy/tmux.nvim",
		config = function()
			require("shawn.tmux")
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
			{
				"crispgm/nvim-tabline",
				dependencies = { "nvim-tree/nvim-web-devicons" }, -- optional
				config = function()
					require("tabline").setup({
						show_index = true, -- show tab index
						show_modify = true, -- show buffer modification indicator
						show_icon = false, -- show file extension icon
						fnamemodify = ":t", -- file name modifier
						modify_indicator = "[+]", -- modify indicator
						no_name = "No name", -- no name buffer name
						brackets = { "[", "]" }, -- file name brackets surrounding
						inactive_tab_max_length = 0, -- max length of inactive tab titles, 0 to ignore
					})
				end,
			},
			-- {
			--    "kdheepak/tabline.nvim",
			--    config = function()
			--       require("tabline").setup({
			--          options = {
			--             show_tabs_always = false, -- this shows tabs only when there are more than one tab or if the first tab is named
			--             show_devicons = true, -- this shows devicons in buffer section
			--             show_bufnr = false, -- this appends [bufnr] to buffer section,
			--             show_filename_only = true, -- shows base filename only instead of relative path in filename
			--             modified_italic = false, -- set to true by default; this determines whether the filename turns italic if modified
			--             show_tabs_only = true, -- this shows only tabs instead of tabs + buffers
			--          },
			--       })
			--    end,
			-- },
		},
		config = function()
			require("shawn.lualine")
		end,
	},

	-- {
	--    "itchyny/lightline.vim",
	--    config = function()
	--       require("shawn.lightline")
	--    end,
	-- },
	{
		"vim-test/vim-test",
		event = "VeryLazy",
	},
	{
		"ahmedkhalf/project.nvim",
		config = function()
			require("shawn.project")
		end,
	},

	{
		"danymat/neogen",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		lazy = true,
		cmd = "Neogen",
		config = function()
			require("shawn.neogen")
		end,
	},

	{
		"andweeb/presence.nvim",
		event = "VeryLazy",
		config = function()
			require("shawn.presence")
		end,
	},
	{
		"stevearc/oil.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("shawn.oil")
		end,
	},
	{
		"saghen/blink.pairs",
		dependencies = "saghen/blink.lib",
		event = "VeryLazy",
		version = "*",
		build = function()
			require("blink.pairs").download():pwait(60000)
		end,
		--- @module 'blink.pairs'
		--- @type blink.pairs.Config
		opts = {
			mappings = {
				-- you can call require("blink.pairs.mappings").enable()
				-- and require("blink.pairs.mappings").disable()
				-- to enable/disable mappings at runtime
				enabled = true,
				cmdline = false,
			},
			highlights = {
				enabled = true,
				-- requires require('vim._core.ui2').enable({}), otherwise has no effect
				cmdline = true,
				-- set to { 'BlinkPairs' } to disable rainbow highlighting
				groups = { "BlinkPairsOrange", "BlinkPairsPurple", "BlinkPairsBlue" },
				unmatched_group = "BlinkPairsUnmatched",

				-- highlights matching pairs under the cursor
				matchparen = {
					-- optionally only for the given token types, e.g. 'delimiter'
					enabled = true,
					-- known issue where typing won't update matchparen highlight, disabled by default
					cmdline = false,
					-- also include pairs not on top of the cursor, but surrounding the cursor
					-- optionally only for the given token types, which must be a subset of `enabled`,
					-- if defined
					include_surrounding = true,
					group = "BlinkPairsMatchParen",
					priority = 250,
				},
			},
		},
	},
	-- { "windwp/nvim-autopairs" },
	-- {
	--    "SirVer/ultisnips",
	--    event = "InsertEnter",
	--    config = function()
	--       require("shawn.ultisnips")
	--    end,
	-- },
	{
		"L3MON4D3/LuaSnip",
		event = "VeryLazy",
		-- follow latest release.
		version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
		-- install jsregexp (optional!).
		build = "make install_jsregexp",
		config = function()
			require("shawn.luasnip")
		end,
		dependencies = {
			"honza/vim-snippets",
			-- "rafamadriz/friendly-snippets",
		},
	},
	{
		"j-hui/fidget.nvim",
		config = function()
			require("shawn.fidget")
		end,
	},
	{ "lukas-reineke/indent-blankline.nvim" },
	{
		"ThePrimeagen/harpoon",
		-- branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("shawn.harpoon")
		end,
	},
	{
		"ThePrimeagen/refactoring.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		event = "VeryLazy",
		config = function()
			require("shawn.refactor")
		end,
	},
	-- native LSP
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate", -- :MasonUpdate updates registry contents
		version = "v2.*",
		-- version = "^1.0.0",
		event = "VeryLazy",
		config = function()
			require("shawn.mason")
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
		version = "^2.0.0",
		config = function()
			require("mason-lspconfig").setup({
				automatic_enable = false,
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			require("shawn.lsp")
		end,
	},
	{ "mfussenegger/nvim-jdtls" },
	{
		"mrcjkb/rustaceanvim",
		version = "^4", -- Recommended
		ft = { "rust" },
	},
	{
		"saghen/blink.cmp",
		event = "UIEnter",
		version = "v1.*",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"mgalliou/blink-cmp-tmux",
			-- "andersevenrud/cmp-tmux",
			-- "giuxtaposition/blink-cmp-copilot",
			-- "zbirenbaum/copilot-cmp",
			-- "saadparwaiz1/cmp_luasnip",
			-- lock compat to tagged versions, if you've also locked blink.cmp to tagged versions
			{
				"saghen/blink.compat",
				version = "*",
				opts = { impersonate_nvim_cmp = true },
			},
		},

		config = function()
			require("shawn.blink_cmp")
		end,
	},
	{
		"stevearc/conform.nvim",
		config = function()
			require("shawn.conform")
		end,
	},
	{
		"chrisbra/csv.vim",
		-- ft = { "csv" },
	},
	{
		"nvimtools/none-ls.nvim",
		event = "LspAttach",
		config = function()
			require("shawn.null-ls")
		end,
	},
	{
		"brianhuster/live-preview.nvim",
		ft = { "markdown" },
		config = function()
			require("livepreview.config").set({
				port = 5500,
				browser = "default",
				dynamic_root = false,
				sync_scroll = true,
				picker = "vim.ui.select",
				address = "127.0.0.1",
			})
		end,
	},
	{
		"shawnyu5/executor.nvim",
		config = function()
			require("shawn.executor_settings")
		end,
	},
	{
		"mzlogin/vim-markdown-toc",
		ft = "markdown",
	}, -- auto generate table of contents,
	{
		"jakewvincent/mkdnflow.nvim",
		ft = "markdown",
		config = function()
			require("shawn.mkdnflow")
		end,
	},
	{
		-- work with bullet lists in md nicely
		"dkarter/bullets.vim",
		ft = { "markdown", "text" },
	},
	{
		"tweekmonster/wstrip.vim",
		event = "InsertEnter",
	}, -- rmove trailing white spaces,
	{ "ferrine/md-img-paste.vim" }, -- auto paste images into markdown,
	{ "shawnyu5/mdnav" }, -- opening links in markdown,
	-- {
	-- 	"numToStr/Comment.nvim",
	-- 	event = "VeryLazy",
	-- 	config = function()
	-- 		require("shawn.comment")
	-- 	end,
	-- 	enabled = true,
	-- },

	-- {
	--    "preservim/nerdcommenter",
	--    event = "VeryLazy",
	--    config = function()
	--       require("shawn.nerdcommenter")
	--    end,
	-- },
	-- {
	-- 	"nvim-telescope/telescope.nvim",
	-- 	dependencies = {
	-- 		{
	-- 			"nvim-telescope/telescope-fzf-native.nvim",
	-- 			build = function()
	-- 				local have_make = vim.fn.executable("make") == 1
	-- 				if have_make then
	-- 					print("Using make")
	-- 					return "make"
	-- 				else
	-- 					return "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release && cmake --install build --prefix build"
	-- 				end
	-- 			end,
	-- 			-- build = "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release",
	-- 		},
	-- 		-- "nvim-telescope/telescope-frecency.nvim",
	-- 		{
	-- 			"crispgm/telescope-heading.nvim",
	-- 			ft = { "markdown" },
	-- 		},
	-- 		{
	-- 			"shawnyu5/telescope-oil.nvim",
	-- 		},
	-- 	},
	-- 	config = function()
	-- 		require("shawn.telescope")
	-- 	end,
	-- },
	-- {
	-- 	"ibhagwan/fzf-lua",
	-- 	-- optional for icon support
	-- 	dependencies = { "nvim-tree/nvim-web-devicons" },
	-- 	-- or if using mini.icons/mini.nvim
	-- 	-- dependencies = { "nvim-mini/mini.icons" },
	-- 	config = function()
	-- 		require("shawn.fzf-lua")
	-- 	end,
	-- },
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		config = function()
			require("shawn.snacks")
		end,
	},
	{
		"Shatur/neovim-session-manager",
		config = function()
			require("shawn.session_manager")
		end,
	},
	{
		"karb94/neoscroll.nvim",
		config = function()
			require("shawn.neoscroll")
		end,
		-- enabled = Utils.get_system_config().system_name ~= Utils.system_names.work_laptop,
	},
	{
		"folke/sidekick.nvim",
		enabled = Utils.get_system_config().system_name == Utils.system_names.work_laptop,
		event = "VeryLazy",
		config = function()
			require("shawn.sidekick")
		end,
	},
	{
		"olimorris/codecompanion.nvim",
		event = "VeryLazy",
		-- Prefer copilotChat.lua on work laptop
		enabled = Utils.get_system_config().system_name ~= Utils.system_names.work_laptop,
		version = "^19.0.0",
		config = function()
			require("shawn.codecompanion")
		end,
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
			"franco-ruggeri/codecompanion-spinner.nvim",
		},
	},
	{
		"zbirenbaum/copilot.lua",
		config = function()
			require("shawn.copilot")
		end,
		event = "InsertEnter",
		enabled = Utils.get_system_config().system_name == Utils.system_names.work_laptop,
		dependencies = {
			{

				"CopilotC-Nvim/CopilotChat.nvim",
				dependencies = {
					-- "github/copilot.vim",
					{ "nvim-lua/plenary.nvim", branch = "master" }, -- for curl, log and async functions
				},
				build = "make tiktoken", -- Only on MacOS or Linux
				enabled = Utils.get_system_config().system_name == Utils.system_names.work_laptop,
				opts = {
					-- See Configuration section for options
				},
				event = "VeryLazy",
				config = function()
					require("shawn.copilot_chat")
				end,
			},
		},
	},
	-- {
	--    "nvim-telescope/telescope-file-browser.nvim",
	--    dependencies = { "nvim-telescope/telescope.nvim" },
	-- },
	{ "szw/vim-maximizer" }, -- vim maximizer,
	-- { "adelarsq/vim-matchit" }, -- matchit,
	{ "tpope/vim-surround" }, -- vim surround,
	{ "sedm0784/vim-you-autocorrect" },
	{
		"mboughaba/i3config.vim",
		config = function()
			local group = vim.api.nvim_create_augroup("i3config_ft_detection", {})
			vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
				group = group,
				pattern = "~/personal/.config/i3/config",
				callback = function()
					vim.bo.filetype = "i3config"
				end,
			})
		end,
	}, -- i3config highlighting
	{
		"alvan/vim-closetag",
		ft = { "html" },
	}, -- auto close html tags,
}

lazy.setup(pluginSpec, {
	dev = {
		path = "~",
	},
})
