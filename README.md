# Roblox-Ui-Expert-Skill

<p align="center">
  <img src="https://img.shields.io/badge/Roblox-Luau-00a2ff?style=for-the-badge&logo=roblox" alt="Roblox Luau" />
  <img src="https://img.shields.io/badge/Renderer-Headless%20Vector-6f42c1?style=for-the-badge" alt="Headless Vector Renderer" />
  <img src="https://img.shields.io/badge/Executor%20API-373%2F373-3fb950?style=for-the-badge" alt="Executor API Coverage" />
  <img src="https://img.shields.io/badge/Delta%20Env-9%20modes-orange?style=for-the-badge" alt="Delta Env Modes" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License" />
  <a href="https://hub.xerj.org/contributors/WasKKal"><img src="https://hub.xerj.org/contributors/WasKKal/badge.svg" alt="XERJ Corpus Hub contributor" /></a>
</p>

> 一套**无头 Roblox UI 运行时 + 矢量渲染器**：用 Luau 代码构建 UI，不需要 Roblox Studio，就能拿到结构树 / ASCII 线框 / 清晰 PNG / 可交互 HTML / APNG 动画，并可直接渲染真实 UI 库与真实脚本。

---

## ✨ 特性

- 🧊 **完整无头运行时** —— `Instance` 树、值类型（`UDim2` / `Color3` / `ColorSequence` / `Vector3` / `CFrame`）、`Enum`、`Signal`、`TweenService`、`task` 调度与虚拟时钟，补间按时间真实插值。
- 🎨 **矢量高清渲染** —— 超采样 + Roblox 同源字体，还原圆角、渐变、描边、边框、图标、裁剪、旋转、组透明度与文本对齐。
- 📐 **像素级贴合** —— 同心圆角描边与字形 ink-bbox 对齐，附带可复现的几何精度自检（见「渲染精度」）。
- 🔌 **执行器 API 兼容层** —— 覆盖真实执行器环境探测到的 **373 个全局 API**，让真实脚本不再因缺全局函数而中断。
- 🅱️ **Delta 执行器环境模拟** —— 复刻 `_G` 空共享表、`getgenv()` 独立 `REAL_ENV`、`getfenv` / `getrenv` 多形态与 9 种 `DELTA_MODE`，可对真实库做红蓝对抗式差分验证。
- 🧩 **真实库开箱即用** —— `Instance.new(class, parent)` 双参数、`Color3:ToHSV()`、Lucide 离线桩（含 DeltaUI 的 `@latest` / `master` 兜底 URL）、`HttpGet` 未命中诊断全部内置，无需在场景里手写 shim。
- 🖱️ **交互与动画** —— 命中测试 + 点击派发、逐帧采样 APNG 与 HTML 时间轴播放器、本地预览服务。
- 🔍 **静默失败可观测** —— 未注册的 `HttpGet` / `request` URL 单独记录，不污染 warnings 断言。
- 🧪 **双执行路径** —— `lupa`（Lua 5.5，进程内）与真实 `luau` 解释器共用同一套 Lua 源码，结果一致。

## 📦 安装

```bash
# 运行时依赖
pip3 install pillow lupa flask cairosvg fonttools

# PNG 超清渲染需要真实 Luau 解释器（源码编译，可选）
git clone --depth 1 https://github.com/luau-lang/luau && cd luau
cmake -B build && make -C build Luau.Repl.CLI && cp build/luau /usr/local/bin/
```

> `lupa` 路径（文本报告 + 断言）无需 `luau` 可执行文件；`PNG / HTML / APNG` 路径需要它。

## 🚀 快速开始

```bash
# 1) 文本报告 + 断言（最快）
python3 scripts/run_ui.py \
  --lib "https://mock.local/rich_ui.lua=examples/rich_ui.lua" \
  --scenario examples/rich_scenario.lua

# 2) 清晰 PNG + 可交互 HTML
python3 scripts/run_ui_luau.py \
  --lib "https://mock.local/rich_ui.lua=examples/rich_ui.lua" \
  --scenario examples/rich_scenario.lua \
  --out rich.png --style both --scale 2 --ss 3

# 3) 动画：每 0.1 虚拟秒采一帧 → APNG + 时间轴播放器
python3 scripts/run_ui_luau.py \
  --lib "https://mock.local/anim_ui.lua=examples/anim_ui.lua" \
  --scenario examples/anim_scenario.lua \
  --out anim.png --style both --capture 0.1 --anim

# 4) 渲染真实 UI 库：只映射库 URL，Lucide CDN 桩由 CLI 自动补齐
python3 scripts/run_ui_luau.py \
  --lib "https://ghfast.top/https://raw.githubusercontent.com/OWNER/REPO/main/MyLib.lua=/path/MyLib.lua" \
  --scenario my_scenario.lua --out mylib.png --offline

# 5) Delta 执行器环境：渲染真实 DeltaUI（_G 空表 + getgenv 独立 REAL_ENV）
python3 scripts/run_ui_luau.py \
  --lib "https://mock.local/DeltaUI.lua=/path/DeltaUI.lua" \
  --scenario examples/delta_scenario.lua --delta-mode getfenv_real \
  --out delta.png --style both --scale 2
python3 scripts/check_delta_env.py          # 9 模式 × 双路径差分矩阵

# 6) 本地预览服务：上传任意 .lua 即渲染，可在画布上点击交互
python3 scripts/preview_server.py --port 8765
```

> 真实库用 `loadstring(game:HttpGet(...))()` 加载时，只需 `--lib URL=PATH`；`Instance.new` 双参数、`Color3` HSV、Lucide 图标均无需手写 shim。

## 🗂️ 能力一览

| 类别 | 能力 | 入口 |
| --- | --- | --- |
| 渲染 | 圆角 / 描边 / 边框 / 渐变 / 图标 / 变换 | `scripts/render_hires.py`、`scripts/render_html.py` |
| 输出 | 文本报告 / 结构树 / ASCII / PNG / HTML / APNG | `scripts/run_ui.py`、`scripts/run_ui_luau.py` |
| 兼容 | 执行器 API 兼容层、内置 Lucide 离线桩自动注册 | `scripts/executor_api.lua`、`scripts/auto_libs.py` |
| Delta 环境 | `_G` 空表 / 独立 `REAL_ENV` / 9 模式矩阵 / `DBG_SNAP` | `scripts/delta_env.lua`、`scripts/delta_modes.py` |
| 自检 | 渲染几何精度、执行器 API 支持率、Delta 环境差分、真实脚本 API 兼容、Roblox 行为保真、UIScale 等比缩放、保真输入分发 | `scripts/check_render_precision.py`、`scripts/check_api_support.py`、`scripts/check_delta_env.py`、`examples/real_script_api_scenario.lua`、`examples/fidelity_scenario.lua`、`examples/scale_fidelity_scenario.lua`、`examples/input_fidelity_scenario.lua` |
| 交互 | 命中测试 / 点击重放 / 预览服务 | `scripts/preview_server.py` |

## 🧪 Roblox 行为保真

汇总历史 UI 库迭代中反复踩坑、现已按真机语义对齐的 mock 差异，全部由 `examples/fidelity_scenario.lua` 固化为回归（**37/37**，lupa 与真实 luau 结果完全一致）：

| 保真点 | 修复前 | 修复后（真机语义） |
| --- | --- | --- |
| `HttpService:JSONEncode` | 方法自吞 `self`，冒号调用把服务表本身序列化 | 冒号 / 点调用都只序列化传入参数；`JSONDecode` 同理 |
| `math.sign/lerp/map/log2` | 缺失或 lupa/luau 行为不一 | 两条路径一致，`log2` 经 stdlib 代理注入兼容 luau 只读表 |
| `table.create` | lupa 内置桩返回空表，`#t == 0` | 强制按 Roblox 语义填充，`#table.create(3,0) == 3` |
| `string.trim/startswith/endswith` | 缺失，luau 无法注入只读表 | 通过全局代理注入，双路径一致 |
| 值类型算术 | `Vector`/`UDim`/`UDim2`/`Color3` 无法 `+ - * /` | 支持算术与 `Lerp` / `Magnitude`，标量与颜色运算合法 |
| `task.cancel` | 缺失 | 取消运行线程报错、结束线程空操作、挂起线程可取消 |
| Tween `delay` | 延迟期间每帧把起始值写回目标，覆盖同一对象上并行运行的其他补间（如拨钮挤压 + 延迟回弹）；起始值在 `Play` 时即固定 | 延迟期间不写属性，延迟结束、补间真正启动时才读取当时属性值作为起点（同属性先后两段补间可无缝衔接），与真机 TweenService 一致；由 `examples/instance_member_guard.lua` 与 Solaris 主题切换回归固化 |
| `game` DataModel | 缺容器方法 | `WaitForChild` / `FindFirstChild` / `GetChildren` 按 DataModel 语义提供 |
| `typeof` / `Color3.fromHex` / `Enum` | 部分缺失 | 返回真机一致的类型名与枚举，`TextTruncate` 等枚举组齐全 |
| `UIScale` 等比缩放 | 只缩放几何 `Position`/`Size`，文字、圆角、描边、边框、内边距、平铺尺寸仍按原始像素绘制，导致主 Frame 缩放后内部结构与窗口比例失调 | 累积缩放系数透传到全部像素视觉属性，整棵子树一致缩放；由 `examples/scale_fidelity_scenario.lua` 固化（**8/8**） |
| Instance 自定义字段 | 实例是普通可写表，`g._stroke = stroke` 静默成功，换真机直接报 `not a valid member`；库内补间持有者写成实例同理 | 对实例读写 `_` 前缀字段按真机抛出 `_x is not a valid member of Class "Path"`，内部字段走白名单；由 `examples/instance_member_guard.lua` 固化（**6/6**） |
| `CanvasGroup` 下的 `UIGradient` | 渐变只作用于父对象底色，组内 `TextLabel` 仍按原色绘制，掩盖了真机"白字与渐变相乘后与底色同色、文字消失"的问题 | 渐变沿组矩形作用于整棵后代子树（含文字颜色），与官方文档一致；需把文字移出渐变 CanvasGroup 或改用外层普通 Frame 承载渐变（由 Solaris 按钮/下拉回归固化） |
| `UIListLayout` + `UIPadding` 的子级宽度 | 子级 `Size.X.Scale = 1` 按父级全宽计算，未扣除左右内边距，行末元素（如下拉选中圆点）向右溢出 `PaddingRight` 并在 `CanvasGroup` 圆角处被裁掉 | 子级缩放尺寸相对扣除 `UIPadding` 后的内容区计算，与真机一致；由 Solaris 下拉菜单选中指示器回归固化 |
| `TextBox` 继承与文本 | `TextBox` 未声明为 `GuiObject`，布局引擎直接跳过，输入文字与占位符完全不渲染；且缺 `Focused` 事件 | 继承 `GuiObject`、默认 `Active=true`，提供 `Focused` / `FocusLost` 事件；空文本时按 `PlaceholderText` 与 `PlaceholderColor3` 排版绘制；由 Solaris Input 控件回归固化 |

> 这些修复让 mock 与 Roblox 真实行为一致，避免"在 mock 里能跑、上真机出错"或反向的误判。

### 保真输入分发（真机交互 bug 可复现）

旧的 `fireUI` / `tapUI` 是**点对点强制注入**：直接把事件打到指定控件，绕过命中测试与所有门控。这会掩盖真机交互 bug——例如被上层 `Active` 遮罩吞掉输入、隐藏页面里的按钮仍被点到、`Interactable=false` 仍响应、`GuiButton` 未 `Active` 却触发 `Activated`。新增的保真分发层按 Roblox 真实语义工作，由 `examples/input_fidelity_scenario.lua` 固化（**34/34**，lupa 与 luau 一致）：

| 语义 | 旧 mock（点对点注入） | 保真分发（真机语义） |
| --- | --- | --- |
| 命中栈 | 无命中测试，直接打目标 | `hitStackAt(x,y)` 返回该点自顶向下的可见无遮挡控件栈 |
| `Active` 吞输入 | 无效，下层照收 `InputBegan` | `InputBegan` 沿命中栈下传，遇首个 `Active=true` 即 sink，其下不再收到 |
| `Visible` 链 | 隐藏控件仍被激活 | 自身或任一祖先 `Visible=false` 不参与命中 |
| `Interactable` 链 | 无效 | 自身或任一祖先 `Interactable=false` 不接收输入、不激活 |
| `Activated` | 任意控件都能触发 | 仅命中栈里可见、可交互、`Active=true` 的 `GuiButton`/`TextBox` |
| 类默认值 | 全部 `Active=false` | `GuiButton`/`TextBox` 默认 `Active=true`，其余 `false`；`Interactable` 默认 `true` |

场景 API（harness 全局）：`clickAt(x,y)`、`pointerAt(ev,x,y)`、`tapOn(inst)`、`hitStackAt(x,y)`、`isInputReachable(inst)`、`setStrictInput(true)`、`clearInputTrace()` / `inputTrace()`。

- `clickAt` / `pointerAt` / `tapOn` 走保真路径，返回真正被命中的控件（`nil` 表示真机点不到，据此复现 bug）。
- `setStrictInput(true)` 让 `tapUI` / `fireUI` 也改走保真分发，可用熟悉的 API 复现真机 bug；默认关闭以保持历史场景兼容。
- `inputTrace()` 记录每次分发的命中栈、接收者、sink 点，便于诊断"为什么点不到"。

## 📐 渲染精度

渲染器以「主体轮廓」为唯一基准绘制描边与文字，附带 `check_render_precision.py` 做像素级回归：

```bash
python3 scripts/check_render_precision.py            # 人类可读
python3 scripts/check_render_precision.py --json --strict   # CI（超阈值退出码 1）
```

| 指标（逻辑像素） | 修复前 | 修复后 |
| --- | --- | --- |
| 圆角描边中心线偏离主体轮廓 | `5.0` | **`0.0`** |
| 直边描边内缩 / 外扩 | 偏外 `3.0` | `-1.5 / +1.5`（居中） |
| 主体填充中心偏移 | `-5.33` | **`0.0`** |
| 文字垂直居中偏差 | `+2.17` | **`-0.17`** |

根因与修复：

- 裁剪层局部原点 `ox` 符号写反，所有带 `UIStroke` / `BorderSizePixel` 的元素整体偏移并被裁掉边角（因此只有「部分」线条不贴合）；
- `UIStroke` 原用 PIL `rounded_rectangle(width=...)` 向内画且不同步调整圆角半径，角部必然错位；现改为**外框 / 内框差分的同心环形**，半径同步 `±thickness/2`；
- `BorderSizePixel` 原用直角 `rectangle`，现改为同样贴合圆角的环形；
- 文字原按字体行盒（`asc+desc`）+ PIL 默认 ascender 锚点定位，现改为基于**可见字形 ink bbox** 与基线锚点对齐；HTML 渲染器同步改用同心圆角描边层与 `line-height: 1`。

## 🔌 API 兼容层

`references/executor-api-list.txt` 固化了真实执行器环境探测到的 **373 个全局 API**。`scripts/executor_api.lua` 分两层覆盖：

| 层级 | 说明 |
| --- | --- |
| **语义实现** | 文件系统、HTTP、剪贴板、闭包 / hook、`crypt` / `base64` / `bit`、`debug`、`Drawing`、时间 / 身份 / 输入、`getgenv()` 真实环境代理等，返回合理值，脚本可继续往下执行 |
| **存在性桩** | 探测型 / 内部型 API 注册为静默无副作用函数，保证「全局函数不存在」不再中断脚本 |

> 诚实边界：373/373 指**环境探测意义上的存在性覆盖**；其中多数内部 hook / 调试 API 为无副作用桩，并不模拟真实副作用。核心子集（约 80 个）具备可用语义。

量化结果：

| 指标 | 改进前 | 改进后 |
| --- | --- | --- |
| 执行器 API 支持率（`lupa`） | `29/373 · 7.8%` | **`373/373 · 100%`** |
| 执行器 API 支持率（`luau`） | `22/373 · 5.9%` | **`373/373 · 100%`** |
| 两份真实脚本的关键 API 断言 | `41/68 · 60.3%`（另 5 条警告） | **`68/68 · 100%`**（0 错误 0 警告，双路径） |

```bash
python3 scripts/check_api_support.py              # 支持率（lupa）
python3 scripts/check_api_support.py --luau --details   # 真实 luau 路径 + 缺失清单
python3 scripts/run_ui.py --scenario examples/real_script_api_scenario.lua \
  --lib "https://api.pastes.dev/wbm8z5CjsN=examples/ui_lib_stub.lua"
```

Roblox 侧同步补齐：`Color3.fromHex/toHex`、`game:IsLoaded()` / `game.Loaded`、`StarterGui:SetCore`、`LocalPlayer:WaitForChild("PlayerGui")`、`workspace.DescendantAdded`、`CurrentCamera:WorldToViewportPoint`，以及 20+ 常用 `GetService` 服务（消除「未模拟 service」警告）。

> 说明：两份真实脚本是**常驻外挂脚本**，含 `while task.wait(...) do` / `while true do` 主循环，无头虚拟时钟无法自然终止，因此不做完整执行回归；改用有限的 `real_script_api_scenario.lua` 断言其依赖 API，并用 `--lib` 把远程 UI 库映射到 `examples/ui_lib_stub.lua` 验证加载链。

## 🅱️ Delta 执行器环境

不同执行器对全局环境的处理并不一致。`delta_mock.txt`（红蓝对抗 / 复杂脚本验证用）刻画的 Delta 指纹是：**`_G` 是 0 字段空共享表（或 nil），`getgenv()` 返回独立的 `REAL_ENV` 代理，而不是 `_G`**；`getfenv` / `getrenv` 还有多种形态。把「`getgenv().X` 等价于 `_G.X`」当常识写的库，在 Delta 上会读到空值。

`scripts/delta_env.lua` 把这些特征做成**可选环境层**，由 `--delta-mode` 在所有引擎模块加载完之后注入（工具内部靠裸全局名共享，不依赖 `_G`，因此替换 `_G` 不会破坏渲染引擎）：

| Delta 特征 | 普通执行器环境 | Delta 模拟 |
| --- | --- | --- |
| `_G` | 真实可写全局 / 只读内建表 | **0 字段空共享表或 nil** |
| `getgenv()` | `getfenv(0)` 真实全局 | **独立 `REAL_ENV`**（`__index` 回落真实全局），≠ `_G` |
| `getfenv()` | 返回 `_G` | **4 态**：REAL_ENV / 空 `_G` / 抛错 / 缺失 |
| `getrenv()` | 复制的 `_G` | **3 态**：REAL_ENV / 空 `_G` / 返回 nil |
| `setfenv()` | no-op | no-op |
| `checkcaller()` | 恒 true | 恒 true（差分信任，避免误杀） |
| `iscclosure()` | 常量 false | `C_SET` 标记 + `debug.getinfo().what=="C"` 真判定 |
| `DBG_SNAP` | 无 | 记录对空 `_G` 的缺失键访问，`DBGDUMP()` 输出 |

9 种模式（单一数据源 `scripts/delta_modes.py` ↔ `DeltaEnv.MODES`）：

```bash
python3 scripts/check_delta_env.py                 # 9 模式 × lupa/luau，18 项全通过
python3 scripts/check_delta_env.py --mode G_nil --json
python3 scripts/run_ui.py --scenario examples/delta_env_scenario.lua \
  --delta-mode getfenv_real --no-final-snapshot    # 单次运行 106 条语义断言
```

| 模式 | `_G` | `getgenv` | `getfenv` | `getrenv` |
| --- | --- | --- | --- | --- |
| `getfenv_real`（默认） | 空表 | → REAL_ENV | → REAL_ENV | 未定义 |
| `getfenv_empty` | 空表 | → REAL_ENV | → 空 `_G` | 未定义 |
| `getfenv_err` | 空表 | → REAL_ENV | 抛错 | 未定义 |
| `no_getfenv` | 空表 | → REAL_ENV | 缺失 | 未定义 |
| `no_getgenv` | 空表 | 缺失 | → 空 `_G` | 未定义 |
| `getrenv_real` | 空表 | 缺失 | → 空 `_G` | → REAL_ENV |
| `getrenv_empty` | 空表 | 缺失 | → 空 `_G` | → 空 `_G` |
| `getrenv_nil` | 空表 | 缺失 | → 空 `_G` | → nil |
| `G_nil` | **nil** | → REAL_ENV | → REAL_ENV | 未定义 |

**DeltaUI 遗留项已解决**：此前 `examples/delta_scenario.lua` 只有 3/12 通过、`countInstances()=0`，一度被归因为「库顶层对执行器环境依赖较强」。实际根因是 `auto_libs.py` 只注册了 `@lucide-v6` 的三个 Lucide URL，而 DeltaUI 的 `LoadLucide()` 请求 `@latest` / `master` 两个 URL 全部落空，触发 4 次 `task.wait(0.3)` 重试，把顶层 UI 构建（约第 4882 行）拖到 `pump(2.0)` 之外——**编译成功但零实例、零报错的静默失败**。补齐 URL 后：

| 指标 | 修复前 | 修复后 |
| --- | --- | --- |
| 实例数 / ScreenGui | `0 / 0` | **`638 / 1`** |
| 结构断言（`delta_scenario.lua`） | `3/12` | **`12/12`**；带 `--delta-mode` 为 **`19/19`**（双路径） |
| 高清渲染 | 空画布 | **73 draws / 9 Tween / 0 错误 0 警告** |

新增的 7 条 Delta 断言验证了一个可观测指纹：DeltaUI 顶层把整套 UI 写进它看到的 `_G`（经 shim 绑定为 `getfenv()` = `REAL_ENV`），`getgenv().__DeltaUI_screenGui` 有值，而**共享 `_G` 仍是空表**。预览服务的 DeltaUI 示例也提供模式下拉框（`?mode=` / `?snap=1`）。

> 诚实边界：`getfenv_err` / `no_getfenv` 等模式下，依赖 `getfenv()` 的库会按真实 Delta 变体那样加载失败——这正是差分验证要暴露的差异，不是工具缺陷。luau 的 `_G` 为只读表，无法完全置空；`apply()` 逐项 `pcall` 降级并在 `[delta-sim]` / `DeltaEnv.report()` 中如实标注该运行时下不可用的特征。

## ✅ 验证清单

| 场景 | 期望 |
| --- | --- |
| `examples/simple_scenario.lua` | **13/13**、0 错误（luau + lupa） |
| `examples/rich_scenario.lua` | **16/16**、0 错误（luau + lupa） |
| `examples/anim_scenario.lua` | **11/11**、0 错误（luau + lupa） |
| `examples/compat_scenario.lua` | **16/16**、0 错误（luau + lupa） |
| `examples/real_script_api_scenario.lua` | **68/68**、0 错误 0 警告（luau + lupa） |
| `examples/fidelity_scenario.lua` | **37/37**、0 错误（Roblox 行为保真，luau + lupa 结果一致） |
| `examples/scale_fidelity_scenario.lua` | **8/8**、0 错误（UIScale 等比缩放，luau + lupa 结果一致） |
| `examples/input_fidelity_scenario.lua` | **34/34**、0 错误（保真输入分发／真机交互 bug 可复现，luau + lupa 结果一致） |
| `examples/delta_scenario.lua`（真实库 DeltaUI） | **12/12**（普通环境）/ **19/19**（`--delta-mode getfenv_real`），0 错误（luau + lupa） |
| `examples/delta_env_scenario.lua` | **106/106**、0 错误（9 模式语义差分，单次运行） |
| `scripts/check_delta_env.py` | **18/18**（9 模式 × lupa/luau） |
| `scripts/check_render_precision.py --strict` | 7 项几何指标全部通过 |
| `scripts/check_api_support.py` | `373/373`（lupa + luau） |

## 🎯 设计理念

- **单一数据源**：布局引擎产出「每个 GuiObject 的精确矩形 + 样式」，PNG / HTML / APNG 三个渲染器共用同一份绘制列表，避免各写一套布局规则。
- **双运行时一致**：`lupa` 与真实 `luau` 复用同一套 Lua 源码；差异（如内建 `typeof`、只读 `_G`）由场景断言显式规避，而非掩盖。
- **环境可切换**：执行器环境不是硬编码常量，而是可选模块 + 模式矩阵；同一份 UI 源码可在普通 / 9 种 Delta 变体下重复渲染，差异由断言显式暴露。
- **静默失败可观测**：缺资源、缺全局不再无声无息——`httpMisses` 独立通道、支持率探针、几何自检与环境差分共同构成可量化的回归网。
- **兼容但不假装**：兼容层明确区分「语义实现」与「存在性桩」，文档与报告都不把存在性覆盖当成功能等价。

## 📄 许可证

本项目基于 [MIT License](./LICENSE) 开源。

---

<p align="center">Made with ❤️ by WasKKal</p>
