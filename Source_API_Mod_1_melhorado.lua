-- This file was created by SnowDev!
local cloneref = cloneref or function(x) return x end
local function getService(name)
    local ok, svc = pcall(game.GetService, game, name)
    if ok and svc then return cloneref(svc) end
    return nil
end

local Players          = getService("Players")
local TweenService     = getService("TweenService")
local UserInputService = getService("UserInputService")
local HttpService      = getService("HttpService")
local TextService      = getService("TextService")
local GuiService       = getService("GuiService")

local LocalPlayer = Players.LocalPlayer

-- Re-executar o script descarrega a instância anterior (evita conexões duplicadas)
local env = (getgenv and getgenv()) or _G
if type(env.AstryxLib) == "table" and type(env.AstryxLib.Unload) == "function" then
    pcall(env.AstryxLib.Unload, env.AstryxLib)
end

local Library = { Version = "2.0.0", Windows = {}, CurrentTheme = "Dark" }
local OUTLINE_T = 0.9

--=====================================================================
--  TEMAS
--=====================================================================
local Presets = {}
Presets.Dark = {
    Bg = "#101010", Panel = "#18181b", Element = "#1f1f23", ElementHover = "#27272c", ElementPress = "#34343a",
    Outline = "#ffffff", Text = "#f4f4f5", SubText = "#a1a1aa", Placeholder = "#7a7a7a", Track = "#3f3f46",
    Accent = "#6000bb", Success = "#6000bb", Danger = "#f87171", Warn = "#fbbf24", Info = "#60a5fa",
}

local function preset(over)
    local t = {}
    for k, v in pairs(Presets.Dark) do t[k] = v end
    for k, v in pairs(over) do t[k] = v end
    return t
end

Presets.Midnight = preset({
    Bg = "#0b1020", Panel = "#111830", Element = "#18213d", ElementHover = "#1f2a4d", ElementPress = "#2a375f",
    Text = "#eef2ff", SubText = "#94a3c8", Placeholder = "#6b7aa3", Track = "#2f3b63", Accent = "#60a5fa",
})
Presets.Violet = preset({
    Bg = "#100d18", Panel = "#171322", Element = "#1e192c", ElementHover = "#272139", ElementPress = "#342c4b",
    Text = "#f5f3ff", SubText = "#a79fc4", Placeholder = "#776f94", Track = "#3b3354", Accent = "#a78bfa",
})
Presets.Rose = preset({
    Bg = "#140d10", Panel = "#1c1216", Element = "#251a1f", ElementHover = "#30232a", ElementPress = "#3d2c35",
    Text = "#fff1f3", SubText = "#c3a1a9", Placeholder = "#8f6e76", Track = "#4a343c", Accent = "#fb7185",
})
Presets.Ocean = preset({
    Bg = "#0a1214", Panel = "#101c1f", Element = "#162529", ElementHover = "#1d3136", ElementPress = "#27414a",
    Text = "#ecfeff", SubText = "#8fb5bc", Placeholder = "#62868d", Track = "#2a4650", Accent = "#22d3ee",
})
-- temas da Redz
Presets.Darker = preset({
    Bg = "#0a0a0a", Panel = "#111111", Element = "#171717", ElementHover = "#1f1f1f", ElementPress = "#2a2a2a",
    Track = "#333333", Accent = "#ef4444",
})
Presets.Purple = preset({
    Bg = "#140c1f", Panel = "#1b1129", Element = "#241838", ElementHover = "#2e2046", ElementPress = "#3b2a59",
    Text = "#f6f0ff", SubText = "#b3a2d1", Placeholder = "#8070a0", Track = "#413060", Accent = "#9333ea",
})
Presets.Light = preset({
    Bg = "#f4f4f5", Panel = "#ffffff", Element = "#ffffff", ElementHover = "#f1f1f3", ElementPress = "#e4e4e7",
    Outline = "#000000", Text = "#18181b", SubText = "#6b6b76", Placeholder = "#9a9aa3", Track = "#d4d4d8",
    Accent = "#6000bb", Success = "#6000bb", Danger = "#dc2626", Warn = "#d97706", Info = "#2563eb",
})

local Theme = {}
Library.Theme = Theme
Library.Themes = Presets

local function toColor(v)
    if typeof(v) == "Color3" then return v end
    if type(v) == "string" then
        local ok, c = pcall(Color3.fromHex, v)
        if ok then return c end
    end
    return nil
end

-- luminância relativa (WCAG) — usada para derivar cores legíveis a partir do tema
local function luminance(c)
    local function f(v) return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
    return 0.2126 * f(c.R) + 0.7152 * f(c.G) + 0.0722 * f(c.B)
end

-- clareia a cor em direção ao branco até atingir a luminância mínima (mantém o matiz)
local function lift(c, minL)
    if luminance(c) >= minL then return c end
    local white, lo, hi = Color3.new(1, 1, 1), 0, 1
    for _ = 1, 12 do
        local mid = (lo + hi) / 2
        if luminance(c:Lerp(white, mid)) >= minL then hi = mid else lo = mid end
    end
    return c:Lerp(white, hi)
end

-- Chaves derivadas (recalculadas a cada troca de tema):
--   <Cor>Text  → versão legível da cor sobre superfícies escuras (ícones, check, texto de destaque)
--   On<Cor>    → cor de texto com bom contraste sobre um fundo preenchido com <Cor>
local function deriveTheme()
    for _, k in ipairs({ "Accent", "Success", "Danger", "Warn", "Info" }) do
        local base = Theme[k]
        if base then
            local onDark = luminance(Theme.Panel or Color3.new(0, 0, 0)) < 0.4
            Theme[k .. "Text"] = onDark and lift(base, 0.22) or base
            -- escolhe, entre quase-preto e branco, a cor de texto com maior contraste sobre o preenchimento
            local l = luminance(base)
            local darkText, darkL = Color3.fromRGB(14, 14, 18), luminance(Color3.fromRGB(14, 14, 18))
            Theme["On" .. k] = ((l + 0.05) / (darkL + 0.05)) >= (1.05 / (l + 0.05)) and darkText or Color3.fromRGB(255, 255, 255)
        end
    end
end

local function loadTheme(src)
    for k, v in pairs(src) do
        local c = toColor(v)
        if c then Theme[k] = c end
    end
    deriveTheme()
end
loadTheme(Presets.Dark)

--=====================================================================
--  REGISTRO DE TEMA (permite trocar o tema com a janela aberta)
--=====================================================================
local Reg -- registro da janela que está sendo construída

local function regFn(fn)
    fn()
    if Reg then Reg[#Reg + 1] = { fn = fn } end
end

local function reg(inst, map)
    for prop, key in pairs(map) do inst[prop] = Theme[key] end
    if Reg then Reg[#Reg + 1] = { inst = inst, map = map } end
end

local function applyReg(list)
    for _, e in ipairs(list) do
        if e.fn then
            pcall(e.fn)
        else
            for prop, key in pairs(e.map) do e.inst[prop] = Theme[key] end
        end
    end
end

--=====================================================================
--  HELPERS
--=====================================================================
--- new("Frame", { ..., Theme = { BackgroundColor3 = "Element" } }, { filhos })
local function new(class, props, children)
    local inst = Instance.new(class)
    local parent, themeMap
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v
        elseif k == "Theme" then themeMap = v
        else inst[k] = v end
    end
    if themeMap then reg(inst, themeMap) end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end

local function stroke(transparency, key, thickness)
    return new("UIStroke", {
        Transparency = transparency or OUTLINE_T,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Theme = { Color = key or "Outline" },
    })
end

local function pad(l, t, r, b)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t),
    })
end

local function tween(inst, time, props, style, dir)
    if not time or time <= 0 then
        for k, v in pairs(props) do inst[k] = v end
        return
    end
    local tw = TweenService:Create(inst,
        TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

--- label(parent, { Color = "SubText", ... })  — Color é uma chave do tema
local function label(parent, props)
    props.BackgroundTransparency = 1
    props.Parent = parent
    props.Font = props.Font or Enum.Font.GothamMedium
    props.TextSize = props.TextSize or 13
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.Theme = { TextColor3 = props.Color or "Text" }
    props.Color = nil
    return new("TextLabel", props)
end

--- anel de foco: a borda da TextBox acende na cor do tema enquanto ela tem foco
local function focusRing(box)
    local st = box:FindFirstChildOfClass("UIStroke")
    if not st then return end
    box.Focused:Connect(function()
        st.Color = Theme.AccentText or Theme.Accent
        tween(st, 0.15, { Transparency = 0.25 })
    end)
    box.FocusLost:Connect(function()
        st.Color = Theme.Outline
        tween(st, 0.15, { Transparency = OUTLINE_T })
    end)
end

local function safe(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = xpcall(fn, debug.traceback, ...)
    if not ok then warn("[AstryxLib] " .. tostring(err)) end
end

local function insetY()
    local ok, inset = pcall(function() return GuiService:GetGuiInset() end)
    return (ok and inset) and inset.Y or 0
end

local function isPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

--- Arrasto genérico. onBegin(input) · onMove(posição) · onEnd()
--  A conexão de movimento só existe enquanto o ponteiro está pressionado.
local function dragInput(handle, onBegin, onMove, onEnd)
    handle.InputBegan:Connect(function(input)
        if not isPointer(input) then return end
        if onBegin and onBegin(input) == false then return end
        local moveCon = UserInputService.InputChanged:Connect(function(mi)
            if isMove(mi) and onMove then onMove(mi.Position) end
        end)
        local endCon
        endCon = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                moveCon:Disconnect()
                endCon:Disconnect()
                if onEnd then onEnd() end
            end
        end)
    end)
end

local function decimals(n)
    local frac = tostring(n):match("%.(%d+)")
    return frac and #frac or 0
end

--=====================================================================
--  ÍCONES (, asset IDs embutidos)
--=====================================================================
Library.Icons = {
    ["accessibility"] = "rbxassetid://10709751939",
    ["activity"] = "rbxassetid://10709752035",
    ["air-vent"] = "rbxassetid://10709752131",
    ["airplay"] = "rbxassetid://10709752254",
    ["alarm-check"] = "rbxassetid://10709752405",
    ["alarm-clock"] = "rbxassetid://10709752630",
    ["alarm-clock-off"] = "rbxassetid://10709752508",
    ["alarm-minus"] = "rbxassetid://10709752732",
    ["alarm-plus"] = "rbxassetid://10709752825",
    ["album"] = "rbxassetid://10709752906",
    ["alert-circle"] = "rbxassetid://10709752996",
    ["alert-octagon"] = "rbxassetid://10709753064",
    ["alert-triangle"] = "rbxassetid://10709753149",
    ["align-center"] = "rbxassetid://10709753570",
    ["align-center-horizontal"] = "rbxassetid://10709753272",
    ["align-center-vertical"] = "rbxassetid://10709753421",
    ["align-end-horizontal"] = "rbxassetid://10709753692",
    ["align-end-vertical"] = "rbxassetid://10709753808",
    ["align-horizontal-distribute-center"] = "rbxassetid://10747779791",
    ["align-horizontal-distribute-end"] = "rbxassetid://10747784534",
    ["align-horizontal-distribute-start"] = "rbxassetid://10709754118",
    ["align-horizontal-justify-center"] = "rbxassetid://10709754204",
    ["align-horizontal-justify-end"] = "rbxassetid://10709754317",
    ["align-horizontal-justify-start"] = "rbxassetid://10709754436",
    ["align-horizontal-space-around"] = "rbxassetid://10709754590",
    ["align-horizontal-space-between"] = "rbxassetid://10709754749",
    ["align-justify"] = "rbxassetid://10709759610",
    ["align-left"] = "rbxassetid://10709759764",
    ["align-right"] = "rbxassetid://10709759895",
    ["align-start-horizontal"] = "rbxassetid://10709760051",
    ["align-start-vertical"] = "rbxassetid://10709760244",
    ["align-vertical-distribute-center"] = "rbxassetid://10709760351",
    ["align-vertical-distribute-end"] = "rbxassetid://10709760434",
    ["align-vertical-distribute-start"] = "rbxassetid://10709760612",
    ["align-vertical-justify-center"] = "rbxassetid://10709760814",
    ["align-vertical-justify-end"] = "rbxassetid://10709761003",
    ["align-vertical-justify-start"] = "rbxassetid://10709761176",
    ["align-vertical-space-around"] = "rbxassetid://10709761324",
    ["align-vertical-space-between"] = "rbxassetid://10709761434",
    ["anchor"] = "rbxassetid://10709761530",
    ["angry"] = "rbxassetid://10709761629",
    ["annoyed"] = "rbxassetid://10709761722",
    ["aperture"] = "rbxassetid://10709761813",
    ["apple"] = "rbxassetid://10709761889",
    ["archive"] = "rbxassetid://10709762233",
    ["archive-restore"] = "rbxassetid://10709762058",
    ["armchair"] = "rbxassetid://10709762327",
    ["arrow-big-down"] = "rbxassetid://10747796644",
    ["arrow-big-left"] = "rbxassetid://10709762574",
    ["arrow-big-right"] = "rbxassetid://10709762727",
    ["arrow-big-up"] = "rbxassetid://10709762879",
    ["arrow-down"] = "rbxassetid://10709767827",
    ["arrow-down-circle"] = "rbxassetid://10709763034",
    ["arrow-down-left"] = "rbxassetid://10709767656",
    ["arrow-down-right"] = "rbxassetid://10709767750",
    ["arrow-left"] = "rbxassetid://10709768114",
    ["arrow-left-circle"] = "rbxassetid://10709767936",
    ["arrow-left-right"] = "rbxassetid://10709768019",
    ["arrow-right"] = "rbxassetid://10709768347",
    ["arrow-right-circle"] = "rbxassetid://10709768226",
    ["arrow-up"] = "rbxassetid://10709768939",
    ["arrow-up-circle"] = "rbxassetid://10709768432",
    ["arrow-up-down"] = "rbxassetid://10709768538",
    ["arrow-up-left"] = "rbxassetid://10709768661",
    ["arrow-up-right"] = "rbxassetid://10709768787",
    ["asterisk"] = "rbxassetid://10709769095",
    ["at-sign"] = "rbxassetid://10709769286",
    ["award"] = "rbxassetid://10709769406",
    ["axe"] = "rbxassetid://10709769508",
    ["axis-3d"] = "rbxassetid://10709769598",
    ["baby"] = "rbxassetid://10709769732",
    ["backpack"] = "rbxassetid://10709769841",
    ["baggage-claim"] = "rbxassetid://10709769935",
    ["banana"] = "rbxassetid://10709770005",
    ["banknote"] = "rbxassetid://10709770178",
    ["bar-chart"] = "rbxassetid://10709773755",
    ["bar-chart-2"] = "rbxassetid://10709770317",
    ["bar-chart-3"] = "rbxassetid://10709770431",
    ["bar-chart-4"] = "rbxassetid://10709770560",
    ["bar-chart-horizontal"] = "rbxassetid://10709773669",
    ["barcode"] = "rbxassetid://10747360675",
    ["baseline"] = "rbxassetid://10709773863",
    ["bath"] = "rbxassetid://10709773963",
    ["battery"] = "rbxassetid://10709774640",
    ["battery-charging"] = "rbxassetid://10709774068",
    ["battery-full"] = "rbxassetid://10709774206",
    ["battery-low"] = "rbxassetid://10709774370",
    ["battery-medium"] = "rbxassetid://10709774513",
    ["beaker"] = "rbxassetid://10709774756",
    ["bed"] = "rbxassetid://10709775036",
    ["bed-double"] = "rbxassetid://10709774864",
    ["bed-single"] = "rbxassetid://10709774968",
    ["beer"] = "rbxassetid://10709775167",
    ["bell"] = "rbxassetid://10709775704",
    ["bell-minus"] = "rbxassetid://10709775241",
    ["bell-off"] = "rbxassetid://10709775320",
    ["bell-plus"] = "rbxassetid://10709775448",
    ["bell-ring"] = "rbxassetid://10709775560",
    ["bike"] = "rbxassetid://10709775894",
    ["binary"] = "rbxassetid://10709776050",
    ["bitcoin"] = "rbxassetid://10709776126",
    ["bluetooth"] = "rbxassetid://10709776655",
    ["bluetooth-connected"] = "rbxassetid://10709776240",
    ["bluetooth-off"] = "rbxassetid://10709776344",
    ["bluetooth-searching"] = "rbxassetid://10709776501",
    ["bold"] = "rbxassetid://10747813908",
    ["bomb"] = "rbxassetid://10709781460",
    ["bone"] = "rbxassetid://10709781605",
    ["book"] = "rbxassetid://10709781824",
    ["book-open"] = "rbxassetid://10709781717",
    ["bookmark"] = "rbxassetid://10709782154",
    ["bookmark-minus"] = "rbxassetid://10709781919",
    ["bookmark-plus"] = "rbxassetid://10709782044",
    ["bot"] = "rbxassetid://10709782230",
    ["box"] = "rbxassetid://10709782497",
    ["box-select"] = "rbxassetid://10709782342",
    ["boxes"] = "rbxassetid://10709782582",
    ["briefcase"] = "rbxassetid://10709782662",
    ["brush"] = "rbxassetid://10709782758",
    ["bug"] = "rbxassetid://10709782845",
    ["building"] = "rbxassetid://10709783051",
    ["building-2"] = "rbxassetid://10709782939",
    ["bus"] = "rbxassetid://10709783137",
    ["cake"] = "rbxassetid://10709783217",
    ["calculator"] = "rbxassetid://10709783311",
    ["calendar"] = "rbxassetid://10709789505",
    ["calendar-check"] = "rbxassetid://10709783474",
    ["calendar-check-2"] = "rbxassetid://10709783392",
    ["calendar-clock"] = "rbxassetid://10709783577",
    ["calendar-days"] = "rbxassetid://10709783673",
    ["calendar-heart"] = "rbxassetid://10709783835",
    ["calendar-minus"] = "rbxassetid://10709783959",
    ["calendar-off"] = "rbxassetid://10709788784",
    ["calendar-plus"] = "rbxassetid://10709788937",
    ["calendar-range"] = "rbxassetid://10709789053",
    ["calendar-search"] = "rbxassetid://10709789200",
    ["calendar-x"] = "rbxassetid://10709789407",
    ["calendar-x-2"] = "rbxassetid://10709789329",
    ["camera"] = "rbxassetid://10709789686",
    ["camera-off"] = "rbxassetid://10747822677",
    ["car"] = "rbxassetid://10709789810",
    ["carrot"] = "rbxassetid://10709789960",
    ["cast"] = "rbxassetid://10709790097",
    ["charge"] = "rbxassetid://10709790202",
    ["check"] = "rbxassetid://10709790644",
    ["check-circle"] = "rbxassetid://10709790387",
    ["check-circle-2"] = "rbxassetid://10709790298",
    ["check-square"] = "rbxassetid://10709790537",
    ["chef-hat"] = "rbxassetid://10709790757",
    ["cherry"] = "rbxassetid://10709790875",
    ["chevron-down"] = "rbxassetid://10709790948",
    ["chevron-first"] = "rbxassetid://10709791015",
    ["chevron-last"] = "rbxassetid://10709791130",
    ["chevron-left"] = "rbxassetid://10709791281",
    ["chevron-right"] = "rbxassetid://10709791437",
    ["chevron-up"] = "rbxassetid://10709791523",
    ["chevrons-down"] = "rbxassetid://10709796864",
    ["chevrons-down-up"] = "rbxassetid://10709791632",
    ["chevrons-left"] = "rbxassetid://10709797151",
    ["chevrons-left-right"] = "rbxassetid://10709797006",
    ["chevrons-right"] = "rbxassetid://10709797382",
    ["chevrons-right-left"] = "rbxassetid://10709797274",
    ["chevrons-up"] = "rbxassetid://10709797622",
    ["chevrons-up-down"] = "rbxassetid://10709797508",
    ["chrome"] = "rbxassetid://10709797725",
    ["circle"] = "rbxassetid://10709798174",
    ["circle-dot"] = "rbxassetid://10709797837",
    ["circle-ellipsis"] = "rbxassetid://10709797985",
    ["circle-slashed"] = "rbxassetid://10709798100",
    ["citrus"] = "rbxassetid://10709798276",
    ["clapperboard"] = "rbxassetid://10709798350",
    ["clipboard"] = "rbxassetid://10709799288",
    ["clipboard-check"] = "rbxassetid://10709798443",
    ["clipboard-copy"] = "rbxassetid://10709798574",
    ["clipboard-edit"] = "rbxassetid://10709798682",
    ["clipboard-list"] = "rbxassetid://10709798792",
    ["clipboard-signature"] = "rbxassetid://10709798890",
    ["clipboard-type"] = "rbxassetid://10709798999",
    ["clipboard-x"] = "rbxassetid://10709799124",
    ["clock"] = "rbxassetid://10709805144",
    ["clock-1"] = "rbxassetid://10709799535",
    ["clock-10"] = "rbxassetid://10709799718",
    ["clock-11"] = "rbxassetid://10709799818",
    ["clock-12"] = "rbxassetid://10709799962",
    ["clock-2"] = "rbxassetid://10709803876",
    ["clock-3"] = "rbxassetid://10709803989",
    ["clock-4"] = "rbxassetid://10709804164",
    ["clock-5"] = "rbxassetid://10709804291",
    ["clock-6"] = "rbxassetid://10709804435",
    ["clock-7"] = "rbxassetid://10709804599",
    ["clock-8"] = "rbxassetid://10709804784",
    ["clock-9"] = "rbxassetid://10709804996",
    ["cloud"] = "rbxassetid://10709806740",
    ["cloud-cog"] = "rbxassetid://10709805262",
    ["cloud-drizzle"] = "rbxassetid://10709805371",
    ["cloud-fog"] = "rbxassetid://10709805477",
    ["cloud-hail"] = "rbxassetid://10709805596",
    ["cloud-lightning"] = "rbxassetid://10709805727",
    ["cloud-moon"] = "rbxassetid://10709805942",
    ["cloud-moon-rain"] = "rbxassetid://10709805838",
    ["cloud-off"] = "rbxassetid://10709806060",
    ["cloud-rain"] = "rbxassetid://10709806277",
    ["cloud-rain-wind"] = "rbxassetid://10709806166",
    ["cloud-snow"] = "rbxassetid://10709806374",
    ["cloud-sun"] = "rbxassetid://10709806631",
    ["cloud-sun-rain"] = "rbxassetid://10709806475",
    ["cloudy"] = "rbxassetid://10709806859",
    ["clover"] = "rbxassetid://10709806995",
    ["code"] = "rbxassetid://10709810463",
    ["code-2"] = "rbxassetid://10709807111",
    ["codepen"] = "rbxassetid://10709810534",
    ["codesandbox"] = "rbxassetid://10709810676",
    ["coffee"] = "rbxassetid://10709810814",
    ["cog"] = "rbxassetid://10709810948",
    ["coins"] = "rbxassetid://10709811110",
    ["columns"] = "rbxassetid://10709811261",
    ["command"] = "rbxassetid://10709811365",
    ["compass"] = "rbxassetid://10709811445",
    ["component"] = "rbxassetid://10709811595",
    ["concierge-bell"] = "rbxassetid://10709811706",
    ["connection"] = "rbxassetid://10747361219",
    ["contact"] = "rbxassetid://10709811834",
    ["contrast"] = "rbxassetid://10709811939",
    ["cookie"] = "rbxassetid://10709812067",
    ["copy"] = "rbxassetid://10709812159",
    ["copyleft"] = "rbxassetid://10709812251",
    ["copyright"] = "rbxassetid://10709812311",
    ["corner-down-left"] = "rbxassetid://10709812396",
    ["corner-down-right"] = "rbxassetid://10709812485",
    ["corner-left-down"] = "rbxassetid://10709812632",
    ["corner-left-up"] = "rbxassetid://10709812784",
    ["corner-right-down"] = "rbxassetid://10709812939",
    ["corner-right-up"] = "rbxassetid://10709813094",
    ["corner-up-left"] = "rbxassetid://10709813185",
    ["corner-up-right"] = "rbxassetid://10709813281",
    ["cpu"] = "rbxassetid://10709813383",
    ["croissant"] = "rbxassetid://10709818125",
    ["crop"] = "rbxassetid://10709818245",
    ["cross"] = "rbxassetid://10709818399",
    ["crosshair"] = "rbxassetid://10709818534",
    ["crown"] = "rbxassetid://10709818626",
    ["cup-soda"] = "rbxassetid://10709818763",
    ["curly-braces"] = "rbxassetid://10709818847",
    ["currency"] = "rbxassetid://10709818931",
    ["database"] = "rbxassetid://10709818996",
    ["delete"] = "rbxassetid://10709819059",
    ["diamond"] = "rbxassetid://10709819149",
    ["dice-1"] = "rbxassetid://10709819266",
    ["dice-2"] = "rbxassetid://10709819361",
    ["dice-3"] = "rbxassetid://10709819508",
    ["dice-4"] = "rbxassetid://10709819670",
    ["dice-5"] = "rbxassetid://10709819801",
    ["dice-6"] = "rbxassetid://10709819896",
    ["dices"] = "rbxassetid://10723343321",
    ["diff"] = "rbxassetid://10723343416",
    ["disc"] = "rbxassetid://10723343537",
    ["divide"] = "rbxassetid://10723343805",
    ["divide-circle"] = "rbxassetid://10723343636",
    ["divide-square"] = "rbxassetid://10723343737",
    ["dollar-sign"] = "rbxassetid://10723343958",
    ["download"] = "rbxassetid://10723344270",
    ["download-cloud"] = "rbxassetid://10723344088",
    ["droplet"] = "rbxassetid://10723344432",
    ["droplets"] = "rbxassetid://10734883356",
    ["drumstick"] = "rbxassetid://10723344737",
    ["edit"] = "rbxassetid://10734883598",
    ["edit-2"] = "rbxassetid://10723344885",
    ["edit-3"] = "rbxassetid://10723345088",
    ["egg"] = "rbxassetid://10723345518",
    ["egg-fried"] = "rbxassetid://10723345347",
    ["electricity"] = "rbxassetid://10723345749",
    ["electricity-off"] = "rbxassetid://10723345643",
    ["equal"] = "rbxassetid://10723345990",
    ["equal-not"] = "rbxassetid://10723345866",
    ["eraser"] = "rbxassetid://10723346158",
    ["euro"] = "rbxassetid://10723346372",
    ["expand"] = "rbxassetid://10723346553",
    ["external-link"] = "rbxassetid://10723346684",
    ["eye"] = "rbxassetid://10723346959",
    ["eye-off"] = "rbxassetid://10723346871",
    ["factory"] = "rbxassetid://10723347051",
    ["fan"] = "rbxassetid://10723354359",
    ["fast-forward"] = "rbxassetid://10723354521",
    ["feather"] = "rbxassetid://10723354671",
    ["figma"] = "rbxassetid://10723354801",
    ["file"] = "rbxassetid://10723374641",
    ["file-archive"] = "rbxassetid://10723354921",
    ["file-audio"] = "rbxassetid://10723355148",
    ["file-audio-2"] = "rbxassetid://10723355026",
    ["file-axis-3d"] = "rbxassetid://10723355272",
    ["file-badge"] = "rbxassetid://10723355622",
    ["file-badge-2"] = "rbxassetid://10723355451",
    ["file-bar-chart"] = "rbxassetid://10723355887",
    ["file-bar-chart-2"] = "rbxassetid://10723355746",
    ["file-box"] = "rbxassetid://10723355989",
    ["file-check"] = "rbxassetid://10723356210",
    ["file-check-2"] = "rbxassetid://10723356100",
    ["file-clock"] = "rbxassetid://10723356329",
    ["file-code"] = "rbxassetid://10723356507",
    ["file-cog"] = "rbxassetid://10723356830",
    ["file-cog-2"] = "rbxassetid://10723356676",
    ["file-diff"] = "rbxassetid://10723357039",
    ["file-digit"] = "rbxassetid://10723357151",
    ["file-down"] = "rbxassetid://10723357322",
    ["file-edit"] = "rbxassetid://10723357495",
    ["file-heart"] = "rbxassetid://10723357637",
    ["file-image"] = "rbxassetid://10723357790",
    ["file-input"] = "rbxassetid://10723357933",
    ["file-json"] = "rbxassetid://10723364435",
    ["file-json-2"] = "rbxassetid://10723364361",
    ["file-key"] = "rbxassetid://10723364605",
    ["file-key-2"] = "rbxassetid://10723364515",
    ["file-line-chart"] = "rbxassetid://10723364725",
    ["file-lock"] = "rbxassetid://10723364957",
    ["file-lock-2"] = "rbxassetid://10723364861",
    ["file-minus"] = "rbxassetid://10723365254",
    ["file-minus-2"] = "rbxassetid://10723365086",
    ["file-output"] = "rbxassetid://10723365457",
    ["file-pie-chart"] = "rbxassetid://10723365598",
    ["file-plus"] = "rbxassetid://10723365877",
    ["file-plus-2"] = "rbxassetid://10723365766",
    ["file-question"] = "rbxassetid://10723365987",
    ["file-scan"] = "rbxassetid://10723366167",
    ["file-search"] = "rbxassetid://10723366550",
    ["file-search-2"] = "rbxassetid://10723366340",
    ["file-signature"] = "rbxassetid://10723366741",
    ["file-spreadsheet"] = "rbxassetid://10723366962",
    ["file-symlink"] = "rbxassetid://10723367098",
    ["file-terminal"] = "rbxassetid://10723367244",
    ["file-text"] = "rbxassetid://10723367380",
    ["file-type"] = "rbxassetid://10723367606",
    ["file-type-2"] = "rbxassetid://10723367509",
    ["file-up"] = "rbxassetid://10723367734",
    ["file-video"] = "rbxassetid://10723373884",
    ["file-video-2"] = "rbxassetid://10723367834",
    ["file-volume"] = "rbxassetid://10723374172",
    ["file-volume-2"] = "rbxassetid://10723374030",
    ["file-warning"] = "rbxassetid://10723374276",
    ["file-x"] = "rbxassetid://10723374544",
    ["file-x-2"] = "rbxassetid://10723374378",
    ["files"] = "rbxassetid://10723374759",
    ["film"] = "rbxassetid://10723374981",
    ["filter"] = "rbxassetid://10723375128",
    ["fingerprint"] = "rbxassetid://10723375250",
    ["flag"] = "rbxassetid://10723375890",
    ["flag-off"] = "rbxassetid://10723375443",
    ["flag-triangle-left"] = "rbxassetid://10723375608",
    ["flag-triangle-right"] = "rbxassetid://10723375727",
    ["flame"] = "rbxassetid://10723376114",
    ["flashlight"] = "rbxassetid://10723376471",
    ["flashlight-off"] = "rbxassetid://10723376365",
    ["flask-conical"] = "rbxassetid://10734883986",
    ["flask-round"] = "rbxassetid://10723376614",
    ["flip-horizontal"] = "rbxassetid://10723376884",
    ["flip-horizontal-2"] = "rbxassetid://10723376745",
    ["flip-vertical"] = "rbxassetid://10723377138",
    ["flip-vertical-2"] = "rbxassetid://10723377026",
    ["flower"] = "rbxassetid://10747830374",
    ["flower-2"] = "rbxassetid://10723377305",
    ["focus"] = "rbxassetid://10723377537",
    ["folder"] = "rbxassetid://10723387563",
    ["folder-archive"] = "rbxassetid://10723384478",
    ["folder-check"] = "rbxassetid://10723384605",
    ["folder-clock"] = "rbxassetid://10723384731",
    ["folder-closed"] = "rbxassetid://10723384893",
    ["folder-cog"] = "rbxassetid://10723385213",
    ["folder-cog-2"] = "rbxassetid://10723385036",
    ["folder-down"] = "rbxassetid://10723385338",
    ["folder-edit"] = "rbxassetid://10723385445",
    ["folder-heart"] = "rbxassetid://10723385545",
    ["folder-input"] = "rbxassetid://10723385721",
    ["folder-key"] = "rbxassetid://10723385848",
    ["folder-lock"] = "rbxassetid://10723386005",
    ["folder-minus"] = "rbxassetid://10723386127",
    ["folder-open"] = "rbxassetid://10723386277",
    ["folder-output"] = "rbxassetid://10723386386",
    ["folder-plus"] = "rbxassetid://10723386531",
    ["folder-search"] = "rbxassetid://10723386787",
    ["folder-search-2"] = "rbxassetid://10723386674",
    ["folder-symlink"] = "rbxassetid://10723386930",
    ["folder-tree"] = "rbxassetid://10723387085",
    ["folder-up"] = "rbxassetid://10723387265",
    ["folder-x"] = "rbxassetid://10723387448",
    ["folders"] = "rbxassetid://10723387721",
    ["form-input"] = "rbxassetid://10723387841",
    ["forward"] = "rbxassetid://10723388016",
    ["frame"] = "rbxassetid://10723394389",
    ["framer"] = "rbxassetid://10723394565",
    ["frown"] = "rbxassetid://10723394681",
    ["fuel"] = "rbxassetid://10723394846",
    ["function-square"] = "rbxassetid://10723395041",
    ["gamepad"] = "rbxassetid://10723395457",
    ["gamepad-2"] = "rbxassetid://10723395215",
    ["gauge"] = "rbxassetid://10723395708",
    ["gavel"] = "rbxassetid://10723395896",
    ["gem"] = "rbxassetid://10723396000",
    ["ghost"] = "rbxassetid://10723396107",
    ["gift"] = "rbxassetid://10723396402",
    ["gift-card"] = "rbxassetid://10723396225",
    ["git-branch"] = "rbxassetid://10723396676",
    ["git-branch-plus"] = "rbxassetid://10723396542",
    ["git-commit"] = "rbxassetid://10723396812",
    ["git-compare"] = "rbxassetid://10723396954",
    ["git-fork"] = "rbxassetid://10723397049",
    ["git-merge"] = "rbxassetid://10723397165",
    ["git-pull-request"] = "rbxassetid://10723397431",
    ["git-pull-request-closed"] = "rbxassetid://10723397268",
    ["git-pull-request-draft"] = "rbxassetid://10734884302",
    ["glass"] = "rbxassetid://10723397788",
    ["glass-2"] = "rbxassetid://10723397529",
    ["glass-water"] = "rbxassetid://10723397678",
    ["glasses"] = "rbxassetid://10723397895",
    ["globe"] = "rbxassetid://10723404337",
    ["globe-2"] = "rbxassetid://10723398002",
    ["grab"] = "rbxassetid://10723404472",
    ["graduation-cap"] = "rbxassetid://10723404691",
    ["grape"] = "rbxassetid://10723404822",
    ["grid"] = "rbxassetid://10723404936",
    ["grip-horizontal"] = "rbxassetid://10723405089",
    ["grip-vertical"] = "rbxassetid://10723405236",
    ["hammer"] = "rbxassetid://10723405360",
    ["hand"] = "rbxassetid://10723405649",
    ["hand-metal"] = "rbxassetid://10723405508",
    ["hard-drive"] = "rbxassetid://10723405749",
    ["hard-hat"] = "rbxassetid://10723405859",
    ["hash"] = "rbxassetid://10723405975",
    ["haze"] = "rbxassetid://10723406078",
    ["headphones"] = "rbxassetid://10723406165",
    ["heart"] = "rbxassetid://10723406885",
    ["heart-crack"] = "rbxassetid://10723406299",
    ["heart-handshake"] = "rbxassetid://10723406480",
    ["heart-off"] = "rbxassetid://10723406662",
    ["heart-pulse"] = "rbxassetid://10723406795",
    ["help-circle"] = "rbxassetid://10723406988",
    ["hexagon"] = "rbxassetid://10723407092",
    ["highlighter"] = "rbxassetid://10723407192",
    ["history"] = "rbxassetid://10723407335",
    ["home"] = "rbxassetid://10723407389",
    ["hourglass"] = "rbxassetid://10723407498",
    ["ice-cream"] = "rbxassetid://10723414308",
    ["image"] = "rbxassetid://10723415040",
    ["image-minus"] = "rbxassetid://10723414487",
    ["image-off"] = "rbxassetid://10723414677",
    ["image-plus"] = "rbxassetid://10723414827",
    ["import"] = "rbxassetid://10723415205",
    ["inbox"] = "rbxassetid://10723415335",
    ["indent"] = "rbxassetid://10723415494",
    ["indian-rupee"] = "rbxassetid://10723415642",
    ["infinity"] = "rbxassetid://10723415766",
    ["info"] = "rbxassetid://10723415903",
    ["inspect"] = "rbxassetid://10723416057",
    ["italic"] = "rbxassetid://10723416195",
    ["japanese-yen"] = "rbxassetid://10723416363",
    ["joystick"] = "rbxassetid://10723416527",
    ["key"] = "rbxassetid://10723416652",
    ["keyboard"] = "rbxassetid://10723416765",
    ["lamp"] = "rbxassetid://10723417513",
    ["lamp-ceiling"] = "rbxassetid://10723416922",
    ["lamp-desk"] = "rbxassetid://10723417016",
    ["lamp-floor"] = "rbxassetid://10723417131",
    ["lamp-wall-down"] = "rbxassetid://10723417240",
    ["lamp-wall-up"] = "rbxassetid://10723417356",
    ["landmark"] = "rbxassetid://10723417608",
    ["languages"] = "rbxassetid://10723417703",
    ["laptop"] = "rbxassetid://10723423881",
    ["laptop-2"] = "rbxassetid://10723417797",
    ["lasso"] = "rbxassetid://10723424235",
    ["lasso-select"] = "rbxassetid://10723424058",
    ["laugh"] = "rbxassetid://10723424372",
    ["layers"] = "rbxassetid://10723424505",
    ["layout"] = "rbxassetid://10723425376",
    ["layout-dashboard"] = "rbxassetid://10723424646",
    ["layout-grid"] = "rbxassetid://10723424838",
    ["layout-list"] = "rbxassetid://10723424963",
    ["layout-template"] = "rbxassetid://10723425187",
    ["leaf"] = "rbxassetid://10723425539",
    ["library"] = "rbxassetid://10723425615",
    ["life-buoy"] = "rbxassetid://10723425685",
    ["lightbulb"] = "rbxassetid://10723425852",
    ["lightbulb-off"] = "rbxassetid://10723425762",
    ["line-chart"] = "rbxassetid://10723426393",
    ["link"] = "rbxassetid://10723426722",
    ["link-2"] = "rbxassetid://10723426595",
    ["link-2-off"] = "rbxassetid://10723426513",
    ["list"] = "rbxassetid://10723433811",
    ["list-checks"] = "rbxassetid://10734884548",
    ["list-end"] = "rbxassetid://10723426886",
    ["list-minus"] = "rbxassetid://10723426986",
    ["list-music"] = "rbxassetid://10723427081",
    ["list-ordered"] = "rbxassetid://10723427199",
    ["list-plus"] = "rbxassetid://10723427334",
    ["list-start"] = "rbxassetid://10723427494",
    ["list-video"] = "rbxassetid://10723427619",
    ["list-x"] = "rbxassetid://10723433655",
    ["loader"] = "rbxassetid://10723434070",
    ["loader-2"] = "rbxassetid://10723433935",
    ["locate"] = "rbxassetid://10723434557",
    ["locate-fixed"] = "rbxassetid://10723434236",
    ["locate-off"] = "rbxassetid://10723434379",
    ["lock"] = "rbxassetid://10723434711",
    ["log-in"] = "rbxassetid://10723434830",
    ["log-out"] = "rbxassetid://10723434906",
    ["luggage"] = "rbxassetid://10723434993",
    ["magnet"] = "rbxassetid://10723435069",
    ["mail"] = "rbxassetid://10734885430",
    ["mail-check"] = "rbxassetid://10723435182",
    ["mail-minus"] = "rbxassetid://10723435261",
    ["mail-open"] = "rbxassetid://10723435342",
    ["mail-plus"] = "rbxassetid://10723435443",
    ["mail-question"] = "rbxassetid://10723435515",
    ["mail-search"] = "rbxassetid://10734884739",
    ["mail-warning"] = "rbxassetid://10734885015",
    ["mail-x"] = "rbxassetid://10734885247",
    ["mails"] = "rbxassetid://10734885614",
    ["map"] = "rbxassetid://10734886202",
    ["map-pin"] = "rbxassetid://10734886004",
    ["map-pin-off"] = "rbxassetid://10734885803",
    ["maximize"] = "rbxassetid://10734886735",
    ["maximize-2"] = "rbxassetid://10734886496",
    ["medal"] = "rbxassetid://10734887072",
    ["megaphone"] = "rbxassetid://10734887454",
    ["megaphone-off"] = "rbxassetid://10734887311",
    ["meh"] = "rbxassetid://10734887603",
    ["menu"] = "rbxassetid://10734887784",
    ["message-circle"] = "rbxassetid://10734888000",
    ["message-square"] = "rbxassetid://10734888228",
    ["mic"] = "rbxassetid://10734888864",
    ["mic-2"] = "rbxassetid://10734888430",
    ["mic-off"] = "rbxassetid://10734888646",
    ["microscope"] = "rbxassetid://10734889106",
    ["microwave"] = "rbxassetid://10734895076",
    ["milestone"] = "rbxassetid://10734895310",
    ["minimize"] = "rbxassetid://10734895698",
    ["minimize-2"] = "rbxassetid://10734895530",
    ["minus"] = "rbxassetid://10734896206",
    ["minus-circle"] = "rbxassetid://10734895856",
    ["minus-square"] = "rbxassetid://10734896029",
    ["monitor"] = "rbxassetid://10734896881",
    ["monitor-off"] = "rbxassetid://10734896360",
    ["monitor-speaker"] = "rbxassetid://10734896512",
    ["moon"] = "rbxassetid://10734897102",
    ["more-horizontal"] = "rbxassetid://10734897250",
    ["more-vertical"] = "rbxassetid://10734897387",
    ["mountain"] = "rbxassetid://10734897956",
    ["mountain-snow"] = "rbxassetid://10734897665",
    ["mouse"] = "rbxassetid://10734898592",
    ["mouse-pointer"] = "rbxassetid://10734898476",
    ["mouse-pointer-2"] = "rbxassetid://10734898194",
    ["mouse-pointer-click"] = "rbxassetid://10734898355",
    ["move"] = "rbxassetid://10734900011",
    ["move-3d"] = "rbxassetid://10734898756",
    ["move-diagonal"] = "rbxassetid://10734899164",
    ["move-diagonal-2"] = "rbxassetid://10734898934",
    ["move-horizontal"] = "rbxassetid://10734899414",
    ["move-vertical"] = "rbxassetid://10734899821",
    ["music"] = "rbxassetid://10734905958",
    ["music-2"] = "rbxassetid://10734900215",
    ["music-3"] = "rbxassetid://10734905665",
    ["music-4"] = "rbxassetid://10734905823",
    ["navigation"] = "rbxassetid://10734906744",
    ["navigation-2"] = "rbxassetid://10734906332",
    ["navigation-2-off"] = "rbxassetid://10734906144",
    ["navigation-off"] = "rbxassetid://10734906580",
    ["network"] = "rbxassetid://10734906975",
    ["newspaper"] = "rbxassetid://10734907168",
    ["octagon"] = "rbxassetid://10734907361",
    ["option"] = "rbxassetid://10734907649",
    ["outdent"] = "rbxassetid://10734907933",
    ["package"] = "rbxassetid://10734909540",
    ["package-2"] = "rbxassetid://10734908151",
    ["package-check"] = "rbxassetid://10734908384",
    ["package-minus"] = "rbxassetid://10734908626",
    ["package-open"] = "rbxassetid://10734908793",
    ["package-plus"] = "rbxassetid://10734909016",
    ["package-search"] = "rbxassetid://10734909196",
    ["package-x"] = "rbxassetid://10734909375",
    ["paint-bucket"] = "rbxassetid://10734909847",
    ["paintbrush"] = "rbxassetid://10734910187",
    ["paintbrush-2"] = "rbxassetid://10734910030",
    ["palette"] = "rbxassetid://10734910430",
    ["palmtree"] = "rbxassetid://10734910680",
    ["paperclip"] = "rbxassetid://10734910927",
    ["party-popper"] = "rbxassetid://10734918735",
    ["pause"] = "rbxassetid://10734919336",
    ["pause-circle"] = "rbxassetid://10735024209",
    ["pause-octagon"] = "rbxassetid://10734919143",
    ["pen-tool"] = "rbxassetid://10734919503",
    ["pencil"] = "rbxassetid://10734919691",
    ["percent"] = "rbxassetid://10734919919",
    ["person-standing"] = "rbxassetid://10734920149",
    ["phone"] = "rbxassetid://10734921524",
    ["phone-call"] = "rbxassetid://10734920305",
    ["phone-forwarded"] = "rbxassetid://10734920508",
    ["phone-incoming"] = "rbxassetid://10734920694",
    ["phone-missed"] = "rbxassetid://10734920845",
    ["phone-off"] = "rbxassetid://10734921077",
    ["phone-outgoing"] = "rbxassetid://10734921288",
    ["pie-chart"] = "rbxassetid://10734921727",
    ["piggy-bank"] = "rbxassetid://10734921935",
    ["pin"] = "rbxassetid://10734922324",
    ["pin-off"] = "rbxassetid://10734922180",
    ["pipette"] = "rbxassetid://10734922497",
    ["pizza"] = "rbxassetid://10734922774",
    ["plane"] = "rbxassetid://10734922971",
    ["play"] = "rbxassetid://10734923549",
    ["play-circle"] = "rbxassetid://10734923214",
    ["plus"] = "rbxassetid://10734924532",
    ["plus-circle"] = "rbxassetid://10734923868",
    ["plus-square"] = "rbxassetid://10734924219",
    ["podcast"] = "rbxassetid://10734929553",
    ["pointer"] = "rbxassetid://10734929723",
    ["pound-sterling"] = "rbxassetid://10734929981",
    ["power"] = "rbxassetid://10734930466",
    ["power-off"] = "rbxassetid://10734930257",
    ["printer"] = "rbxassetid://10734930632",
    ["puzzle"] = "rbxassetid://10734930886",
    ["quote"] = "rbxassetid://10734931234",
    ["radio"] = "rbxassetid://10734931596",
    ["radio-receiver"] = "rbxassetid://10734931402",
    ["rectangle-horizontal"] = "rbxassetid://10734931777",
    ["rectangle-vertical"] = "rbxassetid://10734932081",
    ["recycle"] = "rbxassetid://10734932295",
    ["redo"] = "rbxassetid://10734932822",
    ["redo-2"] = "rbxassetid://10734932586",
    ["refresh-ccw"] = "rbxassetid://10734933056",
    ["refresh-cw"] = "rbxassetid://10734933222",
    ["refrigerator"] = "rbxassetid://10734933465",
    ["regex"] = "rbxassetid://10734933655",
    ["repeat"] = "rbxassetid://10734933966",
    ["repeat-1"] = "rbxassetid://10734933826",
    ["reply"] = "rbxassetid://10734934252",
    ["reply-all"] = "rbxassetid://10734934132",
    ["rewind"] = "rbxassetid://10734934347",
    ["rocket"] = "rbxassetid://10734934585",
    ["rocking-chair"] = "rbxassetid://10734939942",
    ["rotate-3d"] = "rbxassetid://10734940107",
    ["rotate-ccw"] = "rbxassetid://10734940376",
    ["rotate-cw"] = "rbxassetid://10734940654",
    ["rss"] = "rbxassetid://10734940825",
    ["ruler"] = "rbxassetid://10734941018",
    ["russian-ruble"] = "rbxassetid://10734941199",
    ["sailboat"] = "rbxassetid://10734941354",
    ["save"] = "rbxassetid://10734941499",
    ["scale"] = "rbxassetid://10734941912",
    ["scale-3d"] = "rbxassetid://10734941739",
    ["scaling"] = "rbxassetid://10734942072",
    ["scan"] = "rbxassetid://10734942565",
    ["scan-face"] = "rbxassetid://10734942198",
    ["scan-line"] = "rbxassetid://10734942351",
    ["scissors"] = "rbxassetid://10734942778",
    ["screen-share"] = "rbxassetid://10734943193",
    ["screen-share-off"] = "rbxassetid://10734942967",
    ["scroll"] = "rbxassetid://10734943448",
    ["search"] = "rbxassetid://10734943674",
    ["send"] = "rbxassetid://10734943902",
    ["separator-horizontal"] = "rbxassetid://10734944115",
    ["separator-vertical"] = "rbxassetid://10734944326",
    ["server"] = "rbxassetid://10734949856",
    ["server-cog"] = "rbxassetid://10734944444",
    ["server-crash"] = "rbxassetid://10734944554",
    ["server-off"] = "rbxassetid://10734944668",
    ["settings"] = "rbxassetid://10734950309",
    ["settings-2"] = "rbxassetid://10734950020",
    ["share"] = "rbxassetid://10734950813",
    ["share-2"] = "rbxassetid://10734950553",
    ["sheet"] = "rbxassetid://10734951038",
    ["shield"] = "rbxassetid://10734951847",
    ["shield-alert"] = "rbxassetid://10734951173",
    ["shield-check"] = "rbxassetid://10734951367",
    ["shield-close"] = "rbxassetid://10734951535",
    ["shield-off"] = "rbxassetid://10734951684",
    ["shirt"] = "rbxassetid://10734952036",
    ["shopping-bag"] = "rbxassetid://10734952273",
    ["shopping-cart"] = "rbxassetid://10734952479",
    ["shovel"] = "rbxassetid://10734952773",
    ["shower-head"] = "rbxassetid://10734952942",
    ["shrink"] = "rbxassetid://10734953073",
    ["shrub"] = "rbxassetid://10734953241",
    ["shuffle"] = "rbxassetid://10734953451",
    ["sidebar"] = "rbxassetid://10734954301",
    ["sidebar-close"] = "rbxassetid://10734953715",
    ["sidebar-open"] = "rbxassetid://10734954000",
    ["sigma"] = "rbxassetid://10734954538",
    ["signal"] = "rbxassetid://10734961133",
    ["signal-high"] = "rbxassetid://10734954807",
    ["signal-low"] = "rbxassetid://10734955080",
    ["signal-medium"] = "rbxassetid://10734955336",
    ["signal-zero"] = "rbxassetid://10734960878",
    ["siren"] = "rbxassetid://10734961284",
    ["skip-back"] = "rbxassetid://10734961526",
    ["skip-forward"] = "rbxassetid://10734961809",
    ["skull"] = "rbxassetid://10734962068",
    ["slack"] = "rbxassetid://10734962339",
    ["slash"] = "rbxassetid://10734962600",
    ["slice"] = "rbxassetid://10734963024",
    ["sliders"] = "rbxassetid://10734963400",
    ["sliders-horizontal"] = "rbxassetid://10734963191",
    ["smartphone"] = "rbxassetid://10734963940",
    ["smartphone-charging"] = "rbxassetid://10734963671",
    ["smile"] = "rbxassetid://10734964441",
    ["smile-plus"] = "rbxassetid://10734964188",
    ["snowflake"] = "rbxassetid://10734964600",
    ["sofa"] = "rbxassetid://10734964852",
    ["sort-asc"] = "rbxassetid://10734965115",
    ["sort-desc"] = "rbxassetid://10734965287",
    ["speaker"] = "rbxassetid://10734965419",
    ["sprout"] = "rbxassetid://10734965572",
    ["square"] = "rbxassetid://10734965702",
    ["star"] = "rbxassetid://10734966248",
    ["star-half"] = "rbxassetid://10734965897",
    ["star-off"] = "rbxassetid://10734966097",
    ["stethoscope"] = "rbxassetid://10734966384",
    ["sticker"] = "rbxassetid://10734972234",
    ["sticky-note"] = "rbxassetid://10734972463",
    ["stop-circle"] = "rbxassetid://10734972621",
    ["stretch-horizontal"] = "rbxassetid://10734972862",
    ["stretch-vertical"] = "rbxassetid://10734973130",
    ["strikethrough"] = "rbxassetid://10734973290",
    ["subscript"] = "rbxassetid://10734973457",
    ["sun"] = "rbxassetid://10734974297",
    ["sun-dim"] = "rbxassetid://10734973645",
    ["sun-medium"] = "rbxassetid://10734973778",
    ["sun-moon"] = "rbxassetid://10734973999",
    ["sun-snow"] = "rbxassetid://10734974130",
    ["sunrise"] = "rbxassetid://10734974522",
    ["sunset"] = "rbxassetid://10734974689",
    ["superscript"] = "rbxassetid://10734974850",
    ["swiss-franc"] = "rbxassetid://10734975024",
    ["switch-camera"] = "rbxassetid://10734975214",
    ["sword"] = "rbxassetid://10734975486",
    ["swords"] = "rbxassetid://10734975692",
    ["syringe"] = "rbxassetid://10734975932",
    ["table"] = "rbxassetid://10734976230",
    ["table-2"] = "rbxassetid://10734976097",
    ["tablet"] = "rbxassetid://10734976394",
    ["tag"] = "rbxassetid://10734976528",
    ["tags"] = "rbxassetid://10734976739",
    ["target"] = "rbxassetid://10734977012",
    ["tent"] = "rbxassetid://10734981750",
    ["terminal"] = "rbxassetid://10734982144",
    ["terminal-square"] = "rbxassetid://10734981995",
    ["text-cursor"] = "rbxassetid://10734982395",
    ["text-cursor-input"] = "rbxassetid://10734982297",
    ["thermometer"] = "rbxassetid://10734983134",
    ["thermometer-snowflake"] = "rbxassetid://10734982571",
    ["thermometer-sun"] = "rbxassetid://10734982771",
    ["thumbs-down"] = "rbxassetid://10734983359",
    ["thumbs-up"] = "rbxassetid://10734983629",
    ["ticket"] = "rbxassetid://10734983868",
    ["timer"] = "rbxassetid://10734984606",
    ["timer-off"] = "rbxassetid://10734984138",
    ["timer-reset"] = "rbxassetid://10734984355",
    ["toggle-left"] = "rbxassetid://10734984834",
    ["toggle-right"] = "rbxassetid://10734985040",
    ["tornado"] = "rbxassetid://10734985247",
    ["toy-brick"] = "rbxassetid://10747361919",
    ["train"] = "rbxassetid://10747362105",
    ["trash"] = "rbxassetid://10747362393",
    ["trash-2"] = "rbxassetid://10747362241",
    ["tree-deciduous"] = "rbxassetid://10747362534",
    ["tree-pine"] = "rbxassetid://10747362748",
    ["trees"] = "rbxassetid://10747363016",
    ["trending-down"] = "rbxassetid://10747363205",
    ["trending-up"] = "rbxassetid://10747363465",
    ["triangle"] = "rbxassetid://10747363621",
    ["trophy"] = "rbxassetid://10747363809",
    ["truck"] = "rbxassetid://10747364031",
    ["tv"] = "rbxassetid://10747364593",
    ["tv-2"] = "rbxassetid://10747364302",
    ["type"] = "rbxassetid://10747364761",
    ["umbrella"] = "rbxassetid://10747364971",
    ["underline"] = "rbxassetid://10747365191",
    ["undo"] = "rbxassetid://10747365484",
    ["undo-2"] = "rbxassetid://10747365359",
    ["unlink"] = "rbxassetid://10747365771",
    ["unlink-2"] = "rbxassetid://10747397871",
    ["unlock"] = "rbxassetid://10747366027",
    ["upload"] = "rbxassetid://10747366434",
    ["upload-cloud"] = "rbxassetid://10747366266",
    ["usb"] = "rbxassetid://10747366606",
    ["user"] = "rbxassetid://10747373176",
    ["user-check"] = "rbxassetid://10747371901",
    ["user-cog"] = "rbxassetid://10747372167",
    ["user-minus"] = "rbxassetid://10747372346",
    ["user-plus"] = "rbxassetid://10747372702",
    ["user-x"] = "rbxassetid://10747372992",
    ["users"] = "rbxassetid://10747373426",
    ["utensils"] = "rbxassetid://10747373821",
    ["utensils-crossed"] = "rbxassetid://10747373629",
    ["venetian-mask"] = "rbxassetid://10747374003",
    ["verified"] = "rbxassetid://10747374131",
    ["vibrate"] = "rbxassetid://10747374489",
    ["vibrate-off"] = "rbxassetid://10747374269",
    ["video"] = "rbxassetid://10747374938",
    ["video-off"] = "rbxassetid://10747374721",
    ["view"] = "rbxassetid://10747375132",
    ["voicemail"] = "rbxassetid://10747375281",
    ["volume"] = "rbxassetid://10747376008",
    ["volume-1"] = "rbxassetid://10747375450",
    ["volume-2"] = "rbxassetid://10747375679",
    ["volume-x"] = "rbxassetid://10747375880",
    ["wallet"] = "rbxassetid://10747376205",
    ["wand"] = "rbxassetid://10747376565",
    ["wand-2"] = "rbxassetid://10747376349",
    ["watch"] = "rbxassetid://10747376722",
    ["waves"] = "rbxassetid://10747376931",
    ["webcam"] = "rbxassetid://10747381992",
    ["wifi"] = "rbxassetid://10747382504",
    ["wifi-off"] = "rbxassetid://10747382268",
    ["wind"] = "rbxassetid://10747382750",
    ["wrap-text"] = "rbxassetid://10747383065",
    ["wrench"] = "rbxassetid://10747383470",
    ["x"] = "rbxassetid://10747384394",
    ["x-circle"] = "rbxassetid://10747383819",
    ["x-octagon"] = "rbxassetid://10747384037",
    ["x-square"] = "rbxassetid://10747384217",
    ["zoom-in"] = "rbxassetid://10747384552",
    ["zoom-out"] = "rbxassetid://10747384679",
}
-- Conjunto Lucide embutido (nomes "lucide-zap", "lucide-settings"...): funciona 100% offline.
local RemoteIcons = {
    ["lucide-accessibility"] = "rbxassetid://10709751939",
    ["lucide-activity"] = "rbxassetid://10709752035",
    ["lucide-air-vent"] = "rbxassetid://10709752131",
    ["lucide-airplay"] = "rbxassetid://10709752254",
    ["lucide-alarm-check"] = "rbxassetid://10709752405",
    ["lucide-alarm-clock"] = "rbxassetid://10709752630",
    ["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
    ["lucide-alarm-minus"] = "rbxassetid://10709752732",
    ["lucide-alarm-plus"] = "rbxassetid://10709752825",
    ["lucide-album"] = "rbxassetid://10709752906",
    ["lucide-alert-circle"] = "rbxassetid://10709752996",
    ["lucide-alert-octagon"] = "rbxassetid://10709753064",
    ["lucide-alert-triangle"] = "rbxassetid://10709753149",
    ["lucide-align-center"] = "rbxassetid://10709753570",
    ["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
    ["lucide-align-center-vertical"] = "rbxassetid://10709753421",
    ["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
    ["lucide-align-end-vertical"] = "rbxassetid://10709753808",
    ["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
    ["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
    ["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
    ["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
    ["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
    ["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
    ["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
    ["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
    ["lucide-align-justify"] = "rbxassetid://10709759610",
    ["lucide-align-left"] = "rbxassetid://10709759764",
    ["lucide-align-right"] = "rbxassetid://10709759895",
    ["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
    ["lucide-align-start-vertical"] = "rbxassetid://10709760244",
    ["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
    ["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
    ["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
    ["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
    ["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
    ["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
    ["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
    ["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
    ["lucide-anchor"] = "rbxassetid://10709761530",
    ["lucide-angry"] = "rbxassetid://10709761629",
    ["lucide-annoyed"] = "rbxassetid://10709761722",
    ["lucide-aperture"] = "rbxassetid://10709761813",
    ["lucide-apple"] = "rbxassetid://10709761889",
    ["lucide-archive"] = "rbxassetid://10709762233",
    ["lucide-archive-restore"] = "rbxassetid://10709762058",
    ["lucide-armchair"] = "rbxassetid://10709762327",
    ["lucide-arrow-big-down"] = "rbxassetid://10747796644",
    ["lucide-arrow-big-left"] = "rbxassetid://10709762574",
    ["lucide-arrow-big-right"] = "rbxassetid://10709762727",
    ["lucide-arrow-big-up"] = "rbxassetid://10709762879",
    ["lucide-arrow-down"] = "rbxassetid://10709767827",
    ["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
    ["lucide-arrow-down-left"] = "rbxassetid://10709767656",
    ["lucide-arrow-down-right"] = "rbxassetid://10709767750",
    ["lucide-arrow-left"] = "rbxassetid://10709768114",
    ["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
    ["lucide-arrow-left-right"] = "rbxassetid://10709768019",
    ["lucide-arrow-right"] = "rbxassetid://10709768347",
    ["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
    ["lucide-arrow-up"] = "rbxassetid://10709768939",
    ["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
    ["lucide-arrow-up-down"] = "rbxassetid://10709768538",
    ["lucide-arrow-up-left"] = "rbxassetid://10709768661",
    ["lucide-arrow-up-right"] = "rbxassetid://10709768787",
    ["lucide-asterisk"] = "rbxassetid://10709769095",
    ["lucide-at-sign"] = "rbxassetid://10709769286",
    ["lucide-award"] = "rbxassetid://10709769406",
    ["lucide-axe"] = "rbxassetid://10709769508",
    ["lucide-axis-3d"] = "rbxassetid://10709769598",
    ["lucide-baby"] = "rbxassetid://10709769732",
    ["lucide-backpack"] = "rbxassetid://10709769841",
    ["lucide-baggage-claim"] = "rbxassetid://10709769935",
    ["lucide-banana"] = "rbxassetid://10709770005",
    ["lucide-banknote"] = "rbxassetid://10709770178",
    ["lucide-bar-chart"] = "rbxassetid://10709773755",
    ["lucide-bar-chart-2"] = "rbxassetid://10709770317",
    ["lucide-bar-chart-3"] = "rbxassetid://10709770431",
    ["lucide-bar-chart-4"] = "rbxassetid://10709770560",
    ["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
    ["lucide-barcode"] = "rbxassetid://10747360675",
    ["lucide-baseline"] = "rbxassetid://10709773863",
    ["lucide-bath"] = "rbxassetid://10709773963",
    ["lucide-battery"] = "rbxassetid://10709774640",
    ["lucide-battery-charging"] = "rbxassetid://10709774068",
    ["lucide-battery-full"] = "rbxassetid://10709774206",
    ["lucide-battery-low"] = "rbxassetid://10709774370",
    ["lucide-battery-medium"] = "rbxassetid://10709774513",
    ["lucide-beaker"] = "rbxassetid://10709774756",
    ["lucide-bed"] = "rbxassetid://10709775036",
    ["lucide-bed-double"] = "rbxassetid://10709774864",
    ["lucide-bed-single"] = "rbxassetid://10709774968",
    ["lucide-beer"] = "rbxassetid://10709775167",
    ["lucide-bell"] = "rbxassetid://10709775704",
    ["lucide-bell-minus"] = "rbxassetid://10709775241",
    ["lucide-bell-off"] = "rbxassetid://10709775320",
    ["lucide-bell-plus"] = "rbxassetid://10709775448",
    ["lucide-bell-ring"] = "rbxassetid://10709775560",
    ["lucide-bike"] = "rbxassetid://10709775894",
    ["lucide-binary"] = "rbxassetid://10709776050",
    ["lucide-bitcoin"] = "rbxassetid://10709776126",
    ["lucide-bluetooth"] = "rbxassetid://10709776655",
    ["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
    ["lucide-bluetooth-off"] = "rbxassetid://10709776344",
    ["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
    ["lucide-bold"] = "rbxassetid://10747813908",
    ["lucide-bomb"] = "rbxassetid://10709781460",
    ["lucide-bone"] = "rbxassetid://10709781605",
    ["lucide-book"] = "rbxassetid://10709781824",
    ["lucide-book-open"] = "rbxassetid://10709781717",
    ["lucide-bookmark"] = "rbxassetid://10709782154",
    ["lucide-bookmark-minus"] = "rbxassetid://10709781919",
    ["lucide-bookmark-plus"] = "rbxassetid://10709782044",
    ["lucide-bot"] = "rbxassetid://10709782230",
    ["lucide-box"] = "rbxassetid://10709782497",
    ["lucide-box-select"] = "rbxassetid://10709782342",
    ["lucide-boxes"] = "rbxassetid://10709782582",
    ["lucide-briefcase"] = "rbxassetid://10709782662",
    ["lucide-brush"] = "rbxassetid://10709782758",
    ["lucide-bug"] = "rbxassetid://10709782845",
    ["lucide-building"] = "rbxassetid://10709783051",
    ["lucide-building-2"] = "rbxassetid://10709782939",
    ["lucide-bus"] = "rbxassetid://10709783137",
    ["lucide-cake"] = "rbxassetid://10709783217",
    ["lucide-calculator"] = "rbxassetid://10709783311",
    ["lucide-calendar"] = "rbxassetid://10709789505",
    ["lucide-calendar-check"] = "rbxassetid://10709783474",
    ["lucide-calendar-check-2"] = "rbxassetid://10709783392",
    ["lucide-calendar-clock"] = "rbxassetid://10709783577",
    ["lucide-calendar-days"] = "rbxassetid://10709783673",
    ["lucide-calendar-heart"] = "rbxassetid://10709783835",
    ["lucide-calendar-minus"] = "rbxassetid://10709783959",
    ["lucide-calendar-off"] = "rbxassetid://10709788784",
    ["lucide-calendar-plus"] = "rbxassetid://10709788937",
    ["lucide-calendar-range"] = "rbxassetid://10709789053",
    ["lucide-calendar-search"] = "rbxassetid://10709789200",
    ["lucide-calendar-x"] = "rbxassetid://10709789407",
    ["lucide-calendar-x-2"] = "rbxassetid://10709789329",
    ["lucide-camera"] = "rbxassetid://10709789686",
    ["lucide-camera-off"] = "rbxassetid://10747822677",
    ["lucide-car"] = "rbxassetid://10709789810",
    ["lucide-carrot"] = "rbxassetid://10709789960",
    ["lucide-cast"] = "rbxassetid://10709790097",
    ["lucide-charge"] = "rbxassetid://10709790202",
    ["lucide-check"] = "rbxassetid://10709790644",
    ["lucide-check-circle"] = "rbxassetid://10709790387",
    ["lucide-check-circle-2"] = "rbxassetid://10709790298",
    ["lucide-check-square"] = "rbxassetid://10709790537",
    ["lucide-chef-hat"] = "rbxassetid://10709790757",
    ["lucide-cherry"] = "rbxassetid://10709790875",
    ["lucide-chevron-down"] = "rbxassetid://10709790948",
    ["lucide-chevron-first"] = "rbxassetid://10709791015",
    ["lucide-chevron-last"] = "rbxassetid://10709791130",
    ["lucide-chevron-left"] = "rbxassetid://10709791281",
    ["lucide-chevron-right"] = "rbxassetid://10709791437",
    ["lucide-chevron-up"] = "rbxassetid://10709791523",
    ["lucide-chevrons-down"] = "rbxassetid://10709796864",
    ["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
    ["lucide-chevrons-left"] = "rbxassetid://10709797151",
    ["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
    ["lucide-chevrons-right"] = "rbxassetid://10709797382",
    ["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
    ["lucide-chevrons-up"] = "rbxassetid://10709797622",
    ["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
    ["lucide-chrome"] = "rbxassetid://10709797725",
    ["lucide-circle"] = "rbxassetid://10709798174",
    ["lucide-circle-dot"] = "rbxassetid://10709797837",
    ["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
    ["lucide-circle-slashed"] = "rbxassetid://10709798100",
    ["lucide-citrus"] = "rbxassetid://10709798276",
    ["lucide-clapperboard"] = "rbxassetid://10709798350",
    ["lucide-clipboard"] = "rbxassetid://10709799288",
    ["lucide-clipboard-check"] = "rbxassetid://10709798443",
    ["lucide-clipboard-copy"] = "rbxassetid://10709798574",
    ["lucide-clipboard-edit"] = "rbxassetid://10709798682",
    ["lucide-clipboard-list"] = "rbxassetid://10709798792",
    ["lucide-clipboard-signature"] = "rbxassetid://10709798890",
    ["lucide-clipboard-type"] = "rbxassetid://10709798999",
    ["lucide-clipboard-x"] = "rbxassetid://10709799124",
    ["lucide-clock"] = "rbxassetid://10709805144",
    ["lucide-clock-1"] = "rbxassetid://10709799535",
    ["lucide-clock-10"] = "rbxassetid://10709799718",
    ["lucide-clock-11"] = "rbxassetid://10709799818",
    ["lucide-clock-12"] = "rbxassetid://10709799962",
    ["lucide-clock-2"] = "rbxassetid://10709803876",
    ["lucide-clock-3"] = "rbxassetid://10709803989",
    ["lucide-clock-4"] = "rbxassetid://10709804164",
    ["lucide-clock-5"] = "rbxassetid://10709804291",
    ["lucide-clock-6"] = "rbxassetid://10709804435",
    ["lucide-clock-7"] = "rbxassetid://10709804599",
    ["lucide-clock-8"] = "rbxassetid://10709804784",
    ["lucide-clock-9"] = "rbxassetid://10709804996",
    ["lucide-cloud"] = "rbxassetid://10709806740",
    ["lucide-cloud-cog"] = "rbxassetid://10709805262",
    ["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
    ["lucide-cloud-fog"] = "rbxassetid://10709805477",
    ["lucide-cloud-hail"] = "rbxassetid://10709805596",
    ["lucide-cloud-lightning"] = "rbxassetid://10709805727",
    ["lucide-cloud-moon"] = "rbxassetid://10709805942",
    ["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
    ["lucide-cloud-off"] = "rbxassetid://10709806060",
    ["lucide-cloud-rain"] = "rbxassetid://10709806277",
    ["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
    ["lucide-cloud-snow"] = "rbxassetid://10709806374",
    ["lucide-cloud-sun"] = "rbxassetid://10709806631",
    ["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
    ["lucide-cloudy"] = "rbxassetid://10709806859",
    ["lucide-clover"] = "rbxassetid://10709806995",
    ["lucide-code"] = "rbxassetid://10709810463",
    ["lucide-code-2"] = "rbxassetid://10709807111",
    ["lucide-codepen"] = "rbxassetid://10709810534",
    ["lucide-codesandbox"] = "rbxassetid://10709810676",
    ["lucide-coffee"] = "rbxassetid://10709810814",
    ["lucide-cog"] = "rbxassetid://10709810948",
    ["lucide-coins"] = "rbxassetid://10709811110",
    ["lucide-columns"] = "rbxassetid://10709811261",
    ["lucide-command"] = "rbxassetid://10709811365",
    ["lucide-compass"] = "rbxassetid://10709811445",
    ["lucide-component"] = "rbxassetid://10709811595",
    ["lucide-concierge-bell"] = "rbxassetid://10709811706",
    ["lucide-connection"] = "rbxassetid://10747361219",
    ["lucide-contact"] = "rbxassetid://10709811834",
    ["lucide-contrast"] = "rbxassetid://10709811939",
    ["lucide-cookie"] = "rbxassetid://10709812067",
    ["lucide-copy"] = "rbxassetid://10709812159",
    ["lucide-copyleft"] = "rbxassetid://10709812251",
    ["lucide-copyright"] = "rbxassetid://10709812311",
    ["lucide-corner-down-left"] = "rbxassetid://10709812396",
    ["lucide-corner-down-right"] = "rbxassetid://10709812485",
    ["lucide-corner-left-down"] = "rbxassetid://10709812632",
    ["lucide-corner-left-up"] = "rbxassetid://10709812784",
    ["lucide-corner-right-down"] = "rbxassetid://10709812939",
    ["lucide-corner-right-up"] = "rbxassetid://10709813094",
    ["lucide-corner-up-left"] = "rbxassetid://10709813185",
    ["lucide-corner-up-right"] = "rbxassetid://10709813281",
    ["lucide-cpu"] = "rbxassetid://10709813383",
    ["lucide-croissant"] = "rbxassetid://10709818125",
    ["lucide-crop"] = "rbxassetid://10709818245",
    ["lucide-cross"] = "rbxassetid://10709818399",
    ["lucide-crosshair"] = "rbxassetid://10709818534",
    ["lucide-crown"] = "rbxassetid://10709818626",
    ["lucide-cup-soda"] = "rbxassetid://10709818763",
    ["lucide-curly-braces"] = "rbxassetid://10709818847",
    ["lucide-currency"] = "rbxassetid://10709818931",
    ["lucide-database"] = "rbxassetid://10709818996",
    ["lucide-delete"] = "rbxassetid://10709819059",
    ["lucide-diamond"] = "rbxassetid://10709819149",
    ["lucide-dice-1"] = "rbxassetid://10709819266",
    ["lucide-dice-2"] = "rbxassetid://10709819361",
    ["lucide-dice-3"] = "rbxassetid://10709819508",
    ["lucide-dice-4"] = "rbxassetid://10709819670",
    ["lucide-dice-5"] = "rbxassetid://10709819801",
    ["lucide-dice-6"] = "rbxassetid://10709819896",
    ["lucide-dices"] = "rbxassetid://10723343321",
    ["lucide-diff"] = "rbxassetid://10723343416",
    ["lucide-disc"] = "rbxassetid://10723343537",
    ["lucide-divide"] = "rbxassetid://10723343805",
    ["lucide-divide-circle"] = "rbxassetid://10723343636",
    ["lucide-divide-square"] = "rbxassetid://10723343737",
    ["lucide-dollar-sign"] = "rbxassetid://10723343958",
    ["lucide-download"] = "rbxassetid://10723344270",
    ["lucide-download-cloud"] = "rbxassetid://10723344088",
    ["lucide-droplet"] = "rbxassetid://10723344432",
    ["lucide-droplets"] = "rbxassetid://10734883356",
    ["lucide-drumstick"] = "rbxassetid://10723344737",
    ["lucide-edit"] = "rbxassetid://10734883598",
    ["lucide-edit-2"] = "rbxassetid://10723344885",
    ["lucide-edit-3"] = "rbxassetid://10723345088",
    ["lucide-egg"] = "rbxassetid://10723345518",
    ["lucide-egg-fried"] = "rbxassetid://10723345347",
    ["lucide-electricity"] = "rbxassetid://10723345749",
    ["lucide-electricity-off"] = "rbxassetid://10723345643",
    ["lucide-equal"] = "rbxassetid://10723345990",
    ["lucide-equal-not"] = "rbxassetid://10723345866",
    ["lucide-eraser"] = "rbxassetid://10723346158",
    ["lucide-euro"] = "rbxassetid://10723346372",
    ["lucide-expand"] = "rbxassetid://10723346553",
    ["lucide-external-link"] = "rbxassetid://10723346684",
    ["lucide-eye"] = "rbxassetid://10723346959",
    ["lucide-eye-off"] = "rbxassetid://10723346871",
    ["lucide-factory"] = "rbxassetid://10723347051",
    ["lucide-fan"] = "rbxassetid://10723354359",
    ["lucide-fast-forward"] = "rbxassetid://10723354521",
    ["lucide-feather"] = "rbxassetid://10723354671",
    ["lucide-figma"] = "rbxassetid://10723354801",
    ["lucide-file"] = "rbxassetid://10723374641",
    ["lucide-file-archive"] = "rbxassetid://10723354921",
    ["lucide-file-audio"] = "rbxassetid://10723355148",
    ["lucide-file-audio-2"] = "rbxassetid://10723355026",
    ["lucide-file-axis-3d"] = "rbxassetid://10723355272",
    ["lucide-file-badge"] = "rbxassetid://10723355622",
    ["lucide-file-badge-2"] = "rbxassetid://10723355451",
    ["lucide-file-bar-chart"] = "rbxassetid://10723355887",
    ["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
    ["lucide-file-box"] = "rbxassetid://10723355989",
    ["lucide-file-check"] = "rbxassetid://10723356210",
    ["lucide-file-check-2"] = "rbxassetid://10723356100",
    ["lucide-file-clock"] = "rbxassetid://10723356329",
    ["lucide-file-code"] = "rbxassetid://10723356507",
    ["lucide-file-cog"] = "rbxassetid://10723356830",
    ["lucide-file-cog-2"] = "rbxassetid://10723356676",
    ["lucide-file-diff"] = "rbxassetid://10723357039",
    ["lucide-file-digit"] = "rbxassetid://10723357151",
    ["lucide-file-down"] = "rbxassetid://10723357322",
    ["lucide-file-edit"] = "rbxassetid://10723357495",
    ["lucide-file-heart"] = "rbxassetid://10723357637",
    ["lucide-file-image"] = "rbxassetid://10723357790",
    ["lucide-file-input"] = "rbxassetid://10723357933",
    ["lucide-file-json"] = "rbxassetid://10723364435",
    ["lucide-file-json-2"] = "rbxassetid://10723364361",
    ["lucide-file-key"] = "rbxassetid://10723364605",
    ["lucide-file-key-2"] = "rbxassetid://10723364515",
    ["lucide-file-line-chart"] = "rbxassetid://10723364725",
    ["lucide-file-lock"] = "rbxassetid://10723364957",
    ["lucide-file-lock-2"] = "rbxassetid://10723364861",
    ["lucide-file-minus"] = "rbxassetid://10723365254",
    ["lucide-file-minus-2"] = "rbxassetid://10723365086",
    ["lucide-file-output"] = "rbxassetid://10723365457",
    ["lucide-file-pie-chart"] = "rbxassetid://10723365598",
    ["lucide-file-plus"] = "rbxassetid://10723365877",
    ["lucide-file-plus-2"] = "rbxassetid://10723365766",
    ["lucide-file-question"] = "rbxassetid://10723365987",
    ["lucide-file-scan"] = "rbxassetid://10723366167",
    ["lucide-file-search"] = "rbxassetid://10723366550",
    ["lucide-file-search-2"] = "rbxassetid://10723366340",
    ["lucide-file-signature"] = "rbxassetid://10723366741",
    ["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
    ["lucide-file-symlink"] = "rbxassetid://10723367098",
    ["lucide-file-terminal"] = "rbxassetid://10723367244",
    ["lucide-file-text"] = "rbxassetid://10723367380",
    ["lucide-file-type"] = "rbxassetid://10723367606",
    ["lucide-file-type-2"] = "rbxassetid://10723367509",
    ["lucide-file-up"] = "rbxassetid://10723367734",
    ["lucide-file-video"] = "rbxassetid://10723373884",
    ["lucide-file-video-2"] = "rbxassetid://10723367834",
    ["lucide-file-volume"] = "rbxassetid://10723374172",
    ["lucide-file-volume-2"] = "rbxassetid://10723374030",
    ["lucide-file-warning"] = "rbxassetid://10723374276",
    ["lucide-file-x"] = "rbxassetid://10723374544",
    ["lucide-file-x-2"] = "rbxassetid://10723374378",
    ["lucide-files"] = "rbxassetid://10723374759",
    ["lucide-film"] = "rbxassetid://10723374981",
    ["lucide-filter"] = "rbxassetid://10723375128",
    ["lucide-fingerprint"] = "rbxassetid://10723375250",
    ["lucide-flag"] = "rbxassetid://10723375890",
    ["lucide-flag-off"] = "rbxassetid://10723375443",
    ["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
    ["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
    ["lucide-flame"] = "rbxassetid://10723376114",
    ["lucide-flashlight"] = "rbxassetid://10723376471",
    ["lucide-flashlight-off"] = "rbxassetid://10723376365",
    ["lucide-flask-conical"] = "rbxassetid://10734883986",
    ["lucide-flask-round"] = "rbxassetid://10723376614",
    ["lucide-flip-horizontal"] = "rbxassetid://10723376884",
    ["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
    ["lucide-flip-vertical"] = "rbxassetid://10723377138",
    ["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
    ["lucide-flower"] = "rbxassetid://10747830374",
    ["lucide-flower-2"] = "rbxassetid://10723377305",
    ["lucide-focus"] = "rbxassetid://10723377537",
    ["lucide-folder"] = "rbxassetid://10723387563",
    ["lucide-folder-archive"] = "rbxassetid://10723384478",
    ["lucide-folder-check"] = "rbxassetid://10723384605",
    ["lucide-folder-clock"] = "rbxassetid://10723384731",
    ["lucide-folder-closed"] = "rbxassetid://10723384893",
    ["lucide-folder-cog"] = "rbxassetid://10723385213",
    ["lucide-folder-cog-2"] = "rbxassetid://10723385036",
    ["lucide-folder-down"] = "rbxassetid://10723385338",
    ["lucide-folder-edit"] = "rbxassetid://10723385445",
    ["lucide-folder-heart"] = "rbxassetid://10723385545",
    ["lucide-folder-input"] = "rbxassetid://10723385721",
    ["lucide-folder-key"] = "rbxassetid://10723385848",
    ["lucide-folder-lock"] = "rbxassetid://10723386005",
    ["lucide-folder-minus"] = "rbxassetid://10723386127",
    ["lucide-folder-open"] = "rbxassetid://10723386277",
    ["lucide-folder-output"] = "rbxassetid://10723386386",
    ["lucide-folder-plus"] = "rbxassetid://10723386531",
    ["lucide-folder-search"] = "rbxassetid://10723386787",
    ["lucide-folder-search-2"] = "rbxassetid://10723386674",
    ["lucide-folder-symlink"] = "rbxassetid://10723386930",
    ["lucide-folder-tree"] = "rbxassetid://10723387085",
    ["lucide-folder-up"] = "rbxassetid://10723387265",
    ["lucide-folder-x"] = "rbxassetid://10723387448",
    ["lucide-folders"] = "rbxassetid://10723387721",
    ["lucide-form-input"] = "rbxassetid://10723387841",
    ["lucide-forward"] = "rbxassetid://10723388016",
    ["lucide-frame"] = "rbxassetid://10723394389",
    ["lucide-framer"] = "rbxassetid://10723394565",
    ["lucide-frown"] = "rbxassetid://10723394681",
    ["lucide-fuel"] = "rbxassetid://10723394846",
    ["lucide-function-square"] = "rbxassetid://10723395041",
    ["lucide-gamepad"] = "rbxassetid://10723395457",
    ["lucide-gamepad-2"] = "rbxassetid://10723395215",
    ["lucide-gauge"] = "rbxassetid://10723395708",
    ["lucide-gavel"] = "rbxassetid://10723395896",
    ["lucide-gem"] = "rbxassetid://10723396000",
    ["lucide-ghost"] = "rbxassetid://10723396107",
    ["lucide-gift"] = "rbxassetid://10723396402",
    ["lucide-gift-card"] = "rbxassetid://10723396225",
    ["lucide-git-branch"] = "rbxassetid://10723396676",
    ["lucide-git-branch-plus"] = "rbxassetid://10723396542",
    ["lucide-git-commit"] = "rbxassetid://10723396812",
    ["lucide-git-compare"] = "rbxassetid://10723396954",
    ["lucide-git-fork"] = "rbxassetid://10723397049",
    ["lucide-git-merge"] = "rbxassetid://10723397165",
    ["lucide-git-pull-request"] = "rbxassetid://10723397431",
    ["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
    ["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
    ["lucide-glass"] = "rbxassetid://10723397788",
    ["lucide-glass-2"] = "rbxassetid://10723397529",
    ["lucide-glass-water"] = "rbxassetid://10723397678",
    ["lucide-glasses"] = "rbxassetid://10723397895",
    ["lucide-globe"] = "rbxassetid://10723404337",
    ["lucide-globe-2"] = "rbxassetid://10723398002",
    ["lucide-grab"] = "rbxassetid://10723404472",
    ["lucide-graduation-cap"] = "rbxassetid://10723404691",
    ["lucide-grape"] = "rbxassetid://10723404822",
    ["lucide-grid"] = "rbxassetid://10723404936",
    ["lucide-grip-horizontal"] = "rbxassetid://10723405089",
    ["lucide-grip-vertical"] = "rbxassetid://10723405236",
    ["lucide-hammer"] = "rbxassetid://10723405360",
    ["lucide-hand"] = "rbxassetid://10723405649",
    ["lucide-hand-metal"] = "rbxassetid://10723405508",
    ["lucide-hard-drive"] = "rbxassetid://10723405749",
    ["lucide-hard-hat"] = "rbxassetid://10723405859",
    ["lucide-hash"] = "rbxassetid://10723405975",
    ["lucide-haze"] = "rbxassetid://10723406078",
    ["lucide-headphones"] = "rbxassetid://10723406165",
    ["lucide-heart"] = "rbxassetid://10723406885",
    ["lucide-heart-crack"] = "rbxassetid://10723406299",
    ["lucide-heart-handshake"] = "rbxassetid://10723406480",
    ["lucide-heart-off"] = "rbxassetid://10723406662",
    ["lucide-heart-pulse"] = "rbxassetid://10723406795",
    ["lucide-help-circle"] = "rbxassetid://10723406988",
    ["lucide-hexagon"] = "rbxassetid://10723407092",
    ["lucide-highlighter"] = "rbxassetid://10723407192",
    ["lucide-history"] = "rbxassetid://10723407335",
    ["lucide-home"] = "rbxassetid://10723407389",
    ["lucide-hourglass"] = "rbxassetid://10723407498",
    ["lucide-ice-cream"] = "rbxassetid://10723414308",
    ["lucide-image"] = "rbxassetid://10723415040",
    ["lucide-image-minus"] = "rbxassetid://10723414487",
    ["lucide-image-off"] = "rbxassetid://10723414677",
    ["lucide-image-plus"] = "rbxassetid://10723414827",
    ["lucide-import"] = "rbxassetid://10723415205",
    ["lucide-inbox"] = "rbxassetid://10723415335",
    ["lucide-indent"] = "rbxassetid://10723415494",
    ["lucide-indian-rupee"] = "rbxassetid://10723415642",
    ["lucide-infinity"] = "rbxassetid://10723415766",
    ["lucide-info"] = "rbxassetid://10723415903",
    ["lucide-inspect"] = "rbxassetid://10723416057",
    ["lucide-italic"] = "rbxassetid://10723416195",
    ["lucide-japanese-yen"] = "rbxassetid://10723416363",
    ["lucide-joystick"] = "rbxassetid://10723416527",
    ["lucide-key"] = "rbxassetid://10723416652",
    ["lucide-keyboard"] = "rbxassetid://10723416765",
    ["lucide-lamp"] = "rbxassetid://10723417513",
    ["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
    ["lucide-lamp-desk"] = "rbxassetid://10723417016",
    ["lucide-lamp-floor"] = "rbxassetid://10723417131",
    ["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
    ["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
    ["lucide-landmark"] = "rbxassetid://10723417608",
    ["lucide-languages"] = "rbxassetid://10723417703",
    ["lucide-laptop"] = "rbxassetid://10723423881",
    ["lucide-laptop-2"] = "rbxassetid://10723417797",
    ["lucide-lasso"] = "rbxassetid://10723424235",
    ["lucide-lasso-select"] = "rbxassetid://10723424058",
    ["lucide-laugh"] = "rbxassetid://10723424372",
    ["lucide-layers"] = "rbxassetid://10723424505",
    ["lucide-layout"] = "rbxassetid://10723425376",
    ["lucide-layout-dashboard"] = "rbxassetid://10723424646",
    ["lucide-layout-grid"] = "rbxassetid://10723424838",
    ["lucide-layout-list"] = "rbxassetid://10723424963",
    ["lucide-layout-template"] = "rbxassetid://10723425187",
    ["lucide-leaf"] = "rbxassetid://10723425539",
    ["lucide-library"] = "rbxassetid://10723425615",
    ["lucide-life-buoy"] = "rbxassetid://10723425685",
    ["lucide-lightbulb"] = "rbxassetid://10723425852",
    ["lucide-lightbulb-off"] = "rbxassetid://10723425762",
    ["lucide-line-chart"] = "rbxassetid://10723426393",
    ["lucide-link"] = "rbxassetid://10723426722",
    ["lucide-link-2"] = "rbxassetid://10723426595",
    ["lucide-link-2-off"] = "rbxassetid://10723426513",
    ["lucide-list"] = "rbxassetid://10723433811",
    ["lucide-list-checks"] = "rbxassetid://10734884548",
    ["lucide-list-end"] = "rbxassetid://10723426886",
    ["lucide-list-minus"] = "rbxassetid://10723426986",
    ["lucide-list-music"] = "rbxassetid://10723427081",
    ["lucide-list-ordered"] = "rbxassetid://10723427199",
    ["lucide-list-plus"] = "rbxassetid://10723427334",
    ["lucide-list-start"] = "rbxassetid://10723427494",
    ["lucide-list-video"] = "rbxassetid://10723427619",
    ["lucide-list-x"] = "rbxassetid://10723433655",
    ["lucide-loader"] = "rbxassetid://10723434070",
    ["lucide-loader-2"] = "rbxassetid://10723433935",
    ["lucide-locate"] = "rbxassetid://10723434557",
    ["lucide-locate-fixed"] = "rbxassetid://10723434236",
    ["lucide-locate-off"] = "rbxassetid://10723434379",
    ["lucide-lock"] = "rbxassetid://10723434711",
    ["lucide-log-in"] = "rbxassetid://10723434830",
    ["lucide-log-out"] = "rbxassetid://10723434906",
    ["lucide-luggage"] = "rbxassetid://10723434993",
    ["lucide-magnet"] = "rbxassetid://10723435069",
    ["lucide-mail"] = "rbxassetid://10734885430",
    ["lucide-mail-check"] = "rbxassetid://10723435182",
    ["lucide-mail-minus"] = "rbxassetid://10723435261",
    ["lucide-mail-open"] = "rbxassetid://10723435342",
    ["lucide-mail-plus"] = "rbxassetid://10723435443",
    ["lucide-mail-question"] = "rbxassetid://10723435515",
    ["lucide-mail-search"] = "rbxassetid://10734884739",
    ["lucide-mail-warning"] = "rbxassetid://10734885015",
    ["lucide-mail-x"] = "rbxassetid://10734885247",
    ["lucide-mails"] = "rbxassetid://10734885614",
    ["lucide-map"] = "rbxassetid://10734886202",
    ["lucide-map-pin"] = "rbxassetid://10734886004",
    ["lucide-map-pin-off"] = "rbxassetid://10734885803",
    ["lucide-maximize"] = "rbxassetid://10734886735",
    ["lucide-maximize-2"] = "rbxassetid://10734886496",
    ["lucide-medal"] = "rbxassetid://10734887072",
    ["lucide-megaphone"] = "rbxassetid://10734887454",
    ["lucide-megaphone-off"] = "rbxassetid://10734887311",
    ["lucide-meh"] = "rbxassetid://10734887603",
    ["lucide-menu"] = "rbxassetid://10734887784",
    ["lucide-message-circle"] = "rbxassetid://10734888000",
    ["lucide-message-square"] = "rbxassetid://10734888228",
    ["lucide-mic"] = "rbxassetid://10734888864",
    ["lucide-mic-2"] = "rbxassetid://10734888430",
    ["lucide-mic-off"] = "rbxassetid://10734888646",
    ["lucide-microscope"] = "rbxassetid://10734889106",
    ["lucide-microwave"] = "rbxassetid://10734895076",
    ["lucide-milestone"] = "rbxassetid://10734895310",
    ["lucide-minimize"] = "rbxassetid://10734895698",
    ["lucide-minimize-2"] = "rbxassetid://10734895530",
    ["lucide-minus"] = "rbxassetid://10734896206",
    ["lucide-minus-circle"] = "rbxassetid://10734895856",
    ["lucide-minus-square"] = "rbxassetid://10734896029",
    ["lucide-monitor"] = "rbxassetid://10734896881",
    ["lucide-monitor-off"] = "rbxassetid://10734896360",
    ["lucide-monitor-speaker"] = "rbxassetid://10734896512",
    ["lucide-moon"] = "rbxassetid://10734897102",
    ["lucide-more-horizontal"] = "rbxassetid://10734897250",
    ["lucide-more-vertical"] = "rbxassetid://10734897387",
    ["lucide-mountain"] = "rbxassetid://10734897956",
    ["lucide-mountain-snow"] = "rbxassetid://10734897665",
    ["lucide-mouse"] = "rbxassetid://10734898592",
    ["lucide-mouse-pointer"] = "rbxassetid://10734898476",
    ["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
    ["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
    ["lucide-move"] = "rbxassetid://10734900011",
    ["lucide-move-3d"] = "rbxassetid://10734898756",
    ["lucide-move-diagonal"] = "rbxassetid://10734899164",
    ["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
    ["lucide-move-horizontal"] = "rbxassetid://10734899414",
    ["lucide-move-vertical"] = "rbxassetid://10734899821",
    ["lucide-music"] = "rbxassetid://10734905958",
    ["lucide-music-2"] = "rbxassetid://10734900215",
    ["lucide-music-3"] = "rbxassetid://10734905665",
    ["lucide-music-4"] = "rbxassetid://10734905823",
    ["lucide-navigation"] = "rbxassetid://10734906744",
    ["lucide-navigation-2"] = "rbxassetid://10734906332",
    ["lucide-navigation-2-off"] = "rbxassetid://10734906144",
    ["lucide-navigation-off"] = "rbxassetid://10734906580",
    ["lucide-network"] = "rbxassetid://10734906975",
    ["lucide-newspaper"] = "rbxassetid://10734907168",
    ["lucide-octagon"] = "rbxassetid://10734907361",
    ["lucide-option"] = "rbxassetid://10734907649",
    ["lucide-outdent"] = "rbxassetid://10734907933",
    ["lucide-package"] = "rbxassetid://10734909540",
    ["lucide-package-2"] = "rbxassetid://10734908151",
    ["lucide-package-check"] = "rbxassetid://10734908384",
    ["lucide-package-minus"] = "rbxassetid://10734908626",
    ["lucide-package-open"] = "rbxassetid://10734908793",
    ["lucide-package-plus"] = "rbxassetid://10734909016",
    ["lucide-package-search"] = "rbxassetid://10734909196",
    ["lucide-package-x"] = "rbxassetid://10734909375",
    ["lucide-paint-bucket"] = "rbxassetid://10734909847",
    ["lucide-paintbrush"] = "rbxassetid://10734910187",
    ["lucide-paintbrush-2"] = "rbxassetid://10734910030",
    ["lucide-palette"] = "rbxassetid://10734910430",
    ["lucide-palmtree"] = "rbxassetid://10734910680",
    ["lucide-paperclip"] = "rbxassetid://10734910927",
    ["lucide-party-popper"] = "rbxassetid://10734918735",
    ["lucide-pause"] = "rbxassetid://10734919336",
    ["lucide-pause-circle"] = "rbxassetid://10735024209",
    ["lucide-pause-octagon"] = "rbxassetid://10734919143",
    ["lucide-pen-tool"] = "rbxassetid://10734919503",
    ["lucide-pencil"] = "rbxassetid://10734919691",
    ["lucide-percent"] = "rbxassetid://10734919919",
    ["lucide-person-standing"] = "rbxassetid://10734920149",
    ["lucide-phone"] = "rbxassetid://10734921524",
    ["lucide-phone-call"] = "rbxassetid://10734920305",
    ["lucide-phone-forwarded"] = "rbxassetid://10734920508",
    ["lucide-phone-incoming"] = "rbxassetid://10734920694",
    ["lucide-phone-missed"] = "rbxassetid://10734920845",
    ["lucide-phone-off"] = "rbxassetid://10734921077",
    ["lucide-phone-outgoing"] = "rbxassetid://10734921288",
    ["lucide-pie-chart"] = "rbxassetid://10734921727",
    ["lucide-piggy-bank"] = "rbxassetid://10734921935",
    ["lucide-pin"] = "rbxassetid://10734922324",
    ["lucide-pin-off"] = "rbxassetid://10734922180",
    ["lucide-pipette"] = "rbxassetid://10734922497",
    ["lucide-pizza"] = "rbxassetid://10734922774",
    ["lucide-plane"] = "rbxassetid://10734922971",
    ["lucide-play"] = "rbxassetid://10734923549",
    ["lucide-play-circle"] = "rbxassetid://10734923214",
    ["lucide-plus"] = "rbxassetid://10734924532",
    ["lucide-plus-circle"] = "rbxassetid://10734923868",
    ["lucide-plus-square"] = "rbxassetid://10734924219",
    ["lucide-podcast"] = "rbxassetid://10734929553",
    ["lucide-pointer"] = "rbxassetid://10734929723",
    ["lucide-pound-sterling"] = "rbxassetid://10734929981",
    ["lucide-power"] = "rbxassetid://10734930466",
    ["lucide-power-off"] = "rbxassetid://10734930257",
    ["lucide-printer"] = "rbxassetid://10734930632",
    ["lucide-puzzle"] = "rbxassetid://10734930886",
    ["lucide-quote"] = "rbxassetid://10734931234",
    ["lucide-radio"] = "rbxassetid://10734931596",
    ["lucide-radio-receiver"] = "rbxassetid://10734931402",
    ["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
    ["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
    ["lucide-recycle"] = "rbxassetid://10734932295",
    ["lucide-redo"] = "rbxassetid://10734932822",
    ["lucide-redo-2"] = "rbxassetid://10734932586",
    ["lucide-refresh-ccw"] = "rbxassetid://10734933056",
    ["lucide-refresh-cw"] = "rbxassetid://10734933222",
    ["lucide-refrigerator"] = "rbxassetid://10734933465",
    ["lucide-regex"] = "rbxassetid://10734933655",
    ["lucide-repeat"] = "rbxassetid://10734933966",
    ["lucide-repeat-1"] = "rbxassetid://10734933826",
    ["lucide-reply"] = "rbxassetid://10734934252",
    ["lucide-reply-all"] = "rbxassetid://10734934132",
    ["lucide-rewind"] = "rbxassetid://10734934347",
    ["lucide-rocket"] = "rbxassetid://10734934585",
    ["lucide-rocking-chair"] = "rbxassetid://10734939942",
    ["lucide-rotate-3d"] = "rbxassetid://10734940107",
    ["lucide-rotate-ccw"] = "rbxassetid://10734940376",
    ["lucide-rotate-cw"] = "rbxassetid://10734940654",
    ["lucide-rss"] = "rbxassetid://10734940825",
    ["lucide-ruler"] = "rbxassetid://10734941018",
    ["lucide-russian-ruble"] = "rbxassetid://10734941199",
    ["lucide-sailboat"] = "rbxassetid://10734941354",
    ["lucide-save"] = "rbxassetid://10734941499",
    ["lucide-scale"] = "rbxassetid://10734941912",
    ["lucide-scale-3d"] = "rbxassetid://10734941739",
    ["lucide-scaling"] = "rbxassetid://10734942072",
    ["lucide-scan"] = "rbxassetid://10734942565",
    ["lucide-scan-face"] = "rbxassetid://10734942198",
    ["lucide-scan-line"] = "rbxassetid://10734942351",
    ["lucide-scissors"] = "rbxassetid://10734942778",
    ["lucide-screen-share"] = "rbxassetid://10734943193",
    ["lucide-screen-share-off"] = "rbxassetid://10734942967",
    ["lucide-scroll"] = "rbxassetid://10734943448",
    ["lucide-search"] = "rbxassetid://10734943674",
    ["lucide-send"] = "rbxassetid://10734943902",
    ["lucide-separator-horizontal"] = "rbxassetid://10734944115",
    ["lucide-separator-vertical"] = "rbxassetid://10734944326",
    ["lucide-server"] = "rbxassetid://10734949856",
    ["lucide-server-cog"] = "rbxassetid://10734944444",
    ["lucide-server-crash"] = "rbxassetid://10734944554",
    ["lucide-server-off"] = "rbxassetid://10734944668",
    ["lucide-settings"] = "rbxassetid://10734950309",
    ["lucide-settings-2"] = "rbxassetid://10734950020",
    ["lucide-share"] = "rbxassetid://10734950813",
    ["lucide-share-2"] = "rbxassetid://10734950553",
    ["lucide-sheet"] = "rbxassetid://10734951038",
    ["lucide-shield"] = "rbxassetid://10734951847",
    ["lucide-shield-alert"] = "rbxassetid://10734951173",
    ["lucide-shield-check"] = "rbxassetid://10734951367",
    ["lucide-shield-close"] = "rbxassetid://10734951535",
    ["lucide-shield-off"] = "rbxassetid://10734951684",
    ["lucide-shirt"] = "rbxassetid://10734952036",
    ["lucide-shopping-bag"] = "rbxassetid://10734952273",
    ["lucide-shopping-cart"] = "rbxassetid://10734952479",
    ["lucide-shovel"] = "rbxassetid://10734952773",
    ["lucide-shower-head"] = "rbxassetid://10734952942",
    ["lucide-shrink"] = "rbxassetid://10734953073",
    ["lucide-shrub"] = "rbxassetid://10734953241",
    ["lucide-shuffle"] = "rbxassetid://10734953451",
    ["lucide-sidebar"] = "rbxassetid://10734954301",
    ["lucide-sidebar-close"] = "rbxassetid://10734953715",
    ["lucide-sidebar-open"] = "rbxassetid://10734954000",
    ["lucide-sigma"] = "rbxassetid://10734954538",
    ["lucide-signal"] = "rbxassetid://10734961133",
    ["lucide-signal-high"] = "rbxassetid://10734954807",
    ["lucide-signal-low"] = "rbxassetid://10734955080",
    ["lucide-signal-medium"] = "rbxassetid://10734955336",
    ["lucide-signal-zero"] = "rbxassetid://10734960878",
    ["lucide-siren"] = "rbxassetid://10734961284",
    ["lucide-skip-back"] = "rbxassetid://10734961526",
    ["lucide-skip-forward"] = "rbxassetid://10734961809",
    ["lucide-skull"] = "rbxassetid://10734962068",
    ["lucide-slack"] = "rbxassetid://10734962339",
    ["lucide-slash"] = "rbxassetid://10734962600",
    ["lucide-slice"] = "rbxassetid://10734963024",
    ["lucide-sliders"] = "rbxassetid://10734963400",
    ["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
    ["lucide-smartphone"] = "rbxassetid://10734963940",
    ["lucide-smartphone-charging"] = "rbxassetid://10734963671",
    ["lucide-smile"] = "rbxassetid://10734964441",
    ["lucide-smile-plus"] = "rbxassetid://10734964188",
    ["lucide-snowflake"] = "rbxassetid://10734964600",
    ["lucide-sofa"] = "rbxassetid://10734964852",
    ["lucide-sort-asc"] = "rbxassetid://10734965115",
    ["lucide-sort-desc"] = "rbxassetid://10734965287",
    ["lucide-speaker"] = "rbxassetid://10734965419",
    ["lucide-sprout"] = "rbxassetid://10734965572",
    ["lucide-square"] = "rbxassetid://10734965702",
    ["lucide-star"] = "rbxassetid://10734966248",
    ["lucide-star-half"] = "rbxassetid://10734965897",
    ["lucide-star-off"] = "rbxassetid://10734966097",
    ["lucide-stethoscope"] = "rbxassetid://10734966384",
    ["lucide-sticker"] = "rbxassetid://10734972234",
    ["lucide-sticky-note"] = "rbxassetid://10734972463",
    ["lucide-stop-circle"] = "rbxassetid://10734972621",
    ["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
    ["lucide-stretch-vertical"] = "rbxassetid://10734973130",
    ["lucide-strikethrough"] = "rbxassetid://10734973290",
    ["lucide-subscript"] = "rbxassetid://10734973457",
    ["lucide-sun"] = "rbxassetid://10734974297",
    ["lucide-sun-dim"] = "rbxassetid://10734973645",
    ["lucide-sun-medium"] = "rbxassetid://10734973778",
    ["lucide-sun-moon"] = "rbxassetid://10734973999",
    ["lucide-sun-snow"] = "rbxassetid://10734974130",
    ["lucide-sunrise"] = "rbxassetid://10734974522",
    ["lucide-sunset"] = "rbxassetid://10734974689",
    ["lucide-superscript"] = "rbxassetid://10734974850",
    ["lucide-swiss-franc"] = "rbxassetid://10734975024",
    ["lucide-switch-camera"] = "rbxassetid://10734975214",
    ["lucide-sword"] = "rbxassetid://10734975486",
    ["lucide-swords"] = "rbxassetid://10734975692",
    ["lucide-syringe"] = "rbxassetid://10734975932",
    ["lucide-table"] = "rbxassetid://10734976230",
    ["lucide-table-2"] = "rbxassetid://10734976097",
    ["lucide-tablet"] = "rbxassetid://10734976394",
    ["lucide-tag"] = "rbxassetid://10734976528",
    ["lucide-tags"] = "rbxassetid://10734976739",
    ["lucide-target"] = "rbxassetid://10734977012",
    ["lucide-tent"] = "rbxassetid://10734981750",
    ["lucide-terminal"] = "rbxassetid://10734982144",
    ["lucide-terminal-square"] = "rbxassetid://10734981995",
    ["lucide-text-cursor"] = "rbxassetid://10734982395",
    ["lucide-text-cursor-input"] = "rbxassetid://10734982297",
    ["lucide-thermometer"] = "rbxassetid://10734983134",
    ["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
    ["lucide-thermometer-sun"] = "rbxassetid://10734982771",
    ["lucide-thumbs-down"] = "rbxassetid://10734983359",
    ["lucide-thumbs-up"] = "rbxassetid://10734983629",
    ["lucide-ticket"] = "rbxassetid://10734983868",
    ["lucide-timer"] = "rbxassetid://10734984606",
    ["lucide-timer-off"] = "rbxassetid://10734984138",
    ["lucide-timer-reset"] = "rbxassetid://10734984355",
    ["lucide-toggle-left"] = "rbxassetid://10734984834",
    ["lucide-toggle-right"] = "rbxassetid://10734985040",
    ["lucide-tornado"] = "rbxassetid://10734985247",
    ["lucide-toy-brick"] = "rbxassetid://10747361919",
    ["lucide-train"] = "rbxassetid://10747362105",
    ["lucide-trash"] = "rbxassetid://10747362393",
    ["lucide-trash-2"] = "rbxassetid://10747362241",
    ["lucide-tree-deciduous"] = "rbxassetid://10747362534",
    ["lucide-tree-pine"] = "rbxassetid://10747362748",
    ["lucide-trees"] = "rbxassetid://10747363016",
    ["lucide-trending-down"] = "rbxassetid://10747363205",
    ["lucide-trending-up"] = "rbxassetid://10747363465",
    ["lucide-triangle"] = "rbxassetid://10747363621",
    ["lucide-trophy"] = "rbxassetid://10747363809",
    ["lucide-truck"] = "rbxassetid://10747364031",
    ["lucide-tv"] = "rbxassetid://10747364593",
    ["lucide-tv-2"] = "rbxassetid://10747364302",
    ["lucide-type"] = "rbxassetid://10747364761",
    ["lucide-umbrella"] = "rbxassetid://10747364971",
    ["lucide-underline"] = "rbxassetid://10747365191",
    ["lucide-undo"] = "rbxassetid://10747365484",
    ["lucide-undo-2"] = "rbxassetid://10747365359",
    ["lucide-unlink"] = "rbxassetid://10747365771",
    ["lucide-unlink-2"] = "rbxassetid://10747397871",
    ["lucide-unlock"] = "rbxassetid://10747366027",
    ["lucide-upload"] = "rbxassetid://10747366434",
    ["lucide-upload-cloud"] = "rbxassetid://10747366266",
    ["lucide-usb"] = "rbxassetid://10747366606",
    ["lucide-user"] = "rbxassetid://10747373176",
    ["lucide-user-check"] = "rbxassetid://10747371901",
    ["lucide-user-cog"] = "rbxassetid://10747372167",
    ["lucide-user-minus"] = "rbxassetid://10747372346",
    ["lucide-user-plus"] = "rbxassetid://10747372702",
    ["lucide-user-x"] = "rbxassetid://10747372992",
    ["lucide-users"] = "rbxassetid://10747373426",
    ["lucide-utensils"] = "rbxassetid://10747373821",
    ["lucide-utensils-crossed"] = "rbxassetid://10747373629",
    ["lucide-venetian-mask"] = "rbxassetid://10747374003",
    ["lucide-verified"] = "rbxassetid://10747374131",
    ["lucide-vibrate"] = "rbxassetid://10747374489",
    ["lucide-vibrate-off"] = "rbxassetid://10747374269",
    ["lucide-video"] = "rbxassetid://10747374938",
    ["lucide-video-off"] = "rbxassetid://10747374721",
    ["lucide-view"] = "rbxassetid://10747375132",
    ["lucide-voicemail"] = "rbxassetid://10747375281",
    ["lucide-volume"] = "rbxassetid://10747376008",
    ["lucide-volume-1"] = "rbxassetid://10747375450",
    ["lucide-volume-2"] = "rbxassetid://10747375679",
    ["lucide-volume-x"] = "rbxassetid://10747375880",
    ["lucide-wallet"] = "rbxassetid://10747376205",
    ["lucide-wand"] = "rbxassetid://10747376565",
    ["lucide-wand-2"] = "rbxassetid://10747376349",
    ["lucide-watch"] = "rbxassetid://10747376722",
    ["lucide-waves"] = "rbxassetid://10747376931",
    ["lucide-webcam"] = "rbxassetid://10747381992",
    ["lucide-wifi"] = "rbxassetid://10747382504",
    ["lucide-wifi-off"] = "rbxassetid://10747382268",
    ["lucide-wind"] = "rbxassetid://10747382750",
    ["lucide-wrap-text"] = "rbxassetid://10747383065",
    ["lucide-wrench"] = "rbxassetid://10747383470",
    ["lucide-x"] = "rbxassetid://10747384394",
    ["lucide-x-circle"] = "rbxassetid://10747383819",
    ["lucide-x-octagon"] = "rbxassetid://10747384037",
    ["lucide-x-square"] = "rbxassetid://10747384217",
    ["lucide-zoom-in"] = "rbxassetid://10747384552",
    ["lucide-zoom-out"] = "rbxassetid://10747384679",
}

-- (opcional) fonte externa para atualizar/estender o conjunto. Lida como TEXTO, sem loadstring.
Library.IconsUrl = "https://raw.githubusercontent.com/raelhubfunctions/Rael-hub-libary/refs/heads/main/Icons.lua"
local ICON_CACHE = "AstryxLib/icons.lua"

local function parseIcons(src)
    local n = 0
    for k, v in src:gmatch('%["([^"]+)"%]%s*=%s*"(rbxassetid://%d+)"') do
        RemoteIcons[k] = v
        n = n + 1
    end
    return n
end

--- Baixa e carrega o conjunto de ícones. Usa cache em arquivo se a rede falhar. Retorna a quantidade carregada.
function Library:LoadIcons(url)
    local src
    local ok, res = pcall(function() return game:HttpGet(url or self.IconsUrl) end)
    if ok and type(res) == "string" and #res > 100 then
        src = res
        if type(writefile) == "function" then
            pcall(function()
                if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("AstryxLib") then
                    makefolder("AstryxLib")
                end
                writefile(ICON_CACHE, src)
            end)
        end
    elseif type(readfile) == "function" and type(isfile) == "function" then
        local okc, cached = pcall(function() return isfile(ICON_CACHE) and readfile(ICON_CACHE) end)
        if okc and type(cached) == "string" then src = cached end
    end
    return src and parseIcons(src) or 0
end

--- Aceita "zap" ou "lucide-zap", número ou "rbxassetid://ID"
local function resolveIconId(name)
    if type(name) == "number" then return "rbxassetid://" .. name end
    if type(name) ~= "string" then return nil end
    if name:find("^rbxassetid://") or name:find("^rbxasset://") then return name end
    local bare = name:gsub("^lucide%-", "")
    return RemoteIcons["lucide-" .. bare] or Library.Icons[bare] or Library.Icons[name]
end

function Library:AddIcons(tbl)
    for k, v in pairs(tbl) do self.Icons[k] = v end
end
function Library:GetIcon(name) return resolveIconId(name) end

--- makeIcon(pai, nome, tamanho, corDoTema|Color3, { Position, AnchorPoint, LayoutOrder })
local function makeIcon(parent, name, size, color, props)
    props = props or {}
    local frame = new("Frame", {
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
        Position = props.Position, AnchorPoint = props.AnchorPoint,
        LayoutOrder = props.LayoutOrder or 0, Parent = parent,
    })
    local img = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = frame,
    })
    local cur = color or "Text"
    local obj = { Frame = frame, Image = img }

    local function paint()
        local c = cur
        if type(c) == "string" then c = Theme[c] or Theme.Text end
        img.ImageColor3 = c
    end
    function obj:SetColor(c) cur = c or cur; paint() end
    function obj:SetIcon(n)
        local id = resolveIconId(n)
        if id then
            img.Image = id; img.Visible = true
        else
            img.Visible = false
        end
    end
    obj:SetIcon(name)
    regFn(paint)
    return obj
end

--=====================================================================
--  API DE TEMA
--=====================================================================
--- Library:SetTheme("Midnight")  ou  Library:SetTheme({ Accent = "#ff5577" })  (tabelas são mescladas)
function Library:SetTheme(src)
    local data
    if type(src) == "string" then data = Presets[src] elseif type(src) == "table" then data = src end
    if not data then
        warn("[AstryxLib] tema inválido: " .. tostring(src))
        return false
    end
    loadTheme(data)
    if type(src) == "string" then self.CurrentTheme = src end
    for _, w in ipairs(self.Windows) do applyReg(w._reg) end
    return true
end

function Library:AddTheme(name, data) Presets[name] = preset(data) end

function Library:GetThemes()
    local names = {}
    for k in pairs(Presets) do names[#names + 1] = k end
    table.sort(names)
    return names
end

function Library:Unload()
    for i = #self.Windows, 1, -1 do
        local w = self.Windows[i]
        pcall(function() w:Destroy(true) end)
    end
    self.Windows = {}
    self.Unloaded = true
end

--- Library:SetScale(1.2) — escala de todas as janelas (igual ao astryxlib:SetScale)
function Library:SetScale(n)
    for _, w in ipairs(self.Windows) do w:SetScale(n) end
end

--=====================================================================
--  API ESTILO REDZ (MakeWindow / MakeNotify)
--=====================================================================
--- Library:MakeWindow({ Title = "Hub", SubTitle = "by você", SaveFolder = "meu-hub" })
--  ou  Library:MakeWindow({ "Hub", "by você", "meu-hub" }).
--  SaveFolder define a pasta das configs e liga o salvamento automático (como na Redz).
function Library:MakeWindow(a)
    if type(a) ~= "table" then a = { Title = a } end
    local c = {}
    for k, v in pairs(a) do if type(k) == "string" then c[k] = v end end
    if c.Title == nil then c.Title = a[1] or c.Name end
    if c.Subtitle == nil then c.Subtitle = c.SubTitle or a[2] end
    c.SubTitle = nil
    if c.Title == c.Name then c.Name = nil end -- Name da Redz é o título; aqui Name é o nome do ScreenGui
    local save = c.SaveFolder or a[3]
    if type(save) == "string" and save ~= "" then
        local clean = save:gsub("%.%w+$", ""):gsub("[^%w%-_ ]", "")
        if clean ~= "" and c.ConfigFolder == nil then c.ConfigFolder = "AstryxLib/" .. clean end
        if c.AutoSave == nil then c.AutoSave = true end
    end
    return self:CreateWindow(c)
end

--- converte as opções de notificação da Redz (Title, Description/Content, Time/Delay) para o Notify daqui
function Library._astryxNotify(a)
    if type(a) ~= "table" then return { Content = tostring(a) } end
    local dur = a.Duration or a.Time or a.Delay
    return {
        Title = a.Title or a.Name,
        Content = a.Content or a.Description or a.Text or a.SubContent,
        Type = a.Type, Icon = a.Icon,
        Duration = type(dur) == "number" and dur or nil,
    }
end

--- Library:MakeNotify({ Title, Description, Content, Time }) — usa a janela mais recente
function Library:MakeNotify(a)
    local w = self.Windows[#self.Windows]
    if not w then return end
    return w:Notify(Library._astryxNotify(a))
end

--=====================================================================
--  JANELA
--=====================================================================
function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = {
        Flags = {}, Tabs = {}, _conns = {}, _reg = {}, _setters = {}, _toasts = {},
        _visible = true, _listening = 0, _userScale = 1, _sideOrder = 0,
    }
    Reg = Window._reg
    local function bind() Reg = Window._reg end
    Window._bind = bind

    if cfg.Theme then Library:SetTheme(cfg.Theme) end

    local function connect(signal, fn)
        local c = signal:Connect(fn)
        Window._conns[#Window._conns + 1] = c
        return c
    end
    Window._connect = connect

    local function num(v, d) return type(v) == "number" and v or d end
    local width  = num(cfg.Size and cfg.Size.X, 640)
    local height = num(cfg.Size and cfg.Size.Y, 420)
    local minW   = num(cfg.MinSize and cfg.MinSize.X, 500)
    local minH   = num(cfg.MinSize and cfg.MinSize.Y, 320)
    local HEADER = 52
    local guiName = cfg.Name or "AstryxLibUI"
    local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightAlt -- mesma tecla padrão da Redz
    local showProfile = cfg.ShowProfile ~= false
    local animations = cfg.Animations ~= false
    local notifications = cfg.Notifications ~= false
    local resizable = cfg.Resizable ~= false
    local searchable = cfg.Search ~= false
    local confirmClose = cfg.ConfirmClose ~= false
    local persistUi = cfg.SaveWindow ~= false

    ---------------------------------------------------------------- arquivos (configs + estado da janela)
    local folder = cfg.ConfigFolder or ("AstryxLib/" .. guiName)
    local function fsReady() return type(writefile) == "function" and type(readfile) == "function" end
    local function ensureFolder()
        if type(makefolder) ~= "function" or type(isfolder) ~= "function" then return end
        local path = ""
        for part in folder:gmatch("[^/]+") do
            path = (path == "") and part or (path .. "/" .. part)
            if not isfolder(path) then pcall(makefolder, path) end
        end
    end
    local function readJson(name)
        if not fsReady() then return nil end
        local path = folder .. "/" .. name
        if type(isfile) == "function" and not isfile(path) then return nil end
        local ok, raw = pcall(readfile, path)
        if not ok or type(raw) ~= "string" then return nil end
        local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
        return (ok2 and type(data) == "table") and data or nil
    end
    local function writeRaw(name, text)
        if not fsReady() then return end
        ensureFolder()
        pcall(writefile, folder .. "/" .. name, text)
    end

    -- estado salvo da janela (estilo Redz: tamanho da janela, largura das abas, posição do botão)
    local ui = (persistUi and readJson("_window.dat")) or {}
    if resizable and type(ui.Width) == "number" and type(ui.Height) == "number" then
        width = math.clamp(ui.Width, minW, 1400)
        height = math.clamp(ui.Height, minH, 1000)
    end
    local SIDE_MIN, SIDE_MAX = 135, 250
    local sideW = math.clamp(type(ui.Side) == "number" and ui.Side or 150, SIDE_MIN, SIDE_MAX)

    -- modo translúcido (ideia do WindUI): fundo da janela e das linhas deixam o jogo aparecer por trás
    local MAIN_SOLID, MAIN_GLASS, ROW_GLASS = 0.04, 0.3, 0.35
    if cfg.Transparent ~= nil then
        Window._transparent = cfg.Transparent and true or false
    else
        Window._transparent = ui.Transparent == true
    end

    if cfg.AutoSave ~= nil then
        Window._autoSave = cfg.AutoSave and true or false
    else
        Window._autoSave = ui.AutoSave == true
    end
    if Window._autoSave then Window._autoData = readJson("_autosave.dat") end

    local saveToken = 0
    local saveUi -- definido logo abaixo (precisa do botão flutuante, criado mais adiante)
    saveUi = function()
        if not persistUi or not fsReady() then return end
        saveToken = saveToken + 1
        local mine = saveToken
        task.delay(0.6, function()
            if mine ~= saveToken then return end
            local data = {
                Width = width, Height = height, Side = sideW, AutoSave = Window._autoSave,
                Transparent = Window._transparent,
            }
            local fb = Window.FloatingButton
            if fb and fb.Parent then data.BtnX, data.BtnY = fb.AbsolutePosition.X, fb.AbsolutePosition.Y end
            local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
            if ok then writeRaw("_window.dat", json) end
        end)
    end

    local function getParent()
        local ok, h = pcall(function() return gethui and gethui() end)
        if ok and h then return h end
        return LocalPlayer:WaitForChild("PlayerGui")
    end
    local parentGui = getParent()
    local old = parentGui:FindFirstChild(guiName)
    if old then old:Destroy() end

    local gui = new("ScreenGui", {
        Name = guiName, ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = num(cfg.DisplayOrder, 100),
    })
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    gui.Parent = parentGui
    Window.Gui = gui

    local main = new("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height), BackgroundTransparency = Window._transparent and MAIN_GLASS or MAIN_SOLID,
        BorderSizePixel = 0, ClipsDescendants = true,
        Theme = { BackgroundColor3 = "Bg" }, Parent = gui,
    }, {
        corner(16), stroke(0.88),
        -- degradê vertical bem sutil: dá profundidade sem mudar a cor do tema
        new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(224, 224, 224)) }),
    })
    Window.Main = main

    local uiScale = new("UIScale", { Parent = main })
    local function baseScale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local fit = math.clamp(math.min(vp.X / (width + 60), vp.Y / (height + 60)), 0.5, 1)
        return fit * Window._userScale
    end
    uiScale.Scale = baseScale()

    do -- reajusta a escala quando a tela muda
        local camConn
        local function hookCamera()
            if camConn then camConn:Disconnect() end
            local cam = workspace.CurrentCamera
            if cam then
                camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                    if Window._visible then uiScale.Scale = baseScale() end
                end)
                Window._conns[#Window._conns + 1] = camConn
            end
        end
        hookCamera()
        connect(workspace:GetPropertyChangedSignal("CurrentCamera"), hookCamera)
    end

    ---------------------------------------------------------------- header
    local header = new("Frame", {
        Name = "TopBar", Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Parent = main,
    })
    Window.TopBar = header -- igual à "Top Bar" da Redz: logo, título, subtítulo, pesquisa e botões – / X
    new("Frame", {
        Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = OUTLINE_T, BorderSizePixel = 0,
        Theme = { BackgroundColor3 = "Outline" }, Parent = header,
    })
    -- realce na cor do tema sob o cabeçalho (some suavemente para a direita)
    new("Frame", {
        Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(0.5, 0, 0, 1), BorderSizePixel = 0,
        Theme = { BackgroundColor3 = "Accent" }, Parent = header,
    }, {
        new("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
        }),
    })
    local logoBox = new("Frame", {
        Position = UDim2.new(0, 16, 0.5, -16), Size = UDim2.fromOffset(32, 32),
        Theme = { BackgroundColor3 = "Element" }, Parent = header,
    }, { corner(9), stroke(OUTLINE_T) })
    makeIcon(logoBox, cfg.Icon or "droplets", 18, "AccentText", { Position = UDim2.new(0.5, -9, 0.5, -9) })

    local titleLabel = label(header, {
        Position = UDim2.new(0, 58, 0, 9), Size = UDim2.new(1, -330, 0, 18),
        Text = cfg.Title or "Window", TextSize = 15, Font = Enum.Font.GothamBold,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local subtitleLabel = label(header, {
        Position = UDim2.new(0, 58, 0, 28), Size = UDim2.new(1, -330, 0, 14),
        Text = cfg.Subtitle or "", Color = "SubText", TextSize = 11, Font = Enum.Font.Gotham,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    function Window:SetTitle(t) titleLabel.Text = tostring(t) end
    function Window:SetSubtitle(t) subtitleLabel.Text = tostring(t) end
    --- Window:Set("Título", "Subtítulo")  (igual ao Window:Set da Redz)
    function Window:Set(t, s)
        if t ~= nil then Window:SetTitle(t) end
        if s ~= nil then Window:SetSubtitle(s) end
    end

    local function headerButton(iconName, xOffset, hoverKey)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, xOffset, 0.5, -15),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
            Theme = { BackgroundColor3 = "Outline" }, Parent = header,
        }, { corner(8) })
        local ic = makeIcon(b, iconName, 16, "SubText", { Position = UDim2.new(0.5, -8, 0.5, -8) })
        b.MouseEnter:Connect(function()
            tween(b, 0.15, { BackgroundTransparency = 0.92 }); ic:SetColor(hoverKey or "Text")
        end)
        b.MouseLeave:Connect(function()
            tween(b, 0.15, { BackgroundTransparency = 1 }); ic:SetColor("SubText")
        end)
        return b, ic
    end
    local closeBtn = headerButton("x", -42, "Danger")
    local minBtn, minIcon = headerButton("minus", -76)

    -- pesquisa de elementos
    local searchBox, searchIcon
    if searchable then
        searchBox = new("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -88, 0.5, 0),
            Size = UDim2.fromOffset(150, 28), Font = Enum.Font.Gotham, TextSize = 12, Text = "",
            PlaceholderText = "Pesquisar...", ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Theme = { BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
            Parent = header,
        }, { corner(8), stroke(OUTLINE_T), pad(28, 0, 8, 0) })
        focusRing(searchBox)
        searchIcon = makeIcon(header, "search", 14, "SubText", { Position = UDim2.new(1, -229, 0.5, -7) })
    end
    local function layoutHeader()
        if searchBox then
            searchBox.Visible = width >= 520
            searchIcon.Frame.Visible = searchBox.Visible
        end
    end
    layoutHeader()

    do -- arrastar a janela (limitada à tela)
        local startMouse, startPos
        dragInput(header,
            function(input) startMouse, startPos = input.Position, main.Position end,
            function(pos)
                local s = uiScale.Scale
                local vp = gui.AbsoluteSize
                local lx, ly = (vp.X / 2 - 80) / s, (vp.Y / 2 - 30) / s
                local dx, dy = (pos.X - startMouse.X) / s, (pos.Y - startMouse.Y) / s
                main.Position = UDim2.new(
                    startPos.X.Scale, math.clamp(startPos.X.Offset + dx, -lx, lx),
                    startPos.Y.Scale, math.clamp(startPos.Y.Offset + dy, -ly, ly))
            end)
    end

    ---------------------------------------------------------------- corpo
    local body = new("Frame", {
        Position = UDim2.new(0, 0, 0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER),
        BackgroundTransparency = 1, Parent = main,
    })
    local sidebar = new("Frame", {
        Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(0, sideW, 1, -40),
        BackgroundTransparency = 1, Parent = body,
    })
    local tabList = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, showProfile and -54 or 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sidebar,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local pages = new("Frame", {
        Position = UDim2.new(0, sideW + 20, 0, 10), Size = UDim2.new(1, -(sideW + 30), 1, -40),
        BackgroundTransparency = 1, Parent = body,
    })

    -- alça para ajustar a largura da coluna de abas (estilo Redz: 135–250 px, lembrada entre execuções)
    local sideGrip
    local function applySide()
        sidebar.Size = UDim2.new(0, sideW, 1, -40)
        pages.Position = UDim2.new(0, sideW + 20, 0, 10)
        pages.Size = UDim2.new(1, -(sideW + 30), 1, -40)
        if sideGrip then sideGrip.Position = UDim2.new(0, sideW + 10, 0, 10) end
    end
    if resizable then
        sideGrip = new("TextButton", {
            Name = "SideResize", Position = UDim2.new(0, sideW + 10, 0, 10), Size = UDim2.new(0, 10, 1, -40),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5, Parent = body,
        })
        local pill = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(2, 28),
            BackgroundTransparency = 0.85, BorderSizePixel = 0, Theme = { BackgroundColor3 = "SubText" }, Parent = sideGrip,
        }, { corner(1) })
        local sideDrag, sx, sw0 = false, 0, sideW
        sideGrip.MouseEnter:Connect(function() if not sideDrag then tween(pill, 0.15, { BackgroundTransparency = 0.5 }) end end)
        sideGrip.MouseLeave:Connect(function() if not sideDrag then tween(pill, 0.15, { BackgroundTransparency = 0.85 }) end end)
        dragInput(sideGrip,
            function(input)
                sideDrag, sx, sw0 = true, input.Position.X, sideW
                tween(pill, 0.1, { BackgroundTransparency = 0.25 })
            end,
            function(pos)
                local maxW = math.max(SIDE_MIN, math.min(SIDE_MAX, width - 300))
                sideW = math.clamp(sw0 + (pos.X - sx) / (uiScale and uiScale.Scale or 1), SIDE_MIN, maxW)
                applySide()
            end,
            function()
                sideDrag = false
                tween(pill, 0.15, { BackgroundTransparency = 0.85 })
                saveUi()
            end)
    end

    -- rodapé
    local footer = new("Frame", {
        Position = UDim2.new(0, 14, 1, -26), Size = UDim2.new(1, -50, 0, 18),
        BackgroundTransparency = 1, Parent = body,
    })
    local footerLeft = label(footer, {
        Size = UDim2.new(0.6, 0, 1, 0), Text = "", Color = "SubText", TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local footerRight = label(footer, {
        Position = UDim2.fromScale(0.6, 0), Size = UDim2.fromScale(0.4, 1), Text = "",
        Color = "SubText", TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Right,
    })
    function Window:SetFooter(left, right)
        if left ~= nil then footerLeft.Text = tostring(left) end
        if right ~= nil then footerRight.Text = tostring(right) end
    end

    if showProfile then
        local profile = new("Frame", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 46), Theme = { BackgroundColor3 = "Element" }, Parent = sidebar,
        }, { corner(12), stroke(OUTLINE_T) })
        local av = new("ImageLabel", {
            Position = UDim2.new(0, 7, 0.5, -16), Size = UDim2.fromOffset(32, 32),
            Theme = { BackgroundColor3 = "Bg" }, Parent = profile,
        }, { corner(16) })
        task.spawn(function()
            local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            if ok and av.Parent then av.Image = img end
        end)
        label(profile, {
            Position = UDim2.new(0, 46, 0, 7), Size = UDim2.new(1, -52, 0, 16),
            Text = LocalPlayer.DisplayName, TextSize = 12, Font = Enum.Font.GothamBold,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        label(profile, {
            Position = UDim2.new(0, 46, 0, 24), Size = UDim2.new(1, -52, 0, 14),
            Text = "@" .. LocalPlayer.Name, Color = "SubText", TextSize = 10, Font = Enum.Font.Gotham,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        -- indicador de "online" no canto do avatar
        new("Frame", {
            Position = UDim2.new(0, 30, 0.5, 5), Size = UDim2.fromOffset(10, 10), ZIndex = 3,
            BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = profile,
        }, { corner(5), new("UIStroke", { Thickness = 2, Theme = { Color = "Element" } }) })
    end

    -- alça de redimensionar
    local grip
    if resizable then
        grip = new("TextButton", {
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -3), Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 30, Parent = main,
        })
        for _, p in ipairs({ { 13, 13 }, { 13, 7 }, { 7, 13 } }) do
            new("Frame", {
                Position = UDim2.fromOffset(p[1], p[2]), Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 0.55,
                Theme = { BackgroundColor3 = "SubText" }, Parent = grip,
            }, { corner(1) })
        end
        local sw, sh, sm, sp
        dragInput(grip,
            function(input) sw, sh, sm, sp = width, height, input.Position, main.Position end,
            function(pos)
                local s = uiScale.Scale
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
                local nw = math.clamp(sw + (pos.X - sm.X) / s, minW, math.max(minW, vp.X / s - 20))
                local nh = math.clamp(sh + (pos.Y - sm.Y) / s, minH, math.max(minH, vp.Y / s - 20))
                width, height = nw, nh
                main.Size = UDim2.fromOffset(nw, nh)
                -- mantém o canto superior esquerdo parado (a janela é ancorada no centro)
                main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + (nw - sw) / 2, sp.Y.Scale, sp.Y.Offset + (nh - sh) / 2)
                layoutHeader()
            end,
            function() saveUi() end)
    end

    ---------------------------------------------------------------- tooltip
    local tip = new("Frame", {
        Name = "Tooltip", Visible = false, AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0), ZIndex = 100,
        Theme = { BackgroundColor3 = "Panel" }, Parent = gui,
    }, { corner(8), stroke(0.8), pad(9, 6) })
    local tipLabel = label(tip, {
        AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), Text = "",
        TextSize = 12, Font = Enum.Font.Gotham, TextWrapped = true,
    })
    new("UISizeConstraint", { MaxSize = Vector2.new(240, 600), Parent = tipLabel })

    local tipToken = 0
    local function placeTip()
        local m = UserInputService:GetMouseLocation()
        local vp = gui.AbsoluteSize
        local x, y = m.X + 14, m.Y + 18
        if x + tip.AbsoluteSize.X > vp.X - 8 then x = m.X - tip.AbsoluteSize.X - 10 end
        if y + tip.AbsoluteSize.Y > vp.Y - 8 then y = m.Y - tip.AbsoluteSize.Y - 10 end
        tip.Position = UDim2.fromOffset(x, y)
    end
    connect(UserInputService.InputChanged, function(i)
        if tip.Visible and i.UserInputType == Enum.UserInputType.MouseMovement then placeTip() end
    end)
    function Window._tooltip(inst, text)
        if type(text) ~= "string" or text == "" then return end
        inst.MouseEnter:Connect(function()
            tipToken = tipToken + 1
            local mine = tipToken
            task.delay(0.45, function()
                if mine == tipToken and not Window._destroyed and Window._visible then
                    tipLabel.Text = text
                    tip.Visible = true
                    placeTip()
                end
            end)
        end)
        inst.MouseLeave:Connect(function()
            tipToken = tipToken + 1
            tip.Visible = false
        end)
    end

    ---------------------------------------------------------------- notificações
    local toastHolder = new("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(300, 520), BackgroundTransparency = 1, Parent = gui,
    }, {
        new("UIListLayout", {
            Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local ToastStyle = {
        error   = { "Danger",  "circle-alert" },
        success = { "Success", "circle-check" },
        warn    = { "Warn",    "triangle-alert" },
        info    = { "Info",    "info" },
    }
    local toastSeq = 0

    --- Window:Notify("texto", "success")  ou  Window:Notify({ Title, Content, Type, Duration, Icon })
    --  Duration = 0 → fica até ser clicada. Retorna { Dismiss = function }.
    function Window:Notify(a, b)
        if not notifications or Window._destroyed then return end
        bind()
        local n = type(a) == "table" and a or { Content = a, Type = b }
        local style = ToastStyle[n.Type or "info"] or ToastStyle.info
        local hasTitle = n.Title ~= nil and n.Title ~= ""
        local content = tostring(n.Content or "")
        local W, textW = 300, 300 - 76 -- sobra espaço à direita para o botão de fechar
        local csize = hasTitle and 12 or 13
        local cfont = hasTitle and Enum.Font.Gotham or Enum.Font.GothamMedium
        local contentH = 0
        if content ~= "" then
            contentH = TextService:GetTextSize(content, csize, cfont, Vector2.new(textW, 10000)).Y
        end
        local height = math.max(46, 24 + (hasTitle and 16 or 0) + ((hasTitle and contentH > 0) and 4 or 0) + contentH)

        toastSeq = toastSeq + 1
        local wrapper = new("Frame", {
            Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1,
            LayoutOrder = toastSeq, Parent = toastHolder,
        })
        local toastStroke = stroke(1)
        local toast = new("CanvasGroup", {
            Position = UDim2.new(1, 40, 0, 0), Size = UDim2.fromScale(1, 1), GroupTransparency = 1,
            Theme = { BackgroundColor3 = "Panel" }, Parent = wrapper,
        }, { corner(12), toastStroke })
        -- faixa lateral colorida pelo tipo (versão "Text" da cor = legível sobre o painel escuro)
        new("Frame", {
            Size = UDim2.new(0, 3, 1, 0), BorderSizePixel = 0,
            Theme = { BackgroundColor3 = style[1] .. "Text" }, Parent = toast,
        })
        makeIcon(toast, n.Icon or style[2], 18, style[1] .. "Text", { Position = UDim2.new(0, 14, 0, 14) })
        local closeIcon = makeIcon(toast, "x", 14, "SubText",
            { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12) })
        local y = 12
        if hasTitle then
            label(toast, {
                Position = UDim2.new(0, 42, 0, y), Size = UDim2.new(1, -72, 0, 16), Text = tostring(n.Title),
                Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
            })
            y = y + 20
        end
        if content ~= "" then
            label(toast, {
                Position = UDim2.new(0, 42, 0, hasTitle and y or 0), Size = UDim2.new(1, -72, 0, hasTitle and contentH or height),
                Text = content, TextSize = csize, Font = cfont, TextWrapped = true,
                Color = hasTitle and "SubText" or "Text",
                TextYAlignment = hasTitle and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            })
        end
        local dur = n.Duration == nil and 3.2 or n.Duration
        if dur > 0 then
            local bar = new("Frame", {
                Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 0.35,
                BorderSizePixel = 0, Theme = { BackgroundColor3 = style[1] .. "Text" }, Parent = toast,
            })
            tween(bar, dur, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
        end

        local handle = {}
        local dead = false
        local function dismiss()
            if dead then return end
            dead = true
            for i, h in ipairs(Window._toasts) do
                if h == handle then table.remove(Window._toasts, i) break end
            end
            if not wrapper.Parent then return end
            tween(toast, 0.25, { Position = UDim2.new(1, 40, 0, 0), GroupTransparency = 1 })
            tween(toastStroke, 0.2, { Transparency = 1 })
            task.wait(0.22)
            if not wrapper.Parent then return end
            tween(wrapper, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
            task.wait(0.2)
            if wrapper.Parent then wrapper:Destroy() end
        end
        handle.Dismiss = dismiss
        Window._toasts[#Window._toasts + 1] = handle

        local click = new("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = toast,
        })
        click.MouseButton1Click:Connect(dismiss)
        click.MouseEnter:Connect(function() closeIcon:SetColor("Text") end)
        click.MouseLeave:Connect(function() closeIcon:SetColor("SubText") end)

        tween(toast, animations and 0.3 or 0, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 })
        tween(toastStroke, 0.3, { Transparency = 0.85 })
        if dur > 0 then task.delay(dur, dismiss) end
        while #Window._toasts > 5 do
            local oldest = table.remove(Window._toasts, 1)
            task.spawn(oldest.Dismiss)
        end
        return handle
    end

    function Window:ClearNotifications()
        for i = #Window._toasts, 1, -1 do
            local h = Window._toasts[i]
            task.spawn(h.Dismiss)
        end
    end

    ---------------------------------------------------------------- diálogo modal
    -- Painéis em CanvasGroup: a UIStroke do próprio CanvasGroup NÃO acompanha o GroupTransparency,
    -- então ela é animada manualmente junto (senão a borda "vaza" durante o fade).
    local function popIn(group, st, sc)
        tween(group, 0.2, { GroupTransparency = 0 })
        tween(st, 0.2, { Transparency = 0.85 })
        tween(sc, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
    end
    local function popOut(group, st, sc)
        tween(group, 0.15, { GroupTransparency = 1 })
        tween(st, 0.15, { Transparency = 1 })
        tween(sc, 0.15, { Scale = 0.94 })
    end

    --- Window:Dialog({ Title, Content, Dismissable, Buttons = { { Title, Style = "primary"|"danger", Callback } } })
    function Window:Dialog(d)
        bind()
        d = d or {}
        -- formato da Redz: { Title, Text, Options = { { "Confirm", função }, { "Cancel" } } }
        if d.Options and not d.Buttons then
            local btns = {}
            for i, o in ipairs(d.Options) do
                local t = type(o) == "table" and (o.Title or o.Name or o[1]) or o
                local cb = type(o) == "table" and (o.Callback or o[2]) or nil
                btns[i] = { Title = tostring(t), Callback = cb, Style = (i == 1 and #d.Options > 1) and "primary" or nil }
            end
            d = { Title = d.Title, Content = d.Content or d.Text, Buttons = btns, Dismissable = d.Dismissable }
        elseif d.Text and not d.Content then
            d.Content = d.Text
        end
        -- o diálogo vive dentro da janela: se ela estiver recolhida, expande antes
        if Window._collapsed and Window.MinimizeBtn then Window:MinimizeBtn(false) end
        local overlay = new("TextButton", {
            Name = "Dialog", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 50, Parent = main,
        }, { corner(16) })
        local boxStroke = stroke(1)
        local box = new("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(310, 0), AutomaticSize = Enum.AutomaticSize.Y, Active = true,
            GroupTransparency = 1, Theme = { BackgroundColor3 = "Panel" }, Parent = overlay,
        }, { corner(14), boxStroke, pad(18, 16), new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
        local sc = new("UIScale", { Scale = 0.92, Parent = box })

        label(box, {
            Size = UDim2.new(1, 0, 0, 18), Text = tostring(d.Title or "Aviso"), TextSize = 15,
            Font = Enum.Font.GothamBold, LayoutOrder = 1,
        })
        if d.Content and d.Content ~= "" then
            label(box, {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(d.Content),
                Color = "SubText", TextSize = 12, Font = Enum.Font.Gotham, TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
            })
        end
        local btnRow = new("Frame", {
            Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3, Parent = box,
        }, {
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
                HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
            }),
        })

        local closed = false
        local function close()
            if closed then return end
            closed = true
            popOut(box, boxStroke, sc)
            tween(overlay, 0.15, { BackgroundTransparency = 1 })
            task.delay(0.17, function() overlay:Destroy() end)
        end

        for i, b in ipairs(d.Buttons or { { Title = "OK", Style = "primary" } }) do
            local style = b.Style
            local bg = (style == "primary" and "Accent") or (style == "danger" and "Danger") or "Element"
            -- texto com contraste garantido sobre o fundo preenchido (branco ou quase preto, conforme a cor)
            local fg = (style == "primary" and "OnAccent") or (style == "danger" and "OnDanger") or "Text"
            local btn = new("TextButton", {
                Size = UDim2.new(0, 92, 1, 0), AutoButtonColor = false, Text = "", LayoutOrder = i,
                Theme = { BackgroundColor3 = bg }, Parent = btnRow,
            }, { corner(8), (not style) and stroke(OUTLINE_T) or nil })
            label(btn, {
                Size = UDim2.fromScale(1, 1), Text = tostring(b.Title or "OK"), TextSize = 12, Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Center, Color = fg,
            })
            btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundTransparency = style and 0.12 or 0.3 }) end)
            btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundTransparency = 0 }) end)
            btn.MouseButton1Click:Connect(function()
                close()
                safe(b.Callback)
            end)
        end
        overlay.MouseButton1Click:Connect(function() if d.Dismissable ~= false then close() end end)

        tween(overlay, 0.2, { BackgroundTransparency = 0.45 })
        popIn(box, boxStroke, sc)
        return { Close = close }
    end

    ---------------------------------------------------------------- pesquisa
    local activeTab
    local function applySearch()
        if not activeTab then return end
        local q = searchBox and searchBox.Text:lower() or ""
        local matches = 0
        for _, it in ipairs(activeTab._items) do
            local show = true
            if q ~= "" then show = (not it.deco) and it.text:find(q, 1, true) ~= nil end
            it.row.Visible = show and not it.hidden
            if it.row.Visible and not it.deco then matches = matches + 1 end
        end
        if activeTab._empty then activeTab._empty.Visible = (q ~= "" and matches == 0) end
        if activeTab._emptyState then activeTab._emptyState.Visible = (q == "" and #activeTab._items == 0) end
    end
    if searchBox then connect(searchBox:GetPropertyChangedSignal("Text"), applySearch) end
    Window._applySearch = applySearch

    ---------------------------------------------------------------- abas
    local function paintTab(t, animate)
        local on = (activeTab == t)
        local tm = animate and 0.18 or 0
        local wasVisible = t.Page.Visible
        t.Page.Visible = on
        -- aba ativa: fundo com um toque da cor do tema; inativa: realce branco neutro no hover
        t._btn.BackgroundColor3 = on and Theme.Accent or Theme.Outline
        tween(t._btn, tm, { BackgroundTransparency = on and 0.84 or 1 })
        tween(t._bar, tm, { BackgroundTransparency = on and 0 or 1 })
        t._label.TextColor3 = on and Theme.Text or Theme.SubText
        t._icon:SetColor(on and "AccentText" or "SubText")
        -- transição de página: o conteúdo desliza de leve ao trocar de aba
        if on and animate and not wasVisible and animations then
            t.Page.Position = UDim2.fromOffset(0, 10)
            tween(t.Page, 0.22, { Position = UDim2.fromOffset(0, 0) })
        else
            t.Page.Position = UDim2.fromOffset(0, 0)
        end
    end

    function Window:SelectTab(tab)
        if type(tab) == "number" then
            tab = Window.Tabs[tab]
        elseif type(tab) == "string" then
            for _, t in ipairs(Window.Tabs) do
                if t.Title == tab then tab = t; break end
            end
        end
        if type(tab) ~= "table" then return end
        activeTab = tab
        for _, t in ipairs(Window.Tabs) do paintTab(t, true) end
        applySearch()
    end

    --- Separador/rótulo na barra lateral entre abas
    function Window:Separator(text)
        bind()
        Window._sideOrder = Window._sideOrder + 1
        local l = label(tabList, {
            Size = UDim2.new(1, 0, 0, text and 24 or 10), Text = text and tostring(text):upper() or "",
            Color = "SubText", TextSize = 10, TextTransparency = 0.25, LayoutOrder = Window._sideOrder,
            TextYAlignment = Enum.TextYAlignment.Bottom,
        })
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 4), Parent = l })
        return l
    end

    function Window:Tab(tcfg)
        if type(tcfg) == "string" then tcfg = { Title = tcfg } end
        tcfg = tcfg or {}
        bind()
        local Tab = { Window = Window, Title = tcfg.Title or "Tab", _order = 0, _items = {} }
        Window._sideOrder = Window._sideOrder + 1

        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
            LayoutOrder = Window._sideOrder, Theme = { BackgroundColor3 = "Outline" }, Parent = tabList,
        }, { corner(10) })
        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(3, 16),
            BackgroundTransparency = 1, BorderSizePixel = 0, Theme = { BackgroundColor3 = "AccentText" }, Parent = btn,
        }, { corner(2) })
        local ic = makeIcon(btn, tcfg.Icon, 16, "SubText", { Position = UDim2.new(0, 14, 0.5, -8) })
        local lbl = label(btn, {
            Position = UDim2.new(0, tcfg.Icon and 40 or 16, 0, 0), Size = UDim2.new(1, -44, 1, 0),
            Text = Tab.Title, Color = "SubText", TextTruncate = Enum.TextTruncate.AtEnd,
        })
        btn.MouseEnter:Connect(function()
            if activeTab ~= Tab then tween(btn, 0.15, { BackgroundTransparency = 0.96 }) end
        end)
        btn.MouseLeave:Connect(function()
            if activeTab ~= Tab then tween(btn, 0.15, { BackgroundTransparency = 1 }) end
        end)
        btn.MouseButton1Click:Connect(function() Window:SelectTab(Tab) end)

        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
            Visible = false, Theme = { ScrollBarImageColor3 = "SubText" }, Parent = pages,
        }, {
            new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
            pad(1, 1, 7, 8),
        })

        Tab.Page, Tab._btn, Tab._bar, Tab._label, Tab._icon = page, btn, bar, lbl, ic

        -- estado vazio da pesquisa (aparece só quando a busca não encontra nada nesta aba)
        Tab._empty = label(page, {
            Size = UDim2.new(1, 0, 0, 64), Text = "Nenhum resultado encontrado", Color = "SubText", TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1000000, Visible = false,
        })

        -- aba sem nenhum elemento: placeholder amigável (some assim que o primeiro elemento é criado)
        Tab._emptyState = new("Frame", {
            Name = "EmptyState", Size = UDim2.new(1, 0, 0, 170), BackgroundTransparency = 1,
            LayoutOrder = 999999, Parent = page,
        }, {
            new("UIListLayout", {
                Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
            }),
        })
        makeIcon(Tab._emptyState, "inbox", 36, "SubText", { LayoutOrder = 1 }).Image.ImageTransparency = 0.45
        label(Tab._emptyState, {
            Size = UDim2.new(1, 0, 0, 18), Text = "Esta aba está vazia", Color = "SubText", TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2,
        })
        Window.Tabs[#Window.Tabs + 1] = Tab
        if #Window.Tabs == 1 then Window:SelectTab(Tab) else paintTab(Tab, false) end
        regFn(function() paintTab(Tab, false) end)

        function Tab:Select() Window:SelectTab(Tab) end

        ------------------------------------------------------------ base de elementos
        local function nextOrder()
            Tab._order = Tab._order + 1
            return Tab._order
        end

        local function makeRow(h)
            return new("Frame", {
                Size = UDim2.new(1, 0, 0, h), LayoutOrder = nextOrder(),
                BackgroundTransparency = Window._transparent and ROW_GLASS or 0,
                Theme = { BackgroundColor3 = "Element" }, Parent = page,
            }, { corner(12), stroke(OUTLINE_T) })
        end

        local function register(row, title, desc, deco)
            local item = { row = row, title = title or "", desc = desc or "", deco = deco, hidden = false }
            item.text = (item.title .. " " .. item.desc):lower()
            Tab._items[#Tab._items + 1] = item
            if Tab._emptyState then Tab._emptyState.Visible = false end
            return item
        end

        -- título + descrição (uma linha cada; o texto completo aparece no Tooltip)
        local function rowText(row, ecfg, left, right, hasDesc)
            local title = label(row, {
                Position = UDim2.new(0, left, 0, hasDesc and 10 or 0),
                Size = UDim2.new(1, -(left + right), 0, hasDesc and 16 or 42),
                Text = tostring(ecfg.Title or ""), Color = ecfg.Danger and "Danger" or "Text",
                Font = hasDesc and Enum.Font.GothamBold or Enum.Font.GothamMedium,
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local desc
            if hasDesc then
                desc = label(row, {
                    Position = UDim2.new(0, left, 0, 28), Size = UDim2.new(1, -(left + right), 0, 14),
                    Text = tostring(ecfg.Desc), Color = "SubText", TextSize = 11, Font = Enum.Font.Gotham,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
            end
            return title, desc
        end

        -- linha padrão: ícone + título/descrição; rightPad reserva espaço para o controle da direita
        local function buildRow(ecfg, rightPad)
            local hasDesc = ecfg.Desc ~= nil and ecfg.Desc ~= ""
            local row = makeRow(hasDesc and 56 or 42)
            local icon
            if ecfg.Icon then
                icon = makeIcon(row, ecfg.Icon, 16, ecfg.Danger and "Danger" or "SubText", { Position = UDim2.new(0, 14, 0.5, -8) })
            end
            local title, desc = rowText(row, ecfg, ecfg.Icon and 44 or 14, rightPad, hasDesc)
            local item = register(row, ecfg.Title, ecfg.Desc)
            return row, title, desc, item, icon
        end

        local function baseObject(ecfg, row, title, desc, item, cons)
            local obj = { Row = row }
            local function retext() item.text = (item.title .. " " .. item.desc):lower() end
            function obj:SetTitle(t) t = tostring(t); title.Text = t; item.title = t; retext() end
            function obj:SetDesc(t)
                if desc then desc.Text = tostring(t); item.desc = tostring(t); retext() end
            end
            function obj:SetVisible(v) item.hidden = not v; row.Visible = v; applySearch() end
            local lock
            function obj:SetLocked(v)
                if v and not lock then
                    bind()
                    lock = new("Frame", {
                        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.45, ZIndex = 30, Active = true,
                        Theme = { BackgroundColor3 = "Bg" }, Parent = row,
                    }, { corner(12) })
                    -- cadeado no canto: deixa claro que o elemento está bloqueado (como no WindUI)
                    local li = makeIcon(lock, "lock", 16, "SubText",
                        { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0) })
                    li.Frame.ZIndex = 31
                    li.Image.ZIndex = 31
                elseif not v and lock then
                    lock:Destroy(); lock = nil
                end
            end
            function obj:Destroy()
                for _, c in ipairs(cons or {}) do c:Disconnect() end
                for i, it in ipairs(Tab._items) do
                    if it == item then table.remove(Tab._items, i) break end
                end
                row:Destroy()
                if Tab._emptyState then Tab._emptyState.Visible = #Tab._items == 0 end
            end
            if ecfg.Tooltip then Window._tooltip(row, ecfg.Tooltip) end
            return obj
        end

        -- conexão global que morre junto com o elemento
        local function econnect(cons, signal, fn)
            local c = connect(signal, fn)
            cons[#cons + 1] = c
            return c
        end

        -- registra o elemento em Flags / configs
        local function flagged(ecfg, value, setter)
            if not ecfg.Flag then return end
            Window.Flags[ecfg.Flag] = value
            Window._setters[ecfg.Flag] = setter
            -- salvamento automático (estilo Redz): restaura o último valor ao criar o elemento
            local saved = Window._autoData and Window._autoData[ecfg.Flag]
            if saved ~= nil then
                Window._restoring = true
                pcall(setter, saved)
                Window._restoring = false
            end
        end

        -- hover padrão de linha
        local function rowHover(row, hit)
            hit.MouseEnter:Connect(function() tween(row, 0.15, { BackgroundColor3 = Theme.ElementHover }) end)
            hit.MouseLeave:Connect(function() tween(row, 0.15, { BackgroundColor3 = Theme.Element }) end)
        end

        ------------------------------------------------------------ Section / Divider / Label / Paragraph
        -- cabeçalho de seção: barrinha na cor do tema + título + linha fina que preenche o resto
        function Tab:Section(text)
            local holder = new("Frame", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = page,
            })
            new("Frame", {
                AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, -4), Size = UDim2.fromOffset(3, 12),
                BorderSizePixel = 0, Theme = { BackgroundColor3 = "AccentText" }, Parent = holder,
            }, { corner(2) })
            local l = label(holder, {
                Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 0, 1, -2), Text = "", Font = Enum.Font.GothamBold,
                TextSize = 12, Color = "SubText", TextYAlignment = Enum.TextYAlignment.Bottom,
            })
            local line = new("Frame", {
                BorderSizePixel = 0, BackgroundTransparency = OUTLINE_T, Theme = { BackgroundColor3 = "Outline" }, Parent = holder,
            })
            local function setText(t)
                t = tostring(t or "")
                l.Text = t
                local w = 0
                if t ~= "" then
                    w = math.ceil(TextService:GetTextSize(t, 12, Enum.Font.GothamBold, Vector2.new(1000, 20)).X) + 2
                end
                l.Size = UDim2.new(0, w, 1, -2)
                local startX = 12 + w + 10
                line.Position = UDim2.new(0, startX, 1, -10)
                line.Size = UDim2.new(1, -startX, 0, 1)
                line.Visible = t ~= "" and w < 360
            end
            setText(text)
            register(holder, text, "", true)
            return { SetText = function(_, t) setText(t) end, Destroy = function() holder:Destroy() end }
        end

        function Tab:Divider()
            local holder = new("Frame", {
                Size = UDim2.new(1, 0, 0, 10), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = page,
            })
            new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1),
                BackgroundTransparency = OUTLINE_T, BorderSizePixel = 0,
                Theme = { BackgroundColor3 = "Outline" }, Parent = holder,
            })
            register(holder, "", "", true)
            return { Destroy = function() holder:Destroy() end }
        end

        function Tab:Label(text, color)
            if type(text) == "table" then text, color = text.Text or text.Title, text.Color end
            local row = makeRow(34)
            row.AutomaticSize = Enum.AutomaticSize.Y
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
                PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), Parent = row,
            })
            local l = label(row, {
                Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(text or ""),
                Color = color or "SubText", TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
            })
            local item = register(row, text, "")
            return {
                Row = row,
                SetText = function(_, t) l.Text = tostring(t); item.title = tostring(t); item.text = item.title:lower() end,
                SetColor = function(_, k) l.TextColor3 = Theme[k] or Theme.SubText end,
                SetVisible = function(_, v) item.hidden = not v; row.Visible = v; applySearch() end,
                Destroy = function() row:Destroy() end,
            }
        end

        function Tab:Paragraph(ecfg)
            if type(ecfg) == "string" then ecfg = { Content = ecfg } end
            ecfg = ecfg or {}
            local row = makeRow(0)
            row.AutomaticSize = Enum.AutomaticSize.Y
            row.Size = UDim2.new(1, 0, 0, 0)
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
                PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), Parent = row,
            })
            new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row })
            local t = label(row, {
                Size = UDim2.new(1, 0, 0, 16), Text = tostring(ecfg.Title or ""), Font = Enum.Font.GothamBold,
                LayoutOrder = 1, Visible = (ecfg.Title ~= nil and ecfg.Title ~= ""),
            })
            local d = label(row, {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                Text = tostring(ecfg.Content or ecfg.Desc or ""), Color = "SubText", TextSize = 12,
                Font = Enum.Font.Gotham, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
            })
            local item = register(row, ecfg.Title, ecfg.Content or ecfg.Desc)
            return {
                Row = row,
                SetTitle = function(_, v) t.Text = tostring(v); t.Visible = v ~= nil and v ~= ""; item.title = tostring(v) end,
                SetContent = function(_, v) d.Text = tostring(v); item.desc = tostring(v) end,
                SetVisible = function(_, v) item.hidden = not v; row.Visible = v; applySearch() end,
                Destroy = function() row:Destroy() end,
            }
        end

        ------------------------------------------------------------ DiscordInvite (estilo Redz)
        -- Tab:DiscordInvite({ Name, Description, Logo, Invite })   (aceita também Title / Desc / Icon)
        -- Logo: "rbxassetid://123", número (id) ou nome de ícone Lucide. Invite: link ou só o código.
        function Tab:DiscordInvite(ecfg)
            if type(ecfg) == "string" then ecfg = { Invite = ecfg } end
            ecfg = ecfg or {}
            local name = tostring(ecfg.Name or ecfg.Title or "Discord")
            local descText = tostring(ecfg.Description or ecfg.Desc or "")
            local invite = tostring(ecfg.Invite or ecfg.Link or "")
            local code = invite:match("discord%.gg/([%w%-_]+)")
                or invite:match("discord%.com/invite/([%w%-_]+)")
                or invite:match("discordapp%.com/invite/([%w%-_]+)")
                or invite:match("^([%w%-_]+)$")
            local link = invite:find("^https?://") and invite or (code and ("https://discord.gg/" .. code)) or invite
            local BLURPLE, BLURPLE_HOVER = Color3.fromRGB(88, 101, 242), Color3.fromRGB(71, 82, 196)

            local row = makeRow(0)
            row.AutomaticSize = Enum.AutomaticSize.Y
            row.Size = UDim2.new(1, 0, 0, 0)
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
                PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), Parent = row,
            })
            new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row })

            -- cabeçalho: logo + nome + descrição
            local header = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = 1, Parent = row,
            }, { new("UISizeConstraint", { MinSize = Vector2.new(0, 46) }) })

            local logoBox = new("Frame", {
                Size = UDim2.fromOffset(46, 46), BackgroundColor3 = BLURPLE, Parent = header,
            }, { corner(10) })
            local logo = ecfg.Logo or ecfg.Icon
            if type(logo) == "number" then logo = "rbxassetid://" .. logo end
            if type(logo) == "string" and logo:match("^%d+$") then logo = "rbxassetid://" .. logo end
            if type(logo) == "string" and (logo:find("^rbxassetid://") or logo:find("^rbxasset://") or logo:find("^https?://")) then
                new("ImageLabel", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logo,
                    ScaleType = Enum.ScaleType.Crop, Parent = logoBox,
                }, { corner(10) })
            else
                makeIcon(logoBox, logo or "message-circle", 24, Color3.new(1, 1, 1), {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                })
            end

            local textCol = new("Frame", {
                Position = UDim2.fromOffset(58, 0), Size = UDim2.new(1, -58, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = header,
            }, { new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }) })
            local titleLabel = label(textCol, {
                Size = UDim2.new(1, 0, 0, 18), Text = name, Font = Enum.Font.GothamBold, TextSize = 14,
                TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1,
            })
            local descLabel = label(textCol, {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = descText,
                Color = "SubText", TextSize = 12, Font = Enum.Font.Gotham, TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Visible = descText ~= "",
            })

            -- botões: Entrar (cheio) + copiar
            local actions = new("Frame", {
                Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 2, Parent = row,
            })
            local joinBtn = new("TextButton", {
                Size = UDim2.new(1, -42, 1, 0), BackgroundColor3 = BLURPLE, AutoButtonColor = false,
                Text = "Entrar no servidor", Font = Enum.Font.GothamBold, TextSize = 13,
                TextColor3 = Color3.new(1, 1, 1), Parent = actions,
            }, { corner(8) })
            local copyBtn = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(34, 34),
                AutoButtonColor = false, Text = "", Theme = { BackgroundColor3 = "ElementHover" }, Parent = actions,
            }, { corner(8), stroke(OUTLINE_T) })
            makeIcon(copyBtn, "copy", 16, "SubText", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            })

            joinBtn.MouseEnter:Connect(function() tween(joinBtn, 0.15, { BackgroundColor3 = BLURPLE_HOVER }) end)
            joinBtn.MouseLeave:Connect(function() tween(joinBtn, 0.15, { BackgroundColor3 = BLURPLE }) end)
            copyBtn.MouseEnter:Connect(function() tween(copyBtn, 0.15, { BackgroundColor3 = Theme.ElementPress }) end)
            copyBtn.MouseLeave:Connect(function() tween(copyBtn, 0.15, { BackgroundColor3 = Theme.ElementHover }) end)

            local function copyLink()
                local fn = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
                if not fn then return false end
                return (pcall(fn, link))
            end

            -- pede ao app do Discord (RPC local, portas 6463–6472) para abrir o convite
            local function openInDiscord()
                if not code then return false end
                local req = (syn and syn.request) or request or http_request or (http and http.request)
                if not req then return false end
                for port = 6463, 6472 do
                    local ok, res = pcall(req, {
                        Url = "http://127.0.0.1:" .. port .. "/rpc?v=1",
                        Method = "POST",
                        Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                        Body = HttpService:JSONEncode({
                            cmd = "INVITE_BROWSER", args = { code = code },
                            nonce = HttpService:GenerateGUID(false),
                        }),
                    })
                    if ok and type(res) == "table" and (res.StatusCode == 200 or res.Success == true) then
                        return true
                    end
                end
                return false
            end

            local busy = false
            joinBtn.MouseButton1Click:Connect(function()
                if busy then return end
                busy = true
                task.spawn(function()
                    local copied = copyLink()
                    local opened = openInDiscord()
                    if opened then
                        Window:Notify({ Title = name, Content = "Abrindo o convite no Discord…", Type = "success" })
                    elseif copied then
                        Window:Notify({ Title = name, Content = "Link do Discord copiado! Cole no navegador para entrar.", Type = "success" })
                    else
                        Window:Notify({ Title = name, Content = link, Type = "info" })
                    end
                    task.wait(1.5)
                    busy = false
                end)
            end)
            copyBtn.MouseButton1Click:Connect(function()
                if copyLink() then
                    Window:Notify({ Title = name, Content = "Link copiado!", Type = "success" })
                else
                    Window:Notify({ Title = name, Content = link, Type = "info" })
                end
            end)

            local item = register(row, name, descText)
            local obj = {
                Row = row,
                SetName = function(_, v) name = tostring(v); titleLabel.Text = name; item.title = name end,
                SetDescription = function(_, v)
                    descLabel.Text = tostring(v); descLabel.Visible = tostring(v) ~= ""; item.desc = tostring(v)
                end,
                SetInvite = function(_, v)
                    invite = tostring(v)
                    code = invite:match("discord%.gg/([%w%-_]+)") or invite:match("discord%.com/invite/([%w%-_]+)")
                        or invite:match("^([%w%-_]+)$")
                    link = invite:find("^https?://") and invite or (code and ("https://discord.gg/" .. code)) or invite
                end,
                SetVisible = function(_, v) item.hidden = not v; row.Visible = v; applySearch() end,
                Destroy = function()
                    for i, it in ipairs(Tab._items) do
                        if it == item then table.remove(Tab._items, i) break end
                    end
                    row:Destroy()
                end,
            }
            if ecfg.Tooltip then Window._tooltip(row, ecfg.Tooltip) end
            return obj
        end

        ------------------------------------------------------------ Button
        function Tab:Button(ecfg)
            ecfg = ecfg or {}
            local row, title, desc, item, icon = buildRow(ecfg, 36)
            local rest = ecfg.Danger and "Danger" or "SubText"
            local hot = ecfg.Danger and "Danger" or "Text"
            local btn = new("TextButton", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
                AutoButtonColor = false, ZIndex = 5, Parent = row,
            })
            -- seta à direita: indica que a linha é clicável e dá um empurrãozinho no hover
            local chev = makeIcon(row, "chevron-right", 14, rest,
                { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0) })
            local last = 0
            btn.MouseEnter:Connect(function()
                tween(row, 0.15, { BackgroundColor3 = Theme.ElementHover })
                tween(chev.Frame, 0.15, { Position = UDim2.new(1, -12, 0.5, 0) })
                chev:SetColor(hot)
                if icon then icon:SetColor(hot) end
            end)
            btn.MouseLeave:Connect(function()
                tween(row, 0.15, { BackgroundColor3 = Theme.Element })
                tween(chev.Frame, 0.15, { Position = UDim2.new(1, -16, 0.5, 0) })
                chev:SetColor(rest)
                if icon then icon:SetColor(rest) end
            end)
            btn.MouseButton1Click:Connect(function()
                local now = os.clock()
                if now - last < (ecfg.Cooldown or 0.25) then return end
                last = now
                row.BackgroundColor3 = Theme.ElementPress
                tween(row, 0.3, { BackgroundColor3 = Theme.ElementHover })
                safe(ecfg.Callback)
            end)
            local obj = baseObject(ecfg, row, title, desc, item, nil)
            function obj:Fire() safe(ecfg.Callback) end
            function obj:SetCallback(fn) ecfg.Callback = fn end
            function obj:SetIcon(n) if icon then icon:SetIcon(n) end end
            return obj
        end

        ------------------------------------------------------------ Toggle
        function Tab:Toggle(ecfg)
            ecfg = ecfg or {}
            local row, title, desc, item = buildRow(ecfg, 70)
            local state = ecfg.Default == true
            local KS, STRETCH = 16, 26 -- bolinha: tamanho normal / largura esticada durante a troca
            local function knobX(on) return on and 20 or 4 end

            local track = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset(40, 22), AutoButtonColor = false, Text = "", Parent = row,
            }, { corner(11) })
            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, knobX(state), 0.5, 0),
                Size = UDim2.fromOffset(KS, KS), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
            }, { corner(8) })

            local rowStroke = row:FindFirstChildOfClass("UIStroke")
            local animToken = 0
            local function paint(animate)
                local on = state
                animToken = animToken + 1
                local my = animToken
                tween(track, animate and 0.2 or 0, { BackgroundColor3 = on and Theme.Accent or Theme.Track })
                -- linha ligada ganha uma borda discreta na cor do tema (dá pra ver o estado de relance)
                if rowStroke then
                    rowStroke.Color = on and Theme.AccentText or Theme.Outline
                    tween(rowStroke, animate and 0.2 or 0, { Transparency = on and 0.6 or OUTLINE_T })
                end
                if not animate then
                    knob.Size = UDim2.fromOffset(KS, KS)
                    knob.Position = UDim2.new(0, knobX(on), 0.5, 0)
                    return
                end
                -- fase 1: a bolinha estica rumo ao destino (a borda da frente chega primeiro)
                local x = on and (36 - STRETCH) or 4
                tween(knob, 0.13, { Size = UDim2.fromOffset(STRETCH, KS), Position = UDim2.new(0, x, 0.5, 0) })
                -- fase 2: já no destino, volta ao tamanho normal
                task.delay(0.13, function()
                    if my ~= animToken or not knob.Parent then return end
                    tween(knob, 0.12, { Size = UDim2.fromOffset(KS, KS), Position = UDim2.new(0, knobX(on), 0.5, 0) })
                end)
            end
            regFn(function() paint(false) end)

            local obj = baseObject(ecfg, row, title, desc, item, nil)
            function obj:Set(v, silent)
                local nv = v and true or false
                local changed = nv ~= state
                state = nv
                if ecfg.Flag then Window._setFlag(ecfg.Flag, state) end
                if changed then paint(true) end
                if changed and not silent then safe(ecfg.Callback, state) end
            end
            function obj:Get() return state end
            function obj:Toggle() obj:Set(not state) end
            flagged(ecfg, state, function(v) obj:Set(v) end)

            track.MouseButton1Click:Connect(function() obj:Set(not state) end)
            local hit = new("TextButton", {
                Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1, Text = "", Parent = row,
            })
            hit.MouseButton1Click:Connect(function() obj:Set(not state) end)
            rowHover(row, hit)
            return obj
        end

        ------------------------------------------------------------ Slider
        function Tab:Slider(ecfg)
            ecfg = ecfg or {}
            local min, max = ecfg.Min or 0, ecfg.Max or 100
            local step = (ecfg.Step and ecfg.Step > 0) and ecfg.Step or 1
            local dec = decimals(step)
            local suffix, prefix = ecfg.Suffix or "", ecfg.Prefix or ""
            local row = makeRow(58)
            local item = register(row, ecfg.Title, ecfg.Desc)
            local title = label(row, {
                Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(1, -120, 0, 16), Text = tostring(ecfg.Title or ""),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            -- valor em "pílula" (continua digitável)
            local valueBox = new("TextBox", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(76, 22),
                BackgroundTransparency = 0, Font = Enum.Font.GothamMedium, TextSize = 12, Text = "",
                TextXAlignment = Enum.TextXAlignment.Center, ClearTextOnFocus = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Theme = { TextColor3 = "SubText", BackgroundColor3 = "Panel" }, Parent = row,
            }, { corner(6), stroke(OUTLINE_T), pad(4, 0) })
            focusRing(valueBox)
            local track = new("Frame", {
                Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 6),
                Theme = { BackgroundColor3 = "Track" }, Parent = row,
            }, { corner(3) })
            local fill = new("Frame", {
                Size = UDim2.fromScale(0, 1), Theme = { BackgroundColor3 = "AccentText" }, Parent = track,
            }, { corner(3) })
            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
            }, { corner(7), stroke(0, "AccentText", 2) })

            local value = min
            local function raw(v)
                if dec > 0 then return string.format("%." .. dec .. "f", v) end
                return tostring(math.floor(v + 0.5))
            end
            local function snap(v)
                v = math.clamp(tonumber(v) or min, min, max)
                v = min + math.floor((v - min) / step + 0.5) * step
                local p = 10 ^ dec
                return math.clamp(math.floor(v * p + 0.5) / p, min, max)
            end
            local function render(animate)
                local a = (max == min) and 0 or (value - min) / (max - min)
                local t = animate and 0.08 or 0
                tween(fill, t, { Size = UDim2.fromScale(a, 1) })
                tween(knob, t, { Position = UDim2.fromScale(a, 0.5) })
                if not valueBox:IsFocused() then valueBox.Text = prefix .. raw(value) .. suffix end
            end

            local obj = baseObject(ecfg, row, title, nil, item, nil)
            function obj:Set(v, silent)
                v = snap(v)
                local changed = v ~= value
                value = v
                if ecfg.Flag then Window._setFlag(ecfg.Flag, value) end
                render(true)
                if changed and not silent then safe(ecfg.Callback, value) end
            end
            function obj:Get() return value end
            value = snap(ecfg.Default or min)
            render(false)
            flagged(ecfg, value, function(v)
                local n = tonumber(v)
                if n then obj:Set(n) end
            end)

            -- valor digitável
            valueBox.Focused:Connect(function()
                valueBox.Text = raw(value)
                valueBox.TextColor3 = Theme.Text
            end)
            valueBox.FocusLost:Connect(function()
                valueBox.TextColor3 = Theme.SubText
                local n = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
                if n then obj:Set(n) end
                render(false)
            end)

            -- arrastar
            local function fromX(x)
                local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                obj:Set(min + (max - min) * a)
            end
            local hit = new("TextButton", {
                Position = UDim2.new(0, 8, 0, 28), Size = UDim2.new(1, -16, 0, 26),
                BackgroundTransparency = 1, Text = "", Parent = row,
            })
            dragInput(hit,
                function(input)
                    tween(knob, 0.1, { Size = UDim2.fromOffset(17, 17) })
                    fromX(input.Position.X)
                end,
                function(pos) fromX(pos.X) end,
                function() tween(knob, 0.12, { Size = UDim2.fromOffset(14, 14) }) end)
            rowHover(row, hit)
            return obj
        end

        ------------------------------------------------------------ Progress (somente leitura)
        function Tab:Progress(ecfg)
            ecfg = ecfg or {}
            local min, max = ecfg.Min or 0, ecfg.Max or 100
            local row = makeRow(50)
            local item = register(row, ecfg.Title, ecfg.Desc)
            local title = label(row, {
                Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -110, 0, 16), Text = tostring(ecfg.Title or ""),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local valueLabel = label(row, {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(90, 16),
                Color = "SubText", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
            })
            local track = new("Frame", {
                Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -28, 0, 6),
                Theme = { BackgroundColor3 = "Track" }, Parent = row,
            }, { corner(3) })
            local fill = new("Frame", {
                Size = UDim2.fromScale(0, 1), Theme = { BackgroundColor3 = "AccentText" }, Parent = track,
            }, { corner(3) })
            local value = min
            local obj = baseObject(ecfg, row, title, nil, item, nil)
            function obj:Set(v, text)
                value = math.clamp(tonumber(v) or min, min, max)
                local a = (max == min) and 0 or (value - min) / (max - min)
                tween(fill, 0.25, { Size = UDim2.fromScale(a, 1) })
                valueLabel.Text = text or (type(ecfg.Format) == "function" and ecfg.Format(value, a))
                    or (math.floor(a * 100 + 0.5) .. "%")
            end
            function obj:Get() return value end
            obj:Set(ecfg.Default or min)
            return obj
        end

        ------------------------------------------------------------ Input
        function Tab:Input(ecfg)
            ecfg = ecfg or {}
            local row, title, desc, item = buildRow(ecfg, 170)
            local committed = ecfg.Default
            local box = new("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 28),
                PlaceholderText = ecfg.Placeholder or "...", Text = tostring(ecfg.Default or ""), TextSize = 12,
                Font = Enum.Font.Gotham, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Theme = { BackgroundColor3 = "Panel", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
                Parent = row,
            }, { corner(8), stroke(OUTLINE_T), pad(8, 0) })
            local boxStroke = box:FindFirstChildOfClass("UIStroke")
            local obj = baseObject(ecfg, row, title, desc, item, nil)

            local function commit(v, silent)
                committed = v
                if ecfg.Flag then Window._setFlag(ecfg.Flag, v) end
                if not silent then safe(ecfg.Callback, v) end
            end

            focusRing(box)
            box.FocusLost:Connect(function(enter)
                if ecfg.Numeric then
                    local n = tonumber(box.Text)
                    if n then
                        if ecfg.Min then n = math.max(n, ecfg.Min) end
                        if ecfg.Max then n = math.min(n, ecfg.Max) end
                        box.Text = tostring(n)
                        commit(n)
                    else
                        box.Text = tostring(committed or "")
                    end
                elseif enter or ecfg.CallbackOnBlur then
                    commit(box.Text)
                end
                if ecfg.ClearOnSubmit and enter then box.Text = "" end
            end)
            if ecfg.Live then
                box:GetPropertyChangedSignal("Text"):Connect(function() safe(ecfg.Callback, box.Text) end)
            end

            function obj:Set(v, silent)
                box.Text = tostring(v == nil and "" or v)
                local out = ecfg.Numeric and (tonumber(box.Text) or committed) or box.Text
                commit(out, silent)
            end
            function obj:Get() return ecfg.Numeric and (tonumber(box.Text) or committed) or box.Text end
            function obj:Focus() box:CaptureFocus() end
            flagged(ecfg, ecfg.Default, function(v) obj:Set(v) end)
            return obj
        end

        ------------------------------------------------------------ Keybind
        function Tab:Keybind(ecfg)
            ecfg = ecfg or {}
            local cons = {}
            local row, title, desc, item = buildRow(ecfg, 110)
            local mode = ecfg.Mode or "Press" -- Press: Callback(tecla) · Toggle: Callback(ligado) · Hold: Callback(segurando)

            local function toKey(k)
                if typeof(k) == "EnumItem" then return k end
                if type(k) == "string" then
                    local ok, e = pcall(function() return Enum.KeyCode[k] end)
                    if ok and e then return e end
                end
                return Enum.KeyCode.Unknown
            end
            local key = toKey(ecfg.Default)
            local listening, active = false, false

            local btn = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(90, 28),
                AutoButtonColor = false, Text = "", Theme = { BackgroundColor3 = "Panel" }, Parent = row,
            }, { corner(8), stroke(OUTLINE_T) })
            local btnStroke = btn:FindFirstChildOfClass("UIStroke")
            local keyLabel = label(btn, {
                Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local function render()
                keyLabel.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Nenhuma" or key.Name)
                tween(btnStroke, 0.15, { Transparency = listening and 0.5 or OUTLINE_T })
            end
            render()

            local function setListening(v)
                if listening == v then return end
                listening = v
                Window._listening = Window._listening + (v and 1 or -1)
                render()
            end

            local obj = baseObject(ecfg, row, title, desc, item, cons)
            local function setKey(k, fromUser)
                key = toKey(k)
                if ecfg.Flag then Window._setFlag(ecfg.Flag, key) end
                render()
                if fromUser then safe(ecfg.Changed, key) end
            end
            function obj:Set(k) setKey(k, false) end
            function obj:Get() return key end
            function obj:GetState() return active end
            flagged(ecfg, key, function(v) setKey(v, true) end)

            btn.MouseButton1Click:Connect(function() setListening(true) end)
            econnect(cons, UserInputService.InputBegan, function(input, processed)
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        setKey(input.KeyCode == Enum.KeyCode.Escape and Enum.KeyCode.Unknown or input.KeyCode, true)
                        setListening(false)
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                        task.defer(setListening, false) -- clique fora cancela
                    end
                    return
                end
                if processed or key == Enum.KeyCode.Unknown or input.KeyCode ~= key then return end
                if mode == "Toggle" then
                    active = not active
                    safe(ecfg.Callback, active)
                elseif mode == "Hold" then
                    active = true
                    safe(ecfg.Callback, true)
                else
                    safe(ecfg.Callback, key)
                end
            end)
            econnect(cons, UserInputService.InputEnded, function(input)
                if mode == "Hold" and active and input.KeyCode == key then
                    active = false
                    safe(ecfg.Callback, false)
                end
            end)
            local baseDestroy = obj.Destroy
            function obj:Destroy() setListening(false); baseDestroy(obj) end
            return obj
        end

        ------------------------------------------------------------ Dropdown (painel flutuante, estilo Redz)
        function Tab:Dropdown(ecfg)
            ecfg = ecfg or {}
            local cons = {}
            local values = ecfg.Values or {}
            local multi = ecfg.Multi == true
            local OPT_H = 32
            local selected = multi and {} or nil
            local popup

            local row, title, desc, item = buildRow(ecfg, 164)
            local pill = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(146, 28),
                Theme = { BackgroundColor3 = "Panel" }, Parent = row,
            }, { corner(8), stroke(OUTLINE_T) })
            local valueLabel = label(pill, {
                Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -34, 1, 0), Color = "SubText", TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local chevron = makeIcon(pill, "chevron-down", 14, "SubText",
                { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) })
            local hit = new("TextButton", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
                AutoButtonColor = false, ZIndex = 5, Parent = row,
            })
            local obj = baseObject(ecfg, row, title, desc, item, cons)

            local function isSelected(v)
                if multi then return selected[v] == true end
                return selected == v
            end
            local function chosen()
                local out = {}
                for _, x in ipairs(values) do if selected[x] then out[#out + 1] = x end end
                return out
            end
            local function visibleValues(filter)
                if filter == "" then return values end
                local out = {}
                for _, v in ipairs(values) do
                    if tostring(v):lower():find(filter, 1, true) then out[#out + 1] = v end
                end
                return out
            end
            local function renderValue()
                local has
                if multi then
                    local names = {}
                    for _, v in ipairs(values) do if selected[v] then names[#names + 1] = tostring(v) end end
                    has = #names > 0
                    valueLabel.Text = has and table.concat(names, ", ") or (ecfg.Placeholder or "Selecionar")
                else
                    has = selected ~= nil
                    valueLabel.Text = has and tostring(selected) or (ecfg.Placeholder or "Selecionar")
                end
                valueLabel.TextColor3 = has and Theme.Text or Theme.SubText
            end
            regFn(renderValue)

            local function closePopup()
                local p = popup
                if not p then return end
                popup = nil
                tween(chevron.Frame, 0.2, { Rotation = 0 })
                popOut(p.panel, p.stroke, p.scale)
                tween(p.overlay, 0.15, { BackgroundTransparency = 1 })
                task.delay(0.17, function() p.overlay:Destroy() end)
            end

            local function openPopup()
                if popup then return end
                bind()
                local filter = ""
                local pw = math.min(260, width - 28)
                local showSearch = ecfg.Search ~= false
                local listY = showSearch and 76 or 46
                local function maxShown()
                    local avail = height - HEADER - 40 - listY
                    return math.max(3, math.min(7, math.floor(avail / (OPT_H + 2))))
                end

                local overlay = new("TextButton", {
                    Name = "DropdownPopup", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 40, Parent = main,
                }, { corner(16) })
                local pst = stroke(1)
                local panel = new("CanvasGroup", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 14),
                    Size = UDim2.fromOffset(pw, 120), Active = true, GroupTransparency = 1,
                    Theme = { BackgroundColor3 = "Panel" }, Parent = overlay,
                }, { corner(14), pst })
                local sc = new("UIScale", { Scale = 0.94, Parent = panel })

                label(panel, {
                    Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -56, 0, 20), Text = tostring(ecfg.Title or "Selecionar"),
                    Font = Enum.Font.GothamBold, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local closeX = new("TextButton", {
                    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(24, 24),
                    BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = panel,
                })
                local xi = makeIcon(closeX, "x", 14, "SubText", { Position = UDim2.new(0.5, -7, 0.5, -7) })
                closeX.MouseEnter:Connect(function() xi:SetColor("Text") end)
                closeX.MouseLeave:Connect(function() xi:SetColor("SubText") end)
                closeX.MouseButton1Click:Connect(closePopup)

                local search
                if showSearch then
                    search = new("TextBox", {
                        Position = UDim2.new(0, 12, 0, 40), Size = UDim2.new(1, -24, 0, 28), Font = Enum.Font.Gotham,
                        TextSize = 12, Text = "", PlaceholderText = "Pesquisar...", ClearTextOnFocus = false,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Theme = { BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" },
                        Parent = panel,
                    }, { corner(8), stroke(OUTLINE_T), pad(10, 0) })
                    focusRing(search)
                end
                local list = new("ScrollingFrame", {
                    Position = UDim2.new(0, 8, 0, listY), Size = UDim2.new(1, -16, 0, 0), BackgroundTransparency = 1,
                    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
                    Theme = { ScrollBarImageColor3 = "SubText" }, Parent = panel,
                }, { new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }) })
                local empty = label(panel, {
                    Position = UDim2.new(0, 8, 0, listY), Size = UDim2.new(1, -16, 0, OPT_H), Text = "Nenhum resultado",
                    Color = "SubText", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Visible = false,
                })

                local function relayout(animate)
                    local vis = #visibleValues(filter)
                    local shown = math.min(vis, maxShown())
                    local t = animate and 0.15 or 0
                    empty.Visible = vis == 0
                    tween(list, t, { Size = UDim2.new(1, -16, 0, shown * (OPT_H + 2)) })
                    tween(panel, t, { Size = UDim2.fromOffset(pw, listY + math.max(shown, 1) * (OPT_H + 2) + 10) })
                end

                local function build()
                    bind()
                    for _, c in ipairs(list:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for i, v in ipairs(visibleValues(filter)) do
                        local on = isSelected(v)
                        local opt = new("TextButton", {
                            Size = UDim2.new(1, -6, 0, OPT_H), BackgroundTransparency = on and 0.92 or 1,
                            AutoButtonColor = false, Text = "", LayoutOrder = i,
                            Theme = { BackgroundColor3 = "Outline" }, Parent = list,
                        }, { corner(8) })
                        local mark = new("Frame", {
                            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0),
                            Size = UDim2.fromOffset(3, on and 16 or 0), BorderSizePixel = 0,
                            Theme = { BackgroundColor3 = "AccentText" }, Parent = opt,
                        }, { corner(2) })
                        local txt = label(opt, {
                            Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(1, -46, 1, 0), Text = tostring(v),
                            TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
                        })
                        txt.TextColor3 = on and Theme.Text or Theme.SubText
                        local check = makeIcon(opt, "check", 14, "AccentText",
                            { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) })
                        check.Frame.Visible = on

                        local function paint()
                            local sel = isSelected(v)
                            tween(opt, 0.12, { BackgroundTransparency = sel and 0.92 or 1 })
                            tween(mark, 0.15, { Size = UDim2.fromOffset(3, sel and 16 or 0) })
                            txt.TextColor3 = sel and Theme.Text or Theme.SubText
                            check.Frame.Visible = sel
                        end
                        opt.MouseEnter:Connect(function()
                            if not isSelected(v) then tween(opt, 0.12, { BackgroundTransparency = 0.95 }) end
                        end)
                        opt.MouseLeave:Connect(function()
                            tween(opt, 0.12, { BackgroundTransparency = isSelected(v) and 0.92 or 1 })
                        end)
                        opt.MouseButton1Click:Connect(function()
                            if multi then
                                selected[v] = (not selected[v]) or nil
                                paint()
                                renderValue()
                                local out = chosen()
                                if ecfg.Flag then Window._setFlag(ecfg.Flag, out) end
                                safe(ecfg.Callback, out)
                            else
                                selected = v
                                if ecfg.Flag then Window._setFlag(ecfg.Flag, v) end
                                renderValue()
                                closePopup()
                                safe(ecfg.Callback, v)
                            end
                        end)
                    end
                end

                popup = {
                    overlay = overlay, panel = panel, stroke = pst, scale = sc,
                    rebuild = function() build(); relayout(false) end,
                }
                if search then
                    search:GetPropertyChangedSignal("Text"):Connect(function()
                        filter = search.Text:lower()
                        build(); relayout(true)
                    end)
                end
                overlay.MouseButton1Click:Connect(closePopup) -- clique fora fecha

                build(); relayout(false)
                tween(overlay, 0.2, { BackgroundTransparency = 0.55 })
                popIn(panel, pst, sc)
                tween(chevron.Frame, 0.2, { Rotation = 180 })
            end

            function obj:Get() return multi and chosen() or selected end
            function obj:Set(v, silent)
                if multi then
                    selected = {}
                    for _, x in ipairs(type(v) == "table" and v or { v }) do selected[x] = true end
                else
                    selected = v
                end
                if ecfg.Flag then Window._setFlag(ecfg.Flag, obj:Get()) end
                renderValue()
                if popup then popup.rebuild() end
                if not silent then safe(ecfg.Callback, obj:Get()) end
            end
            function obj:Refresh(newValues)
                values = newValues or {}
                if multi then
                    for k in pairs(selected) do if not table.find(values, k) then selected[k] = nil end end
                elseif selected ~= nil and not table.find(values, selected) then
                    selected = nil
                end
                renderValue()
                if popup then popup.rebuild() end
            end
            function obj:Open() openPopup() end
            function obj:Close() closePopup() end
            local baseDestroy = obj.Destroy
            function obj:Destroy()
                closePopup()
                baseDestroy(obj)
            end

            hit.MouseButton1Click:Connect(function()
                if popup then closePopup() else openPopup() end
            end)
            rowHover(row, hit)
            econnect(cons, UserInputService.InputBegan, function(input)
                if popup and input.KeyCode == Enum.KeyCode.Escape then closePopup() end
            end)

            if ecfg.Default ~= nil then
                if multi then
                    for _, x in ipairs(type(ecfg.Default) == "table" and ecfg.Default or { ecfg.Default }) do selected[x] = true end
                else
                    selected = ecfg.Default
                end
            end
            flagged(ecfg, obj:Get(), function(v) obj:Set(v) end)
            renderValue()
            return obj
        end

        ------------------------------------------------------------ ColorPicker
        local rainbow = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
            ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
            ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
            ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
            ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
            ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
        })

        function Tab:ColorPicker(ecfg)
            ecfg = ecfg or {}
            local PICK_H, FULL_H = 104, 200
            local row = makeRow(42)
            row.ClipsDescendants = true
            local item = register(row, ecfg.Title, ecfg.Desc)
            local left = ecfg.Icon and 44 or 14
            if ecfg.Icon then makeIcon(row, ecfg.Icon, 16, "SubText", { Position = UDim2.new(0, 14, 0, 13) }) end
            local title = label(row, {
                Position = UDim2.new(0, left, 0, 0), Size = UDim2.new(1, -(left + 62), 0, 42),
                Text = tostring(ecfg.Title or ""), TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local swatch = new("Frame", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 10), Size = UDim2.fromOffset(34, 22),
                BackgroundColor3 = Color3.new(1, 0, 0), Parent = row,
            }, { corner(6), stroke(0.7) })
            local header = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Text = "",
                AutoButtonColor = false, ZIndex = 5, Parent = row,
            })

            local sv = new("TextButton", {
                Position = UDim2.new(0, 14, 0, 52), Size = UDim2.new(1, -50, 0, PICK_H),
                AutoButtonColor = false, Text = "", Parent = row,
            }, { corner(8) })
            new("Frame", {
                Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = sv,
            }, { corner(8), new("UIGradient", {
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
            }) })
            new("Frame", {
                Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = sv,
            }, { corner(8), new("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
            }) })
            local svCursor = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = sv,
            }, { corner(6), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

            local hue = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 52), Size = UDim2.fromOffset(16, PICK_H),
                AutoButtonColor = false, Text = "", BackgroundColor3 = Color3.new(1, 1, 1), Parent = row,
            }, { corner(8), new("UIGradient", { Rotation = 90, Color = rainbow }) })
            local hueCursor = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 4, 0, 6),
                BackgroundColor3 = Color3.new(1, 1, 1), Parent = hue,
            }, { corner(3), new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.5, Thickness = 1 }) })

            local hexBox = new("TextBox", {
                Position = UDim2.new(0, 14, 0, 52 + PICK_H + 8), Size = UDim2.new(1, -28, 0, 26), Font = Enum.Font.Gotham,
                TextSize = 12, Text = "", PlaceholderText = "#RRGGBB", ClearTextOnFocus = false,
                Theme = { BackgroundColor3 = "Panel", TextColor3 = "Text", PlaceholderColor3 = "Placeholder" }, Parent = row,
            }, { corner(8), stroke(OUTLINE_T), pad(10, 0) })
            focusRing(hexBox)

            local h, s, v = 0, 1, 1
            local function paint()
                local c = Color3.fromHSV(h, s, v)
                swatch.BackgroundColor3 = c
                sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                svCursor.Position = UDim2.fromScale(s, 1 - v)
                hueCursor.Position = UDim2.fromScale(0.5, h)
                if not hexBox:IsFocused() then hexBox.Text = "#" .. c:ToHex():upper() end
                return c
            end

            local obj = baseObject(ecfg, row, title, nil, item, nil)
            local function commit()
                local c = paint()
                if ecfg.Flag then Window._setFlag(ecfg.Flag, c) end
                safe(ecfg.Callback, c)
            end
            function obj:Set(c, silent)
                c = toColor(c)
                if not c then return end
                local h2, s2, v2 = c:ToHSV()
                if s2 > 0.001 and v2 > 0.001 then h = h2 end
                s, v = s2, v2
                local out = paint()
                if ecfg.Flag then Window._setFlag(ecfg.Flag, out) end
                if not silent then safe(ecfg.Callback, out) end
            end
            function obj:Get() return Color3.fromHSV(h, s, v) end
            do
                local c = toColor(ecfg.Default) or Color3.fromRGB(255, 80, 80)
                local h2, s2, v2 = c:ToHSV()
                h, s, v = h2, s2, v2
                paint()
                flagged(ecfg, c, function(val) obj:Set(val) end)
            end

            local function svFrom(pos)
                s = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
                v = 1 - math.clamp((pos.Y + insetY() - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
                commit()
            end
            local function hueFrom(pos)
                h = math.clamp((pos.Y + insetY() - hue.AbsolutePosition.Y) / math.max(hue.AbsoluteSize.Y, 1), 0, 0.999)
                commit()
            end
            dragInput(sv, function(input) svFrom(input.Position) end, svFrom)
            dragInput(hue, function(input) hueFrom(input.Position) end, hueFrom)
            hexBox.FocusLost:Connect(function()
                local c = toColor("#" .. hexBox.Text:gsub("[^%x]", ""))
                if c then obj:Set(c) else paint() end
            end)

            local open = false
            header.MouseEnter:Connect(function() if not open then tween(row, 0.15, { BackgroundColor3 = Theme.ElementHover }) end end)
            header.MouseLeave:Connect(function() tween(row, 0.15, { BackgroundColor3 = Theme.Element }) end)
            header.MouseButton1Click:Connect(function()
                open = not open
                tween(row, 0.22, { Size = UDim2.new(1, 0, 0, open and FULL_H or 42) })
            end)
            return obj
        end

        ------------------------------------------------------------ binding do tema/janela em cada método
        for _, name in ipairs({ "Section", "Divider", "Label", "Paragraph", "Button", "Toggle", "Slider",
            "Progress", "Input", "Keybind", "Dropdown", "ColorPicker" }) do
            local fn = Tab[name]
            Tab[name] = function(self, ...)
                bind()
                return fn(self, ...)
            end
        end

        ------------------------------------------------------------ API estilo Redz (Add*)
        -- Aceita a forma nomeada ({ Name = "x", Callback = f }) e a posicional ({ "x", f }) da Redz.
        -- As chaves da Snow (Title, Desc, Values, Multi...) continuam valendo, então dá pra misturar.
        local function pick(a, ...)
            for i = 1, select("#", ...) do
                local v = a[select(i, ...)]
                if v ~= nil then return v end
            end
            return nil
        end

        -- copia as chaves nomeadas e resolve nome / descrição / callback / flag
        local function astryxBase(a)
            if type(a) ~= "table" then a = { a } end
            local o = {}
            for k, v in pairs(a) do if type(k) == "string" then o[k] = v end end
            o.Title = pick(a, "Title", "Name")
            if o.Title == nil and type(a[1]) == "string" then o.Title = a[1] end
            o.Desc = pick(a, "Desc", "Description", "Content")
            o.Callback = pick(a, "Callback")
            o.Name, o.Description = nil, nil
            -- posicionais depois do nome: função = callback · string = descrição · booleano = valor
            for i = 2, #a do
                local v = a[i]
                if type(v) == "function" then o.Callback = o.Callback or v
                elseif type(v) == "boolean" then if o.Default == nil then o.Default = v end
                end
            end
            return o, a
        end

        function Tab:AddSection(a)
            local text
            if type(a) == "table" then text = pick(a, "Title", "Name", "Text") or a[1] else text = a end
            local o = Tab:Section(text)
            o.Set = function(_, t) o:SetText(t) end
            return o
        end

        function Tab:AddParagraph(a)
            if type(a) ~= "table" then a = { a } end
            local o = {
                Title = pick(a, "Title", "Name") or a[1],
                Content = pick(a, "Content", "Desc", "Description", "Text") or a[2],
            }
            local p = Tab:Paragraph(o)
            p.SetDesc = p.SetContent
            p.Set = function(_, t, c)
                if t ~= nil then p:SetTitle(t) end
                if c ~= nil then p:SetContent(c) end
            end
            return p
        end

        function Tab:AddButton(a)
            local o = astryxBase(a)
            return Tab:Button(o)
        end

        function Tab:AddToggle(a)
            local o = astryxBase(a)
            if o.Default == nil then o.Default = pick(a, "Value") end
            return Tab:Toggle(o)
        end

        --- { Name, Min, Max, Increment, Default, Callback } ou { "Nome", min, max, incremento, padrão, callback }
        function Tab:AddSlider(a)
            local o, raw = astryxBase(a)
            local nums = {}
            for i = 2, #raw do if type(raw[i]) == "number" then nums[#nums + 1] = raw[i] end end
            o.Min = pick(raw, "Min", "MinValue") or nums[1]
            o.Max = pick(raw, "Max", "MaxValue") or nums[2]
            o.Step = pick(raw, "Step", "Increment", "Inc") or nums[3]
            o.Default = pick(raw, "Default", "Value") or nums[4]
            return Tab:Slider(o)
        end

        --- Caixa de texto: o callback roda ao dar Enter ou ao sair da caixa (como na Redz)
        function Tab:AddTextBox(a)
            local o, raw = astryxBase(a)
            o.Placeholder = pick(raw, "Placeholder", "PlaceholderText")
            if o.Default == nil or type(o.Default) == "boolean" then o.Default = pick(raw, "Default", "Text", "Value") end
            if raw.ClearText ~= nil then o.ClearOnSubmit = raw.ClearText end
            if o.CallbackOnBlur == nil then o.CallbackOnBlur = true end
            return Tab:Input(o)
        end

        --- { Name, Description, Options, Default, MultiSelect, Callback }
        function Tab:AddDropdown(a)
            local o, raw = astryxBase(a)
            o.Default = nil
            local vals
            for i = 2, #raw do
                local v = raw[i]
                if type(v) == "table" then
                    if vals == nil then vals = v elseif o.Default == nil then o.Default = v end
                elseif type(v) == "string" or type(v) == "number" then
                    if o.Default == nil then o.Default = v end
                end
            end
            vals = pick(raw, "Values", "Options", "List") or vals or {}
            local def = pick(raw, "Default", "Value")
            if def ~= nil then o.Default = def end
            local multi = pick(raw, "Multi", "MultiSelect")
            o.Multi = multi == true
            local list = {}
            for _, v in ipairs(vals) do list[#list + 1] = v end
            o.Values = list
            local d = Tab:Dropdown(o)
            -- Add / Remove / Clear mantêm a própria lista e atualizam o painel
            function d:Add(x)
                if type(x) == "table" then
                    for _, v in ipairs(x) do list[#list + 1] = v end
                else
                    list[#list + 1] = x
                end
                d:Refresh(list)
            end
            function d:Remove(x)
                local i = table.find(list, x)
                if i then table.remove(list, i) end
                d:Refresh(list)
            end
            function d:Clear()
                for i = #list, 1, -1 do list[i] = nil end
                d:Refresh(list)
            end
            return d
        end

        function Tab:AddDiscordInvite(a) return Tab:DiscordInvite(a) end
        function Tab:AddDivider() return Tab:Divider() end
        function Tab:AddLabel(a)
            if type(a) == "table" then return Tab:Label(pick(a, "Text", "Title", "Name") or a[1], a.Color) end
            return Tab:Label(a)
        end
        function Tab:AddKeybind(a)
            local o = astryxBase(a)
            return Tab:Keybind(o)
        end
        function Tab:AddColorPicker(a)
            local o = astryxBase(a)
            return Tab:ColorPicker(o)
        end

        return Tab
    end

    --- Window:MakeTab({ "Nome", "Ícone" })  ou  { Name = "Nome", Icon = "Ícone" }  (igual ao da Redz)
    function Window:MakeTab(a)
        if type(a) ~= "table" then a = { a } end
        local icon = a.Icon or a[2]
        if type(icon) == "string" and not resolveIconId(icon) then
            local low = icon:lower():gsub("%s+", "-")
            if resolveIconId(low) then icon = low end
        end
        return Window:Tab({ Title = a.Title or a.Name or a[1] or "Tab", Icon = icon })
    end
    --- Window:DivTab("Seção") — divisor com texto na lista de abas
    function Window:DivTab(text) return Window:Separator(text) end
    function Window:MakeNotify(a) return Window:Notify(Library._astryxNotify(a)) end

    ---------------------------------------------------------------- flags & configs
    function Window:GetFlag(flag) return Window.Flags[flag] end
    function Window:SetFlag(flag, value)
        local setter = Window._setters[flag]
        if setter then setter(value) end
    end

    -- salvamento automático: grava todas as flags ~1s depois da última mudança
    local autoToken, autoDirty = 0, false
    local function flushAutoSave()
        if not autoDirty then return end
        autoDirty = false
        writeRaw("_autosave.dat", Window:ExportConfig())
    end
    function Window._setFlag(flag, value)
        Window.Flags[flag] = value
        if Window._autoSave and not Window._restoring then
            autoDirty = true
            autoToken = autoToken + 1
            local mine = autoToken
            task.delay(1, function()
                if mine == autoToken and not Window._destroyed then flushAutoSave() end
            end)
        end
    end
    --- Liga/desliga o salvamento automático (o estado também é lembrado entre execuções)
    function Window:SetAutoSave(v)
        Window._autoSave = v and true or false
        if Window._autoSave then
            autoDirty = true
            flushAutoSave()
        end
        saveUi()
    end
    function Window:GetAutoSave() return Window._autoSave end

    local function cfgPath(name)
        local clean = tostring(name or ""):gsub("[^%w%-_ ]", "")
        if clean == "" then return nil end
        return folder .. "/" .. clean .. ".json"
    end
    local function encodeValue(v)
        local tv = typeof(v)
        if tv == "Color3" then return "#" .. v:ToHex() end
        if tv == "EnumItem" then return v.Name end
        return v
    end

    function Window:ExportConfig()
        local data = {}
        for flag, v in pairs(Window.Flags) do data[flag] = encodeValue(v) end
        return HttpService:JSONEncode(data)
    end

    function Window:ImportConfig(json)
        local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
        if not ok or type(data) ~= "table" then return false, "JSON inválido" end
        for flag, v in pairs(data) do
            local setter = Window._setters[flag]
            if setter then
                local ok2, err = pcall(setter, v)
                if not ok2 then warn("[AstryxLib] config '" .. tostring(flag) .. "': " .. tostring(err)) end
            end
        end
        return true
    end

    function Window:SaveConfig(name)
        if not fsReady() then return false, "sem acesso a arquivos" end
        local path = cfgPath(name)
        if not path then return false, "nome inválido" end
        ensureFolder()
        local ok, err = pcall(writefile, path, Window:ExportConfig())
        return ok, (not ok) and tostring(err) or nil
    end

    function Window:LoadConfig(name)
        if not fsReady() then return false, "sem acesso a arquivos" end
        local path = cfgPath(name)
        if not path then return false, "nome inválido" end
        if type(isfile) == "function" and not isfile(path) then return false, "config não encontrada" end
        local ok, content = pcall(readfile, path)
        if not ok then return false, tostring(content) end
        return Window:ImportConfig(content)
    end

    function Window:DeleteConfig(name)
        local path = cfgPath(name)
        if not path or type(delfile) ~= "function" then return false, "indisponível" end
        local ok, err = pcall(delfile, path)
        return ok, (not ok) and tostring(err) or nil
    end

    function Window:ListConfigs()
        local out = {}
        if type(listfiles) ~= "function" or type(isfolder) ~= "function" or not isfolder(folder) then return out end
        local ok, files = pcall(listfiles, folder)
        if not ok then return out end
        for _, f in ipairs(files) do
            local n = f:match("([^/\\]+)%.json$")
            if n then out[#out + 1] = n end
        end
        table.sort(out)
        return out
    end

    ---------------------------------------------------------------- aba de configurações pronta
    function Window:SettingsTab(tcfg)
        tcfg = tcfg or {}
        local tab = Window:Tab({ Title = tcfg.Title or "Configurações", Icon = tcfg.Icon or "settings" })
        local accentPicker

        tab:Section("Aparência")
        tab:Dropdown({
            Title = "Tema", Icon = "palette", Values = Library:GetThemes(), Default = Library.CurrentTheme, Search = false,
            Callback = function(name)
                Library:SetTheme(name)
                if accentPicker then accentPicker:Set(Theme.Accent, true) end
            end,
        })
        accentPicker = tab:ColorPicker({
            Title = "Cor de destaque", Icon = "sparkles", Default = Theme.Accent,
            Callback = function(c) Library:SetTheme({ Accent = c }) end,
        })
        tab:Slider({
            Title = "Escala da interface", Icon = "move", Min = 50, Max = 150, Step = 5, Default = 100, Suffix = "%",
            Callback = function(v) Window:SetScale(v / 100) end,
        })
        tab:Toggle({
            Title = "Animações", Icon = "wand-sparkles", Default = animations,
            Callback = function(v) animations = v end,
        })
        tab:Toggle({
            Title = "Janela translúcida", Icon = "layers", Default = Window._transparent,
            Desc = "Deixa o jogo aparecer por trás da interface",
            Callback = function(v) Window:SetTransparent(v) end,
        })

        tab:Section("Janela")
        tab:Keybind({
            Title = "Tecla do menu", Icon = "keyboard", Default = toggleKey,
            Desc = "Mostra/oculta a janela",
            Changed = function(k) if k ~= Enum.KeyCode.Unknown then Window:SetToggleKey(k) end end,
        })
        tab:Toggle({
            Title = "Salvar automaticamente", Icon = "save", Default = Window._autoSave,
            Desc = "Guarda e restaura os valores dos elementos que têm Flag",
            Callback = function(v) Window:SetAutoSave(v) end,
        })

        tab:Section("Configurações salvas")
        local chosenName = ""
        local nameInput, cfgDrop
        nameInput = tab:Input({
            Title = "Nome", Icon = "file-text", Placeholder = "default", CallbackOnBlur = true,
            Callback = function(t) chosenName = t end,
        })
        cfgDrop = tab:Dropdown({
            Title = "Salvas", Icon = "folder", Values = Window:ListConfigs(), Placeholder = "Nenhuma",
            Callback = function(v) chosenName = v; nameInput:Set(v, true) end,
        })
        local function refresh() cfgDrop:Refresh(Window:ListConfigs()) end
        local function report(ok, err, okMsg)
            Window:Notify({
                Title = ok and "Pronto" or "Falhou", Content = ok and okMsg or tostring(err),
                Type = ok and "success" or "error",
            })
        end
        tab:Button({
            Title = "Salvar", Icon = "save", Callback = function()
                local ok, err = Window:SaveConfig(chosenName)
                report(ok, err, "Config salva: " .. chosenName)
                refresh()
            end,
        })
        tab:Button({
            Title = "Carregar", Icon = "download", Callback = function()
                local ok, err = Window:LoadConfig(chosenName)
                report(ok, err, "Config carregada: " .. chosenName)
            end,
        })
        tab:Button({
            Title = "Excluir", Icon = "trash-2", Danger = true, Callback = function()
                Window:Dialog({
                    Title = "Excluir config?", Content = "'" .. tostring(chosenName) .. "' será apagada.",
                    Buttons = {
                        { Title = "Cancelar" },
                        { Title = "Excluir", Style = "danger", Callback = function()
                            local ok, err = Window:DeleteConfig(chosenName)
                            report(ok, err, "Config excluída")
                            refresh()
                        end },
                    },
                })
            end,
        })
        tab:Button({ Title = "Atualizar lista", Icon = "refresh-cw", Callback = refresh })
        return tab
    end

    ---------------------------------------------------------------- visibilidade / ciclo de vida
    function Window:SetToggleKey(k) toggleKey = k end
    function Window:SetAccent(c) Library:SetTheme({ Accent = c }) end
    function Window:SetScale(n)
        Window._userScale = math.clamp(tonumber(n) or 1, 0.5, 1.5)
        if Window._visible then tween(uiScale, 0.15, { Scale = baseScale() }) end
    end

    --- Window:SetTransparent(true) — modo translúcido: o jogo aparece por trás da janela e das linhas
    function Window:SetTransparent(v)
        v = v and true or false
        Window._transparent = v
        tween(main, animations and 0.2 or 0, { BackgroundTransparency = v and MAIN_GLASS or MAIN_SOLID })
        for _, t in ipairs(Window.Tabs) do
            for _, it in ipairs(t._items) do
                if not it.deco and it.row:IsA("Frame") then
                    tween(it.row, animations and 0.2 or 0, { BackgroundTransparency = v and ROW_GLASS or 0 })
                end
            end
        end
        saveUi()
    end
    function Window:GetTransparent() return Window._transparent end

    function Window:SetVisible(v)
        v = v and true or false
        if v == Window._visible then return end
        Window._visible = v
        local target = baseScale()
        if v then
            main.Visible = true
            if animations then
                uiScale.Scale = target * 0.96
                tween(uiScale, 0.25, { Scale = target })
            else
                uiScale.Scale = target
            end
        else
            tip.Visible = false
            if animations then
                tween(uiScale, 0.15, { Scale = target * 0.96 })
                task.wait(0.15)
            end
            if not Window._visible then
                main.Visible = false
            end
        end
    end
    function Window:Toggle() Window:SetVisible(not Window._visible) end
    --- Igual ao Window:Minimize da Redz: mostra/esconde a janela inteira (botão flutuante e tecla usam isto)
    function Window:Minimize()
        local willHide = Window._visible
        Window:Toggle()
        -- primeira vez que a janela some: avisa como reabrir (ideia do WindUI)
        if willHide and not Window._hintShown and not Window._destroyed then
            Window._hintShown = true
            local how = Window.FloatingButton and "toque no botão flutuante ou pressione " or "pressione "
            Window:Notify({
                Title = "Janela oculta", Icon = "eye-off", Type = "info", Duration = 5,
                Content = "Para reabrir, " .. how .. tostring(toggleKey.Name or toggleKey) .. ".",
            })
        end
    end

    ---------------------------------------------------------------- minimizar (estilo Redz)
    -- Igual ao Window:MinimizeBtn da Redz: o botão "–" do cabeçalho recolhe a janela até a TopBar
    -- (só a altura muda; largura e topo ficam parados), troca o ícone (minus <-> plus), esconde a
    -- alça de redimensionar e, no segundo clique, volta ao tamanho salvo. Nada de reposicionar:
    -- a janela é ancorada no centro, então a Position compensa metade da variação de altura
    -- para o canto superior esquerdo não sair do lugar (mesma conta da alça de redimensionar).
    local collapsing = false
    function Window:MinimizeBtn(force)
        if collapsing or Window._destroyed then return end
        local want = force
        if want == nil then want = not Window._collapsed end
        want = want and true or false
        if want == Window._collapsed then return end
        collapsing = true
        Window._collapsed = want
        tipToken = tipToken + 1
        tip.Visible = false
        minIcon:SetIcon(want and "plus" or "minus") -- mesmos ícones da Redz

        local dur = animations and 0.25 or 0
        local p = main.Position
        local topY = main.AbsolutePosition.Y -- onde está o topo da janela na tela agora
        local newH = want and HEADER or height
        local dy = (newH - (want and height or HEADER)) / 2 -- compensação da âncora central (topo fica parado)
        if want and grip then grip.Visible = false end
        if not want then body.Visible = true end

        local tw = tween(main, dur, {
            Size = UDim2.fromOffset(width, newH),
            Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + dy),
        })
        task.spawn(function()
            if tw then tw.Completed:Wait() end
            if Window._destroyed then return end
            task.wait() -- deixa o layout atualizar o AbsolutePosition
            -- rede de segurança: se o topo saiu do lugar (ex.: escala automática em tela pequena),
            -- devolve a janela exatamente para onde estava
            local err = topY - main.AbsolutePosition.Y
            if main.Visible and math.abs(err) > 0.5 then
                local q = main.Position
                main.Position = UDim2.new(q.X.Scale, q.X.Offset, q.Y.Scale, q.Y.Offset + err)
            end
            if want then
                if Window._collapsed then body.Visible = false end
            elseif grip and not Window._collapsed then
                grip.Visible = true
            end
            collapsing = false
        end)
    end
    function Window:IsCollapsed() return Window._collapsed == true end

    function Window:Destroy(instant)
        if Window._destroyed then return end
        flushAutoSave()
        Window._destroyed = true
        tipToken = tipToken + 1
        if animations and not instant and gui.Parent then
            tween(uiScale, 0.15, { Scale = uiScale.Scale * 0.94 })
            task.wait(0.15)
        end
        for _, c in ipairs(Window._conns) do pcall(function() c:Disconnect() end) end
        for i, w in ipairs(Library.Windows) do
            if w == Window then table.remove(Library.Windows, i) break end
        end
        gui:Destroy()
        if cfg.OnClose then safe(cfg.OnClose) end
    end

    --- Igual ao Window:CloseBtn da Redz: pede confirmação e fecha (destrói) a janela
    function Window:CloseBtn()
        if confirmClose then
            Window:Dialog({
                Title = "Fechar",
                Content = "Deseja realmente fechar o Astryx Hub?",
                Buttons = {
                    { Title = "Cancelar" },
                    { Title = "Confirmar", Style = "danger", Callback = function() Window:Destroy() end },
                },
            })
        else
            Window:Destroy()
        end
    end

    closeBtn.MouseButton1Click:Connect(function() Window:CloseBtn() end)
    minBtn.MouseButton1Click:Connect(function() Window:MinimizeBtn() end)

    connect(UserInputService.InputBegan, function(input, processed)
        if processed or Window._listening > 0 then return end
        if input.KeyCode == toggleKey then Window:Minimize() end
    end)

    -- botão flutuante (estilo Redz, Window:AddMinimizeButton): fica SEMPRE visível, é arrastável
    -- (não sai da tela) e um clique mostra/esconde a janela inteira.
    --   Window:AddMinimizeButton({
    --       Button = { Image = "droplets" | "rbxassetid://123", Size = UDim2.fromOffset(35, 35), BackgroundTransparency = 0 },
    --       Corner = { CornerRadius = UDim.new(1, 0) },
    --   })
    local function viewport()
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then
            local cam = workspace.CurrentCamera
            vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        end
        return vp
    end

    function Window:AddMinimizeButton(opts)
        if type(opts) ~= "table" then opts = {} end
        local old = Window.FloatingButton
        if old then old:Destroy() end
        Window.FloatingButton, Window.MobileButton = nil, nil

        local bcfg = type(opts.Button) == "table" and opts.Button or {}
        local ccfg = type(opts.Corner) == "table" and opts.Corner or {}
        local w, h = 46, 46
        if typeof(bcfg.Size) == "UDim2" then
            w, h = bcfg.Size.X.Offset, bcfg.Size.Y.Offset
        elseif type(bcfg.Size) == "number" then
            w, h = bcfg.Size, bcfg.Size
        end
        w, h = math.max(w, 24), math.max(h, 24)

        local vp = viewport()
        local px, py = 16, vp.Y / 2 - h / 2
        if type(ui.BtnX) == "number" and type(ui.BtnY) == "number" then px, py = ui.BtnX, ui.BtnY end
        px = math.clamp(px, 0, math.max(0, vp.X - w))
        py = math.clamp(py, 0, math.max(0, vp.Y - h))

        local mb = new("TextButton", {
            Name = "FloatingToggle", Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(px, py),
            AutoButtonColor = false, Text = "", ZIndex = 20,
            BackgroundTransparency = type(bcfg.BackgroundTransparency) == "number" and bcfg.BackgroundTransparency or 0,
            Theme = { BackgroundColor3 = "Element" }, Parent = gui,
        }, {
            new("UICorner", { CornerRadius = typeof(ccfg.CornerRadius) == "UDim" and ccfg.CornerRadius or UDim.new(0, 14) }),
            stroke(0.55, "AccentText"), -- aro na cor do tema: o botão é fácil de achar na tela
        })

        local img = bcfg.Image or opts.Icon or cfg.Icon or "droplets"
        if type(img) == "number" or (type(img) == "string" and img:find("^rbxasset")) then
            -- imagem própria: preenche o botão, sem tingir
            new("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -10, 1, -10), BackgroundTransparency = 1,
                Image = resolveIconId(img) or "", ScaleType = Enum.ScaleType.Fit, Parent = mb,
            })
        else
            local isz = math.floor(math.min(w, h) * 0.48)
            makeIcon(mb, img, isz, "Text", { Position = UDim2.new(0.5, -isz / 2, 0.5, -isz / 2) })
        end

        mb.MouseEnter:Connect(function() tween(mb, 0.12, { BackgroundColor3 = Theme.ElementHover }) end)
        mb.MouseLeave:Connect(function() tween(mb, 0.12, { BackgroundColor3 = Theme.Element }) end)

        local moved, startM, sx0, sy0 = false, nil, 0, 0
        dragInput(mb,
            function(input)
                moved, startM = false, input.Position
                sx0, sy0 = mb.AbsolutePosition.X, mb.AbsolutePosition.Y
            end,
            function(pos)
                local dx, dy = pos.X - startM.X, pos.Y - startM.Y
                if not moved and math.abs(dx) + math.abs(dy) > 8 then moved = true end
                if moved then
                    local v2 = viewport()
                    mb.Position = UDim2.fromOffset(
                        math.clamp(sx0 + dx, 0, math.max(0, v2.X - w)),
                        math.clamp(sy0 + dy, 0, math.max(0, v2.Y - h)))
                end
            end,
            function()
                if moved then saveUi() else Window:Minimize() end
            end)

        Window.FloatingButton = mb
        Window.MobileButton = mb
        return mb
    end

    if cfg.FloatingButton ~= false and cfg.MobileButton ~= false then
        Window:AddMinimizeButton(type(cfg.MinimizeButton) == "table" and cfg.MinimizeButton or nil)
    end

    if animations then
        local target = uiScale.Scale
        uiScale.Scale = target * 0.95
        tween(uiScale, 0.35, { Scale = target })
    end

    Library.Windows[#Library.Windows + 1] = Window
    return Window
end

pcall(function() env.AstryxLib = Library end)

return Library
