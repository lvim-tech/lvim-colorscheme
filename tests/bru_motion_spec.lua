-- The motion-ui anchors bru's theme.css states, held to the contrast they promise.
--
-- motion-ui paints with exactly the colours it is given and corrects none of them, so the only
-- place a text that cannot be read can be stopped is here. The generator floors the text, the
-- accent and the hues against the surfaces they stand on; this measures every one of those pairs
-- on all forty-eight styles and fails on the first that is under its threshold, naming it.

local util = require("lvim-colorscheme.util")
local bru = require("lvim-colorscheme.extra.desktop.bru")

local STYLES = {}
for name, kind in vim.fs.dir(PLUGIN_ROOT .. "/lua/lvim-colorscheme/colors") do
    if kind == "file" and name:match("%.lua$") and name ~= "init.lua" then
        STYLES[#STYLES + 1] = name:sub(1, -5)
    end
end
table.sort(STYLES)

local HUES = { "red", "amber", "green", "blue", "cyan", "purple", "orange", "teal" }
local KEYS = { "mode", "bg", "fg", "accent", "border", "line", "overlay", "selected", "overlay-text", "selected-text" }

---@param style string
---@return table<string, string>
local function motion(style)
    local colors, groups, opts = require("lvim-colorscheme").load({ style = style, plugins = { all = true } })
    colors._style_name = style
    local css = bru.generate(colors, groups, opts)
    local out = {}
    for key, value in css:gmatch("%-%-motion%-([%w%-]+): ([^;]+);") do
        out[key] = value
    end
    return out
end

describe("lvim-colorscheme: bru's motion-ui anchors")

it("every style states every anchor, as a hex with no var() and no spaces", function()
    eq(48, #STYLES)
    for _, style in ipairs(STYLES) do
        local m = motion(style)
        local keys = vim.list_extend(vim.deepcopy(KEYS), vim.tbl_map(function(h)
            return "hue-" .. h
        end, HUES))
        for _, key in ipairs(keys) do
            truthy(m[key], style .. " has no --motion-" .. key)
            if key ~= "mode" then
                truthy(m[key]:match("^#%x%x%x%x%x%x$"), style .. " --motion-" .. key .. " is " .. m[key])
            end
        end
    end
end)

it("the mode is light for the twelve light styles and dark for the rest", function()
    for _, style in ipairs(STYLES) do
        eq(style:match("_light$") and "light" or "dark", motion(style).mode, style)
    end
end)

it("text reads on every surface it stands on, and accents and hues on theirs", function()
    local pairs_ = {
        { "fg", "bg", 4.5 },
        { "fg", "overlay", 4.5 },
        { "fg", "selected", 4.5 },
        { "overlay-text", "overlay", 4.5 },
        { "selected-text", "selected", 4.5 },
        { "accent", "bg", 3 },
        { "accent", "overlay", 3 },
        { "accent", "selected", 3 },
    }
    for _, h in ipairs(HUES) do
        pairs_[#pairs_ + 1] = { "hue-" .. h, "overlay", 3 }
    end
    for _, style in ipairs(STYLES) do
        local m = motion(style)
        for _, p in ipairs(pairs_) do
            local ratio = util.contrast(m[p[1]], m[p[2]])
            truthy(ratio >= p[3], ("%s: --motion-%s on --motion-%s is %.2f:1, under %s"):format(style, p[1], p[2], ratio, p[3]))
        end
    end
end)
