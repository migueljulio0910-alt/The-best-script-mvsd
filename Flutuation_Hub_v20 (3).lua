-- Flutuation Hub v20 | Triggerbot + ESP + mira silenciosa (Delta / MVSD)
local function svc(n) local s = game:GetService(n) return (cloneref and cloneref(s)) or s end
local Players, RunService, UIS, Workspace = svc("Players"), svc("RunService"), svc("UserInputService"), svc("Workspace")
local GuiService = svc("GuiService")
local LP = Players.LocalPlayer

if getgenv().FlutuationCleanup then pcall(getgenv().FlutuationCleanup) end

local state = { trigger = false, esp = false, gfxNight = false, gfxReal = false, fov = 30, color = Color3.fromRGB(0, 170, 255) }
local conns, highlights = {}, {}
local applyGfx = function() end -- definido mais abaixo

-- GUI root
local gui = Instance.new("ScreenGui")
gui.Name = "FlutuationHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() gui.Parent = (gethui and gethui()) or svc("CoreGui") end)
if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local function corner(o, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
local function stroke(o, col, t) local s = Instance.new("UIStroke") s.Color = col s.Thickness = t s.Parent = o return s end

-- Circulo FOV (centro da tela)
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = gui
corner(fovCircle, 1000)
local fovStroke = stroke(fovCircle, state.color, 2)

local function maxRadius()
	local v = Workspace.CurrentCamera.ViewportSize
	return math.sqrt(v.X ^ 2 + v.Y ^ 2) / 2 -- 100 = enche a tela toda
end
local function currentRadius() return (state.fov / 100) * maxRadius() end
local function updateFov()
	local d = math.max(currentRadius() * 2, 2)
	fovCircle.Size = UDim2.fromOffset(d, d)
	if state.color then fovStroke.Color = state.color end
	fovStroke.Transparency = state.color == nil and 1 or 0
end

-- Painel principal (fixo, nao arrasta)
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 238)
main.Position = UDim2.fromOffset(15, 52)
main.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
main.Active = true
main.Parent = gui
corner(main, 14)
stroke(main, Color3.fromRGB(110, 40, 255), 3)

-- o painel "engole" o toque: personagem e camera nao mexem quando voce toca nele
local sink = Instance.new("TextButton")
sink.Size = UDim2.fromScale(1, 1)
sink.BackgroundTransparency = 1
sink.Text = ""
sink.AutoButtonColor = false
sink.ZIndex = 0
sink.Parent = main

local function makeToggle(text, y, key, onChange)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -24, 0, 34)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = main
	corner(b, 12)
	stroke(b, Color3.fromRGB(110, 40, 255), 1.5)
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(20, 20)
	dot.Position = UDim2.fromOffset(14, 7)
	dot.Parent = b
	corner(dot, 10)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -50, 1, 0)
	lbl.Position = UDim2.fromOffset(46, 0)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 17
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = b
	local function refresh()
		local on = state[key]
		local col = on and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
		dot.BackgroundColor3 = col
		lbl.TextColor3 = col
		lbl.Text = text .. (on and ":ON" or ": OFF")
	end
	refresh()
	b.Activated:Connect(function()
		state[key] = not state[key]
		refresh()
		if onChange then onChange(state[key]) end
	end)
end
makeToggle("TRIGERBOT", 8, "trigger")
makeToggle("ESP", 46, "esp")

-- Slider FOV
local sl = Instance.new("TextLabel")
sl.BackgroundTransparency = 1
sl.Position = UDim2.fromOffset(14, 86)
sl.Size = UDim2.new(1, -28, 0, 20)
sl.Font = Enum.Font.GothamBold
sl.TextSize = 16
sl.TextColor3 = Color3.fromRGB(150, 150, 255)
sl.TextXAlignment = Enum.TextXAlignment.Left
sl.Text = "Auto Shoot FOV"
sl.Parent = main
local val = Instance.new("TextLabel")
val.BackgroundTransparency = 1
val.Position = UDim2.fromOffset(14, 86)
val.Size = UDim2.new(1, -28, 0, 20)
val.Font = Enum.Font.GothamBold
val.TextSize = 16
val.TextColor3 = Color3.new(1, 1, 1)
val.TextXAlignment = Enum.TextXAlignment.Right
val.Parent = main

local bar = Instance.new("Frame")
bar.Position = UDim2.fromOffset(14, 112)
bar.Size = UDim2.new(1, -28, 0, 12)
bar.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
bar.Active = true
bar.Parent = main
corner(bar, 6)
local fill = Instance.new("Frame")
fill.BackgroundColor3 = Color3.fromRGB(0, 190, 170)
fill.Parent = bar
corner(fill, 6)
local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(18, 26)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.ZIndex = 3
knob.Parent = bar
corner(knob, 8)

local function setFov(v)
	state.fov = math.clamp(math.floor(v + 0.5), 0, 100)
	fill.Size = UDim2.new(state.fov / 100, 0, 1, 0)
	knob.Position = UDim2.new(state.fov / 100, 0, 0.5, 0)
	val.Text = tostring(state.fov)
	updateFov()
end
setFov(state.fov)

local dragging = false
local function fromInput(pos)
	setFov(math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * 100)
end
bar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		fromInput(i.Position)
	end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
		fromInput(i.Position)
	end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end))

-- Cores
local ct = Instance.new("TextLabel")
ct.BackgroundTransparency = 1
ct.Position = UDim2.fromOffset(0, 128)
ct.Size = UDim2.new(1, 0, 0, 22)
ct.Font = Enum.Font.GothamBold
ct.TextSize = 18
ct.TextColor3 = Color3.fromRGB(0, 170, 255)
ct.Text = "Color FOV"
ct.Parent = main

local options = {
	{ Color3.fromRGB(0, 170, 255) }, { Color3.fromRGB(255, 230, 0) },
	{ Color3.fromRGB(120, 40, 255) }, { Color3.fromRGB(255, 40, 190) }, { nil },
}
local selectors = {}
for idx, opt in ipairs(options) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(30, 30)
	b.Position = UDim2.fromOffset(14 + (idx - 1) * 44, 154)
	b.Text = opt[1] and "" or "X"
	b.TextSize = 16
	b.TextColor3 = Color3.fromRGB(200, 200, 200)
	b.BackgroundColor3 = opt[1] or Color3.fromRGB(60, 60, 80)
	b.Parent = main
	corner(b, 15)
	local sel = stroke(b, Color3.new(1, 1, 1), 2)
	sel.Enabled = (idx == 1)
	selectors[idx] = sel
	b.Activated:Connect(function()
		for _, s in ipairs(selectors) do s.Enabled = false end
		sel.Enabled = true
		state.color = opt[1]
		updateFov()
	end)
end

local brand = Instance.new("TextLabel")
brand.BackgroundTransparency = 1
brand.Position = UDim2.new(0, 0, 1, -34)
brand.Size = UDim2.new(1, 0, 0, 20)
brand.Font = Enum.Font.GothamBold
brand.TextSize = 12
brand.TextColor3 = Color3.fromRGB(110, 110, 170)
brand.Text = "FLUTUATION HUB"
brand.Parent = main

-- Icone fixo no canto inferior esquerdo: toque abre/fecha o painel.
-- HIDE esconde o icone; para ele voltar, toque no mesmo lugar onde ele estava.
local icon = Instance.new("TextButton")
icon.Name = "FlutuationIcon"
icon.Size = UDim2.fromOffset(44, 44)
icon.Position = UDim2.new(0, 10, 1, -62)
icon.BackgroundColor3 = Color3.fromRGB(12, 14, 24)
icon.Text = ""
icon.AutoButtonColor = false
icon.Parent = gui
corner(icon, 22)
local iconStroke = stroke(icon, Color3.fromRGB(0, 210, 195), 3)
local iconDot = Instance.new("Frame")
iconDot.Size = UDim2.fromOffset(16, 16)
iconDot.AnchorPoint = Vector2.new(0.5, 0.5)
iconDot.Position = UDim2.fromScale(0.5, 0.5)
iconDot.BackgroundColor3 = Color3.fromRGB(0, 210, 195)
iconDot.Parent = icon
corner(iconDot, 8)
local iconHidden = false
local function setIconVisual(show)
	local t = show and 0 or 1
	icon.BackgroundTransparency = t
	iconStroke.Transparency = t
	iconDot.BackgroundTransparency = t
end
local lastIconTap = 0
local function onIcon()
	if tick() - lastIconTap < 0.25 then return end
	lastIconTap = tick()
	if iconHidden then
		iconHidden = false
		setIconVisual(true)
	else
		main.Visible = not main.Visible
	end
end
icon.Activated:Connect(onIcon)
icon.TouchTap:Connect(onIcon)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(0, 10, 1, -42)
closeBtn.BackgroundColor3 = Color3.new(1, 1, 1)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.TextColor3 = Color3.fromRGB(60, 60, 60)
closeBtn.Parent = main
corner(closeBtn, 16)
closeBtn.Activated:Connect(function() main.Visible = false end)

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(54, 28)
hideBtn.Position = UDim2.new(1, -64, 1, -40)
hideBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
hideBtn.Text = "HIDE"
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 13
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.Parent = main
corner(hideBtn, 8)
stroke(hideBtn, Color3.fromRGB(110, 40, 255), 1.5)
hideBtn.Activated:Connect(function()
	main.Visible = false
	iconHidden = true
	setIconVisual(false)
end)

-- Painel de graficos: lado DIREITO da tela, 2 opcoes separadas
local gfxPanel = Instance.new("Frame")
gfxPanel.Size = UDim2.fromOffset(150, 168)
gfxPanel.Position = UDim2.new(1, -164, 0, 60)
gfxPanel.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
gfxPanel.Active = true
gfxPanel.Visible = main.Visible
gfxPanel.Parent = gui
corner(gfxPanel, 14)
stroke(gfxPanel, Color3.fromRGB(110, 40, 255), 3)
main:GetPropertyChangedSignal("Visible"):Connect(function() gfxPanel.Visible = main.Visible end)
local gsink = Instance.new("TextButton")
gsink.Size = UDim2.fromScale(1, 1)
gsink.BackgroundTransparency = 1
gsink.Text = ""
gsink.AutoButtonColor = false
gsink.ZIndex = 0
gsink.Parent = gfxPanel

local gt = Instance.new("TextLabel")
gt.BackgroundTransparency = 1
gt.Position = UDim2.fromOffset(0, 4)
gt.Size = UDim2.new(1, 0, 0, 18)
gt.Font = Enum.Font.GothamBold
gt.TextSize = 14
gt.TextColor3 = Color3.fromRGB(0, 170, 255)
gt.Text = "GRAFICOS"
gt.Parent = gfxPanel

local pv = Instance.new("Frame")
pv.Position = UDim2.fromOffset(8, 26)
pv.Size = UDim2.fromOffset(134, 72)
pv.BackgroundColor3 = Color3.new(1, 1, 1)
pv.ClipsDescendants = true
pv.Parent = gfxPanel
corner(pv, 8)
local skyG = Instance.new("UIGradient")
skyG.Rotation = 90
skyG.Color = ColorSequence.new(Color3.fromRGB(90, 140, 230), Color3.fromRGB(235, 220, 225))
skyG.Parent = pv

local function box(parent, x, y, w, h, col, round, z)
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = z or 1
	f.Parent = parent
	if round then corner(f, round) end
	return f
end
local sunGlow = box(pv, 66, -8, 54, 54, Color3.fromRGB(255, 244, 200), 27)
sunGlow.BackgroundTransparency = 0.6
sunGlow.Visible = false
box(pv, 80, 6, 26, 26, Color3.fromRGB(255, 248, 215), 13)
box(pv, -20, 48, 190, 60, Color3.fromRGB(86, 104, 48), 30)
box(pv, 0, 58, 134, 20, Color3.fromRGB(70, 88, 40))
local warm = box(pv, 0, 0, 134, 72, Color3.fromRGB(255, 190, 110), nil, 4)
warm.BackgroundTransparency = 1
local shade = box(pv, 0, 0, 134, 72, Color3.new(0, 0, 0), nil, 5)
shade.BackgroundTransparency = 1
local figHead = box(pv, 28, 30, 9, 9, Color3.fromRGB(226, 190, 160), 5, 6)
local figBody = box(pv, 27, 39, 11, 15, Color3.fromRGB(60, 110, 200), 3, 6)

local function refreshPreview()
	shade.BackgroundTransparency = state.gfxNight and 0.35 or 1
	warm.BackgroundTransparency = state.gfxReal and 0.82 or 1
	sunGlow.Visible = state.gfxReal
end

local function gfxToggle(text, y, key)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(134, 26)
	b.Position = UDim2.fromOffset(8, y)
	b.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = gfxPanel
	corner(b, 8)
	stroke(b, Color3.fromRGB(110, 40, 255), 1)
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(12, 12)
	dot.Position = UDim2.fromOffset(8, 7)
	dot.Parent = b
	corner(dot, 6)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -28, 1, 0)
	lbl.Position = UDim2.fromOffset(26, 0)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = text
	lbl.Parent = b
	local function refresh()
		local col = state[key] and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
		dot.BackgroundColor3 = col
		lbl.TextColor3 = col
	end
	refresh()
	b.Activated:Connect(function()
		state[key] = not state[key]
		refresh()
		refreshPreview()
		applyGfx()
	end)
end
gfxToggle("PERSONAGEM CLARO", 104, "gfxNight")
gfxToggle("REALISTA", 134, "gfxReal")

-- ESP (verde = meu time, vermelho = inimigo)
local function isEnemy(p)
	if p.Team and LP.Team then return p.Team ~= LP.Team end
	return true
end
local function clearEsp()
	for p, h in pairs(highlights) do pcall(function() h:Destroy() end) highlights[p] = nil end
end
task.spawn(function()
	while gui.Parent do
		if state.esp then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and p.Character then
					local h = highlights[p]
					if not h or not h.Parent or h.Adornee ~= p.Character then
						if h then h:Destroy() end
						h = Instance.new("Highlight")
						h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						h.FillTransparency = 0.5
						h.OutlineTransparency = 0
						h.Adornee = p.Character
						h.Parent = gui
						highlights[p] = h
					end
					local c = isEnemy(p) and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
					h.FillColor = c
					h.OutlineColor = c
				end
			end
		else
			clearEsp()
		end
		task.wait(0.3)
	end
end)

-- ===== graficos leves: 1) personagem claro + fundo escuro  2) realista (sol, brilho, cor quente) =====
local Lighting = svc("Lighting")
local gfxSaved, gfxCC, gfxBloom, gfxRays, gfxAtmo, gfxHl = nil, nil, nil, nil, nil, {}
local gfxProps = { "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local function setL(k, v) pcall(function() Lighting[k] = v end) end
local gfxMat = {}
local function gfxClear()
	for p, h in pairs(gfxHl) do pcall(function() h:Destroy() end) gfxHl[p] = nil end
	for part, m in pairs(gfxMat) do
		pcall(function() part.Material = m end)
		gfxMat[part] = nil
	end
end
local function dropAll()
	if gfxCC then gfxCC:Destroy() gfxCC = nil end
	if gfxBloom then gfxBloom:Destroy() gfxBloom = nil end
	if gfxRays then gfxRays:Destroy() gfxRays = nil end
	if gfxAtmo then gfxAtmo:Destroy() gfxAtmo = nil end
end
local function needFx(cur, class, name)
	if cur and cur.Parent then return cur end
	local e = Instance.new(class)
	e.Name = name
	e.Parent = Lighting
	return e
end
-- escurece so o MAPA (cor de cada parte); personagens ficam com a iluminacao normal
local MAP_FATOR = 0.38
local mapSaved, mapConn, mapToken = {}, nil, 0
local function dimColor(c)
	local gray = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
	local k = 0.6
	return Color3.new((gray + (c.R - gray) * k) * MAP_FATOR, (gray + (c.G - gray) * k) * MAP_FATOR, (gray + (c.B - gray) * k) * MAP_FATOR)
end
local function isCharPart(o)
	local m = o:FindFirstAncestorOfClass("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") then return true end
		m = m:FindFirstAncestorOfClass("Model")
	end
	return false
end
local function dimObj(o)
	if mapSaved[o] or o:IsA("Terrain") or isCharPart(o) then return end
	if o:IsA("BasePart") then
		mapSaved[o] = { Color = o.Color, Material = o.Material }
		o.Material = Enum.Material.SmoothPlastic
		o.Color = dimColor(o.Color)
	elseif o:IsA("Decal") then
		mapSaved[o] = { Color3 = o.Color3 }
		o.Color3 = dimColor(o.Color3)
	end
end
local function mapOn()
	if mapConn then return end
	mapToken = mapToken + 1
	local my = mapToken
	mapConn = Workspace.DescendantAdded:Connect(function(o)
		task.delay(0.5, function()
			if mapConn and o.Parent then pcall(dimObj, o) end
		end)
	end)
	task.spawn(function()
		local n = 0
		for _, o in ipairs(Workspace:GetDescendants()) do
			if mapToken ~= my or not mapConn then return end
			pcall(dimObj, o)
			n = n + 1
			if n % 300 == 0 then task.wait() end -- em partes, para nao travar o celular
		end
	end)
end
local function mapOff()
	if mapConn then mapConn:Disconnect() mapConn = nil end
	mapToken = mapToken + 1
	for o, props in pairs(mapSaved) do
		for k, v in pairs(props) do pcall(function() o[k] = v end) end
		mapSaved[o] = nil
	end
end
applyGfx = function()
	local night, real = state.gfxNight, state.gfxReal
	if not (night or real) then
		if gfxSaved then
			for k, v in pairs(gfxSaved) do setL(k, v) end
			gfxSaved = nil
		end
		dropAll()
		gfxClear()
		mapOff()
		return
	end
	if not gfxSaved then
		gfxSaved = {}
		for _, k in ipairs(gfxProps) do
			local ok, v = pcall(function() return Lighting[k] end)
			if ok then gfxSaved[k] = v end
		end
	end
	for k, v in pairs(gfxSaved) do setL(k, v) end
	-- personagem claro + fundo escuro
	if night then
		setL("Brightness", 3)
		setL("Ambient", Color3.fromRGB(165, 165, 170))
		setL("OutdoorAmbient", Color3.fromRGB(150, 150, 155))
	end
	-- realista
	if real then
		setL("EnvironmentDiffuseScale", 1)
		setL("EnvironmentSpecularScale", 1)
		if not night then setL("Brightness", math.max(gfxSaved.Brightness or 2, 2.2)) end
	end
	gfxCC = needFx(gfxCC, "ColorCorrectionEffect", "FlutuationCC")
	gfxCC.Contrast = 0.15
	gfxCC.Saturation = real and 0.22 or 0.08
	gfxCC.Brightness = 0
	gfxCC.TintColor = (real and not night) and Color3.fromRGB(255, 243, 222) or Color3.new(1, 1, 1)
	if real then
		gfxBloom = needFx(gfxBloom, "BloomEffect", "FlutuationBloom")
		gfxBloom.Intensity = 0.4
		gfxBloom.Size = 24
		gfxBloom.Threshold = 0.95
		gfxRays = needFx(gfxRays, "SunRaysEffect", "FlutuationRays")
		gfxRays.Intensity = 0.12
		gfxRays.Spread = 0.7
	else
		if gfxBloom then gfxBloom:Destroy() gfxBloom = nil end
		if gfxRays then gfxRays:Destroy() gfxRays = nil end
	end
	-- neblina leve so no realista
	if real then
		if not gfxAtmo and not Lighting:FindFirstChildOfClass("Atmosphere") then
			gfxAtmo = Instance.new("Atmosphere")
			gfxAtmo.Name = "FlutuationAtmo"
			gfxAtmo.Parent = Lighting
		end
		if gfxAtmo then
			gfxAtmo.Density = 0.25
			gfxAtmo.Offset = 0.25
			gfxAtmo.Color = Color3.fromRGB(199, 199, 199)
			gfxAtmo.Decay = Color3.fromRGB(106, 112, 125)
			gfxAtmo.Glare = 0.2
			gfxAtmo.Haze = 1.2
		end
	else
		if gfxAtmo then gfxAtmo:Destroy() gfxAtmo = nil end
	end
	if night then mapOn() else mapOff() end
	if not night then gfxClear() end
end
-- ===== v5: mira silenciosa (camera nao gira) + auto tiro/faca + log de remotes =====
local token = {}
getgenv().FlutuationToken = token

local VIM
pcall(function() VIM = svc("VirtualInputManager") end)
local PlayerGui = LP:WaitForChild("PlayerGui")
local mouse = LP:GetMouse()

local aimPart, aimPos, myPos = nil, nil, Vector3.new(0, 0, 0)
local aimStamp = nil
local logOn, logLines = false, {}
local diagText = ""

local function centerOf(obj)
	local sg = obj:FindFirstAncestorOfClass("ScreenGui")
	local inset = (sg and not sg.IgnoreGuiInset) and GuiService:GetGuiInset() or Vector2.new(0, 0)
	local c = obj.AbsolutePosition + obj.AbsoluteSize / 2
	return c.X + inset.X, c.Y + inset.Y
end

-- toque de celular (nao usa mouse: mouse troca o jogo para modo PC e solta o analogico)
local touchSeq = 20
local function tapTouch(x, y)
	if not VIM then return false end
	touchSeq = touchSeq + 1
	local id = touchSeq
	return pcall(function()
		VIM:SendTouchEvent(id, 0, x, y)
		task.wait()
		VIM:SendTouchEvent(id, 2, x, y)
	end)
end
local tapScreen = tapTouch

local function isShown(o)
	if not o or not o.Parent then return false end
	local cur = o
	while cur and cur ~= PlayerGui do
		if cur:IsA("GuiObject") and not cur.Visible then return false end
		if cur:IsA("ScreenGui") and not cur.Enabled then return false end
		cur = cur.Parent
	end
	return o.AbsoluteSize.X > 0
end

-- acha botoes do jogo pelo texto ("Lancar" e "Modo de Lancamento")
local btnCache = {}
local function findByText(key, needles)
	local c = btnCache[key]
	if c and c.obj and c.obj.Parent then return c.obj end
	if c and tick() - c.t < 2 then return nil end
	btnCache[key] = { t = tick() }
	for _, o in ipairs(PlayerGui:GetDescendants()) do
		if (o:IsA("TextButton") or o:IsA("TextLabel")) and type(o.Text) == "string" and o.Text ~= "" then
			local t = string.lower(o.Text)
			for _, n in ipairs(needles) do
				if string.find(t, n, 1, true) then
					btnCache[key] = { t = tick(), obj = o }
					return o
				end
			end
		end
	end
	return nil
end

local function pressButton(obj)
	local btn = obj:IsA("GuiButton") and obj or obj:FindFirstAncestorWhichIsA("GuiButton")
	if btn and getconnections then
		for _, name in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down", "TouchTap" }) do
			local fired = false
			pcall(function()
				local list = getconnections(btn[name])
				if list and #list > 0 then
					for _, c in ipairs(list) do pcall(function() c:Fire() end) end
					fired = true
				end
			end)
			if fired then return true end
		end
	end
	local x, y = centerOf(btn or obj)
	return tapTouch(x, y) or tapScreen(x, y)
end

local function isKnifeName(n)
	n = string.lower(n)
	return string.find(n, "knife", 1, true) or string.find(n, "faca", 1, true) or string.find(n, "blade", 1, true)
end

local function lead(part, knife)
	local cam = Workspace.CurrentCamera
	local pos = part.Position
	local dist = (pos - cam.CFrame.Position).Magnitude
	local vel = Vector3.new(0, 0, 0)
	pcall(function() vel = part.AssemblyLinearVelocity end)
	local ping = 0
	pcall(function() ping = LP:GetNetworkPing() end)
	local t = math.clamp(ping, 0, 0.12) -- o servidor ja viu o inimigo mais a frente
	if knife then t = t + math.clamp(dist / 120, 0, 0.35) end
	return pos + vel * t
end

-- ===== log de remotes (para eu ajustar o tiro) =====
local function fmt(v)
	local t = typeof(v)
	if t == "Vector3" then return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
	elseif t == "CFrame" then local p = v.Position return string.format("CF(%.1f,%.1f,%.1f)", p.X, p.Y, p.Z)
	elseif t == "Instance" then return v.ClassName .. ":" .. v.Name
	elseif t == "string" then return '"' .. string.sub(v, 1, 30) .. '"'
	elseif t == "number" or t == "boolean" or t == "nil" then return tostring(v)
	end
	return t
end
local lastLine = ""
local function addLog(self, args, n, changed)
	local parts = {}
	for i = 1, n do parts[i] = fmt(args[i]) end
	local line = self.Name .. " [" .. self.ClassName .. "] (" .. table.concat(parts, ", ") .. ")" .. (changed and " *redirecionado*" or (" [sem alvo: " .. diagText .. "]"))
	if line == lastLine then return end
	lastLine = line
	table.insert(logLines, string.format("%.1f ", tick() % 1000) .. line)
	if #logLines > 120 then table.remove(logLines, 1) end
end

-- ===== mira silenciosa =====
local aimWords = { "shoot", "fire", "gun", "throw", "knife", "hit", "attack", "bullet", "cast", "launch", "stab", "slash", "damage", "revolver", "weapon", "projectile", "lan" }
local function looksAimRemote(name)
	name = string.lower(name)
	for _, k in ipairs(aimWords) do
		if string.find(name, k, 1, true) then return true end
	end
	return false
end

local charSet, targetChar, targetHum, myCharRef = {}, nil, nil, nil
local lastThrow = nil

local function retarget(args, n)
	local changed = false
	local eye = myPos + Vector3.new(0, 1.5, 0)
	for i = 1, n do
		local v = args[i]
		local t = typeof(v)
		if t == "Vector3" then
			local m = v.Magnitude
			if math.abs(m - 1) < 0.05 then
				args[i] = (aimPos - eye).Unit
				changed = true
			elseif (v - myPos).Magnitude > 12 then
				args[i] = aimPos
				changed = true
			end
		elseif t == "CFrame" then
			local p = v.Position
			if (p - myPos).Magnitude > 12 then
				args[i] = CFrame.new(aimPos)
			else
				args[i] = CFrame.lookAt(p, aimPos)
			end
			changed = true
		elseif t == "Instance" then
			local cls = v.ClassName
			if cls == "Model" then
				if charSet[v] and v ~= myCharRef and targetChar then args[i] = targetChar changed = true end
			elseif cls == "Humanoid" then
				local par = v.Parent
				if par and charSet[par] and par ~= myCharRef and targetHum then args[i] = targetHum changed = true end
			else
				local par = v.Parent
				if par and charSet[par] and par ~= myCharRef and aimPart then args[i] = aimPart changed = true end
			end
		end
	end
	return changed
end

-- menor distancia, em pixels, entre o centro da tela e qualquer parte do corpo do inimigo
-- (considera o tamanho de cada parte na tela; 0 = o corpo encosta no centro)
local function silhouetteDist(cam, ch, center)
	local best = nil
	local vp = cam.ViewportSize
	local fovTan = math.tan(math.rad(cam.FieldOfView) / 2)
	for _, o in ipairs(ch:GetChildren()) do
		if o:IsA("BasePart") then
			local pos = cam:WorldToViewportPoint(o.Position)
			if pos.Z > 0 then
				local dist2d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
				local pxPerStud = (vp.Y / 2) / (pos.Z * fovTan)
				local partR = (math.max(o.Size.X, o.Size.Y, o.Size.Z) / 2) * pxPerStud
				local eff = math.max(dist2d - partR, 0)
				if not best or eff < best then best = eff end
			end
		end
	end
	return best
end

local hooked = false
if hookmetamethod and getnamecallmethod and newcclosure and checkcaller then
	local okHook = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if getgenv().FlutuationToken == token and not checkcaller() then
				if method == "FireServer" or method == "InvokeServer" then
					local args = table.pack(...)
						local changed = false
						local nm = self.Name
						if nm == "ThrowHit" and args.n >= 2 then
							local lt = lastThrow
							if lt and lt.part.Parent and tick() - lt.t < 3 then
								args[1] = lt.part
								args[2] = lt.part.Position
								changed = true
							elseif aimPos and aimPart then
								args[1] = aimPart
								args[2] = aimPos
								changed = true
							end
						elseif aimPos and aimPart then
							if nm == "ShootGun" and args.n >= 4 and typeof(args[1]) == "Vector3" then
								local origin = args[1]
								local d = aimPos - origin
								if d.Magnitude > 0.1 then
									local far = d.Magnitude + 1
									if typeof(args[2]) == "Vector3" then far = math.max(far, (args[2] - origin).Magnitude) end
									args[2] = origin + d.Unit * far
									args[3] = aimPart
									args[4] = aimPos
									changed = true
								end
							elseif nm == "ThrowStart" and args.n >= 2 and typeof(args[1]) == "Vector3" then
								local d = aimPos - args[1]
								if d.Magnitude > 0.1 then
									args[2] = d.Unit
									lastThrow = { part = aimPart, t = tick() }
									changed = true
								end
							elseif looksAimRemote(nm) then
								changed = retarget(args, args.n)
							end
						end
						if logOn then addLog(self, args, args.n, changed) end
					if changed then return oldNamecall(self, table.unpack(args, 1, args.n)) end
				elseif aimPos and method == "Raycast" and self.ClassName == "Workspace" then
					local origin, dir, params = ...
					if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude >= 100 then
						local d = aimPos - origin
						if d.Magnitude > 1 then
							return oldNamecall(self, origin, d.Unit * math.max(dir.Magnitude, d.Magnitude + 5), params)
						end
					end
				elseif aimPos and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
					local r = oldNamecall(self, ...)
					return Ray.new(r.Origin, (aimPos - r.Origin).Unit)
				end
			end
			return oldNamecall(self, ...)
		end))
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
			if aimPos and self == mouse and getgenv().FlutuationToken == token and not checkcaller() then
				if key == "Hit" then return CFrame.new(aimPos) end
				if key == "Target" then return aimPart end
			end
			return oldIndex(self, key)
		end))
	end)
	hooked = okHook
end

-- ===== mini painel do log (fica embaixo do painel principal) =====
local logPanel = Instance.new("Frame")
logPanel.Size = UDim2.new(1, 0, 0, 44)
logPanel.Position = UDim2.new(0, 0, 1, 8)
logPanel.BackgroundColor3 = Color3.fromRGB(8, 8, 40)
logPanel.Active = true
logPanel.Parent = main
corner(logPanel, 12)
stroke(logPanel, Color3.fromRGB(110, 40, 255), 2)

local function smallBtn(text, x, y, w)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 32)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = Color3.fromRGB(14, 14, 60)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = true
	b.Parent = logPanel
	corner(b, 8)
	return b
end
local logBtn = smallBtn("LOG: OFF", 8, 6, 112)
local copyBtn = smallBtn("COPIAR LOG", 130, 6, 112)
logBtn.Activated:Connect(function()
	logOn = not logOn
	logBtn.Text = logOn and "LOG: ON" or "LOG: OFF"
	logBtn.TextColor3 = logOn and Color3.fromRGB(0, 255, 0) or Color3.new(1, 1, 1)
end)
copyBtn.Activated:Connect(function()
	local txt = table.concat(logLines, "\n")
	local done = false
	if setclipboard then done = pcall(setclipboard, txt) end
	if writefile then pcall(writefile, "flutuation_log.txt", txt) end
	copyBtn.Text = done and "COPIADO!" or (#logLines .. " linhas")
	task.delay(1.5, function() copyBtn.Text = "COPIAR LOG" end)
end)

-- procura os botoes do jogo em segundo plano (antes isso travava no instante do tiro)
task.spawn(function()
	while gui.Parent and getgenv().FlutuationToken == token do
		pcall(function()
			findByText("launch", { "lan\xC3\xA7ar", "lancar", "throw" })
			findByText("mode", { "lan\xC3\xA7amento", "lancamento" })
		end)
		task.wait(2)
	end
end)

-- ===== loop principal: escolhe alvo, mira silenciosa e atira =====
local lastShot, busy, throwOn = 0, false, false
local bodyFallback = { "UpperTorso", "Torso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- linha de visao ignorando o que nao bloqueia de verdade (transparente ou sem colisao)
local function visibleThrough(origin, targetPos, ch, myChar)
	local list = { myChar }
	for _ = 1, 6 do
		rayParams.FilterDescendantsInstances = list
		local hit = Workspace:Raycast(origin, targetPos - origin, rayParams)
		if not hit then return false end
		local inst = hit.Instance
		if inst:IsDescendantOf(ch) then return true end
		if inst:IsA("BasePart") and (inst.Transparency >= 0.5 or not inst.CanCollide) then
			table.insert(list, inst)
		else
			return false
		end
	end
	return false
end

table.insert(conns, RunService.RenderStepped:Connect(function()
	local cam = Workspace.CurrentCamera
	local myChar = LP.Character
	local root = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if root then myPos = root.Position end
	local newSet = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character then newSet[pl.Character] = true end
	end
	charSet = newSet
	myCharRef = myChar

	-- reseta o estado do modo de lancamento quando o botao some
	local mb = btnCache.mode and btnCache.mode.obj
	if mb and not isShown(mb) then throwOn = false end

	if aimStamp and tick() - aimStamp > 0.2 then aimPart, aimPos = nil, nil end
	if aimPart and not aimPart.Parent then aimPart, aimPos = nil, nil end
	if not state.trigger then aimPart, aimPos = nil, nil diagText = "trigerbot desligado" end
	if not state.trigger or state.fov <= 0 or not cam or not myChar then return end
	local center = cam.ViewportSize / 2
	local radius = currentRadius()
	rayParams.FilterDescendantsInstances = { myChar }

	-- inimigo visivel mais perto do centro, dentro do circulo
	-- FOV 100 = todos os inimigos com linha de visao, em qualquer direcao
	local all = state.fov >= 100
	local myHead = myChar:FindFirstChild("Head")
	local eye = myHead and myHead.Position or (myPos + Vector3.new(0, 1.5, 0))
	local bestPart, bestDist = nil, math.huge
	local nEnemies, nCircle, nBlocked, minD = 0, 0, 0, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if p ~= LP and isEnemy(p) and hum and hum.Health > 0 then
			local head = ch:FindFirstChild("Head")
			local hrp = ch:FindFirstChild("HumanoidRootPart")
			local part = head or hrp
			if part then
				nEnemies = nEnemies + 1
				local d
				if all then
					d = (part.Position - eye).Magnitude
				else
					d = silhouetteDist(cam, ch, center) -- corpo todo, nao so a cabeca
					if d and d < minD then minD = d end
				end
				if d and (all or d <= radius) then
					nCircle = nCircle + 1
					if d < bestDist then
						local target = part
						local vis = visibleThrough(eye, part.Position, ch, myChar)
						if not vis and hrp and part ~= hrp then
							target = hrp -- cabeca escondida: tenta o tronco
							vis = visibleThrough(eye, hrp.Position, ch, myChar)
						end
						if not vis then
							for _, nm in ipairs(bodyFallback) do
								local fp = ch:FindFirstChild(nm)
								if fp and fp:IsA("BasePart") and visibleThrough(eye, fp.Position, ch, myChar) then
									target, vis = fp, true
									break
								end
							end
						end
						if vis then
							bestPart, bestDist = target, d
						else
							nBlocked = nBlocked + 1
						end
					end
				end
			end
		end
	end
	if logOn then
		diagText = string.format("inimigos=%d noCirculo=%d bloqueados=%d menorDist=%s raio=%.0fpx fov=%d", nEnemies, nCircle, nBlocked, minD == math.huge and "-" or string.format("%.0fpx", minD), radius, state.fov)
	end
	if not bestPart then return end
	local lc, mc = btnCache.launch, btnCache.mode
	local launchBtn = (lc and lc.obj and lc.obj.Parent) and lc.obj or nil
	local modeBtn = (mc and mc.obj and mc.obj.Parent) and mc.obj or nil
	local launchShown = launchBtn ~= nil and isShown(launchBtn)
	local modeShown = modeBtn ~= nil and isShown(modeBtn)
	local tool = myChar:FindFirstChildOfClass("Tool")
	local knifeMode = launchShown or modeShown or (tool ~= nil and isKnifeName(tool.Name) ~= nil)
	if not knifeMode then throwOn = false end
	targetChar = bestPart.Parent
	local hitP = targetChar:FindFirstChild("BoxCenter", true) or bestPart
	aimPart = hitP
	aimPos = lead(hitP, knifeMode)
	aimStamp = tick()
	targetHum = targetChar:FindFirstChildOfClass("Humanoid")
	if busy then return end

	if tick() - lastShot < (knifeMode and 0.3 or 0.06) then return end
	lastShot = tick()
	busy = true
	local cx, cy = center.X, center.Y
	task.spawn(function()
		pcall(function()
			if knifeMode then
				if launchShown then
					pressButton(launchBtn)
				else
					if modeShown and not throwOn then
						pressButton(modeBtn)
						throwOn = true
						task.wait(0.05)
					end
					if not tapScreen(cx, cy) and tool then pcall(function() tool:Activate() end) end
				end
			else
				if not tapScreen(cx, cy) and tool then pcall(function() tool:Activate() end) end
			end
		end)
		busy = false
	end)
end))

table.insert(conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFov))

getgenv().FlutuationCleanup = function()
	getgenv().FlutuationToken = nil
	aimPart, aimPos = nil, nil
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	clearEsp()
	state.gfxNight, state.gfxReal = false, false
	pcall(applyGfx)
	pcall(function() gui:Destroy() end)
end
