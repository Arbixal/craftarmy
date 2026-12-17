-- Complete host surface oracle, including hidden properties; no import-time work.
local Surface = {}

function Surface.Surface(ui)
    local roles = {}
    local out = { rows = {}, range = ui.rowRange.text, selection = ui.selection.text }
    local parts = {
        "label",
        "fill",
        "bar",
        "estimate",
        "currentDot",
        "itemBorder",
        "itemIcon",
        "qualityIcon",
        "qualityDigit",
        "qualityFrame",
        "statLetter",
        "statBacking",
        "enchantBadge",
    }
    for i, w in ipairs(ui.widgets) do
        if w.row then
            roles[w] = "row" .. i
            roles[w.bg] = "row" .. i .. ".bg"
            for col, cell in ipairs(w.cells) do
                roles[cell] = "row" .. i .. ".cell" .. col
                for _, part in ipairs(parts) do
                    if cell[part] then
                        roles[cell[part]] = roles[cell] .. "." .. part
                    end
                end
                if cell.bar then
                    roles[cell.bar.textureWidget] = roles[cell] .. ".bartexture"
                    roles[cell.bar.background] = roles[cell] .. ".barbackground"
                end
                if cell.enchantBadge then
                    roles[cell.enchantBadge.backing] = roles[cell] .. ".badgeback"
                    roles[cell.enchantBadge.label] = roles[cell] .. ".badgelabel"
                end
            end
            for n, b in ipairs(w.bars) do
                local texture = b:GetStatusBarTexture()
                roles[b] = "row" .. i .. ".tree" .. n
                roles[b.label] = roles[b] .. ".label"
                roles[texture] = roles[b] .. ".texture"
            end
        end
    end
    local function copy(v)
        if type(v) ~= "table" then
            return v
        end
        if roles[v] then
            return roles[v]
        end
        local x = {}
        for k, a in pairs(v) do
            x[k] = copy(a)
        end
        return x
    end
    local function props(w)
        if not w then
            return false
        end
        return {
            text = w.text,
            shown = w.shown,
            width = w.width,
            height = w.height,
            value = w.value,
            texture = w.texture,
            atlas = w.atlas,
            font = copy(w.font),
            points = copy(w.points),
            textColor = copy(w.style.SetTextColor),
            fill = copy(w.style.SetColorTexture),
            border = copy(w.style.SetBackdropBorderColor),
            barColor = copy(w.style.SetStatusBarColor),
        }
    end
    for _, w in ipairs(ui.widgets) do
        if w.row then
            local r = { key = w.row.key, shown = w.shown, bg = props(w.bg), cells = {}, trees = {} }
            out.rows[#out.rows + 1] = r
            for col, cell in ipairs(w.cells) do
                local x = {}
                r.cells[col] = x
                for _, part in ipairs(parts) do
                    x[part] = props(cell[part])
                end
                if cell.bar then
                    x.barTexture = props(cell.bar.textureWidget)
                    x.barBackground = props(cell.bar.background)
                end
                if cell.enchantBadge then
                    x.badgeBack = props(cell.enchantBadge.backing)
                    x.badgeLabel = props(cell.enchantBadge.label)
                end
            end
            for n, b in ipairs(w.bars) do
                r.trees[n] = { props(b), props(b.label), props(b.textureWidget), props(b.background) }
            end
        end
    end
    return out
end

function Surface.Equivalent(a, b, eq, check, path)
    path = path or "surface"
    eq(type(a), type(b), path)
    if type(a) ~= "table" then
        eq(a, b, path)
        return
    end
    for k, v in pairs(a) do
        Surface.Equivalent(v, b[k], eq, check, path .. "." .. tostring(k))
    end
    for k in pairs(b) do
        check(a[k] ~= nil, path .. " missing " .. tostring(k))
    end
end

return Surface
