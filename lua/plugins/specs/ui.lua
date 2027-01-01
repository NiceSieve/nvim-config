return {
	{ -- colorscheme
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		opts = {
			auto_integrations = false,
			integrations = {
				blink_cmp = { enabled = true },
				diffview = true,
				flash = true,
				lualine = {
					all = function(colors)
						return {
							normal = {
								a = { bg = colors.mauve },
								b = { fg = colors.mauve },
							}
						}
					end,
				},
				mini = { enabled = true },
				neogit = true,
				ufo = true,
				snacks = { enabled = true },
				which_key = true,
			},
			custom_highlights = function(colors)
				return {
					Pmenu = { bg = colors.base },
					PmenuBorder = { bg = colors.base },
					BlinkCmpMenuBorder = { fg = colors.mauve, bg = colors.base },
					FloatBorder = { fg = colors.mauve, bg = colors.base },
					NormalFloat = { bg = colors.base },
					MsgArea = { bg = colors.base },
					UfoFoldedEllipsis = { fg = colors.mauve, bg = 'NONE' },
				}
			end
		}
	},
	{
		"folke/snacks.nvim",
		priority = 500,
		lazy = false,
		opts = {
			bufdelete = { enabled = true },
			explorer = { enabled = true },
			input = { enabled = true },
			picker = { enabled = true },
		},
		dependencies = {
			"nvim-mini/mini.icons",
			config = function()
				require('mini.icons').setup()
				MiniIcons.mock_nvim_web_devicons()
			end,
		},
		keys = {
			{ "<leader>ff", function() Snacks.picker.files() end, desc = "Files" },
			{ "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
			{ "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
			{ "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
			{ "<leader>fe", function() Snacks.explorer() end, desc = "File Explorer" },
			{ "<leader>fh", function() Snacks.picker.help() end, desc = "Help Pages" },
		}
	},
	{
		'nvim-lualine/lualine.nvim',
		event = "VeryLazy",
		opts={
			sections={
				lualine_b={'diagnostics'},
				lualine_c={
					{
						'filename',
						path=2
					}
				},
				lualine_x={},
				lualine_y={
					'filetype'
				}
			},
			tabline={
				lualine_a = {'buffers'},
				lualine_b = {},
				lualine_c = {},
				lualine_x = {},
				lualine_y = {},
				lualine_z = {'tabs'}
			},
			extensions={'quickfix'}
		} 
	},
	{
		"rachartier/tiny-cmdline.nvim",
		event = "VeryLazy",
		init = function()
			vim.o.cmdheight = 0
		end,
		config = function()
			require("vim._core.ui2").enable({})
			require("tiny-cmdline").setup({
				highlighter = true,
				on_reposition = require("tiny-cmdline").adapters.blink,
				native_types = {},
				position = { y = "10%" },
			})

			vim.api.nvim_create_autocmd("User", {
				pattern = "BlinkCmpMenuPositionUpdate",
				callback = function()
					if vim.fn.mode() ~= "c" then
						return
					end

					local ok_ui2, ui2 = pcall(require, "vim._core.ui2")
					local cmd_win = ok_ui2 and ui2.wins and ui2.wins.cmd
					if not cmd_win or not vim.api.nvim_win_is_valid(cmd_win) then
						return
					end
					local cmd_cfg = vim.api.nvim_win_get_config(cmd_win)

					local ok_menu, menu = pcall(require, "blink.cmp.completion.windows.menu")
					if ok_menu and menu.win and menu.win:is_open() then
						pcall(function() menu.win:set_width(cmd_cfg.width) end)
						pcall(function() menu.win:set_win_config({relative="editor", row=vim.g.ui_cmdline_pos[1], col=cmd_cfg.col}) end)
					end
				end,
			})
		end,
	},
	{
		'stevearc/oil.nvim',
		opts = {
			watch_for_changes = true,
			view_options = {
				show_hidden = true,
			},
		},
		dependencies = { "nvim-mini/mini.icons" }, -- use if you prefer nvim-web-devicons
		lazy = false,
	},
	{
		'kevinhwang91/nvim-ufo',
		dependencies = {'kevinhwang91/promise-async'},
		init = function()
			vim.o.foldcolumn = '1' -- '0' is not bad
			vim.o.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
			vim.o.foldlevelstart = 99
			vim.o.foldenable = true
			vim.o.fillchars = 'eob: ,fold: ,foldopen:,foldsep: ,foldinner: ,foldclose:'
		end,
		config = true,
		event = 'VeryLazy',
		keys = {
			{'zR', function() require("ufo").openAllFolds() end},
			{'zM', function() require("ufo").closeAllFolds() end},
		},
	},
}
