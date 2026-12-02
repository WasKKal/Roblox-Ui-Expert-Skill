-- ============================================================================
-- input_fidelity_scenario.lua — 保真输入分发回归（真机交互 bug 可复现）
-- 背景：旧 mock 的 fireInput/tap 是"点对点强制注入"，绕过命中测试与门控，
--       导致真机上"被 Active 遮罩吞输入 / 隐藏页面仍可点 / Interactable=false
--       仍响应 / GuiButton 未 Active 无 Activated"等 bug 在 mock 里测不出来。
-- 本场景验证新增的保真分发层（命中栈 + Active sink + Visible/Interactable 门控）
-- 能真实复现这些 bug，同时旧 API 仍向后兼容。
-- 两条执行路径（lupa / 真实 luau）应得到一致结果。
-- ============================================================================

local passed, failed = 0, 0
local function check(name, cond, detail)
    if cond then
        passed = passed + 1
        print("[OK] " .. name)
    else
        failed = failed + 1
        print("[FAIL] " .. name .. (detail and ("  -> " .. tostring(detail)) or ""))
    end
end
local function ok(f) local r, v = pcall(f); return r, v end
local function centerOf(inst)
    local ap = inst.AbsolutePosition
    local as = inst.AbsoluteSize
    return (ap.X or 0) + (as.X or 0) / 2, (ap.Y or 0) + (as.Y or 0) / 2
end

-- 加载库占位（保持与其它场景一致的启动方式）
local _, guard = ok(function() return loadstring(game:HttpGet("https://mock.local/input_fidelity_ui.lua")) end)
if type(guard) ~= "function" then guard = function() end end
pcall(guard)

-- ---------------------------------------------------------------------------
-- 0. 类默认值与门控原语（真机：GuiButton/TextBox Active=true，其余 false）
-- ---------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Enabled = true

local frame = Instance.new("Frame", gui)
frame.Position = UDim2.fromOffset(100, 100)
frame.Size = UDim2.fromOffset(600, 400)

local btn = Instance.new("TextButton", frame)
btn.Name = "TargetBtn"
btn.Position = UDim2.fromOffset(50, 50)
btn.Size = UDim2.fromOffset(200, 60)

local label = Instance.new("TextLabel", frame)
label.Position = UDim2.fromOffset(50, 150)
label.Size = UDim2.fromOffset(200, 40)

local tb = Instance.new("TextBox", frame)
tb.Position = UDim2.fromOffset(50, 220)
tb.Size = UDim2.fromOffset(200, 40)

check("TextButton 默认 Active=true", btn.Active == true, tostring(btn.Active))
check("ImageButton 默认 Active=true", Instance.new("ImageButton").Active == true)
check("TextBox 默认 Active=true", tb.Active == true, tostring(tb.Active))
check("Frame 默认 Active=false", frame.Active == false, tostring(frame.Active))
check("TextLabel 默认 Active=false", label.Active == false, tostring(label.Active))
check("GuiObject 默认 Interactable=true", frame.Interactable == true, tostring(frame.Interactable))
check("IsA(GuiButton) 对 TextButton 为真", btn:IsA("GuiButton") == true)

-- 触发一次布局，回写 _abs
Snapshot("布局")
check("TargetBtn 有绝对矩形", (btn.AbsoluteSize.X or 0) > 0, tostring(btn.AbsoluteSize.X))

-- 门控原语
check("isInputReachable 正常为 true", isInputReachable(btn) == true)
label.Visible = false
check("isInputReachable Visible=false 为 false", isInputReachable(label) == false)
label.Visible = true
btn.Interactable = false
check("isInputReachable Interactable=false 为 false", isInputReachable(btn) == false)
btn.Interactable = true
frame.Visible = false
check("祖先 Visible=false 阻断后代", isInputReachable(btn) == false)
frame.Visible = true

-- ---------------------------------------------------------------------------
-- 1. 忠实点击命中 GuiButton
-- ---------------------------------------------------------------------------
local activated, clicked = 0, 0
btn.Activated:Connect(function() activated = activated + 1 end)
btn.MouseButton1Click:Connect(function() clicked = clicked + 1 end)

local winner = clickAt(centerOf(btn))
check("clickAt 命中目标按钮", winner == btn, winner and winner.Name or "nil")
check("clickAt 触发 Activated", activated == 1, tostring(activated))
check("clickAt 触发 MouseButton1Click", clicked == 1, tostring(clicked))

-- ---------------------------------------------------------------------------
-- 2. 真机 bug 复现：上层 Active 遮罩吞掉输入，下层按钮收不到 InputBegan
--    （旧 fireUI 点对点注入会掩盖此 bug；保真 pointerAt 能复现）
-- ---------------------------------------------------------------------------
local beganOnBtn = 0
btn.InputBegan:Connect(function() beganOnBtn = beganOnBtn + 1 end)

local overlay = Instance.new("Frame", frame)
overlay.Name = "ActiveOverlay"
overlay.Position = UDim2.fromOffset(50, 50)
overlay.Size = UDim2.fromOffset(200, 60)
overlay.Active = true
overlay.ZIndex = 10
Snapshot("含遮罩布局")

-- 旧 API：点对点强制注入 -> 即使被遮罩盖住，按钮仍"收到"（掩盖 bug）
fireUI(btn, "InputBegan", mkInput({ Position = Vector2.new(centerOf(btn)) }))
check("旧fireUI掩盖遮挡bug(按钮收到)", beganOnBtn == 1, tostring(beganOnBtn))

-- 保真 API：沿命中栈分发，遮罩 Active=true 吞掉输入，按钮收不到（复现 bug）
clearInputTrace()
local reached, stack, sink = pointerAt("InputBegan", centerOf(btn))
local btnInStack = false
for _, n in ipairs(stack) do if n.inst == btn then btnInStack = true end end
check("命中栈含按钮与遮罩", btnInStack == true)
check("Active遮罩成为sink点", sink == overlay, sink and sink.Name or "nil")
check("遮罩吞输入后按钮不再收到", beganOnBtn == 1, tostring(beganOnBtn))
check("保真分发未把输入送到按钮", (function()
    for _, inst in ipairs(reached) do if inst == btn then return false end end
    return true
end)())

-- Active 遮罩不挡其下按钮的点击（真机：click still goes to button under Active frame）
local beforeClickActivated = activated
local w2 = clickAt(centerOf(btn))
check("Active遮罩不挡下层按钮点击", w2 == btn and activated == beforeClickActivated + 1,
    (w2 and w2.Name or "nil") .. "/" .. tostring(activated))

overlay:Destroy()
Snapshot("移除遮罩")

-- ---------------------------------------------------------------------------
-- 3. 真机 bug 复现：隐藏页面里的按钮点不到
-- ---------------------------------------------------------------------------
local hiddenActivated = 0
btn.Activated:Connect(function() hiddenActivated = hiddenActivated + 1 end)
local hideFrame = Instance.new("Frame", gui)
hideFrame.Position = UDim2.fromOffset(400, 100)
hideFrame.Size = UDim2.fromOffset(300, 200)
hideFrame.Visible = false
local hiddenBtn = Instance.new("TextButton", hideFrame)
hiddenBtn.Name = "HiddenBtn"
hiddenBtn.Position = UDim2.fromOffset(20, 20)
hiddenBtn.Size = UDim2.fromOffset(100, 40)
hiddenBtn.Active = true
hiddenBtn.Activated:Connect(function() hiddenActivated = hiddenActivated + 1 end)
Snapshot("含隐藏页布局")

-- 旧 API 点对点：隐藏按钮仍被"激活"（掩盖 bug）
tapUI(hiddenBtn)
check("旧tapUI掩盖隐藏页bug", hiddenActivated == 1, tostring(hiddenActivated))

-- 保真点击：隐藏页按钮不参与命中，点不到
local w3 = clickAt(centerOf(hiddenBtn))
check("隐藏页按钮不被保真点击命中", w3 ~= hiddenBtn, w3 and w3.Name or "nil")
check("保真点击不激活隐藏按钮", hiddenActivated == 1, tostring(hiddenActivated))
check("isInputReachable 隐藏按钮为 false", isInputReachable(hiddenBtn) == false)

hideFrame.Visible = true
Snapshot("显示隐藏页")
local w4 = clickAt(centerOf(hiddenBtn))
check("显示后可命中隐藏按钮", w4 == hiddenBtn, w4 and w4.Name or "nil")
check("显示后 Activated 触发", hiddenActivated == 2, tostring(hiddenActivated))

-- ---------------------------------------------------------------------------
-- 4. 真机 bug 复现：Interactable=false 不接收输入 / 不激活
-- ---------------------------------------------------------------------------
local noInter = Instance.new("TextButton", frame)
noInter.Name = "NoInteract"
noInter.Position = UDim2.fromOffset(300, 50)
noInter.Size = UDim2.fromOffset(120, 40)
noInter.Interactable = false
local noInterActivated = 0
noInter.Activated:Connect(function() noInterActivated = noInterActivated + 1 end)
Snapshot("含Interactable按钮布局")
local w5 = clickAt(centerOf(noInter))
check("Interactable=false 不被保真点击命中", w5 ~= noInter, w5 and w5.Name or "nil")
check("Interactable=false 不激活", noInterActivated == 0, tostring(noInterActivated))
noInter.Interactable = true
Snapshot("恢复Interactable布局")
local w6 = clickAt(centerOf(noInter))
check("恢复Interactable后可命中", w6 == noInter, w6 and w6.Name or "nil")

-- ---------------------------------------------------------------------------
-- 5. 真机 bug 复现：TextButton Active=false 时无 Activated
-- ---------------------------------------------------------------------------
local inact = Instance.new("TextButton", frame)
inact.Name = "Inactive"
inact.Position = UDim2.fromOffset(300, 120)
inact.Size = UDim2.fromOffset(120, 40)
inact.Active = false
local inactActivated = 0
inact.Activated:Connect(function() inactActivated = inactActivated + 1 end)
Snapshot("含Inactive按钮布局")
local w7 = clickAt(centerOf(inact))
check("Active=false 按钮不触发 Activated", w7 ~= inact and inactActivated == 0,
    (w7 and w7.Name or "nil") .. "/" .. tostring(inactActivated))
inact.Active = true
Snapshot("激活Inactive布局")
local w8 = clickAt(centerOf(inact))
check("设Active=true后可激活", w8 == inact and inactActivated == 1,
    (w8 and w8.Name or "nil") .. "/" .. tostring(inactActivated))

-- ---------------------------------------------------------------------------
-- 6. 严格模式：tapUI/fireUI 走保真分发
-- ---------------------------------------------------------------------------
setStrictInput(true)
local strictActivated = 0
local strictBtn = Instance.new("TextButton", frame)
strictBtn.Name = "StrictBtn"
strictBtn.Position = UDim2.fromOffset(300, 200)
strictBtn.Size = UDim2.fromOffset(120, 40)
strictBtn.Activated:Connect(function() strictActivated = strictActivated + 1 end)
frame.Visible = false
Snapshot("严格模式隐藏布局")
tapUI(strictBtn)
check("严格模式隐藏页 tapUI 不激活", strictActivated == 0, tostring(strictActivated))
frame.Visible = true
Snapshot("严格模式显示布局")
tapUI(strictBtn)
check("严格模式显示后 tapUI 激活", strictActivated == 1, tostring(strictActivated))
setStrictInput(false)

print(string.format("[fidelity] 通过 %d / 失败 %d", passed, failed))
