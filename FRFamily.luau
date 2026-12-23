-- FR | Family - Çok amaçlı menü (Hareket, Görsel, Yardımcı, Kayıt)
-- Kayıt motoru: UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw
-- (Kütüphane lisansı gereği bu kredi satırı silinmemelidir.)

local Params = {
    RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
    BackupURL = "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/",
    USSI = "saveinstance",
    Extension = ".luau",
    USSI_FOLDER = "ussi_cache/",
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

local SAVE_DIR = "USSI_Saves/"

---------------------------------------------------------------------
-- Renkler (siyah / gri / kırmızı)
---------------------------------------------------------------------
local C = {
    bg = Color3.fromRGB(12, 12, 14),
    panel = Color3.fromRGB(24, 24, 28),
    gray = Color3.fromRGB(52, 52, 58),
    grayLight = Color3.fromRGB(150, 150, 158),
    red = Color3.fromRGB(205, 30, 42),
    redDark = Color3.fromRGB(120, 18, 26),
    text = Color3.fromRGB(235, 235, 238),
    disabled = Color3.fromRGB(38, 38, 42),
}

local State = {
    running = false,
    data = nil,
    diskFile = nil,
    canSave = false,
    startTime = 0,
    endTime = 0,
    noscripts = false,
    sound = true,
    afk = false,
    est = nil,
}

---------------------------------------------------------------------
-- Genel yardımcılar
---------------------------------------------------------------------
local function getContainer()
    local ok, p = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
    if ok and p then return p end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local container = getContainer()
for _, n in ipairs({ "FR_Family_Menu", "FR_ESP", "FR_Family_Badge" }) do
    local o = container:FindFirstChild(n)
    if o then o:Destroy() end
end

local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
end

local function mk(class, props, parentObj)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parentObj then o.Parent = parentObj end
    return o
end
local function corner(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function stroke(o, color, th)
    return mk("UIStroke", { Color = color, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local function getChar()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and (char:FindFirstChild("HumanoidRootPart") or (hum and hum.RootPart))
    return char, hum, root
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

---------------------------------------------------------------------
-- Pencere
---------------------------------------------------------------------
local gui = mk("ScreenGui", {
    Name = "FR_Family_Menu",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, container)

-- Kayıt sırasında 3D çizim kapalıyken beyaz ekran yerine siyah perde
local curtain = mk("Frame", {
    Name = "Perde", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
    BorderSizePixel = 0, Visible = false, ZIndex = 0,
}, gui)

local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 400)
local W = math.clamp(vp.X - 24, 340, 580)
local H = math.clamp(vp.Y - 40, 250, 360)
local SIDE_W = W < 450 and 92 or 120

local CENTER_POS = UDim2.new(0.5, -W / 2, 0.5, -H / 2)

local main = mk("Frame", {
    Size = UDim2.fromOffset(W * 0.85, H * 0.85),
    Position = UDim2.new(0.5, -W * 0.425, 0.5, -H * 0.425),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true,
    BackgroundTransparency = 1,
}, gui)
corner(main, 12)
local mainStroke = stroke(main, C.red, 1.5)
mainStroke.Transparency = 1

-- Açılış animasyonu
TweenService:Create(main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.fromOffset(W, H), Position = CENTER_POS, BackgroundTransparency = 0,
}):Play()
TweenService:Create(mainStroke, TweenInfo.new(0.28), { Transparency = 0 }):Play()

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(36, 36, 42), BorderSizePixel = 0 }, main)
mk("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 178)), Rotation = 90 }, header)
local function titleText(accent)
    return string.format('<font color="rgb(%d,%d,%d)">FR</font> <font color="rgb(150,150,158)">|</font> Family',
        math.floor(accent.R * 255 + 0.5), math.floor(accent.G * 255 + 0.5), math.floor(accent.B * 255 + 0.5))
end
local titleLabel = mk("TextLabel", {
    Size = UDim2.new(0, 160, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1,
    RichText = true, Font = Enum.Font.GothamBlack, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = C.text, Text = titleText(C.red),
}, header)

local timerLabel = mk("TextLabel", {
    Size = UDim2.fromOffset(110, 40), Position = UDim2.new(1, -196, 0, 0), BackgroundTransparency = 1,
    Text = "", Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right,
    TextColor3 = C.grayLight,
}, header)

local closeBtn = mk("TextButton", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -36, 0, 6), BackgroundColor3 = C.red,
    Text = "X", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
}, header)
corner(closeBtn, 6)
local miniBtn = mk("TextButton", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -70, 0, 6), BackgroundColor3 = C.gray,
    Text = "-", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
}, header)
corner(miniBtn, 6)

mk("UIGradient", {
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.75) }),
}, mk("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromOffset(0, 40), BackgroundColor3 = C.red, BorderSizePixel = 0 }, main))

local body = mk("Frame", { Size = UDim2.new(1, 0, 1, -42), Position = UDim2.fromOffset(0, 42), BackgroundTransparency = 1 }, main)

local side = mk("ScrollingFrame", {
    Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScrollBarThickness = 0,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, body)
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, side)
mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, side)

-- Kenar çubuğu: üstte profil kartı, en altta Discord adresi
do
    local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = C.bg, BorderSizePixel = 0, LayoutOrder = 0 }, side)
    corner(card, 10)
    stroke(card, C.gray, 1).Transparency = 0.5
    local av = mk("ImageLabel", {
        Size = UDim2.fromOffset(38, 38), Position = UDim2.new(0.5, -19, 0, 8), BackgroundColor3 = C.gray,
        BorderSizePixel = 0, Image = "",
    }, card)
    corner(av, 19)
    mk("TextLabel", {
        Size = UDim2.new(1, -8, 0, 14), Position = UDim2.fromOffset(4, 50), BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    mk("TextLabel", {
        Size = UDim2.new(1, -8, 0, 12), Position = UDim2.fromOffset(4, 63), BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.grayLight,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    task.spawn(function()
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and av.Parent then av.Image = img end
    end)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "discord.gg/frfamily", Font = Enum.Font.Gotham,
        TextSize = 10, TextColor3 = C.grayLight, LayoutOrder = 999,
    }, side)
end

local content = mk("Frame", {
    Size = UDim2.new(1, -(SIDE_W + 10), 1, -8), Position = UDim2.fromOffset(SIDE_W + 6, 4), BackgroundTransparency = 1,
}, body)

-- Sürükleme
do
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(i)
        if isPress(i) then dragging, dragStart, startPos = true, i.Position, main.Position end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if isPress(i) then dragging = false end
    end)
end

-- Küçült / büyüt
local minimized = false
miniBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        Size = minimized and UDim2.fromOffset(W, 42) or UDim2.fromOffset(W, H),
    }):Play()
    miniBtn.Text = minimized and "+" or "-"
end)
-- (Menüyü gizle / göster tuşu artık Ayarlar sekmesindeki tuş atamalarında; varsayılan sağ Shift)

---------------------------------------------------------------------
-- Kapatınca kalan küçük rozet (basınca menü tekrar açılır) ve bildirimler
---------------------------------------------------------------------
local badgeGui = mk("ScreenGui", {
    Name = "FR_Family_Badge", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 200,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, container)

local badge = mk("TextButton", {
    Name = "Rozet", Size = UDim2.fromOffset(200, 38), AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 12), BackgroundColor3 = C.bg, AutoButtonColor = false, Text = "",
    Visible = false,
}, badgeGui)
corner(badge, 19)
local badgeStroke = stroke(badge, C.red, 1.5)
do
    local dot = mk("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 16, 0.5, -4), BackgroundColor3 = C.red, BorderSizePixel = 0,
    }, badge)
    corner(dot, 4)
    mk("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(32, 0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = C.text, Text = "discord.gg/frfamily",
    }, badge)
end

local mainRestorePos = CENTER_POS
local busy = false

local function showMain()
    if busy then return end
    busy = true
    badge.Visible = false
    main.Visible = true
    main.Position = UDim2.new(mainRestorePos.X.Scale, mainRestorePos.X.Offset + W * 0.075,
        mainRestorePos.Y.Scale, mainRestorePos.Y.Offset + H * 0.075)
    main.Size = UDim2.fromOffset(W * 0.85, minimized and 42 or H * 0.85)
    main.BackgroundTransparency = 1
    mainStroke.Transparency = 1
    TweenService:Create(main, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = minimized and UDim2.fromOffset(W, 42) or UDim2.fromOffset(W, H),
        Position = mainRestorePos, BackgroundTransparency = 0,
    }):Play()
    TweenService:Create(mainStroke, TweenInfo.new(0.24), { Transparency = 0 }):Play()
    task.delay(0.25, function() busy = false end)
end

local function hideToBadge()
    if busy then return end
    busy = true
    mainRestorePos = main.Position
    TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        Size = UDim2.fromOffset(W * 0.3, 38), Position = UDim2.new(0.5, -W * 0.15, 0, 12), BackgroundTransparency = 1,
    }):Play()
    TweenService:Create(mainStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
    task.wait(0.21)
    main.Visible = false
    badge.Visible = true
    badgeStroke.Transparency = 1
    TweenService:Create(badgeStroke, TweenInfo.new(0.18), { Transparency = 0 }):Play()
    busy = false
end

badge.MouseButton1Click:Connect(showMain)

-- Bildirim kartları (sağ altta belirip kaybolur)
local notify
do
    local holder = mk("Frame", {
        Size = UDim2.fromOffset(250, 320), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
        BackgroundTransparency = 1,
    }, badgeGui)
    mk("UIListLayout", {
        Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
    }, holder)
    local counter = 0
    notify = function(text, kind)
        counter += 1
        local accent = (kind == "error") and C.red or C.text
        local card = mk("Frame", {
            Size = UDim2.fromOffset(250, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel,
            BorderSizePixel = 0, BackgroundTransparency = 1, LayoutOrder = counter,
        }, holder)
        corner(card, 8)
        local st = stroke(card, C.gray, 1)
        st.Transparency = 1
        local bar = mk("Frame", {
            Size = UDim2.new(0, 3, 1, -12), Position = UDim2.fromOffset(7, 6), BackgroundColor3 = accent,
            BorderSizePixel = 0, BackgroundTransparency = 1,
        }, card)
        corner(bar, 2)
        local lbl = mk("TextLabel", {
            Size = UDim2.new(1, -26, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(18, 0),
            BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text, TextTransparency = 1,
        }, card)
        mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, lbl)

        local fi = TweenInfo.new(0.18)
        TweenService:Create(card, fi, { BackgroundTransparency = 0.05 }):Play()
        TweenService:Create(st, fi, { Transparency = 0.4 }):Play()
        TweenService:Create(bar, fi, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(lbl, fi, { TextTransparency = 0 }):Play()
        task.delay(2.8, function()
            if not card.Parent then return end
            local fo = TweenInfo.new(0.25)
            TweenService:Create(card, fo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(st, fo, { Transparency = 1 }):Play()
            TweenService:Create(bar, fo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(lbl, fo, { TextTransparency = 1 }):Play()
            task.wait(0.3)
            card:Destroy()
        end)
    end
end

---------------------------------------------------------------------
-- Bileşenler (sekme, anahtar, kaydırıcı, düğme)
---------------------------------------------------------------------
local pages, tabBtns, orderOf = {}, {}, {}
local tabBars, currentTab = {}, nil
local function nextOrder(p)
    orderOf[p] = (orderOf[p] or 0) + 1
    return orderOf[p]
end

local function selectTab(name)
    currentTab = name
    for n, bar in pairs(tabBars) do
        TweenService:Create(bar, TweenInfo.new(0.15), { BackgroundTransparency = (n == name) and 0 or 1 }):Play()
    end
    for n, p in pairs(pages) do
        if n == name then
            p.Visible = true
            p.Position = UDim2.fromOffset(24, 0)
            local t = TweenService:Create(p, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(0, 0) })
            t:Play()
        else
            p.Visible = false
        end
    end
    for n, b in pairs(tabBtns) do
        local on = (n == name)
        TweenService:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = on and C.redDark or C.bg, TextColor3 = on and C.text or C.grayLight,
        }):Play()
    end
end

local tabCount = 0
local function addTab(name, dotColor)
    tabCount += 1
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.bg, Text = name, Font = Enum.Font.GothamBold,
        TextSize = 12, TextColor3 = C.grayLight, LayoutOrder = tabCount, TextXAlignment = Enum.TextXAlignment.Left,
    }, side)
    corner(btn, 8)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 24) }, btn)
    if dotColor then
        corner(mk("Frame", {
            Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, -16, 0.5, -4), BackgroundColor3 = dotColor, BorderSizePixel = 0,
        }, btn), 4)
    end
    -- Aktif sekmeyi gösteren sol kırmızı çizgi ve üzerine gelince açılan arka plan
    local accent = mk("Frame", {
        Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, -24, 0.5, -9), BackgroundColor3 = C.red,
        BorderSizePixel = 0, BackgroundTransparency = 1,
    }, btn)
    corner(accent, 2)
    tabBars[name] = accent
    btn.MouseEnter:Connect(function()
        if currentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(30, 30, 35) }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= name then
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = C.bg }):Play()
        end
    end)
    local page = mk("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.red, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, page)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamBlack,
        TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text, LayoutOrder = 0,
    }, page)
    pages[name], tabBtns[name] = page, btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

local function row(page, h)
    local r = mk("Frame", {
        Size = UDim2.new(1, 0, 0, h or 38), BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = nextOrder(page),
    }, page)
    corner(r, 8)
    stroke(r, C.gray, 1).Transparency = 0.6
    mk("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 212)), Rotation = 90 }, r)
    return r
end

local function addSection(page, text)
    local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = nextOrder(page) }, page)
    corner(mk("Frame", {
        Size = UDim2.fromOffset(3, 12), Position = UDim2.new(0, 2, 0.5, -6), BackgroundColor3 = C.red, BorderSizePixel = 0,
    }, f), 2)
    mk("TextLabel", {
        Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.grayLight, TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
end

local function addToggle(page, text, default, cb)
    local r = row(page, 38)
    mk("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text,
        TextWrapped = true,
    }, r)
    local sw = mk("TextButton", {
        Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -56, 0.5, -11), BackgroundColor3 = C.gray,
        Text = "", AutoButtonColor = false,
    }, r)
    corner(sw, 11)
    local knob = mk("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = C.text, BorderSizePixel = 0 }, sw)
    corner(knob, 9)
    local val = false
    local function set(v)
        val = v
        TweenService:Create(knob, TweenInfo.new(0.12), { Position = v and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2) }):Play()
        sw.BackgroundColor3 = v and C.red or C.gray
        if cb then task.spawn(cb, v) end
    end
    sw.MouseButton1Click:Connect(function() set(not val) end)
    if default then set(true) end
    return set, function() return val end
end

local function addSlider(page, text, min, max, default, cb)
    local r = row(page, 56)
    mk("TextLabel", {
        Size = UDim2.new(1, -80, 0, 20), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text,
    }, r)
    local valLbl = mk("TextLabel", {
        Size = UDim2.fromOffset(58, 20), Position = UDim2.new(1, -70, 0, 6), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.red,
    }, r)
    local barBg = mk("Frame", { Size = UDim2.new(1, -24, 0, 8), Position = UDim2.fromOffset(12, 38), BackgroundColor3 = C.gray, BorderSizePixel = 0 }, r)
    corner(barBg, 4)
    local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.red, BorderSizePixel = 0 }, barBg)
    corner(fill, 4)
    local knob = mk("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.text, BorderSizePixel = 0 }, barBg)
    corner(knob, 8)

    local function setVal(v, fire)
        v = math.clamp(math.floor(v + 0.5), min, max)
        local a = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.new(a, -8, 0.5, -8)
        valLbl.Text = tostring(v)
        if fire and cb then cb(v) end
    end
    local function fromX(x)
        local rel = (x - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X)
        setVal(min + (max - min) * math.clamp(rel, 0, 1), true)
    end

    local dragging = false
    local hit = mk("TextButton", { Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, 26), BackgroundTransparency = 1, Text = "" }, r)
    hit.InputBegan:Connect(function(i)
        if isPress(i) then
            dragging = true
            page.ScrollingEnabled = false
            fromX(i.Position.X)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if isPress(i) and dragging then
            dragging = false
            page.ScrollingEnabled = true
        end
    end)
    setVal(default, false)
    return setVal
end

local function addButton(page, text, cb, color)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = color or C.red, Text = text, Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = C.text, LayoutOrder = nextOrder(page),
    }, page)
    corner(b, 8)
    -- Hover: beyaz ince çerçeve; tıklama: kısa saydamlık parlaması (düğmenin kendi rengine dokunmaz)
    local hoverStroke = stroke(b, Color3.new(1, 1, 1), 1)
    hoverStroke.Transparency = 1
    b.MouseEnter:Connect(function()
        TweenService:Create(hoverStroke, TweenInfo.new(0.12), { Transparency = 0.55 }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(hoverStroke, TweenInfo.new(0.12), { Transparency = 1 }):Play()
    end)
    b.MouseButton1Click:Connect(function()
        b.BackgroundTransparency = 0.4
        TweenService:Create(b, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
        if cb then task.spawn(cb) end
    end)
    return b
end

local function addTextBox(page, h, text)
    local r = row(page, h)
    stroke(r, C.gray, 1)
    return mk("TextLabel", {
        Size = UDim2.new(1, -20, 1, -16), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1, Text = text or "",
        Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.text,
    }, r)
end

---------------------------------------------------------------------
-- Uçuş için ekran düğmeleri (telefonda yukarı / aşağı)
---------------------------------------------------------------------
local Fly = { on = false, speed = 60, up = false, down = false }
local flyPad = mk("Frame", {
    Size = UDim2.fromOffset(84, 120), Position = UDim2.new(1, -100, 0.5, -60), BackgroundColor3 = C.bg,
    BorderSizePixel = 0, Visible = false,
}, gui)
corner(flyPad, 10)
stroke(flyPad, C.red, 1.5)
local function padBtn(text, y, key)
    local b = mk("TextButton", {
        Size = UDim2.new(1, -12, 0, 48), Position = UDim2.fromOffset(6, y), BackgroundColor3 = C.redDark,
        Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false,
    }, flyPad)
    corner(b, 8)
    b.InputBegan:Connect(function(i)
        if isPress(i) then Fly[key] = true b.BackgroundColor3 = C.red end
    end)
    b.InputEnded:Connect(function(i)
        if isPress(i) then Fly[key] = false b.BackgroundColor3 = C.redDark end
    end)
end
padBtn("Yukarı", 6, "up")
padBtn("Aşağı", 62, "down")

---------------------------------------------------------------------
-- HAREKET özellikleri
---------------------------------------------------------------------
local Speed = { on = false, value = 60, orig = 16 }
local Jump = { on = false, value = 100, orig = 50 }
local Noclip = { on = false }
local InfJump = { on = false }
local FOV = { on = false, value = 70, orig = 70 }

local function setFly(on)
    Fly.on = on
    flyPad.Visible = on
    if not on then
        Fly.up, Fly.down = false, false
        local _, hum, root = getChar()
        if hum then hum.PlatformStand = false end
        if root then root.AssemblyLinearVelocity = Vector3.zero end
    end
end

local function setSpeed(on)
    local _, hum = getChar()
    if on and hum and not Speed.on then Speed.orig = hum.WalkSpeed end
    Speed.on = on
    if not on and hum then hum.WalkSpeed = Speed.orig end
end

local function setJump(on)
    local _, hum = getChar()
    if on and hum and not Jump.on then
        pcall(function() Jump.orig = hum.JumpPower end)
    end
    Jump.on = on
    if not on and hum then pcall(function() hum.JumpPower = Jump.orig end) end
end

local function setFOV(on)
    local cam = workspace.CurrentCamera
    if on and cam and not FOV.on then FOV.orig = cam.FieldOfView end
    FOV.on = on
    if not on and cam then cam.FieldOfView = FOV.orig end
end

bind(UserInputService.JumpRequest, function()
    if InfJump.on then
        local _, hum = getChar()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

bind(RunService.Stepped, function()
    if Noclip.on then
        local char = LocalPlayer.Character
        if char then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
            end
        end
    end
end)

---------------------------------------------------------------------
-- GÖRSEL özellikleri
---------------------------------------------------------------------
local FB = { on = false, saved = nil }
local SH = { on = false, saved = nil }
local ESP = { on = false, objs = {}, acc = 0 }
local espFolder = mk("Folder", { Name = "FR_ESP" }, container)

local function setFullbright(on)
    if on and not FB.on then
        FB.saved = {
            Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
            Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
        }
        pcall(function()
            Lighting.Ambient = Color3.fromRGB(178, 178, 178)
            Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        end)
    end
    FB.on = on
    if not on and FB.saved then
        for k, v in pairs(FB.saved) do pcall(function() Lighting[k] = v end) end
        FB.saved = nil
    end
end

local function setShadows(on)
    if on and not SH.on then SH.saved = Lighting.GlobalShadows end
    SH.on = on
    if on then
        pcall(function() Lighting.GlobalShadows = false end)
    elseif SH.saved ~= nil then
        pcall(function() Lighting.GlobalShadows = SH.saved end)
        SH.saved = nil
    end
end

local function clearESP(p)
    local o = ESP.objs[p]
    if not o then return end
    for _, x in ipairs(o.items) do pcall(function() x:Destroy() end) end
    for _, c in ipairs(o.conns) do pcall(function() c:Disconnect() end) end
    ESP.objs[p] = nil
end

local function buildESP(p)
    clearESP(p)
    local o = { items = {}, conns = {} }
    ESP.objs[p] = o
    local function attach(char)
        for _, x in ipairs(o.items) do pcall(function() x:Destroy() end) end
        o.items, o.label = {}, nil
        if not char then return end
        local hl = mk("Highlight", {
            Adornee = char, FillColor = C.red, FillTransparency = 0.6, OutlineColor = Color3.new(1, 1, 1),
            OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        }, espFolder)
        table.insert(o.items, hl)
        local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        if head then
            local bb = mk("BillboardGui", {
                Adornee = head, Size = UDim2.fromOffset(150, 22), StudsOffset = Vector3.new(0, 2.5, 0), AlwaysOnTop = true,
            }, espFolder)
            o.label = mk("TextLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = p.DisplayName, Font = Enum.Font.GothamBold,
                TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4,
            }, bb)
            table.insert(o.items, bb)
        end
    end
    table.insert(o.conns, p.CharacterAdded:Connect(function(ch)
        task.wait(0.3)
        if ESP.on and ESP.objs[p] == o then attach(ch) end
    end))
    attach(p.Character)
end

local function setESP(on)
    ESP.on = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then buildESP(p) end
        end
    else
        for p in pairs(table.clone(ESP.objs)) do clearESP(p) end
    end
end
bind(Players.PlayerAdded, function(p) if ESP.on and p ~= LocalPlayer then buildESP(p) end end)
bind(Players.PlayerRemoving, function(p) clearESP(p) end)

---------------------------------------------------------------------
-- Ana döngü (hız, zıplama, uçma, FOV, aydınlık, ESP mesafesi)
---------------------------------------------------------------------
bind(RunService.Heartbeat, function(dt)
    local _, hum, root = getChar()
    local cam = workspace.CurrentCamera

    if hum then
        if Speed.on then hum.WalkSpeed = Speed.value end
        if Jump.on then pcall(function() hum.UseJumpPower = true hum.JumpPower = Jump.value end) end
    end

    if Fly.on and hum and root and cam then
        local cf = cam.CFrame
        local flatLook = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        flatLook = flatLook.Magnitude > 0.001 and flatLook.Unit or Vector3.new(0, 0, -1)
        local flatRight = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
        flatRight = flatRight.Magnitude > 0.001 and flatRight.Unit or Vector3.new(1, 0, 0)
        local md = hum.MoveDirection
        local dir = cf.LookVector * md:Dot(flatLook) + cf.RightVector * md:Dot(flatRight)
        if Fly.up or UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if Fly.down or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        hum.PlatformStand = true
        root.AssemblyLinearVelocity = dir.Magnitude > 0.05 and dir.Unit * Fly.speed or Vector3.zero
    end

    if FOV.on and cam then cam.FieldOfView = FOV.value end

    if FB.on then
        pcall(function()
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 1e6
        end)
    end
    if SH.on then pcall(function() Lighting.GlobalShadows = false end) end

    if ESP.on then
        ESP.acc += dt
        if ESP.acc > 0.4 then
            ESP.acc = 0
            if root then
                for p, o in pairs(ESP.objs) do
                    local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                    if o.label and tr then
                        o.label.Text = string.format("%s [%dm]", p.DisplayName, math.floor((root.Position - tr.Position).Magnitude))
                    end
                end
            end
        end
    end
end)

---------------------------------------------------------------------
-- YARDIMCI özellikleri
---------------------------------------------------------------------
local afkConn
local afkToken = 0
local function setAfk(on)
    State.afk = on
    afkToken += 1
    if afkConn then afkConn:Disconnect() afkConn = nil end
    if not on then return end
    pcall(function()
        for _, c in ipairs(getconnections(LocalPlayer.Idled)) do c:Disable() end
    end)
    afkConn = LocalPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
    local myToken = afkToken
    task.spawn(function()
        while State.afk and afkToken == myToken do
            task.wait(45)
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)
end

local function stopSpectate()
    local cam = workspace.CurrentCamera
    local _, hum = getChar()
    if cam and hum then cam.CameraSubject = hum end
end

local function teleportLook()
    local _, _, root = getChar()
    local cam = workspace.CurrentCamera
    if not (root and cam) then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local res = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1000, params)
    if res then
        root.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0))
        return true
    end
    return false
end

---------------------------------------------------------------------
-- KAYIT özellikleri (SaveInstance)
---------------------------------------------------------------------
local SSI
local function getSSI()
    if SSI then return SSI end
    local Cache = Params.USSI_FOLDER .. Params.USSI .. Params.Extension
    local function fetch(url)
        local ok, src = pcall(game.HttpGet, game, url .. Params.USSI .. Params.Extension, true)
        return ok and src and src ~= "" and loadstring(src, Params.USSI), src
    end
    local fn, src = fetch(Params.RepoURL)
    if not fn and Params.BackupURL then fn, src = fetch(Params.BackupURL) end
    if fn then
        task.spawn(function()
            pcall(makefolder, Params.USSI_FOLDER)
            pcall(writefile, Cache, src)
        end)
    else
        local ok, cached = pcall(readfile, Cache)
        fn = ok and cached and cached ~= "" and loadstring(cached, Params.USSI)
    end
    if not fn then return nil, "Kayıt kütüphanesi yüklenemedi. İnternetini kontrol et." end
    local ok, res = pcall(fn)
    if ok and type(res) == "function" then
        SSI = res
        return SSI
    end
    return nil, "Kütüphane başlatılamadı: " .. tostring(res)
end

local savedQuality
local function lowGraphics(on)
    pcall(function() RunService:Set3dRenderingEnabled(not on) end)
    curtain.Visible = on
    pcall(function()
        local r = settings().Rendering
        if on then
            savedQuality = savedQuality or r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
        elseif savedQuality then
            r.QualityLevel = savedQuality
            savedQuality = nil
        end
    end)
end

local function playDone(success)
    if not State.sound then return end
    task.spawn(function()
        for _ = 1, success and 1 or 3 do
            pcall(function()
                local s = Instance.new("Sound")
                s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
                s.Volume = 1
                s.Parent = SoundService
                s:Play()
                task.delay(4, function() s:Destroy() end)
            end)
            task.wait(0.4)
        end
    end)
end

local totalInstances = #game:GetDescendants()
local sweep = 0
local watched, lastText, pct, smoothPct, etaSmooth, samples = {}, "", nil, 0, nil, {}

local function track(o)
    if o:IsA("TextLabel") and not o:IsDescendantOf(gui) and not o:IsDescendantOf(espFolder) then
        table.insert(watched, o)
    end
end
local function parseProgress(t)
    local p = t:match("(%d+%.?%d*)%s*%%")
    if p then return math.clamp(tonumber(p) / 100, 0, 1) end
    local a, b = t:match("(%d+)%s*/%s*(%d+)")
    if a and b and tonumber(b) > 0 then return math.clamp(tonumber(a) / tonumber(b), 0, 1) end
end
local function fmtTime(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", s // 60, s % 60)
end
local descConn
local function startWatching()
    table.clear(watched)
    lastText, pct, smoothPct, etaSmooth = "", nil, 0, nil
    table.clear(samples)
    for _, o in ipairs(container:GetDescendants()) do track(o) end
    descConn = container.DescendantAdded:Connect(track)
end
local function stopWatching()
    if descConn then descConn:Disconnect() descConn = nil end
    table.clear(watched)
end
local function memMB()
    local ok, v = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
    return ok and math.floor(v) or 0
end

-- Boyut tahmini: nesne sayısı x nesne başına ortalama bayt (her kayıttan sonra öğrenir)
local CAL_FILE = SAVE_DIR .. "kalibrasyon.txt"
local bytesPerInstance
pcall(function()
    local n = tonumber(readfile(CAL_FILE))
    if n and n > 50 and n < 20000 then bytesPerInstance = n end
end)
local function estimateText()
    local n = totalInstances
    local lo, hi, note
    if bytesPerInstance then
        lo, hi, note = n * bytesPerInstance * 0.75, n * bytesPerInstance * 1.25, "önceki kayda göre"
    else
        lo, hi, note = n * 400, n * 1500, "kaba tahmin"
    end
    return string.format("Tahmini boyut: %.0f-%.0f MB (%s)", lo / 1048576, hi / 1048576, note)
end

---------------------------------------------------------------------
-- SEKMELER
---------------------------------------------------------------------
-- Yerçekimi, suda dibe yürüme, Ctrl + tık ile ışınlanma
local Extra = { grav = { on = false, value = 196, orig = 196 }, water = { on = false }, ctp = { on = false } }
do
    function Extra.setGravity(on)
        if on and not Extra.grav.on then Extra.grav.orig = workspace.Gravity end
        Extra.grav.on = on
        if not on then workspace.Gravity = Extra.grav.orig end
    end
    function Extra.setWater(on)
        Extra.water.on = on
        if not on then
            local _, hum = getChar()
            if hum then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end) end
        end
    end
    bind(RunService.Heartbeat, function()
        if Extra.grav.on then workspace.Gravity = Extra.grav.value end
        if Extra.water.on then
            local _, hum = getChar()
            if hum then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false) end) end
        end
    end)
    bind(UserInputService.InputBegan, function(i, gp)
        if gp or not Extra.ctp.on then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then return end
        local cam = workspace.CurrentCamera
        local _, _, root = getChar()
        if not (cam and root) then return end
        local mp = UserInputService:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mp.X, mp.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local res = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
        if res then
            root.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0))
            notify("Işınlandın.")
        end
    end)
end

-- Ek özellikler: saat, sis, zoom, renk filtresi, efekt kapatma, oyuncuları gizleme, sabitleme, ölüm konumuna dönme
Extra.clock = { on = false, value = 14, orig = 14 }
Extra.fog = { on = false }
Extra.zoom = { on = false }
Extra.cc = { on = false, sat = 100, con = 100, fx = nil }
Extra.fx = { on = false, list = {} }
Extra.hide = { on = false, acc = 0 }
Extra.anchor = { on = false }
Extra.death = { on = false, cf = nil }
do
    local ccName = "FR_ColorFilter"

    function Extra.setClock(on)
        if on and not Extra.clock.on then Extra.clock.orig = Lighting.ClockTime end
        Extra.clock.on = on
        if not on then pcall(function() Lighting.ClockTime = Extra.clock.orig end) end
    end

    local fogSaved
    function Extra.setFog(on)
        if on and not Extra.fog.on then
            fogSaved = { FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart }
            local atm = Lighting:FindFirstChildOfClass("Atmosphere")
            if atm then fogSaved.Density = atm.Density end
        end
        Extra.fog.on = on
        if not on and fogSaved then
            pcall(function()
                Lighting.FogEnd = fogSaved.FogEnd
                Lighting.FogStart = fogSaved.FogStart
                local atm = Lighting:FindFirstChildOfClass("Atmosphere")
                if atm and fogSaved.Density then atm.Density = fogSaved.Density end
            end)
            fogSaved = nil
        end
    end

    local zoomSaved
    function Extra.setZoom(on)
        if on and not Extra.zoom.on then
            zoomSaved = { LocalPlayer.CameraMaxZoomDistance, LocalPlayer.CameraMinZoomDistance }
        end
        Extra.zoom.on = on
        if not on and zoomSaved then
            pcall(function()
                LocalPlayer.CameraMaxZoomDistance = zoomSaved[1]
                LocalPlayer.CameraMinZoomDistance = zoomSaved[2]
            end)
            zoomSaved = nil
        end
    end

    local function ccApply()
        local e = Extra.cc.fx
        if e then
            e.Saturation = (Extra.cc.sat - 100) / 100
            e.Contrast = (Extra.cc.con - 100) / 100
        end
    end
    function Extra.setCC(on)
        Extra.cc.on = on
        if on then
            if not Extra.cc.fx then
                Extra.cc.fx = mk("ColorCorrectionEffect", { Name = ccName }, Lighting)
            end
            ccApply()
        elseif Extra.cc.fx then
            Extra.cc.fx:Destroy()
            Extra.cc.fx = nil
        end
    end
    function Extra.setSat(v)
        Extra.cc.sat = v
        ccApply()
    end
    function Extra.setCon(v)
        Extra.cc.con = v
        ccApply()
    end

    function Extra.setFx(on)
        if on and not Extra.fx.on then
            Extra.fx.list = {}
            local function scan(root)
                for _, o in ipairs(root:GetChildren()) do
                    if o:IsA("PostEffect") and o.Name ~= ccName and o.Enabled then
                        table.insert(Extra.fx.list, o)
                        o.Enabled = false
                    end
                end
            end
            scan(Lighting)
            if workspace.CurrentCamera then scan(workspace.CurrentCamera) end
        end
        Extra.fx.on = on
        if not on then
            for _, o in ipairs(Extra.fx.list) do
                pcall(function() o.Enabled = true end)
            end
            Extra.fx.list = {}
        end
    end

    function Extra.setHide(on)
        Extra.hide.on = on
        if not on then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character then
                    for _, d in ipairs(p.Character:GetDescendants()) do
                        if d:IsA("BasePart") then pcall(function() d.LocalTransparencyModifier = 0 end) end
                    end
                end
            end
        end
    end

    function Extra.setAnchor(on)
        Extra.anchor.on = on
        local _, _, root = getChar()
        if root then root.Anchored = on end
    end

    bind(RunService.Heartbeat, function(dt)
        if Extra.clock.on then pcall(function() Lighting.ClockTime = Extra.clock.value end) end
        if Extra.fog.on then
            pcall(function()
                Lighting.FogEnd = 1e6
                local atm = Lighting:FindFirstChildOfClass("Atmosphere")
                if atm then atm.Density = 0 end
            end)
        end
        if Extra.zoom.on then
            pcall(function()
                LocalPlayer.CameraMaxZoomDistance = 1e5
                LocalPlayer.CameraMinZoomDistance = 0.5
            end)
        end
        if Extra.hide.on then
            Extra.hide.acc += dt
            if Extra.hide.acc > 0.5 then
                Extra.hide.acc = 0
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        for _, d in ipairs(p.Character:GetDescendants()) do
                            if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
                        end
                    end
                end
            end
        end
    end)

    -- Ölünce aynı yerde doğ
    local function hookChar(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            hum.Died:Connect(function()
                local r = char:FindFirstChild("HumanoidRootPart")
                if r then Extra.death.cf = r.CFrame end
            end)
        end
        if Extra.death.on and Extra.death.cf then
            local root = char:WaitForChild("HumanoidRootPart", 5)
            if root then
                task.wait(0.5)
                root.CFrame = Extra.death.cf
                Extra.death.cf = nil
                notify("Ölüm konumuna dönüldü.")
            end
        end
    end
    bind(LocalPlayer.CharacterAdded, function(c) task.spawn(hookChar, c) end)
    if LocalPlayer.Character then task.spawn(hookChar, LocalPlayer.Character) end
end

local Tg = {}   -- ana sayfadaki hızlı kutucukların bağlanacağı anahtarlar
local pgHome = addTab("Ana Sayfa", Color3.fromRGB(255, 95, 95))
local pgMove = addTab("Hareket", Color3.fromRGB(0, 200, 255))
local pgVisual = addTab("Görsel", Color3.fromRGB(170, 110, 255))
local pgHelp = addTab("Yardımcı", Color3.fromRGB(60, 220, 130))
local pgScan = addTab("Tarama", Color3.fromRGB(255, 170, 40))
local pgSave = addTab("Kayıt", Color3.fromRGB(255, 220, 60))
local pgSet = addTab("Ayarlar", Color3.fromRGB(200, 200, 212))

-- Hareket
addSection(pgMove, "Uçma")
Tg.fly = { addToggle(pgMove, "Uçma", false, setFly) }
addSlider(pgMove, "Uçma hızı", 10, 300, Fly.speed, function(v) Fly.speed = v end)
addSection(pgMove, "Koşma ve zıplama")
Tg.speed = { addToggle(pgMove, "Hız", false, setSpeed) }
addSlider(pgMove, "Yürüme hızı", 16, 300, Speed.value, function(v) Speed.value = v end)
addToggle(pgMove, "Zıplama gücü", false, setJump)
addSlider(pgMove, "Zıplama değeri", 50, 400, Jump.value, function(v) Jump.value = v end)
Tg.inf = { addToggle(pgMove, "Sonsuz zıplama", false, function(v) InfJump.on = v end) }
addSection(pgMove, "Diğer")
Tg.noclip = { addToggle(pgMove, "Duvardan geç (noclip)", false, function(v) Noclip.on = v end) }
addSection(pgMove, "Fizik")
Tg.grav = { addToggle(pgMove, "Yerçekimi ayarı", false, Extra.setGravity) }
addSlider(pgMove, "Yerçekimi değeri", 0, 400, Extra.grav.value, function(v) Extra.grav.value = v end)
Tg.water = { addToggle(pgMove, "Suda dibe yürü", false, Extra.setWater) }
Tg.ctp = { addToggle(pgMove, "Ctrl + tık ile ışınlan (PC)", false, function(v) Extra.ctp.on = v end) }
addSection(pgMove, "Konum")
Tg.anchor = { addToggle(pgMove, "Yerinde dur (sabitle)", false, Extra.setAnchor) }
Tg.death = { addToggle(pgMove, "Ölünce aynı yerde doğ", false, function(v) Extra.death.on = v end) }

-- Görsel
addSection(pgVisual, "Görünüm")
Tg.esp = { addToggle(pgVisual, "Oyuncu çerçevesi (ESP)", false, setESP) }
Tg.fb = { addToggle(pgVisual, "Tam aydınlık", false, setFullbright) }
addToggle(pgVisual, "Gölgeleri kapat", false, setShadows)
addSection(pgVisual, "Kamera")
addToggle(pgVisual, "Görüş açısını (FOV) değiştir", false, setFOV)
addSlider(pgVisual, "FOV", 30, 120, FOV.value, function(v) FOV.value = v end)
addSection(pgVisual, "Ortam")
addToggle(pgVisual, "Gün saatini ayarla", false, Extra.setClock)
addSlider(pgVisual, "Saat (0-24)", 0, 24, Extra.clock.value, function(v) Extra.clock.value = v end)
addToggle(pgVisual, "Sisi kaldır", false, Extra.setFog)
addToggle(pgVisual, "Ekran efektlerini kapat", false, Extra.setFx)
addSection(pgVisual, "Renk filtresi")
addToggle(pgVisual, "Renk filtresi", false, Extra.setCC)
addSlider(pgVisual, "Doygunluk", 0, 200, 100, Extra.setSat)
addSlider(pgVisual, "Kontrast", 0, 200, 100, Extra.setCon)
addSection(pgVisual, "Kamera ve oyuncular")
addToggle(pgVisual, "Zoom sınırını kaldır", false, Extra.setZoom)
addToggle(pgVisual, "Diğer oyuncuları gizle", false, Extra.setHide)
addTextBox(pgVisual, 44, "ESP en fazla 31 oyuncuyu çerçeveler (Roblox sınırı).")

-- Yardımcı
local helpStatus
addSection(pgHelp, "Genel")
addToggle(pgHelp, "AFK koruması", true, setAfk)
addButton(pgHelp, "Bakılan yere ışınlan", function()
    helpStatus.Text = teleportLook() and "Işınlandın." or "Bakılan yerde bir yüzey bulunamadı."
end)
addButton(pgHelp, "İzlemeyi bırak", function()
    stopSpectate()
    helpStatus.Text = "İzleme bırakıldı."
end, C.gray)
addButton(pgHelp, "Karakteri sıfırla", function()
    local _, hum = getChar()
    if hum then
        hum.Health = 0
        notify("Karakter sıfırlandı.")
    end
end, C.gray)
addSection(pgHelp, "Sunucu")
addButton(pgHelp, "Yeniden gir", function()
    helpStatus.Text = "Yeniden giriliyor..."
    local ok, err = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    if not ok then helpStatus.Text = "Başarısız: " .. tostring(err) end
end, C.gray)
addButton(pgHelp, "Sunucu değiştir", function()
    helpStatus.Text = "Sunucu aranıyor..."
    local ok, err = pcall(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
        local data = HttpService:JSONDecode(game:HttpGet(url))
        local list = {}
        for _, s in ipairs(data.data or {}) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then
                table.insert(list, s.id)
            end
        end
        if #list == 0 then error("uygun sunucu bulunamadı") end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(1, #list)], LocalPlayer)
    end)
    if not ok then helpStatus.Text = "Başarısız: " .. tostring(err) end
end, C.gray)
helpStatus = addTextBox(pgHelp, 44, "Hazır.")

addSection(pgHelp, "Oyuncu bilgisi (listede adına dokun)")
local infoBox = addTextBox(pgHelp, 100, "Bir oyuncunun adına dokununca bilgileri burada görünür.")
local function showInfo(p)
    infoBox.Text = "Bilgi alınıyor..."
    task.spawn(function()
        local lines = {
            string.format("%s (@%s)", p.DisplayName, p.Name),
            string.format("Kullanıcı kimliği: %d", p.UserId),
            string.format("Hesap yaşı: %d gün", p.AccountAge),
            "Takım: " .. (p.Team and p.Team.Name or "Yok"),
        }
        local _, _, root = getChar()
        local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if root and tr then
            table.insert(lines, string.format("Mesafe: %d metre", math.floor((root.Position - tr.Position).Magnitude)))
        end
        if hum then
            table.insert(lines, string.format("Can: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth)))
        end
        local ok, friend = pcall(function() return LocalPlayer:IsFriendsWith(p.UserId) end)
        if ok then table.insert(lines, "Arkadaşın mı: " .. (friend and "Evet" or "Hayır")) end
        infoBox.Text = table.concat(lines, "\n")
    end)
end

addSection(pgHelp, "Oyuncular")
addButton(pgHelp, "Listeyi yenile", function() end, C.gray)  -- aşağıda yeniden bağlanır
local plist = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    LayoutOrder = nextOrder(pgHelp),
}, pgHelp)
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, plist)

local function refreshPlayers()
    for _, c in ipairs(plist:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    local any = false
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            any = true
            local r = row(plist, 40)
            local nameBtn = mk("TextButton", {
                Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = p.DisplayName, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = C.text, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false,
            }, r)
            nameBtn.MouseButton1Click:Connect(function() showInfo(p) end)
            local tp = mk("TextButton", {
                Size = UDim2.fromOffset(66, 28), Position = UDim2.new(1, -140, 0.5, -14), BackgroundColor3 = C.red,
                Text = "Işınlan", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
            }, r)
            corner(tp, 6)
            local sp = mk("TextButton", {
                Size = UDim2.fromOffset(60, 28), Position = UDim2.new(1, -68, 0.5, -14), BackgroundColor3 = C.gray,
                Text = "İzle", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
            }, r)
            corner(sp, 6)
            tp.MouseButton1Click:Connect(function()
                local _, _, root = getChar()
                local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if root and tr then
                    root.CFrame = tr.CFrame + Vector3.new(0, 3, 0)
                    helpStatus.Text = p.DisplayName .. " yanına ışınlandın."
                else
                    helpStatus.Text = "Oyuncunun karakteri bulunamadı."
                end
            end)
            sp.MouseButton1Click:Connect(function()
                local cam = workspace.CurrentCamera
                local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                if cam and hum then
                    cam.CameraSubject = hum
                    helpStatus.Text = p.DisplayName .. " izleniyor."
                else
                    helpStatus.Text = "Oyuncunun karakteri bulunamadı."
                end
            end)
        end
    end
    if not any then
        local r = row(plist, 36)
        mk("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
            Text = "Başka oyuncu yok.", Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.grayLight,
        }, r)
    end
end
-- "Listeyi yenile" düğmesini asıl işleve bağla
for _, ch in ipairs(pgHelp:GetChildren()) do
    if ch:IsA("TextButton") and ch.Text == "Listeyi yenile" then
        ch.MouseButton1Click:Connect(refreshPlayers)
    end
end
bind(Players.PlayerAdded, function() task.wait(0.5) refreshPlayers() end)
bind(Players.PlayerRemoving, function() task.wait(0.2) refreshPlayers() end)
refreshPlayers()

-- Kayıtlı konumlar (bu oyun oturumu boyunca)
do
    addSection(pgHelp, "Kayıtlı konumlar")
    local wpList
    local points, counter = {}, 0

    local function renderPoints()
        for _, c in ipairs(wpList:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        if #points == 0 then
            local r = row(wpList, 36)
            mk("TextLabel", {
                Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = "Henüz konum kaydedilmedi.", Font = Enum.Font.Gotham, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.grayLight,
            }, r)
            return
        end
        for i, pt in ipairs(points) do
            local r = row(wpList, 40)
            mk("TextLabel", {
                Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = pt.name, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = C.text, TextTruncate = Enum.TextTruncate.AtEnd,
            }, r)
            local go = mk("TextButton", {
                Size = UDim2.fromOffset(66, 28), Position = UDim2.new(1, -140, 0.5, -14), BackgroundColor3 = C.red,
                Text = "Işınlan", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
            }, r)
            corner(go, 6)
            local del = mk("TextButton", {
                Size = UDim2.fromOffset(60, 28), Position = UDim2.new(1, -68, 0.5, -14), BackgroundColor3 = C.gray,
                Text = "Sil", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
            }, r)
            corner(del, 6)
            go.MouseButton1Click:Connect(function()
                local _, _, root = getChar()
                if root then
                    root.CFrame = pt.cf
                    notify(pt.name .. " konumuna ışınlandın.")
                end
            end)
            del.MouseButton1Click:Connect(function()
                table.remove(points, i)
                renderPoints()
            end)
        end
    end

    addButton(pgHelp, "Bulunduğum konumu kaydet", function()
        local _, _, root = getChar()
        if not root then
            notify("Karakter bulunamadı.", "error")
            return
        end
        counter += 1
        table.insert(points, { name = "Konum " .. counter, cf = root.CFrame })
        renderPoints()
        notify("Konum kaydedildi.")
    end, C.red)
    wpList = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(pgHelp),
    }, pgHelp)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, wpList)
    renderPoints()
end

-- Kayıt
local startBtn, saveBtn, bar, status

local function setBarFull(color)
    bar.Position = UDim2.new(0, 0, 0, 0)
    TweenService:Create(bar, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color }):Play()
end
local function setSaveActive(active, text)
    State.canSave = active
    saveBtn.BackgroundColor3 = active and C.red or C.disabled
    saveBtn.TextColor3 = active and C.text or C.grayLight
    if text then saveBtn.Text = text end
end

local function onStart()
    if State.running then return end
    State.running = true
    State.data = nil
    State.startTime = os.clock()
    startBtn.Text = "Kaydediliyor..."
    startBtn.BackgroundColor3 = C.gray
    setSaveActive(false, "Dosyayı İndir")
    bar.BackgroundColor3 = C.red
    totalInstances = #game:GetDescendants()
    State.est = estimateText()
    startWatching()
    status.Text = "Kayıt kütüphanesi yükleniyor..."

    task.spawn(function()
        local synsaveinstance, loadErr = getSSI()
        local ok, err
        if synsaveinstance then
            lowGraphics(true)
            ok, err = pcall(function()
                synsaveinstance({
                    ShowStatus = true,
                    noscripts = State.noscripts,
                    SafeMode = false,
                    AntiIdle = true,
                    IsolateLocalPlayer = true,
                    IsolateStarterPlayer = true,
                    BoostFPS = false,
                    Callback = function(data) State.data = data end,
                })
            end)
        else
            ok, err = false, loadErr
        end

        State.running = false
        stopWatching()
        lowGraphics(false)
        State.endTime = os.clock()
        timerLabel.Text = "Süre " .. fmtTime(State.endTime - State.startTime)
        startBtn.Text = "Kaydı Başlat"
        startBtn.BackgroundColor3 = C.red

        if ok and State.data then
            setBarFull(C.red)
            setSaveActive(true, "Dosyayı İndir")
            local autoName = string.format("%s%s_%d.rbxlx", SAVE_DIR, tostring(game.PlaceId), os.time())
            pcall(makefolder, SAVE_DIR)
            local wok = pcall(writefile, autoName, State.data)
            State.diskFile = wok and autoName or State.diskFile
            status.Text = string.format("Bitti! Süre: %s  |  Boyut: %.2f MB\n%s\n%s",
                fmtTime(State.endTime - State.startTime), #State.data / 1048576,
                wok and ("Diske yazıldı: " .. autoName) or "Diske yazılamadı, butona bas.",
                State.est or "")
            pcall(function()
                bytesPerInstance = #State.data / math.max(1, totalInstances)
                writefile(CAL_FILE, tostring(math.floor(bytesPerInstance)))
            end)
            playDone(true)
            notify("Kayıt tamamlandı.")
        else
            setBarFull(C.redDark)
            status.Text = "Hata: " .. tostring(err or "veri alınamadı")
            playDone(false)
            notify("Kayıt başarısız oldu.", "error")
        end
    end)
end

local function onSave()
    if not State.canSave then return end
    local data = State.data
    if not data and State.diskFile then
        local rok, r = pcall(readfile, State.diskFile)
        data = rok and r or nil
    end
    if not data then return end
    local name = string.format("%s_%d.rbxlx", tostring(game.PlaceId), os.time())
    local ok, err = pcall(writefile, name, data)
    status.Text = ok and ("Kaydedildi: " .. name .. "\n(Executor'un workspace klasöründe)")
        or ("Yazma hatası: " .. tostring(err))
end

-- Tarama (RemoteEvent / RemoteFunction listesi): gruplama, arama, filtre, toplu kopyalama
do
    local copyFn = (type(setclipboard) == "function" and setclipboard)
        or (type(toclipboard) == "function" and toclipboard)
        or nil

    local keywords = {}
    for w in ("and break do else elseif end false for function if in local nil not or repeat return then true until while"):gmatch("%a+") do
        keywords[w] = true
    end

    -- game:GetService("ReplicatedStorage").Remotes.Satinal gibi kopyalanabilir yol
    local function luaPath(inst)
        local chain, cur = {}, inst
        while cur and cur ~= game do
            table.insert(chain, 1, cur)
            cur = cur.Parent
        end
        if #chain == 0 then return "game" end
        local s = string.format('game:GetService("%s")', chain[1].ClassName)
        for i = 2, #chain do
            local nm = chain[i].Name
            if nm:match("^[%a_][%w_]*$") and not keywords[nm] then
                s = s .. "." .. nm
            else
                s = s .. string.format("[%q]", nm)
            end
        end
        return s
    end

    local entries, shown = {}, {}
    local kindFilter, searchText, renderToken = "Hepsi", "", 0
    local MAX_ROWS = 250
    local render, runScan

    addSection(pgScan, "Açıkları Tara")
    local scanStatus = addTextBox(pgScan, 44, copyFn
        and "Taramak için aşağıdaki butona bas."
        or "Bu executor'da kopyalama (setclipboard) desteklenmiyor, yollar yine de görünür.")
    addButton(pgScan, "Tara", function() runScan() end, C.red)

    -- Arama kutusu
    local sr = row(pgScan, 38)
    local box = mk("TextBox", {
        Size = UDim2.new(1, -20, 1, -12), Position = UDim2.fromOffset(10, 6), BackgroundTransparency = 1,
        Text = "", PlaceholderText = "Ara (isim veya yol)...", PlaceholderColor3 = C.grayLight, ClearTextOnFocus = false,
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
    }, sr)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        searchText = box.Text
        renderToken += 1
        local mine = renderToken
        task.delay(0.3, function()
            if mine == renderToken then render() end
        end)
    end)

    -- Tür filtresi
    local filterBtns = {}
    local function setFilter(name)
        kindFilter = name
        for n, b in pairs(filterBtns) do
            b.BackgroundColor3 = (n == name) and C.red or C.gray
        end
        render()
    end
    local fr = row(pgScan, 40)
    for i, def in ipairs({ { "Hepsi", "Hepsi" }, { "RemoteEvent", "Event" }, { "RemoteFunction", "Function" } }) do
        local b = mk("TextButton", {
            Size = UDim2.new(1 / 3, -8, 1, -10), Position = UDim2.new((i - 1) / 3, 5, 0, 5),
            BackgroundColor3 = (def[1] == kindFilter) and C.red or C.gray, Text = def[2], Font = Enum.Font.GothamBold,
            TextSize = 12, TextColor3 = C.text,
        }, fr)
        corner(b, 6)
        filterBtns[def[1]] = b
        b.MouseButton1Click:Connect(function() setFilter(def[1]) end)
    end

    -- Toplu kopyalama
    local function visibleList()
        local out, q = {}, searchText:lower()
        for _, e in ipairs(entries) do
            if (kindFilter == "Hepsi" or e.kind == kindFilter) and (q == "" or e.lower:find(q, 1, true)) then
                table.insert(out, e)
            end
        end
        return out
    end
    local function copyLines(list, label)
        if #list == 0 then notify("Kopyalanacak sonuç yok.", "error") return end
        if not copyFn then notify("Bu executor'da kopyalama desteklenmiyor.", "error") return end
        local lines = {}
        for i, e in ipairs(list) do lines[i] = string.format("%s -- %s", e.path, e.kind) end
        local ok = pcall(copyFn, table.concat(lines, "\n"))
        if ok then
            notify(string.format("%d adet kopyalandı (%s).", #list, label))
        else
            notify("Kopyalama başarısız oldu.", "error")
        end
    end

    local cr = row(pgScan, 44)
    local function copyBtn(i, text, fn)
        local b = mk("TextButton", {
            Size = UDim2.new(0.5, -8, 1, -12), Position = UDim2.new((i - 1) * 0.5, 5, 0, 6), BackgroundColor3 = C.red,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        }, cr)
        corner(b, 6)
        b.MouseButton1Click:Connect(fn)
    end
    copyBtn(1, "Görünenleri kopyala", function() copyLines(visibleList(), "görünenler") end)
    copyBtn(2, "Tümünü kopyala", function() copyLines(entries, "tümü") end)

    -- Sonuç listesi
    local scanList = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(pgScan),
    }, pgScan)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scanList)

    local function infoRow(text)
        local r = row(scanList, 36)
        mk("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = text,
            Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.grayLight,
        }, r)
    end

    render = function()
        for _, c in ipairs(scanList:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        shown = visibleList()
        local groups, order = {}, {}
        local nEvent, nFunc = 0, 0
        for _, e in ipairs(shown) do
            if not groups[e.service] then
                groups[e.service] = {}
                table.insert(order, e.service)
            end
            table.insert(groups[e.service], e)
            if e.kind == "RemoteFunction" then nFunc += 1 else nEvent += 1 end
        end
        table.sort(order)

        local rendered = 0
        for _, svc in ipairs(order) do
            if rendered >= MAX_ROWS then break end
            local list = groups[svc]
            local h = row(scanList, 34)
            h.BackgroundColor3 = C.redDark
            mk("TextLabel", {
                Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = string.format("%s  (%d)", svc, #list), Font = Enum.Font.GothamBold, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text,
            }, h)
            local gb = mk("TextButton", {
                Size = UDim2.fromOffset(100, 24), Position = UDim2.new(1, -108, 0.5, -12), BackgroundColor3 = C.bg,
                Text = "Grubu kopyala", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
            }, h)
            corner(gb, 6)
            gb.MouseButton1Click:Connect(function() copyLines(list, svc) end)

            for _, e in ipairs(list) do
                if rendered >= MAX_ROWS then break end
                rendered += 1
                local r = row(scanList, 46)
                mk("TextLabel", {
                    Size = UDim2.new(1, -84, 0, 16), Position = UDim2.fromOffset(10, 5), BackgroundTransparency = 1,
                    Text = e.kind, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = (e.kind == "RemoteFunction") and C.text or C.red,
                }, r)
                mk("TextLabel", {
                    Size = UDim2.new(1, -84, 0, 20), Position = UDim2.fromOffset(10, 22), BackgroundTransparency = 1,
                    Text = e.path, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = C.text, TextTruncate = Enum.TextTruncate.AtEnd,
                }, r)
                local cp = mk("TextButton", {
                    Size = UDim2.fromOffset(62, 30), Position = UDim2.new(1, -70, 0.5, -15),
                    BackgroundColor3 = copyFn and C.red or C.disabled, Text = "Kopyala", Font = Enum.Font.GothamBold,
                    TextSize = 11, TextColor3 = copyFn and C.text or C.grayLight,
                }, r)
                corner(cp, 6)
                cp.MouseButton1Click:Connect(function() copyLines({ e }, "1 satır") end)
            end
        end

        if #entries == 0 then
            infoRow("Henüz tarama yapılmadı ya da hiç sonuç bulunamadı.")
        elseif #shown == 0 then
            infoRow("Bu arama ve filtreyle eşleşen sonuç yok.")
        elseif #shown > rendered then
            infoRow(string.format("Performans için ilk %d sonuç gösteriliyor. Kopyalama düğmeleri %d sonucun hepsini alır.", rendered, #shown))
        end
        if #entries > 0 then
            scanStatus.Text = string.format("%d sonuç gösteriliyor (%d RemoteEvent, %d RemoteFunction). Toplam bulunan: %d.",
                #shown, nEvent, nFunc, #entries)
        end
    end

    runScan = function()
        scanStatus.Text = "Taranıyor..."
        entries = {}
        local ok = pcall(function()
            local n = 0
            for _, inst in ipairs(game:GetDescendants()) do
                if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
                    local path = luaPath(inst)
                    local root = inst
                    while root.Parent and root.Parent ~= game do root = root.Parent end
                    table.insert(entries, {
                        kind = inst.ClassName, path = path, lower = path:lower(), service = root.Name,
                    })
                end
                n += 1
                if n % 3000 == 0 then task.wait() end   -- uzun taramada oyunu dondurma
            end
        end)
        if not ok then
            scanStatus.Text = "Tarama sırasında bir hata oluştu."
            notify("Tarama başarısız oldu.", "error")
            return
        end
        table.sort(entries, function(a, b) return a.path < b.path end)
        render()
        notify(string.format("Tarama bitti: %d sonuç.", #entries))
    end

    render()
end

addSection(pgSave, "Ayarlar")
addToggle(pgSave, "Scriptleri de kaydet (yavaş)", true, function(v) State.noscripts = not v end)
local soundReady = false
addToggle(pgSave, "Bitiş sesi", true, function(v)
    State.sound = v
    if v and soundReady then playDone(true) end   -- açarken denemek için bir kez çalar
end)
addSection(pgSave, "Kayıt")
startBtn = addButton(pgSave, "Kaydı Başlat", onStart, C.red)
saveBtn = addButton(pgSave, "Dosyayı İndir", onSave, C.disabled)
saveBtn.TextColor3 = C.grayLight

local barRow = row(pgSave, 22)
local barBg = mk("Frame", { Size = UDim2.new(1, -16, 0, 10), Position = UDim2.fromOffset(8, 6), BackgroundColor3 = C.gray, BorderSizePixel = 0, ClipsDescendants = true }, barRow)
corner(barBg, 5)
bar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.red, BorderSizePixel = 0 }, barBg)
corner(bar, 5)

status = addTextBox(pgSave, 130, "Hazır.\n" .. estimateText())

-- Bu oyun için önceki kayıt varsa tekrar kaydetmeden indirilebilir
pcall(function()
    local prefix = SAVE_DIR .. tostring(game.PlaceId) .. "_"
    local best
    for _, f in ipairs(listfiles(SAVE_DIR)) do
        f = f:gsub("\\", "/")
        local short = SAVE_DIR .. f:match("([^/]+)$")
        if short:sub(1, #prefix) == prefix and (not best or short > best) then best = short end
    end
    if best then
        State.diskFile = best
        setSaveActive(true, "Dosyayı İndir (önceki kayıt)")
        status.Text = "Bu oyun için önceki kayıt bulundu:\n" .. best .. "\n" .. estimateText()
    end
end)

-- Kayıt sırasında canlı ilerleme, süre ve bellek
local acc = 0
bind(RunService.RenderStepped, function(dt)
    if not State.running then return end

    acc += dt
    if acc >= 0.3 then
        acc = 0
        for i = #watched, 1, -1 do
            local l = watched[i]
            if not l.Parent then
                table.remove(watched, i)
            elseif l.Text ~= "" then
                local p = parseProgress(l.Text)
                if p then pct = p lastText = l.Text
                elseif lastText == "" then lastText = l.Text end
            end
        end
    end

    local elapsed = os.clock() - State.startTime
    timerLabel.Text = "Süre " .. fmtTime(elapsed)
    if pct and pct > 0.01 then
        smoothPct += (pct - smoothPct) * math.min(1, dt * 6)
        bar.Position = UDim2.new(0, 0, 0, 0)
        bar.Size = UDim2.new(smoothPct, 0, 1, 0)

        local now = os.clock()
        if #samples == 0 or samples[#samples].p ~= pct then
            table.insert(samples, { t = now, p = pct })
        end
        while #samples > 2 and now - samples[1].t > 90 do table.remove(samples, 1) end
        local eta = elapsed * (1 - pct) / pct
        local s1, s2 = samples[1], samples[#samples]
        if s2.t - s1.t > 5 and s2.p > s1.p then
            eta = (1 - pct) / ((s2.p - s1.p) / (s2.t - s1.t))
        end
        etaSmooth = etaSmooth and (etaSmooth + (eta - etaSmooth) * math.min(1, dt * 2)) or eta

        status.Text = string.format("%%%d  |  Geçen: %s  |  Kalan: ~%s\nBellek: %d MB\n%s",
            math.floor(pct * 100), fmtTime(elapsed), fmtTime(etaSmooth), memMB(), lastText) .. "\n" .. (State.est or "")
    else
        sweep = (sweep + dt * 0.6) % 1.4
        bar.Position = UDim2.new(sweep - 0.4, 0, 0, 0)
        bar.Size = UDim2.new(0.4, 0, 1, 0)
        status.Text = string.format("Geçen: %s  |  Kalan süre: hesaplanıyor...\nBellek: %d MB\n%s",
            fmtTime(elapsed), memMB(),
            lastText ~= "" and lastText or ("Oyunda yaklaşık " .. totalInstances .. " nesne var.")) .. "\n" .. (State.est or "")
    end
end)

---------------------------------------------------------------------
-- Ayarlar sekmesi: tema rengi, tuş atamaları (PC) ve ayarların diske kaydı
---------------------------------------------------------------------
do
    local SETTINGS_FILE = SAVE_DIR .. "ayarlar.txt"
    local THEMES = {
        { "Kırmızı", Color3.fromRGB(205, 30, 42), Color3.fromRGB(120, 18, 26) },
        { "Mavi", Color3.fromRGB(45, 120, 235), Color3.fromRGB(24, 64, 130) },
        { "Mor", Color3.fromRGB(140, 90, 235), Color3.fromRGB(74, 48, 130) },
        { "Yeşil", Color3.fromRGB(40, 180, 100), Color3.fromRGB(20, 96, 54) },
        { "Turuncu", Color3.fromRGB(240, 140, 30), Color3.fromRGB(135, 76, 16) },
        { "Pembe", Color3.fromRGB(235, 80, 150), Color3.fromRGB(130, 42, 82) },
    }
    local themeName = "Kırmızı"
    local swatches = {}
    local binds = { menu = Enum.KeyCode.RightShift }
    local bindBtns = {}
    local listening

    local function saveSettings()
        local lines = { "tema=" .. themeName }
        for act, kc in pairs(binds) do
            table.insert(lines, "bind." .. act .. "=" .. kc.Name)
        end
        pcall(makefolder, SAVE_DIR)
        pcall(writefile, SETTINGS_FILE, table.concat(lines, "\n"))
    end

    local function refreshBind(key)
        local b = bindBtns[key]
        if b then b.Text = binds[key] and binds[key].Name or "Yok" end
    end

    -- Eski vurgu rengindeki her şeyi yeni renge çevirir
    local function applyTheme(def, silent)
        local name, accent, dark = def[1], def[2], def[3]
        themeName = name
        for n, s in pairs(swatches) do
            local st = s:FindFirstChildOfClass("UIStroke")
            if st then st.Transparency = (n == name) and 0 or 1 end
        end
        local oldA, oldD = C.red, C.redDark
        if oldA == accent then return end
        C.red, C.redDark = accent, dark
        local function swap(c)
            if c == oldA then return accent end
            if c == oldD then return dark end
            return nil
        end
        for _, root in ipairs({ gui, badgeGui, espFolder }) do
            for _, o in ipairs(root:GetDescendants()) do
                if not o:GetAttribute("NoTheme") then
                    pcall(function()
                        if o:IsA("UIStroke") then
                            local n = swap(o.Color)
                            if n then o.Color = n end
                        elseif o:IsA("Highlight") then
                            local n = swap(o.FillColor)
                            if n then o.FillColor = n end
                        elseif o:IsA("GuiObject") then
                            local n = swap(o.BackgroundColor3)
                            if n then o.BackgroundColor3 = n end
                            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                                local t = swap(o.TextColor3)
                                if t then o.TextColor3 = t end
                            end
                            if o:IsA("ScrollingFrame") then
                                local b = swap(o.ScrollBarImageColor3)
                                if b then o.ScrollBarImageColor3 = b end
                            end
                        end
                    end)
                end
            end
        end
        titleLabel.Text = titleText(accent)
        if not silent then
            saveSettings()
            notify("Tema: " .. name)
        end
    end

    addSection(pgSet, "Tema")
    local tr = row(pgSet, 68)
    mk("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Text = "Vurgu rengi",
        Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text,
    }, tr)
    for i, def in ipairs(THEMES) do
        local s = mk("TextButton", {
            Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12 + (i - 1) * 36, 32), BackgroundColor3 = def[2],
            Text = "", AutoButtonColor = false,
        }, tr)
        s:SetAttribute("NoTheme", true)
        corner(s, 14)
        stroke(s, Color3.new(1, 1, 1), 2).Transparency = 1
        swatches[def[1]] = s
        s.MouseButton1Click:Connect(function() applyTheme(def) end)
    end

    -- Tuş atamaları
    local function flip(key)
        return function()
            local t = Tg[key]
            if t then t[1](not t[2]()) end
        end
    end
    local ACTIONS = {
        { "fly", "Uçma", flip("fly") },
        { "speed", "Hız", flip("speed") },
        { "noclip", "Duvardan geç", flip("noclip") },
        { "inf", "Sonsuz zıplama", flip("inf") },
        { "esp", "Oyuncu çerçevesi", flip("esp") },
        { "fb", "Tam aydınlık", flip("fb") },
        { "menu", "Menüyü gizle / göster", function() gui.Enabled = not gui.Enabled end },
    }

    addSection(pgSet, "Tuş atamaları (PC)")
    addTextBox(pgSet, 52, "Düğmeye bas, sonra bir tuşa bas. Escape veya Backspace atamayı siler. Telefonda kullanılmaz.")
    for _, a in ipairs(ACTIONS) do
        local key, label = a[1], a[2]
        local r = row(pgSet, 38)
        mk("TextLabel", {
            Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = label,
            Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.text,
            TextWrapped = true,
        }, r)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(96, 26), Position = UDim2.new(1, -106, 0.5, -13), BackgroundColor3 = C.gray,
            Text = "Yok", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        }, r)
        corner(b, 6)
        bindBtns[key] = b
        b.MouseButton1Click:Connect(function()
            listening = key
            b.Text = "Tuşa bas..."
        end)
    end

    bind(UserInputService.InputBegan, function(i, gp)
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if listening then
            local key = listening
            listening = nil
            if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
                binds[key] = nil
            else
                for k, kc in pairs(binds) do
                    if kc == i.KeyCode then
                        binds[k] = nil
                        refreshBind(k)
                    end
                end
                binds[key] = i.KeyCode
            end
            refreshBind(key)
            saveSettings()
            return
        end
        if gp then return end
        for k, kc in pairs(binds) do
            if kc == i.KeyCode then
                for _, a in ipairs(ACTIONS) do
                    if a[1] == k then task.spawn(a[3]) end
                end
            end
        end
    end)

    -- Kayıtlı ayarları yükle
    applyTheme(THEMES[1], true)   -- seçili temanın halkasını göster
    pcall(function()
        local data = readfile(SETTINGS_FILE)
        for line in data:gmatch("[^\r\n]+") do
            local k, v = line:match("^([^=]+)=(.+)$")
            if k == "tema" then
                for _, def in ipairs(THEMES) do
                    if def[1] == v then applyTheme(def, true) end
                end
            elseif k and k:sub(1, 5) == "bind." then
                local ok, kc = pcall(function() return Enum.KeyCode[v] end)
                if ok and kc then binds[k:sub(6)] = kc end
            end
        end
    end)
    for key in pairs(bindBtns) do refreshBind(key) end
end

---------------------------------------------------------------------
-- Ana Sayfa: canlı durum kartları + hızlı kutucuklar
---------------------------------------------------------------------
do
    addSection(pgHome, "Hoş geldin, " .. LocalPlayer.DisplayName)

    local statRow = row(pgHome, 64)
    local statLabels = {}
    local statColors = {
        Color3.fromRGB(0, 200, 255), Color3.fromRGB(60, 220, 130), Color3.fromRGB(255, 170, 40), Color3.fromRGB(170, 110, 255),
    }
    for idx, title in ipairs({ "FPS", "Ping", "Oyuncu", "Bellek" }) do
        local card = mk("Frame", {
            Size = UDim2.new(0.25, -6, 1, -12), Position = UDim2.new((idx - 1) * 0.25, 3, 0, 6),
            BackgroundColor3 = C.bg, BorderSizePixel = 0,
        }, statRow)
        corner(card, 8)
        corner(mk("Frame", {
            Size = UDim2.new(1, -16, 0, 3), Position = UDim2.fromOffset(8, 0), BackgroundColor3 = statColors[idx], BorderSizePixel = 0,
        }, card), 2)
        mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 1,
            Text = title, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.grayLight,
        }, card)
        statLabels[idx] = mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1,
            Text = "-", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = statColors[idx],
        }, card)
    end

    addSection(pgHome, "Hızlı kutucuklar")
    local grid = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(pgHome),
    }, pgHome)
    mk("UIGridLayout", {
        CellSize = UDim2.new(0.5, -4, 0, 40), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder,
    }, grid)

    local tiles = {}
    local tileColors = {
        Color3.fromRGB(0, 200, 255), Color3.fromRGB(60, 220, 130), Color3.fromRGB(255, 170, 40),
        Color3.fromRGB(170, 110, 255), Color3.fromRGB(255, 95, 150), Color3.fromRGB(255, 220, 60),
    }
    local function addTile(text, key)
        local set, get = Tg[key][1], Tg[key][2]
        local b = mk("TextButton", {
            BackgroundColor3 = C.panel, Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
            LayoutOrder = nextOrder(grid),
        }, grid)
        corner(b, 8)
        stroke(b, C.gray, 1).Transparency = 0.5
        b.TextXAlignment = Enum.TextXAlignment.Left
        mk("UIPadding", { PaddingLeft = UDim.new(0, 30) }, b)
        corner(mk("Frame", {
            Size = UDim2.fromOffset(10, 10), Position = UDim2.new(0, -20, 0.5, -5), BorderSizePixel = 0,
            BackgroundColor3 = tileColors[(#tiles % #tileColors) + 1],
        }, b), 5)
        b.MouseButton1Click:Connect(function() set(not get()) end)
        table.insert(tiles, { b = b, get = get })
    end
    local function addAction(text, fn)
        local b = mk("TextButton", {
            BackgroundColor3 = C.gray, Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
            LayoutOrder = nextOrder(grid),
        }, grid)
        corner(b, 8)
        b.MouseButton1Click:Connect(function() task.spawn(fn) end)
    end

    addTile("Uçma", "fly")
    addTile("Hız", "speed")
    addTile("Duvardan geç", "noclip")
    addTile("Sonsuz zıplama", "inf")
    addTile("Oyuncu çerçevesi", "esp")
    addTile("Tam aydınlık", "fb")
    addAction("Bakılan yere ışınlan", function()
        notify(teleportLook() and "Işınlandın." or "Bakılan yerde bir yüzey bulunamadı.")
    end)
    addAction("Menüyü küçült", hideToBadge)

    addSection(pgHome, "Konum ve oyun")
    local posBox = addTextBox(pgHome, 36, "Konum: -")
    local gameBox = addTextBox(pgHome, 84, "Oyun bilgisi alınıyor...")
    local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or nil
    local gameName = "-"
    task.spawn(function()
        local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
        if ok and info then gameName = info.Name end
    end)
    local function updateGame()
        gameBox.Text = string.format("%s\nPlaceId: %d\nSunucu: %s\nOyuncu: %d / %d",
            gameName, game.PlaceId, string.sub(game.JobId, 1, 8), #Players:GetPlayers(), Players.MaxPlayers)
    end
    updateGame()
    local copyRow = row(pgHome, 44)
    for i, def in ipairs({
        { "PlaceId kopyala", function() return tostring(game.PlaceId) end },
        { "JobId kopyala", function() return game.JobId end },
    }) do
        local b = mk("TextButton", {
            Size = UDim2.new(0.5, -8, 1, -12), Position = UDim2.new((i - 1) * 0.5, 5, 0, 6), BackgroundColor3 = C.gray,
            Text = def[1], Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        }, copyRow)
        corner(b, 6)
        b.MouseButton1Click:Connect(function()
            if clip then
                pcall(clip, def[2]())
                notify("Kopyalandı: " .. def[1]:gsub(" kopyala", ""))
            else
                notify("Bu executor'da kopyalama desteklenmiyor.", "error")
            end
        end)
    end

    local fps, timeAcc = 60, 0
    bind(RunService.Heartbeat, function(dt)
        fps = fps * 0.9 + (1 / math.max(dt, 0.001)) * 0.1
        timeAcc += dt
        if timeAcc < 0.5 then return end
        timeAcc = 0
        statLabels[1].Text = tostring(math.floor(fps + 0.5))
        local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        statLabels[2].Text = ok and (math.floor(ping) .. " ms") or "-"
        statLabels[3].Text = tostring(#Players:GetPlayers())
        statLabels[4].Text = memMB() .. " MB"
        local _, _, myRoot = getChar()
        if myRoot then
            local pos = myRoot.Position
            posBox.Text = string.format("Konum: %d, %d, %d", math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z))
        end
        updateGame()
        for _, t in ipairs(tiles) do
            local on = t.get()
            if t.last ~= on then
                t.last = on
                TweenService:Create(t.b, TweenInfo.new(0.15), { BackgroundColor3 = on and C.red or C.panel }):Play()
            end
        end
    end)
end

---------------------------------------------------------------------
-- Kapatma: küçük rozete küçülür, basınca aynı ayarlarla tekrar açılır.
-- (X menüyü gizler, açık hileleri kapatmaz. Oyundan çıkınca her şey
-- Roblox tarafından zaten sıfırlanır.)
---------------------------------------------------------------------
closeBtn.MouseButton1Click:Connect(function()
    task.spawn(hideToBadge)
end)

selectTab("Ana Sayfa")
task.delay(1, function() soundReady = true end)
