-- Synthetic host widgets, not Retail API behavior. Import has no side effects.
local Widgets = {}

function Widgets.Legacy(e, eq)
    local m = {}
    local function new(kind, parent)
        return setmetatable({
            kind = kind,
            parent = parent,
            shown = true,
            scripts = {},
            style = {},
            points = {},
            width = 0,
            height = 14,
            text = "",
            lines = {},
            calls = {},
        }, { __index = m })
    end
    local function call(w, key, ...)
        w.calls[#w.calls + 1] = { key, ... }
        if w.hook then
            w.hook(w, key, ...)
        end
    end
    function m:CreateTexture()
        return new("Texture", self)
    end
    function m:CreateFontString()
        return new("FontString", self)
    end
    function m:SetText(v)
        call(self, "SetText", v)
        eq(type(v), "string")
        self.text = v
    end
    function m:GetText()
        call(self, "GetText")
        if self.kind == "FontString" and self.text == "" then
            return nil
        end
        return self.text
    end
    function m:SetScript(k, v)
        call(self, "SetScript", k)
        self.scripts[k] = v
    end
    function m:SetSize(w, h)
        call(self, "SetSize", w, h)
        self.width = w
        self.height = h
    end
    function m:SetWidth(w)
        call(self, "SetWidth", w)
        self.width = w
    end
    function m:SetHeight(h)
        call(self, "SetHeight", h)
        self.height = h
    end
    function m:GetWidth()
        call(self, "GetWidth")
        return self.width
    end
    function m:GetHeight()
        call(self, "GetHeight")
        return self.height
    end
    function m:SetScale(v)
        call(self, "SetScale", v)
        self.scale = v
    end
    function m:GetFrameLevel()
        return 1
    end
    function m:SetPoint(...)
        call(self, "SetPoint", ...)
        self.points[#self.points + 1] = { ... }
    end
    function m:ClearAllPoints()
        call(self, "ClearAllPoints")
        self.points = {}
    end
    function m:SetAllPoints(v)
        self.allPoints = v or self.parent
    end
    function m:Show()
        call(self, "Show")
        self.shown = true
    end
    function m:Hide()
        call(self, "Hide")
        self.shown = false
    end
    function m:IsShown()
        call(self, "IsShown")
        return self.shown
    end
    function m:SetShown(v)
        call(self, "SetShown", v)
        self.shown = v
    end
    function m:SetTexture(v)
        self.texture = v
        return true
    end
    function m:SetAtlas(v)
        self.atlas = v
    end
    function m:SetFont(...)
        self.font = { ... }
    end
    function m:GetStatusBarTexture()
        if not self.textureWidget then
            self.textureWidget = new("Texture", self)
        end
        return self.textureWidget
    end
    function m:SetValue(v)
        call(self, "SetValue", v)
        self.value = v
        if self.kind == "Slider" and self.scripts.OnValueChanged then
            self.scripts.OnValueChanged(self, v)
        end
    end
    function m:SetMinMaxValues(a, b)
        self.minimum = a
        self.maximum = b
    end
    function m:SetThumbTexture(v)
        self.thumb = new("Texture", self)
        self.thumb:SetTexture(v)
    end
    function m:GetThumbTexture()
        return self.thumb
    end
    function m:GetStringWidth()
        call(self, "GetStringWidth")
        return #self.text * 6
    end
    function m:ClearLines()
        self.lines = {}
    end
    function m:SetHyperlink(v)
        self.link = v
    end
    function m:AddLine(v)
        self.lines[#self.lines + 1] = v
    end
    function m:SetDefaultText(v)
        self.defaultText = v
    end
    function m:SetupMenu(fn)
        fn(self, { CreateRadio = function() end })
    end
    for _, key in ipairs({
        "SetMovable",
        "EnableMouse",
        "RegisterForDrag",
        "StartMoving",
        "StopMovingOrSizing",
        "EnableMouseWheel",
        "SetAutoFocus",
        "ClearFocus",
        "SetHighlightTexture",
        "SetJustifyH",
        "SetWordWrap",
        "SetStatusBarTexture",
        "SetStatusBarColor",
        "SetColorTexture",
        "SetBackdrop",
        "SetBackdropColor",
        "SetTextColor",
        "SetFrameStrata",
        "SetToplevel",
        "Raise",
        "SetBackdropBorderColor",
        "SetOrientation",
        "SetValueStep",
        "SetObeyStepOnDrag",
        "SetEnabled",
        "SetOwner",
        "SetFrameLevel",
    }) do
        local k = key
        m[k] = function(self, ...)
            call(self, k, ...)
            self.style[k] = { ... }
        end
    end
    e.UIParent = new("Frame")
    e.UIParent:SetSize(1920, 1080)
    e.GameTooltip = new("Tooltip")
    e.CreateFrame = function(kind, _, parent)
        return new(kind, parent)
    end
end

function Widgets.Native(e, legacyWidgets, eq)
    legacyWidgets(e)
    local create = e.CreateFrame
    local m = getmetatable(e.UIParent).__index
    function m:SetParent(parent)
        self.parent = parent
    end
    function m:GetParent()
        return self.parent
    end
    local show, hide = m.Show, m.Hide
    function m:Show()
        local changed = not self.shown
        show(self)
        if changed and self.scripts.OnShow then
            self.scripts.OnShow(self)
        end
    end
    function m:Hide()
        local changed = self.shown
        hide(self)
        if changed and self.scripts.OnHide then
            self.scripts.OnHide(self)
        end
    end
    e.nativeFrames = {}
    local control = e.nativeControl or {}
    e.nativeControl = control
    local function invoke(w, key, body, ...)
        control.calls = (control.calls or 0) + 1
        if control.before then
            control.before(w, key, ...)
        end
        local result = body(...)
        if control.after then
            control.after(w, key, ...)
        end
        return result
    end
    local function callback(w, key, ...)
        local fn = w.scripts[key]
        if not fn then
            return
        end
        if control.delay then
            control.queue = control.queue or {}
            control.queue[#control.queue + 1] = { fn, w, ... }
        else
            fn(w, ...)
        end
    end
    e.CreateFrame = function(kind, name, parent, template)
        local w = create(kind, name, parent, template)
        if kind == "ScrollFrame" then
            if control.createError then
                error("synthetic creation fault")
            end
            eq(template, nil, "template-free viewport")
            e.nativeFrames[#e.nativeFrames + 1] = w
            w.vertical = 0
            function w:SetScrollChild(child)
                return invoke(self, "SetScrollChild", function()
                    self.child = child
                    child:SetParent(self)
                end)
            end
            function w:GetScrollChild()
                return invoke(self, "GetScrollChild", function()
                    return self.child
                end)
            end
            function w:GetVerticalScrollRange()
                return invoke(self, "GetVerticalScrollRange", function()
                    return control.range ~= nil and control.range
                        or math.max(0, (self.child and self.child.height or 0) - self.height)
                end)
            end
            function w:GetVerticalScroll()
                return invoke(self, "GetVerticalScroll", function()
                    return control.offset ~= nil and control.offset or self.vertical
                end)
            end
            function w:UpdateScrollChildRect()
                return invoke(self, "UpdateScrollChildRect", function()
                    local range = math.max(0, (self.child and self.child.height or 0) - self.height)
                    if self.range ~= range then
                        self.range = range
                        callback(self, "OnScrollRangeChanged", 0, range)
                    end
                end)
            end
            function w:SetVerticalScroll(value)
                return invoke(self, "SetVerticalScroll", function()
                    local v =
                        math.max(0, math.min(math.max(0, (self.child and self.child.height or 0) - self.height), value))
                    if self.vertical ~= v then
                        self.vertical = v
                        callback(self, "OnVerticalScroll", v)
                    end
                end)
            end
            if control.missing then
                w[control.missing] = false
            end
            if control.inherited then
                local sm = setmetatable({}, { __index = m })
                for _, key in ipairs({
                    "SetScrollChild",
                    "GetScrollChild",
                    "SetVerticalScroll",
                    "GetVerticalScroll",
                    "GetVerticalScrollRange",
                    "UpdateScrollChildRect",
                }) do
                    sm[key] = w[key]
                    w[key] = nil
                end
                setmetatable(w, { __index = sm })
            end
        end
        return w
    end
end

return Widgets
