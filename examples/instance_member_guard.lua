-- 复现真机约束：Roblox 的 Instance 不能挂自定义字段，
-- 向 CanvasGroup 等实例写入 _stroke 之类的字段，真机会抛
-- "_stroke is not a valid member of CanvasGroup \"...\""。
-- mock 现在按同样语义报错，库脚本在 mock 阶段就能暴露问题。
local root = Instance.new("Frame")
root.Name = "Main"
local g = Instance.new("CanvasGroup", root)
g.Name = "Gauge"
local p = Instance.new("Frame", g)

local okWrite, errWrite = pcall(function() g._stroke = Instance.new("UIStroke") end)
check("写入自定义字段应报错", okWrite == false)
check("报错含字段名与类名",
    string.find(tostring(errWrite), "_stroke is not a valid member of CanvasGroup", 1, true) ~= nil)
check("报错含实例路径",
    string.find(tostring(errWrite), "Main.Gauge", 1, true) ~= nil)

local okRead, errRead = pcall(function() return g._stroke end)
check("读取自定义字段应报错",
    okRead == false and string.find(tostring(errRead), "_stroke is not a valid member of CanvasGroup", 1, true) ~= nil)

-- 正确做法：把实例引用挂在普通 Lua 表上，而不是实例本身
local handle = { _obj = g, _stroke = Instance.new("UIStroke", g) }
check("普通 Lua 表可持有实例引用", handle._stroke.Parent == g and handle._stroke.Thickness == 1)
check("实例原生属性仍可读写", (function()
    g.Name = "Gauge"
    g.GroupTransparency = 0.25
    return g.Name == "Gauge" and g.GroupTransparency == 0.25
end)())
