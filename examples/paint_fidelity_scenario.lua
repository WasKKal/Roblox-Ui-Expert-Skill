-- ============================================================================
-- paint_fidelity_scenario.lua — 渐变相乘 / 圆角裁剪 / 旋转裁剪 保真回归
-- 背景（真实 Roblox 行为）：
--   1. UIGradient 的颜色与 GuiObject 自身颜色（BackgroundColor3 / TextColor3 /
--      ImageColor3）相乘，而不是替换；底色非纯白时渐变会被压暗染色。
--   2. ClipsDescendants 只按矩形裁剪，不跟随 UICorner 圆角；需要圆角裁剪
--      必须把容器换成 CanvasGroup。
--   3. ClipsDescendants 会裁剪旋转后代，裁剪容器自身左/右边界会切出直线。
-- 旧 mock 把渐变当替换、给普通 Frame 套了圆角裁剪，导致这三类真机问题
-- 在 mock 里不可见。本场景用同一份 UI 同时画出正确/错误对照。
-- ============================================================================

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game:GetService("Players").LocalPlayer.PlayerGui

local function panel(x, y, title)
    local p = Instance.new("Frame", gui)
    p.Position = UDim2.fromOffset(x, y)
    p.Size = UDim2.fromOffset(230, 190)
    p.BackgroundColor3 = Color3.fromRGB(255, 246, 232)
    p.BorderSizePixel = 0
    local c = Instance.new("UICorner", p)
    c.CornerRadius = UDim.new(0, 12)
    local l = Instance.new("TextLabel", p)
    l.Position = UDim2.fromOffset(12, 8)
    l.Size = UDim2.fromOffset(206, 18)
    l.BackgroundTransparency = 1
    l.Text = title
    l.TextSize = 12
    l.Font = Enum.Font.GothamBold
    l.TextColor3 = Color3.fromRGB(43, 27, 23)
    l.TextXAlignment = Enum.TextXAlignment.Left
    return p
end

local function grad(parent, c1, c2, rot)
    local g = Instance.new("UIGradient", parent)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2),
    })
    g.Rotation = rot or 0
    return g
end

local ORANGE = Color3.fromRGB(255, 107, 53)
local RED = Color3.fromRGB(230, 57, 70)

-- 1) 渐变：底色橙 + 渐变（真机相乘 -> 压暗近似无渐变） vs 底色白（真机原色）
local p1 = panel(20, 20, "Tinted base (orange)")
local f1 = Instance.new("Frame", p1)
f1.Position = UDim2.fromOffset(12, 36)
f1.Size = UDim2.fromOffset(206, 60)
f1.BackgroundColor3 = ORANGE
f1.BorderSizePixel = 0
local q1 = Instance.new("UICorner", f1)
q1.CornerRadius = UDim.new(0, 10)
grad(f1, ORANGE, RED, 0)

local p2 = panel(270, 20, "White base (true gradient)")
local f2 = Instance.new("Frame", p2)
f2.Position = UDim2.fromOffset(12, 36)
f2.Size = UDim2.fromOffset(206, 60)
f2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
f2.BorderSizePixel = 0
local q2 = Instance.new("UICorner", f2)
q2.CornerRadius = UDim.new(0, 10)
grad(f2, ORANGE, RED, 0)

-- 2) 裁剪：普通 Frame + UICorner + ClipsDescendants（四角外溢） vs CanvasGroup
local p3 = panel(20, 220, "Frame clip (rect only)")
local card3 = Instance.new("Frame", p3)
card3.Position = UDim2.fromOffset(40, 70)
card3.Size = UDim2.fromOffset(150, 64)
card3.BackgroundColor3 = Color3.fromRGB(255, 251, 242)
card3.BorderSizePixel = 0
card3.ClipsDescendants = true
local q3 = Instance.new("UICorner", card3)
q3.CornerRadius = UDim.new(0, 14)
local bar3 = Instance.new("Frame", card3)
bar3.Position = UDim2.fromOffset(0, -8)
bar3.Size = UDim2.fromOffset(8, 80)
bar3.BackgroundColor3 = ORANGE
bar3.BorderSizePixel = 0
local bq3 = Instance.new("UICorner", bar3)
bq3.CornerRadius = UDim.new(0, 3)

local p4 = panel(270, 220, "CanvasGroup clip (rounded)")
local card4 = Instance.new("CanvasGroup", p4)
card4.Position = UDim2.fromOffset(40, 70)
card4.Size = UDim2.fromOffset(150, 64)
card4.BackgroundColor3 = Color3.fromRGB(255, 251, 242)
card4.BorderSizePixel = 0
local q4 = Instance.new("UICorner", card4)
q4.CornerRadius = UDim.new(0, 14)
local bar4 = Instance.new("Frame", card4)
bar4.Position = UDim2.fromOffset(0, -8)
bar4.Size = UDim2.fromOffset(8, 80)
bar4.BackgroundColor3 = ORANGE
bar4.BorderSizePixel = 0
local bq4 = Instance.new("UICorner", bar4)
bq4.CornerRadius = UDim.new(0, 3)

-- 3) 旋转裁剪：holder 带 ClipsDescendants（左侧切直边） vs 只在 CanvasGroup 内裁
local p5 = panel(20, 420, "Holder clip (left cut)")
local banner5 = Instance.new("Frame", p5)
banner5.Position = UDim2.fromOffset(12, 36)
banner5.Size = UDim2.fromOffset(206, 70)
banner5.BackgroundColor3 = ORANGE
banner5.BorderSizePixel = 0
local q5 = Instance.new("UICorner", banner5)
q5.CornerRadius = UDim.new(0, 14)
banner5.ClipsDescendants = true
local holder5 = Instance.new("Frame", banner5)
holder5.Position = UDim2.fromOffset(110, -10)
holder5.Size = UDim2.fromOffset(96, 90)
holder5.BackgroundTransparency = 1
holder5.ClipsDescendants = true
for i = 1, 3 do
    local s = Instance.new("Frame", holder5)
    s.Position = UDim2.fromOffset(i * 26 - 16, -60)
    s.Size = UDim2.fromOffset(10, 240)
    s.Rotation = 20
    s.BackgroundColor3 = Color3.fromRGB(255, 246, 232)
    s.BackgroundTransparency = 0.6
    s.BorderSizePixel = 0
end

local p6 = panel(270, 420, "CanvasGroup clip (no left cut)")
local banner6 = Instance.new("CanvasGroup", p6)
banner6.Position = UDim2.fromOffset(12, 36)
banner6.Size = UDim2.fromOffset(206, 70)
banner6.BackgroundColor3 = ORANGE
banner6.BorderSizePixel = 0
local q6 = Instance.new("UICorner", banner6)
q6.CornerRadius = UDim.new(0, 14)
local holder6 = Instance.new("Frame", banner6)
holder6.Position = UDim2.fromOffset(110, -10)
holder6.Size = UDim2.fromOffset(96, 90)
holder6.BackgroundTransparency = 1
for i = 1, 3 do
    local s = Instance.new("Frame", holder6)
    s.Position = UDim2.fromOffset(i * 26 - 16, -60)
    s.Size = UDim2.fromOffset(10, 240)
    s.Rotation = 20
    s.BackgroundColor3 = Color3.fromRGB(255, 246, 232)
    s.BackgroundTransparency = 0.6
    s.BorderSizePixel = 0
end
