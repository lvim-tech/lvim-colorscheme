-- lvim-colorscheme.extra.rmpc: generate an rmpc theme from the palette.
--
--     mkdir -p ~/.config/rmpc/themes
--     ln -sf .../extras/rmpc/LvimNord_dark.ron ~/.config/rmpc/themes/lvim.ron
--     # then in config.ron: theme: Some("lvim"),
--
-- An rmpc theme is the whole interface — layout, panes, song formats — not
-- just colours. Only the colours are generated: rmpc's UiConfigFile is
-- `#[serde(default)]`, so every field left out keeps the built-in value, the
-- default layout included. Shipping a layout here would overwrite one the user
-- built for themselves the moment a theme is switched.
--
-- The default layout's own components still name ANSI colours ("yellow",
-- "blue"), and those come from the terminal's palette, which this project
-- themes from the same source.
--
-- rmpc watches its config directory and re-reads the theme when the file is
-- written in place, so a switch reaches a running rmpc.
--
---@module "lvim-colorscheme.extra.media.rmpc"

local util = require("lvim-colorscheme.util")

local M = {}

--- @param colors ColorScheme
function M.generate(colors)
    -- background_color stays None: rmpc then draws on the terminal's own background, which is the
    -- surface every colour below is measured against.
    local bg = colors.terminal.background

    local function text(hex, block, min)
        return util.ensure_contrast(hex, block or bg, min or 4.5)
    end

    -- Text ON a coloured block — the current row, the active tab, the log levels. Starts from
    -- whichever pole already contrasts better with the block, as yazi's generator does: picking
    -- one pole unconditionally fails on the light styles.
    local function ink(block, min)
        local dark, light = colors.bg_dark, colors.fg_light
        local base = dark
        if util.contrast(light, block) > util.contrast(dark, block) then
            base = light
        end
        return util.ensure_contrast(base, block, min or 4.5)
    end

    local t = vim.tbl_extend("force", colors, {
        rm_text = text(colors.fg),
        rm_label = text(colors.yellow),
        rm_accent = text(colors.blue),
        rm_muted = text(colors.comment, bg, 3),
        -- A border is a line, not words: it only has to be seen.
        rm_border = util.ensure_contrast(colors.border_highlight, bg, 1.6),
        rm_current_bg = colors.bg_highlight,
        rm_current_fg = ink(colors.bg_highlight),
        rm_tab_bg = colors.blue,
        rm_tab_fg = ink(colors.blue),
        rm_modal_bg = colors.bg_dark,
        rm_level_bg = colors.bg_dark,
        rm_info = text(colors.blue, colors.bg_dark),
        rm_warn = text(colors.yellow, colors.bg_dark),
        rm_error = text(colors.red, colors.bg_dark),
        rm_debug = text(colors.green, colors.bg_dark),
        rm_trace = text(colors.magenta, colors.bg_dark),
    })

    return util.template(
        [[
// ${_style_name}
#![enable(implicit_some)]
#![enable(unwrap_newtypes)]
#![enable(unwrap_variant_newtypes)]
(
    background_color: None,
    text_color: "${rm_text}",
    header_background_color: None,
    modal_background_color: "${rm_modal_bg}",
    preview_label_style: (fg: "${rm_label}"),
    preview_metadata_group_style: (fg: "${rm_label}", modifiers: "Bold"),
    highlighted_item_style: (fg: "${rm_accent}", modifiers: "Bold"),
    current_item_style: (fg: "${rm_current_fg}", bg: "${rm_current_bg}", modifiers: "Bold"),
    borders_style: (fg: "${rm_border}"),
    highlight_border_style: (fg: "${rm_accent}"),
    level_styles: (
        info: (fg: "${rm_info}", bg: "${rm_level_bg}"),
        warn: (fg: "${rm_warn}", bg: "${rm_level_bg}"),
        error: (fg: "${rm_error}", bg: "${rm_level_bg}"),
        debug: (fg: "${rm_debug}", bg: "${rm_level_bg}"),
        trace: (fg: "${rm_trace}", bg: "${rm_level_bg}"),
    ),
    progress_bar: (
        symbols: ["█", "█", "█", " ", "█"],
        track_style: (fg: "${rm_muted}"),
        elapsed_style: (fg: "${rm_accent}"),
        thumb_style: (fg: "${rm_accent}"),
        use_track_when_empty: true,
    ),
    scrollbar: (
        symbols: ["│", "█", "▲", "▼"],
        track_style: (fg: "${rm_muted}"),
        ends_style: (fg: "${rm_muted}"),
        thumb_style: (fg: "${rm_accent}"),
    ),
    tab_bar: (
        active_style: (fg: "${rm_tab_fg}", bg: "${rm_tab_bg}", modifiers: "Bold"),
        inactive_style: (fg: "${rm_muted}"),
    ),
)
]],
        t
    )
end

return M
