local mod = get_mod("MinigameHelper")

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "general_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "toggle_auto_key",
						type = "keybind",
						tooltip = "toggle_auto_key_tooltip",
						default_value = {},
						keybind_trigger = "pressed",
						keybind_type = "function_call",
						function_name = "toggle_auto",
					},
					{
						setting_id = "auto_delay",
						type = "numeric",
						tooltip = "auto_delay_tooltip",
						default_value = 350,
						range = { 250, 1500 },
						decimals_number = 0,
					},
					{
						setting_id = "highlight_color",
						type = "dropdown",
						tooltip = "highlight_color_tooltip",
						default_value = "orange",
						options = {
							{ text = "color_orange", value = "orange" },
							{ text = "color_white", value = "white" },
							{ text = "color_cyan", value = "cyan" },
							{ text = "color_magenta", value = "magenta" },
							{ text = "color_yellow", value = "yellow" },
						},
					},
					{
						setting_id = "highlight_opacity",
						type = "numeric",
						tooltip = "highlight_opacity_tooltip",
						default_value = 180,
						range = { 40, 255 },
						decimals_number = 0,
					},
				},
			},
			{
				setting_id = "scan_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "scan_enabled",
						type = "checkbox",
						tooltip = "scan_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "scan_highlight",
						type = "checkbox",
						tooltip = "scan_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "scan_through_walls",
						type = "checkbox",
						tooltip = "scan_through_walls_tooltip",
						default_value = true,
					},
					{
						setting_id = "scan_when",
						type = "dropdown",
						tooltip = "scan_when_tooltip",
						default_value = "objective",
						options = {
							{ text = "scan_when_objective", value = "objective" },
							{ text = "scan_when_equipped", value = "equipped" },
						},
					},
					{
						setting_id = "scan_auto",
						type = "checkbox",
						tooltip = "scan_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "symbols_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "symbols_enabled",
						type = "checkbox",
						tooltip = "symbols_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "symbols_highlight",
						type = "checkbox",
						tooltip = "symbols_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "symbols_rows",
						type = "numeric",
						tooltip = "symbols_rows_tooltip",
						default_value = 3,
						range = { 1, 3 },
						decimals_number = 0,
					},
					{
						setting_id = "symbols_auto",
						type = "checkbox",
						tooltip = "symbols_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "search_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "search_enabled",
						type = "checkbox",
						tooltip = "search_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "search_highlight",
						type = "checkbox",
						tooltip = "search_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "search_auto",
						type = "checkbox",
						tooltip = "search_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "drill_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "drill_enabled",
						type = "checkbox",
						tooltip = "drill_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "drill_highlight",
						type = "checkbox",
						tooltip = "drill_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "drill_auto",
						type = "checkbox",
						tooltip = "drill_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "frequency_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "frequency_enabled",
						type = "checkbox",
						tooltip = "frequency_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "frequency_highlight",
						type = "checkbox",
						tooltip = "frequency_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "frequency_auto",
						type = "checkbox",
						tooltip = "frequency_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "balance_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "balance_enabled",
						type = "checkbox",
						tooltip = "balance_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "balance_highlight",
						type = "checkbox",
						tooltip = "balance_highlight_tooltip",
						default_value = true,
					},
					{
						setting_id = "balance_auto",
						type = "checkbox",
						tooltip = "balance_auto_tooltip",
						default_value = false,
					},
				},
			},
			{
				setting_id = "scanview_group",
				type = "group",
				sub_widgets = {
					{
						setting_id = "scanview_enabled",
						type = "checkbox",
						tooltip = "scanview_enabled_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_crosshair",
						type = "checkbox",
						tooltip = "scanview_crosshair_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_stamina",
						type = "checkbox",
						tooltip = "scanview_stamina_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_abilities",
						type = "checkbox",
						tooltip = "scanview_abilities_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_buffs",
						type = "checkbox",
						tooltip = "scanview_buffs_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_subtitles",
						type = "checkbox",
						tooltip = "scanview_subtitles_tooltip",
						default_value = true,
					},
					{
						setting_id = "scanview_subtitle_opacity",
						type = "numeric",
						tooltip = "scanview_subtitle_opacity_tooltip",
						default_value = 20,
						range = { 0, 100 },
						decimals_number = 0,
					},
				},
			},
		},
	},
}
