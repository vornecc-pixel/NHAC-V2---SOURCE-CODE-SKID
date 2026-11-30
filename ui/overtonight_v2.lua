--[[ OverTonight UI library v2 (Roblox Luau, LocalScript in StarterPlayerScripts)
     UI only: windows, tabs, groups, toggles, sliders, dropdowns, color pickers,
     keybind labels, notifications, tooltips, themes and config save/load.
     Demo menu at the bottom. ]]

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Lib = {
	Flags = {}, _set = {}, _binds = {}, _conns = {},
	Themes = {},
	Order = {"OverTonight", "Magenta Pulse", "Descendant", "Neon Violet", "Frost", "Crimson", "Emerald"},
	Fonts = {"SourceSans", "Gotham", "Ubuntu", "Code", "Arial"},
	_lines = {}, _logoGlows = {}, _winGlow = {},
	GlowOn = false, GlowStrength = 1, Animated = true,
	_search = {}, _keys = {}, _places = {}, _lists = {}, Compact = false, RecentColors = {},
	Sounds = false, SoundVolume = 0.5, EscClose = false, LockPos = false, BlurOn = false,
	PanicKey = "Delete", PanicUnload = false,
	WMOpts = {Name = true, FPS = true, Ping = true, Memory = true, Time = false, User = false}, WMCompact = false,
	Snaps = {"Top left", "Top center", "Top right", "Bottom left", "Bottom right"},
	-- UI sound ids (built-in client sounds; swap for your own rbxassetid:// if any are silent)
	SoundIds = {click = "rbxassetid://106078008876629", toggle = "rbxassetid://106078008876629", notify = "rbxasset://sounds/electronicpingshort.wav"},
}

---------------------------------------------------------------- helpers
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE, BLACK = C(255, 255, 255), C(0, 0, 0)
local function shade(c, d)
	return Color3.fromRGB(math.clamp(c.R * 255 + d, 0, 255), math.clamp(c.G * 255 + d, 0, 255), math.clamp(c.B * 255 + d, 0, 255))
end
local function new(cls, props, kids)
	local i = Instance.new(cls)
	for k, v in pairs(props or {}) do if k ~= "Parent" then i[k] = v end end
	for _, k in ipairs(kids or {}) do k.Parent = i end
	if props and props.Parent then i.Parent = props.Parent end
	return i
end
local function tw(o, t, p)
	if Lib.Animated == false and t < 1 then
		for key, value in pairs(p) do o[key] = value end
		return
	end
	local x = TweenService:Create(o, TweenInfo.new(t * (Lib.TweenScale or 1), Lib.TweenStyle or Enum.EasingStyle.Quad, Lib.TweenDirection or Enum.EasingDirection.Out), p)
	x:Play()
	return x
end
local function T() return Lib.T end
local function bind(fn) table.insert(Lib._binds, fn) fn() end
local function toColor(c) if type(c) == "string" then return Color3.fromHex(c) end return c end

---------------------------------------------------------------- themes (5 presets)
Lib.Themes["Descendant"] = {Accent = C(247, 154, 58), Base = C(27, 28, 32), Text = C(207, 207, 211), Dim = C(139, 140, 146), Line = C(52, 54, 60), Radius = 0, Font = "SourceSans"}
Lib.Themes["Neon Violet"] = {Accent = C(168, 85, 247), Base = C(24, 20, 34), Text = C(220, 214, 236), Dim = C(144, 136, 168), Line = C(54, 46, 80), Radius = 4, Font = "Gotham"}
Lib.Themes["Frost"] = {Accent = C(76, 201, 240), Base = C(22, 28, 36), Text = C(214, 226, 236), Dim = C(130, 146, 162), Line = C(44, 56, 72), Radius = 6, Font = "Ubuntu"}
Lib.Themes["Crimson"] = {Accent = C(255, 59, 79), Base = C(20, 18, 19), Text = C(224, 214, 214), Dim = C(150, 130, 132), Line = C(58, 40, 44), Radius = 0, Font = "Code"}
Lib.Themes["Emerald"] = {Accent = C(61, 220, 132), Base = C(20, 28, 25), Text = C(212, 228, 220), Dim = C(128, 152, 140), Line = C(40, 62, 52), Radius = 3, Font = "SourceSans"}

Lib.Themes["OverTonight"] = {Accent = C(155, 69, 255), A2 = C(97, 17, 171), A3 = C(199, 110, 247), Base = C(20, 14, 30), Text = C(226, 214, 240), Dim = C(150, 134, 172), Line = C(50, 38, 74), Radius = 5, Font = "Gotham"}
Lib.Themes["Magenta Pulse"] = {Accent = C(230, 50, 95), A2 = C(143, 31, 126), A3 = C(255, 90, 134), Base = C(26, 18, 32), Text = C(230, 214, 232), Dim = C(156, 134, 160), Line = C(62, 40, 70), Radius = 5, Font = "Gotham"}

local function derive(t)
	t.Accent2 = t.A2 or shade(t.Accent, -50)
	t.Accent3 = t.A3 or shade(t.Accent, 40)
	t.Line2 = shade(t.Line, 22)
	t.Logo = t.Logo or Lib.LogoImage     -- every preset can override Logo / Cursor with its own asset
	t.Cursor = t.Cursor or Lib.CursorImage
end
function Lib:_apply() for _, f in ipairs(self._binds) do pcall(f) end end
function Lib:SetTheme(name)
	local t = {}
	for k, v in pairs(self.Themes[name]) do t[k] = v end
	t.Name = name
	derive(t)
	self.T = t
	if self.Rainbow and self._rbSnap then self:_rbSnap() end
	self:_apply()
end
function Lib:SetAccent(c)
	self.T.Accent = c self.T.A2 = nil self.T.A3 = nil derive(self.T)
	if self.Rainbow and self._rbSnap then self:_rbSnap() end
	self:_apply()
end
function Lib:SetRadius(n) self.T.Radius = n self:_apply() end
function Lib:SetFont(f) self.T.Font = f self:_apply() end

---------------------------------------------------------------- theme editor: per-colour edit, rainbow accent, text import/export
-- keys: Accent, A2 (accent dark), A3 (accent light), Base, Text, Dim, Line
function Lib:SetThemeColor(key, c)
	c = toColor(c)
	if key == "Accent" then self:SetAccent(c) return end
	self.T[key] = c
	derive(self.T)
	self:_apply()
end
function Lib:ThemeColor(key)
	local t = self.T
	return key == "A2" and t.Accent2 or key == "A3" and t.Accent3 or t[key]
end
local THEME_KEYS = {"Accent", "A2", "A3", "Base", "Text", "Dim", "Line"}
function Lib:ExportTheme()
	local p = {"OT1"}
	for _, k in ipairs(THEME_KEYS) do table.insert(p, k .. "=" .. self:ThemeColor(k):ToHex()) end
	table.insert(p, "Radius=" .. self.T.Radius)
	table.insert(p, "Font=" .. self.T.Font)
	return table.concat(p, ";")
end
function Lib:ImportTheme(str)
	str = tostring(str or ""):gsub("%s", "")
	local parts = str:split(";")
	if parts[1] ~= "OT1" then return false end
	local vals = {}
	for i = 2, #parts do
		local k, v = parts[i]:match("^(%w+)=(%w+)$")
		if k then vals[k] = v end
	end
	local t = table.clone(self.T)
	local found = 0
	for _, k in ipairs(THEME_KEYS) do
		if vals[k] and vals[k]:match("^%x%x%x%x%x%x$") then t[k] = Color3.fromHex(vals[k]) found = found + 1 end
	end
	if found == 0 then return false end
	if tonumber(vals.Radius) then t.Radius = math.clamp(math.floor(tonumber(vals.Radius)), 0, 12) end
	if vals.Font and table.find(self.Fonts, vals.Font) then t.Font = vals.Font end
	t.Name = "Custom"
	derive(t)
	self.T = t
	if self.Rainbow and self._rbSnap then self:_rbSnap() end
	self:_apply()
	return true
end

-- rainbow accent: cycles the hue of the accent (keeps its saturation/brightness); dark/light accents follow.
-- Repaints at ~15 fps because every themed element is re-applied on each step.
Lib.RainbowSpeed = 0.1
function Lib:_rbSnap()
	local t = self.T
	self._rb = {t.Accent, t.A2, t.A3}
	local h, s, v = t.Accent:ToHSV()
	self._rbH, self._rbS, self._rbV = h, math.max(s, 0.45), math.max(v, 0.7)
end
function Lib:SetRainbow(on)
	on = on and true or false
	if on == (self.Rainbow or false) then return end
	if on then
		self:_rbSnap()
		self._rbAcc = 0
		self.Rainbow = true
		if not self._rbConn then
			self._rbConn = RunService.Heartbeat:Connect(function(dt)
				if not self.Rainbow or not self.T then return end
				self._rbH = (self._rbH + dt * self.RainbowSpeed) % 1
				self._rbAcc = self._rbAcc + dt
				if self._rbAcc < 1 / 15 then return end
				self._rbAcc = 0
				self.T.A2, self.T.A3 = nil, nil
				self.T.Accent = Color3.fromHSV(self._rbH, self._rbS, self._rbV)
				derive(self.T)
				self:_apply()
			end)
			table.insert(self._conns, self._rbConn)
		end
	else
		self.Rainbow = false
		local r = self._rb
		if r then self.T.Accent, self.T.A2, self.T.A3 = r[1], r[2], r[3] derive(self.T) self:_apply() end
	end
end

---------------------------------------------------------------- themed building blocks
local KIND = {win = {12, -8}, panel = {3, -6}, group = {8, -3}, inset = {-14, -3}, btn = {16, 0}}
local function flat(kind) return shade(T().Base, (KIND[kind][1] + KIND[kind][2]) / 2) end
local function skin(inst, kind)
	-- FIX: a UIGradient also tints the element's own text, which made buttons/textboxes/tabs unreadable.
	-- Text elements therefore get a flat themed colour; plain frames keep the gradient.
	if inst:IsA("TextButton") or inst:IsA("TextBox") or inst:IsA("TextLabel") then
		bind(function() inst.BackgroundColor3 = flat(kind) end)
		return
	end
	inst.BackgroundColor3 = WHITE
	local g = new("UIGradient", {Rotation = 90, Parent = inst})
	bind(function()
		local k = KIND[kind]
		g.Color = ColorSequence.new(shade(T().Base, k[1]), shade(T().Base, k[2]))
	end)
end
local function stroke(inst, key)
	local s = new("UIStroke", {Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = inst})
	bind(function() s.Color = T()[key or "Line"] end)
	return s
end
local function corner(inst, div)
	local c = new("UICorner", {Parent = inst})
	bind(function() c.CornerRadius = UDim.new(0, math.floor(T().Radius / (div or 1))) end)
end
local function style(inst, key)
	bind(function()
		inst.Font = Enum.Font[T().Font]
		inst.TextColor3 = T()[key or "Text"]
	end)
end
local function label(props, key)
	props.BackgroundTransparency = 1
	props.TextSize = props.TextSize or 13
	local l = new("TextLabel", props)
	style(l, key)
	return l
end
local function accentLine(parent, h)
	local f = new("Frame", {Size = UDim2.new(1, 0, 0, h), BorderSizePixel = 0, BackgroundColor3 = WHITE, Parent = parent})
	local g = new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.1), NumberSequenceKeypoint.new(1, 1)}), Parent = f})
	bind(function() g.Color = ColorSequence.new(T().Accent, T().Accent2) end)
	table.insert(Lib._lines, g) -- swept by Lib:_fx()
	return f
end
local function drag(frame, fn)
	frame.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			fn(i.Position)
			local mv, en
			mv = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then fn(m.Position) end
			end)
			en = UIS.InputEnded:Connect(function(e)
				if e.UserInputType == i.UserInputType then mv:Disconnect() en:Disconnect() end
			end)
		end
	end)
end

---------------------------------------------------------------- logo
-- Set Lib.LogoImage = "rbxassetid://<your uploaded logo>" to use your own image instead of the drawn one.
Lib.LogoImage = "rbxassetid://125798259157903" -- set to "" for the drawn fallback logo
-- visible logo inside the (square, padded) asset: center x/y and width as fractions of the image
Lib.LogoCrop = {cx = 0.5, cy = 0.5, w = 1} -- 1 = show the whole image. For a padded asset use e.g. w = 0.52
function Lib:SetLogo(id) -- Lib:SetLogo(123456) or "rbxassetid://123456"; applies live everywhere
	id = tostring(id) if not id:find("rbxassetid") then id = "rbxassetid://" .. id end
	Lib.LogoImage = id self.T.Logo = id self:_apply()
end
function Lib.Logo(parent, size, pos)
	local outer = new("Frame", {Size = UDim2.fromOffset(size, size), Position = pos, BackgroundTransparency = 1, Parent = parent})
	local glows = {} -- soft pulsing halo behind the logo (driven by Lib:_fx)
	for _, m in ipairs({1.7, 1.4, 1.15}) do
		local g = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(m, m), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = outer})
		new("UICorner", {CornerRadius = UDim.new(1, 0), Parent = g})
		bind(function() g.BackgroundColor3 = T().Accent end)
		table.insert(glows, g)
	end
	local holder = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = outer})
	local us = new("UIScale", {Parent = holder})
	table.insert(Lib._logoGlows, {o = outer, f = glows, s = us})
	-- drawn fallback logo (shown if the asset is blank or fails to load)
	local fb = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = holder})
	local pink, purple = C(238, 53, 98), C(140, 31, 125)
	local function grad(inst, rot) new("UIGradient", {Rotation = rot, Color = ColorSequence.new(pink, purple), Parent = inst}) end
	local ring = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(.74, .74), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = fb})
	new("UICorner", {CornerRadius = UDim.new(1, 0), Parent = ring})
	grad(new("UIStroke", {Thickness = math.max(2, size * 0.12), Color = WHITE, Parent = ring}), 135)
	local function bar(h, rot, cx, cy)
		local b = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(cx, cy), Size = UDim2.fromScale(.13, h), Rotation = rot, BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = fb})
		grad(b, 135)
	end
	bar(.46, 36, .5, .5)
	bar(.56, -36, .54, .53)
	local slit = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.64, .82), Size = UDim2.fromScale(.035, .2), Rotation = -22, BorderSizePixel = 0, Parent = fb})
	bind(function() slit.BackgroundColor3 = shade(T().Base, 10) end)
	if (T().Logo or Lib.LogoImage) ~= "" then
		local c = Lib.LogoCrop
		local img = new("ImageLabel", {AnchorPoint = Vector2.new(c.cx, c.cy), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1 / c.w, 1 / c.w),
			BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = holder})
		holder.ClipsDescendants = c.w < 0.99
		bind(function() img.Image = T().Logo or Lib.LogoImage end)
		task.spawn(function()
			local t0 = os.clock()
			while not img.IsLoaded and os.clock() - t0 < 6 do task.wait(0.1) end
			if img.IsLoaded then fb.Visible = false else img.Visible = false end
		end)
	end
	return outer
end

-- central effects loop: window glow, logo glow/pulse, sweeping accent lines
function Lib:_fx()
	if self._fxOn then return end
	self._fxOn = true
	local t0, k = os.clock(), 0
	table.insert(self._conns, RunService.Heartbeat:Connect(function(dt)
		if self._menuOpen == false then return end
		if self.Animated == false and self.GlowOn == false then
			if not self._fxCleared then
				for _, f in ipairs(self._winGlow) do f.BackgroundTransparency = 1 end
				for _, e in ipairs(self._logoGlows) do
					for _, f in ipairs(e.f) do f.BackgroundTransparency = 1 end
					e.s.Scale = 1
				end
				for _, g in ipairs(self._lines) do g.Offset = Vector2.new(0, 0) end
				self._fxCleared = true
			end
			return
		end
		self._fxCleared = false
		self._fxAccum = (self._fxAccum or 0) + dt
		if self._fxAccum < 1 / 30 then return end
		dt, self._fxAccum = self._fxAccum, 0
		local t = os.clock() - t0
		local anim, glowOn = self.Animated ~= false, self.GlowOn ~= false
		local str = self.GlowStrength or 1
		local pulse = anim and (0.78 + 0.22 * math.sin(t * 2.2)) or 1
		k = k + (((glowOn and self._menuOpen ~= false) and 1 or 0) - k) * math.min(1, dt * 10)
		local tr = math.clamp(1 - 0.075 * k * pulse * str, 0, 1)
		for _, f in ipairs(self._winGlow) do f.BackgroundTransparency = tr end
		local off = anim and math.sin(t * 1.2) * 0.3 or 0
		for i = #self._lines, 1, -1 do
			local g = self._lines[i]
			if g:IsDescendantOf(game) then g.Offset = Vector2.new(off, 0) else table.remove(self._lines, i) end
		end
		local ltr = glowOn and math.clamp(1 - 0.1 * pulse * str, 0, 1) or 1
		local sc = anim and 1 + 0.035 * math.sin(t * 2.2) or 1
		for i = #self._logoGlows, 1, -1 do
			local e = self._logoGlows[i]
			if e.o:IsDescendantOf(game) then
				for _, f in ipairs(e.f) do f.BackgroundTransparency = ltr end
				e.s.Scale = sc
			else table.remove(self._logoGlows, i) end
		end
	end))
end

---------------------------------------------------------------- popups, tooltips, notifications
function Lib:_popup(anchor, size, build, onClose)
	local catch = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 50, Parent = self.Overlay})
	local x, y = anchor.AbsolutePosition.X, anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y + 2
	local camera = workspace.CurrentCamera
	if camera then
		local view = camera.ViewportSize
		x = math.clamp(x, 0, math.max(0, view.X - size.X.Offset))
		if y + size.Y.Offset > view.Y then y = math.max(0, anchor.AbsolutePosition.Y - size.Y.Offset - 2) end
	end
	local p = new("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(size.X.Offset, 0), ClipsDescendants = true, BorderSizePixel = 0, ZIndex = 51, Parent = self.Overlay})
	skin(p, "inset") stroke(p, "Accent2") corner(p)
	tw(p, 0.18, {Size = size})
	local closed = false
	local function close()
		if closed then return end
		closed = true
		if onClose then pcall(onClose) end
		tw(p, 0.12, {Size = UDim2.fromOffset(size.X.Offset, 0)})
		task.delay((self.Animated == false and 0 or 0.12 * (self.TweenScale or 1)) + 0.01, function() catch:Destroy() p:Destroy() end)
	end
	catch.MouseButton1Click:Connect(close)
	build(p, close)
end

function Lib:Notify(title, text, dur, kind)
	if self.Muted then return end
	self:Sound("notify")
	dur = dur or 3.5
	local box = new("Frame", {Size = UDim2.fromOffset(240, 54), BackgroundTransparency = 1, Parent = self.Notes})
	local n = new("Frame", {Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(260, 0), BorderSizePixel = 0, Parent = box})
	skin(n, "win") stroke(n, "Line2") corner(n)
	local bar = new("Frame", {Size = UDim2.fromOffset(3, 54), BorderSizePixel = 0, Parent = n})
	bind(function() bar.BackgroundColor3 = kind == "ok" and C(61, 220, 132) or kind == "err" and C(255, 77, 94) or T().Accent end)
	Lib.Logo(n, 28, UDim2.fromOffset(6, 13))
	label({Text = title, Font = Enum.Font.GothamBold, Position = UDim2.fromOffset(40, 6), Size = UDim2.new(1, -44, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = n}, "Text")
	label({Text = text or "", Position = UDim2.fromOffset(40, 24), Size = UDim2.new(1, -44, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = n}, "Dim")
	local prog = new("Frame", {Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0, Parent = n})
	bind(function() prog.BackgroundColor3 = T().Accent3 end)
	tw(n, 0.3, {Position = UDim2.fromOffset(0, 0)})
	tw(prog, dur, {Size = UDim2.new(0, 0, 0, 2)})
	task.delay(dur, function()
		tw(n, 0.25, {Position = UDim2.fromOffset(260, 0)})
		task.delay(0.3, function() box:Destroy() end)
	end)
end

local function tip(gui, text)
	if not text then return end
	local tg = Lib.Tip
	gui.MouseEnter:Connect(function() tg.Text = " " .. text .. " " tg.Visible = true end)
	gui.MouseLeave:Connect(function() tg.Visible = false end)
end

---------------------------------------------------------------- configs
-- Storage adapter. Default: files via writefile/readfile when the environment provides them,
-- otherwise in-memory. Replace Lib.Storage with your own table (list/read/write/delete/getAuto/setAuto)
-- to use DataStores, a remote, etc.
Lib.Folder = "OverTonight/configs"
local function defaultStorage()
	local hasFS = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
		and type(listfiles) == "function" and type(makefolder) == "function" and type(isfolder) == "function"
	local S = {Kind = hasFS and "files" or "memory"}
	if hasFS then
		pcall(function()
			if not isfolder("OverTonight") then makefolder("OverTonight") end
			if not isfolder(Lib.Folder) then makefolder(Lib.Folder) end
		end)
		local function path(n) return Lib.Folder .. "/" .. n .. ".json" end
		function S.list()
			local out = {}
			for _, f in ipairs(listfiles(Lib.Folder)) do
				local n = tostring(f):match("([^/\\]+)%.json$")
				if n then table.insert(out, n) end
			end
			return out
		end
		function S.read(n) if isfile(path(n)) then return readfile(path(n)) end end
		function S.write(n, j) writefile(path(n), j) end
		function S.delete(n) if type(delfile) == "function" and isfile(path(n)) then delfile(path(n)) end end
		function S.getAuto() local p = "OverTonight/autoload.txt" if isfile(p) then return readfile(p) end return "" end
		function S.setAuto(n) writefile("OverTonight/autoload.txt", n) end
	else
		local mem, auto = {}, ""
		function S.list() local o = {} for k in pairs(mem) do table.insert(o, k) end return o end
		function S.read(n) return mem[n] end
		function S.write(n, j) mem[n] = j end
		function S.delete(n) mem[n] = nil end
		function S.getAuto() return auto end
		function S.setAuto(n) auto = n end
	end
	return S
end
Lib.Storage = defaultStorage()

local function safe(f, ...) local ok, r = pcall(f, ...) if ok then return r end end
local function clean(n)
	n = n:gsub("[^%w _%-]", "")
	n = n:gsub("^%s+", ""):gsub("%s+$", "")
	return n
end
local function enc(v) return HttpService:JSONEncode({v}):sub(2, -2) end

-- deterministic JSON (sorted keys) so "unsaved changes" detection is reliable
function Lib:SaveConfig()
	local keys, parts = {}, {}
	for k in pairs(self.Flags) do table.insert(keys, k) end
	table.sort(keys)
	for _, k in ipairs(keys) do table.insert(parts, enc(k) .. ":" .. enc(self.Flags[k])) end
	return "{" .. table.concat(parts, ",") .. "}"
end
function Lib:LoadConfig(json, quiet)
	local ok, t = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(t) ~= "table" then self:Notify("Config", "Invalid JSON", nil, "err") return false end
	local keys = {}
	for k in pairs(t) do table.insert(keys, k) end
	table.sort(keys, function(a, b) -- theme preset first so accent/radius/font overrides win
		if a == "theme.preset" then return true end
		if b == "theme.preset" then return false end
		return a < b
	end)
	for _, k in ipairs(keys) do if self._set[k] then pcall(self._set[k], t[k]) end end
	if not quiet then self:Notify("Config", "Config loaded") end
	return true
end
function Lib:ListConfigs() local l = safe(self.Storage.list) or {} table.sort(l) return l end
function Lib:GetAutoload() return safe(self.Storage.getAuto) or "" end
function Lib:SetAutoload(n)
	safe(self.Storage.setAuto, n or "")
	self:Notify("Autoload", (n and n ~= "") and ("Set to " .. n) or "Cleared")
end
function Lib:SaveConfigAs(name, quiet)
	name = clean(name or "")
	if name == "" then self:Notify("Config", "Enter a config name", nil, "err") return false end
	if not pcall(self.Storage.write, name, self:SaveConfig()) then self:Notify("Config", "Could not save", nil, "err") return false end
	self.Current, self._lastJson = name, self:SaveConfig()
	if not quiet then self:Notify("Config", "Saved " .. name, nil, "ok") end
	return true
end
function Lib:LoadConfigNamed(name, quiet)
	local j = safe(self.Storage.read, name)
	if not j or not self:LoadConfig(j, true) then return false end
	self.Current, self._lastJson = name, self:SaveConfig()
	if not quiet then self:Notify("Config", "Loaded " .. name) end
	return true
end
function Lib:DeleteConfig(name)
	safe(self.Storage.delete, name)
	if self.Current == name then self.Current = nil end
	if self:GetAutoload() == name then safe(self.Storage.setAuto, "") end
	self:Notify("Config", "Deleted " .. name)
end
function Lib:IsDirty() return self.Current ~= nil and self:SaveConfig() ~= self._lastJson end
function Lib:CaptureDefaults() self.Defaults = self:SaveConfig() end
function Lib:ResetDefaults() if self.Defaults then self:LoadConfig(self.Defaults, true) self:Notify("Settings", "Reset to defaults") end end
function Lib:AutoLoad()
	local n = self:GetAutoload()
	if n ~= "" and self:LoadConfigNamed(n, true) then self:Notify("Autoload", "Loaded " .. n) end
end
function Lib:SetMenuKey(name)
	local ok, k = pcall(function() return Enum.KeyCode[name] end)
	if ok and k then self.MenuKey = k end
end

---------------------------------------------------------------- keybind + color helpers
Lib.Modes = {"Toggle", "Hold", "Always"}
-- ctx: {name, obj (a Toggle to drive), hidden (not in the list / no key logic), noMode}
-- Left-click = rebind, right-click = cycle mode (Toggle / Hold / Always).
-- Side-button events depend on the client/executor exposing these names.
function Lib.InputName(input)
	local t, key = input.UserInputType, input.KeyCode
	local tn = t and t.Name or ""
	local kn = key and key.Name or ""
	local aliases = {MouseButton1="MB1", MouseButton2="MB2", MouseButton3="MB3", MouseButton4="MB4", MouseButton5="MB5", XButton1="MB4", XButton2="MB5", Button4="MB4", Button5="MB5"}
	if aliases[tn] then return aliases[tn] end
	if aliases[kn] then return aliases[kn] end
	if t == Enum.UserInputType.Keyboard and kn ~= "Unknown" then return kn end
end
function Lib._keybind(parent, default, flag, cb, ctx)
	ctx = ctx or {}
	local cur, mode = default, "Toggle"
	local k = new("TextButton", {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundTransparency = 1, Text = "", TextSize = 12, Parent = parent})
	local function show()
		k.Text = "[" .. ((cur and cur ~= "") and cur or "none") .. (mode ~= "Toggle" and (" | " .. mode:lower()) or "") .. "]"
	end
	style(k, "Dim") show()
	local entry
	if not ctx.hidden then
		entry = {name = ctx.name or flag or "Keybind", obj = ctx.obj, state = false, key = function() return cur end, mode = function() return mode end}
		table.insert(Lib._keys, entry)
	end
	local function setMode(m)
		mode = m show()
		if flag then Lib.Flags[flag .. "_mode"] = m end
		if ctx.onMode then ctx.onMode(m) end
		if entry then
			entry.state = (m == "Always")
			if entry.obj and m == "Always" then entry.obj:Set(true) end
		end
	end
	if flag then
		Lib.Flags[flag] = cur
		Lib._set[flag] = function(v) cur = v show() if cb then cb(v) end end
		if not ctx.hidden and not ctx.noMode then Lib.Flags[flag .. "_mode"] = mode Lib._set[flag .. "_mode"] = setMode end
	end
	k.MouseButton1Click:Connect(function()
		if Lib._capture then Lib._capture.cancel() end
		k.Text = "[...]" k.TextColor3 = T().Accent
		Lib._binding = true
		local c, capture
		capture = {cancel = function()
			if c then c:Disconnect(); c = nil end
			show() k.TextColor3 = T().Dim
			if Lib._capture == capture then Lib._capture = nil; Lib._binding = false end
		end}
		Lib._capture = capture
		c = UIS.InputBegan:Connect(function(i)
			local n = Lib.InputName(i)
			if n == "Escape" then n = "" end
			if ctx.keyboardOnly and n and n:match("^MB[1-5]$") then return end
			if n == nil then return end
			c:Disconnect(); c = nil
			Lib._capture = nil
			cur = n show() k.TextColor3 = T().Dim
			if flag then Lib.Flags[flag] = n end
			if cb then cb(n) end
			task.defer(function() if not Lib._capture then Lib._binding = false end end)
		end)
	end)
	k.MouseButton2Click:Connect(function()
		if ctx.noMode or Lib._binding then return end
		Lib:_popup(k, UDim2.fromOffset(110, 60), function(p, close)
			for index, choice in ipairs({"Always", "Hold", "Toggle"}) do
				local item = new("TextButton", {Text = choice == "Always" and "Always on" or choice, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, (index - 1) * 20), BackgroundTransparency = 1, TextSize = 13, ZIndex = 53, Parent = p})
				style(item, choice == mode and "Accent" or "Text")
				item.MouseButton1Click:Connect(function() setMode(choice); close() end)
			end
		end)
	end)
	tip(k, ctx.noMode and "Click to rebind" or "Click: rebind | Right-click: choose mode")
	return {SetMode = function(_, value) if table.find(Lib.Modes, value) then setMode(value) end end, GetMode = function() return mode end}

end

local function pushRecent(c)
	local hex = c:ToHex()
	for i = #Lib.RecentColors, 1, -1 do if Lib.RecentColors[i] == hex then table.remove(Lib.RecentColors, i) end end
	table.insert(Lib.RecentColors, 1, hex)
	while #Lib.RecentColors > 8 do table.remove(Lib.RecentColors) end
end

-- colour swatch + popup: SV square, hue bar, optional alpha bar, hex input, recent colours
function Lib._color(parent, default, flag, cb, useAlpha)
	default = toColor(default)
	local obj = {Value = default, Alpha = 1}
	local sw = new("TextButton", {Size = UDim2.fromOffset(18, 10), Text = "", AutoButtonColor = false, BackgroundColor3 = default, BorderSizePixel = 0, Parent = parent})
	stroke(sw, "Line2") corner(sw, 3)
	local h, s, v = default:ToHSV()
	local function apply(silent)
		sw.BackgroundColor3 = obj.Value
		sw.BackgroundTransparency = 1 - math.max(obj.Alpha, 0.15)
		if flag then
			Lib.Flags[flag] = obj.Value:ToHex()
			if useAlpha then Lib.Flags[flag .. "_a"] = obj.Alpha end
		end
		if cb and not silent then cb(obj.Value, obj.Alpha) end
	end
	function obj:Set(c, silent, a)
		c = toColor(c) h, s, v = c:ToHSV() obj.Value = c
		if a then obj.Alpha = a end
		apply(silent)
	end
	if flag then
		Lib.Flags[flag] = default:ToHex()
		Lib._set[flag] = function(x) obj:Set(x) end
		if useAlpha then
			Lib.Flags[flag .. "_a"] = 1
			Lib._set[flag .. "_a"] = function(a) obj:Set(obj.Value, false, a) end
		end
	end
	sw.MouseButton1Click:Connect(function()
		local startHex = obj.Value:ToHex()
		Lib:_popup(sw, UDim2.fromOffset(164, useAlpha and 194 or 178), function(p)
			local ui
			local function commit() obj.Value = Color3.fromHSV(h, s, v) apply() ui() end
			local sv = new("Frame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(122, 108), BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, Parent = p})
			local w = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = sv})
			new("UIGradient", {Transparency = NumberSequence.new(0, 1), Parent = w})
			local bk = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0, Parent = sv})
			new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = bk})
			local dot = new("Frame", {Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1, Parent = sv})
			new("UIStroke", {Color = WHITE, Parent = dot}) new("UICorner", {CornerRadius = UDim.new(1, 0), Parent = dot})
			local hue = new("Frame", {Position = UDim2.fromOffset(138, 8), Size = UDim2.fromOffset(16, 108), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = p})
			local kp = {}
			for i = 0, 6 do table.insert(kp, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
			new("UIGradient", {Rotation = 90, Color = ColorSequence.new(kp), Parent = hue})
			local hm = new("Frame", {Size = UDim2.new(1, 4, 0, 2), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = hue})
			local y, afill, am = 124, nil, nil
			if useAlpha then
				local ab = new("Frame", {Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(146, 10), BackgroundColor3 = C(34, 34, 40), BorderSizePixel = 0, Parent = p})
				afill = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = obj.Value, BorderSizePixel = 0, Parent = ab})
				new("UIGradient", {Transparency = NumberSequence.new(1, 0), Parent = afill})
				am = new("Frame", {Size = UDim2.new(0, 2, 1, 4), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = ab})
				drag(ab, function(pos) obj.Alpha = math.clamp((pos.X - ab.AbsolutePosition.X) / ab.AbsoluteSize.X, 0, 1) commit() end)
				y = y + 16
			end
			local hx = new("TextBox", {Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(92, 20), Text = "", PlaceholderText = "#RRGGBB", ClearTextOnFocus = false, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = p})
			new("UIPadding", {PaddingLeft = UDim.new(0, 6), Parent = hx})
			skin(hx, "inset") corner(hx, 2) style(hx, "Text") stroke(hx)
			local pv = new("Frame", {Position = UDim2.fromOffset(104, y), Size = UDim2.fromOffset(50, 20), BackgroundColor3 = obj.Value, BorderSizePixel = 0, Parent = p})
			stroke(pv, "Line2") corner(pv, 2)
			y = y + 26
			for i, hex in ipairs(Lib.RecentColors) do -- recent colours: click to reuse
				local rb = new("TextButton", {Position = UDim2.fromOffset(8 + (i - 1) * 18, y), Size = UDim2.fromOffset(14, 14), Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0, Parent = p})
				stroke(rb, "Line2") corner(rb, 2)
				rb.MouseButton1Click:Connect(function() obj:Set(Color3.fromHex(hex)) ui() end)
			end
			ui = function()
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				dot.Position = UDim2.fromScale(s, 1 - v)
				hm.Position = UDim2.fromScale(.5, h)
				pv.BackgroundColor3 = obj.Value
				pv.BackgroundTransparency = useAlpha and (1 - obj.Alpha) or 0
				if afill then afill.BackgroundColor3 = obj.Value am.Position = UDim2.fromScale(obj.Alpha, .5) end
				if not hx:IsFocused() then
					hx.Text = "#" .. obj.Value:ToHex():upper() .. (useAlpha and string.format("%02X", math.floor(obj.Alpha * 255 + 0.5)) or "")
				end
			end
			hx.FocusLost:Connect(function()
				local t = hx.Text:gsub("#", ""):gsub("%s", "")
				if #t == 3 and t:match("^%x+$") then t = t:gsub(".", "%0%0") end
				if (#t == 6 or #t == 8) and t:match("^%x+$") then
					local c = Color3.fromHex(t:sub(1, 6))
					h, s, v = c:ToHSV()
					if useAlpha and #t == 8 then obj.Alpha = (tonumber(t:sub(7, 8), 16) or 255) / 255 end
					commit()
				else ui() end
			end)
			drag(sv, function(pos)
				s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
				v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
				commit()
			end)
			drag(hue, function(pos)
				h = math.clamp((pos.Y - hue.AbsolutePosition.Y) / hue.AbsoluteSize.Y, 0, 0.999)
				commit()
			end)
			ui()
		end, function() if obj.Value:ToHex() ~= startHex then pushRecent(obj.Value) end end)
	end)
	return obj
end

---------------------------------------------------------------- groups and controls
-- each tab page has two scrolling columns; groups stack inside them and can be collapsed
function Lib._column(page, col)
	local sc = new("ScrollingFrame", {Size = UDim2.new(.5, -5, 1, 0), Position = col == 1 and UDim2.new() or UDim2.new(.5, 5, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = page})
	bind(function() sc.ScrollBarImageColor3 = T().Accent2 end)
	local l = new("UIListLayout", {Padding = UDim.new(0, Lib.Compact and 4 or 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sc})
	table.insert(Lib._lists, {l = l, n = 8, c = 4})
	new("UIPadding", {PaddingRight = UDim.new(0, 5), Parent = sc})
	return sc
end
function Lib:SetCompact(v)
	self.Compact = v
	for i = #self._lists, 1, -1 do
		local e = self._lists[i]
		if e.l.Parent then e.l.Padding = UDim.new(0, v and e.c or e.n) else table.remove(self._lists, i) end
	end
end

function Lib._group(colFrame, title, tabRec, order0)
	local f = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, LayoutOrder = order0 or 0, Parent = colFrame})
	skin(f, "group") stroke(f) corner(f)
	accentLine(f, 2)
	label({Text = title, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -40, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = f}, "Text")
	local mark = label({Text = "-", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(16, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = f}, "Dim")
	local dv = new("Frame", {Position = UDim2.fromOffset(10, 25), Size = UDim2.new(1, -20, 0, 1), BorderSizePixel = 0, BackgroundColor3 = WHITE, Parent = f})
	local dg = new("UIGradient", {Transparency = NumberSequence.new(0, 1), Parent = dv})
	bind(function() dg.Color = ColorSequence.new(T().Line2, T().Line2) end)
	local clip = new("Frame", {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ClipsDescendants = true, Parent = f})
	local sc = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = clip})
	local ll = new("UIListLayout", {Padding = UDim.new(0, Lib.Compact and 1 or 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sc})
	table.insert(Lib._lists, {l = ll, n = 5, c = 1})
	new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8), Parent = sc})

	-- collapse: click the header
	local collapsed = false
	local key = "collapse/" .. (tabRec and tabRec.btn.Text or "") .. "/" .. title
	local function setCollapsed(v, instant)
		if v == collapsed then return end
		collapsed = v
		mark.Text = v and "+" or "-"
		Lib.Flags[key] = v
		local full = sc.AbsoluteSize.Y / ((Lib._uiScale and Lib._uiScale.Scale) or 1)
		clip.AutomaticSize = Enum.AutomaticSize.None
		if instant then
			clip.Size = UDim2.new(1, 0, 0, v and 0 or 0)
			if not v then clip.AutomaticSize = Enum.AutomaticSize.Y end
		elseif v then
			clip.Size = UDim2.new(1, 0, 0, full)
			tw(clip, 0.18, {Size = UDim2.new(1, 0, 0, 0)})
		else
			clip.Size = UDim2.new(1, 0, 0, 0)
			tw(clip, 0.18, {Size = UDim2.new(1, 0, 0, full)})
			task.delay(0.2, function()
				if not collapsed then clip.AutomaticSize = Enum.AutomaticSize.Y clip.Size = UDim2.new(1, 0, 0, 0) end
			end)
		end
	end
	Lib.Flags[key] = false
	Lib._set[key] = function(v) setCollapsed(v and true or false, true) end
	local hb = new("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = f})
	hb.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)
	hb.MouseEnter:Connect(function() tw(mark, 0.12, {TextColor3 = T().Accent3}) end)
	hb.MouseLeave:Connect(function() tw(mark, 0.12, {TextColor3 = T().Dim}) end)

	local G, order = {Collapse = function(_, v) setCollapsed(v and true or false) end}, 0
	local function reg(r, text) table.insert(Lib._search, {r = r, own = tostring(text or ""):lower(), tab = tabRec}) end
	local function af(text, o) -- every control gets a flag automatically so configs save everything
		if not o.Flag and not o.NoFlag then
			local f, n = title .. "/" .. text, 2
			while Lib.Flags[f] ~= nil do f = title .. "/" .. text .. n n = n + 1 end
			o.Flag = f
		end
	end
	local function row(h)
		order = order + 1
		return new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = order, Parent = sc})
	end

	function G:Toggle(text, o)
		o = o or {}
		af(text, o)
		local r = row(18)
		reg(r, text)
		local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = r})
		local x = o.Sub and 16 or 0
		local box = new("Frame", {Size = UDim2.fromOffset(11, 11), Position = UDim2.new(0, x, .5, -5), BorderSizePixel = 0, ClipsDescendants = true, Parent = r})
		skin(box, "inset") corner(box, 3)
		local fill = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(0, 0), BackgroundTransparency = 1, BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = box})
		local fg = new("UIGradient", {Rotation = 45, Parent = fill})
		local bs = new("UIStroke", {Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box})
		local lbl = label({Text = text, Position = UDim2.fromOffset(x + 17, 0), Size = UDim2.new(1, -x - 17 - ((o.Key ~= nil or o.Color) and 70 or 0), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Text")
		local ext = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = r})
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), Parent = ext})
		local obj = {Value = o.Value or false, _deps = {}}
		bind(function()
			fg.Color = ColorSequence.new(T().Accent3, T().Accent2)
			bs.Color = obj.Value and T().Accent2 or T().Line2
		end)
		local function enabled() return not o.Parent or o.Parent.Value end
		function obj:Set(v, silent)
			obj.Value = v
			local targetSize, transparency = v and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 0), v and 0 or 1
			if silent then fill.Size, fill.BackgroundTransparency = targetSize, transparency
			else tw(fill, 0.15, {Size = targetSize, BackgroundTransparency = transparency}) end
			bs.Color = v and T().Accent2 or T().Line2
			if o.Flag then Lib.Flags[o.Flag] = v end
			if o.Callback and not silent then o.Callback(v) end
			for _, d in ipairs(obj._deps) do d() end
		end
		if o.Parent then
			table.insert(o.Parent._deps, function() tw(lbl, 0.15, {TextTransparency = enabled() and 0 or 0.6}) end)
			lbl.TextTransparency = enabled() and 0 or 0.6
		end
		btn.MouseButton1Click:Connect(function() if enabled() then Lib:Sound("toggle") obj:Set(not obj.Value) end end)
		btn.MouseEnter:Connect(function() if enabled() then tw(lbl, 0.12, {TextColor3 = T().Accent3}) end end)
		btn.MouseLeave:Connect(function() tw(lbl, 0.12, {TextColor3 = T().Text}) end)
		local extTracked = false
		function obj:AddKeybind(default, options)
			options = options or {}
			if not extTracked then
				extTracked = true
				local function updateWidth()
					local reserved = math.max(0, ext.AbsoluteSize.X) + 6
					lbl.Size = UDim2.new(1, -x - 17 - reserved, 1, 0)
					btn.Size = UDim2.new(1, -reserved, 1, 0)
				end
				ext:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateWidth)
				updateWidth()
			end
			return Lib._keybind(ext, default, options.Flag, options.Callback, {name = text, hidden = options.Hidden, noMode = options.NoMode, keyboardOnly = options.KeyboardOnly, onMode = options.OnMode})
		end
		if o.Key ~= nil then Lib._keybind(ext, o.Key, o.Flag and (o.Flag .. "_key"), o.OnKey, {name = text, obj = obj}) end
		if o.Color then obj.ColorPicker = Lib._color(ext, o.Color, o.Flag and (o.Flag .. "_color"), o.OnColor, o.ColorAlpha) end
		if o.Flag then Lib._set[o.Flag] = function(v) obj:Set(v) end end
		tip(btn, o.Tip)
		obj:Set(obj.Value, true)
		return obj
	end

	function G:Slider(text, o)
		o = o or {}
		af(text, o)
		local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
		local r = row(32)
		reg(r, text)
		label({Text = text, Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Dim")
		local val = new("TextBox", {BackgroundTransparency = 1, Size = UDim2.fromOffset(64, 14), Position = UDim2.new(1, -64, 0, 0), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, ClearTextOnFocus = false, Text = "", Parent = r})
		style(val, "Dim")
		local track = new("Frame", {Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 10), BorderSizePixel = 0, ClipsDescendants = true, Parent = r})
		skin(track, "inset") stroke(track) corner(track, 2)
		local fillf = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = track})
		local fg = new("UIGradient", {Parent = fillf})
		bind(function() fg.Color = ColorSequence.new(T().Accent2, T().Accent3) end)
		new("Frame", {Size = UDim2.fromScale(1, .5), BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = fillf})
		local obj = {Value = o.Value or min}
		function obj:Set(v, silent)
			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
			obj.Value = v
			local targetSize = UDim2.fromScale((v - min) / (max - min), 1)
			if silent then fillf.Size = targetSize else tw(fillf, 0.08, {Size = targetSize}) end
			val.Text = tostring(v) .. (o.Suffix or "")
			if o.Flag then Lib.Flags[o.Flag] = v end
			if o.Callback and not silent then o.Callback(v) end
		end
		drag(track, function(pos) obj:Set(min + math.clamp((pos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * (max - min)) end)
		val.Focused:Connect(function() val.Text = tostring(obj.Value) val.TextColor3 = T().Accent end)
		val.FocusLost:Connect(function()
			local n = tonumber(val.Text:match("%-?%d+%.?%d*"))
			val.TextColor3 = T().Dim
			obj:Set(n or obj.Value)
		end)
		tip(val, "Click the value to type it")
		if o.Flag then Lib._set[o.Flag] = function(v) obj:Set(v) end end
		tip(r, o.Tip)
		obj:Set(obj.Value, true)
		return obj
	end

	function G:Dropdown(text, items, o)
		o = o or {}
		af(text, o)
		local multi = o.Multi
		local r = row((text ~= "" and 38 or 22))
		reg(r, text)
		if text ~= "" then label({Text = text, Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Dim") end
		local btn = new("TextButton", {Position = UDim2.fromOffset(0, text ~= "" and 16 or 0), Size = UDim2.new(1, 0, 0, 20), Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = r})
		skin(btn, "inset") corner(btn, 2)
		local bs = stroke(btn)
		local tx = label({Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -24, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn}, "Text")
		for n = 0, 2 do new("Frame", {Size = UDim2.fromOffset(9, 1), Position = UDim2.new(1, -15, .5, -3 + n * 3), BackgroundColor3 = C(170, 170, 170), BorderSizePixel = 0, Parent = btn}) end
		btn.MouseEnter:Connect(function() tw(bs, 0.12, {Color = T().Accent2}) end)
		btn.MouseLeave:Connect(function() tw(bs, 0.12, {Color = T().Line}) end)
		local obj = {Value = o.Value or (multi and {} or items[1])}
		local function show() tx.Text = multi and (#obj.Value > 0 and table.concat(obj.Value, ", ") or "None") or obj.Value end
		function obj:Set(v, silent)
			obj.Value = v show()
			if o.Flag then Lib.Flags[o.Flag] = v end
			if o.Callback and not silent then o.Callback(v) end
		end
		btn.MouseButton1Click:Connect(function()
			Lib:_popup(btn, UDim2.fromOffset(btn.AbsoluteSize.X, math.min(math.max(#items * 20, 20), 200)), function(p, close)
				local scroll = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.fromOffset(0, #items * 20), ScrollBarThickness = 3, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 52, Parent = p})
				for i, it in ipairs(items) do
					local b = new("TextButton", {Text = "  " .. it, Size = UDim2.new(1, -3, 0, 20), Position = UDim2.fromOffset(0, (i - 1) * 20), BackgroundTransparency = 1,
						TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53, Parent = scroll})
					local function paint()
						local on = multi and table.find(obj.Value, it) or obj.Value == it
						b.Font = Enum.Font[T().Font]
						b.TextColor3 = on and T().Accent or T().Text
					end
					paint()
					b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.9 b.BackgroundColor3 = WHITE end)
					b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
					b.MouseButton1Click:Connect(function()
						if multi then
							local nv = table.clone(obj.Value)
							local idx = table.find(nv, it)
							if idx then table.remove(nv, idx) else table.insert(nv, it) end
							obj:Set(nv) paint()
						else
							obj:Set(it) close()
						end
					end)
				end
			end)
		end)
		if o.Flag then Lib._set[o.Flag] = function(v) obj:Set(v) end end
		tip(r, o.Tip)
		obj:Set(obj.Value, true)
		return obj
	end

	function G:Button(text, cb, o)
		local r = row(22)
		reg(r, text)
		local b = new("TextButton", {Size = UDim2.fromScale(1, 1), Text = text, TextSize = 13, AutoButtonColor = false, BorderSizePixel = 0, Parent = r})
		skin(b, "btn") stroke(b, "Line2") corner(b, 2) style(b, "Text")
		b.MouseEnter:Connect(function() b.TextColor3 = T().Accent3 tw(b, 0.12, {BackgroundColor3 = shade(flat("btn"), 10)}) end)
		b.MouseLeave:Connect(function() b.TextColor3 = T().Text tw(b, 0.12, {BackgroundColor3 = flat("btn")}) end)
		b.MouseButton1Click:Connect(function()
			Lib:Sound("click")
			b.BackgroundColor3 = T().Accent2
			tw(b, 0.25, {BackgroundColor3 = flat("btn")})
			if cb then cb() end
		end)
		tip(b, o and o.Tip)
	end

	function G:Textbox(text, o)
		o = o or {}
		af(text, o)
		local r = row(text ~= "" and 38 or 22)
		reg(r, text)
		if text ~= "" then label({Text = text, Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Dim") end
		local tb = new("TextBox", {Position = UDim2.fromOffset(0, text ~= "" and 16 or 0), Size = UDim2.new(1, 0, 0, 20), Text = o.Value or "", PlaceholderText = o.Placeholder or "",
			ClearTextOnFocus = false, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = r})
		new("UIPadding", {PaddingLeft = UDim.new(0, 6), Parent = tb})
		skin(tb, "inset") corner(tb, 2) style(tb, "Text")
		local bs = stroke(tb)
		bind(function() tb.PlaceholderColor3 = T().Dim end)
		tb.Focused:Connect(function() bs.Color = T().Accent end)
		local obj = {Value = tb.Text}
		if o.Flag then Lib.Flags[o.Flag] = obj.Value end
		function obj:Set(v) tb.Text = v obj.Value = v if o.Flag then Lib.Flags[o.Flag] = v end end
		tb.FocusLost:Connect(function() bs.Color = T().Line obj:Set(tb.Text) if o.Callback then o.Callback(tb.Text) end end)
		if o.Flag then Lib._set[o.Flag] = function(v) obj:Set(v) end end
		return obj
	end

	function G:ColorPicker(text, default, o)
		o = o or {}
		af(text, o)
		local r = row(18)
		reg(r, text)
		label({Text = text, Size = UDim2.new(1, -24, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Text")
		local holder = new("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.fromScale(1, .5), Size = UDim2.fromOffset(18, 10), BackgroundTransparency = 1, Parent = r})
		return Lib._color(holder, default, o.Flag, o.Callback, o.Alpha)
	end

	function G:Keybind(text, default, o)
		o = o or {}
		af(text, o)
		local r = row(18)
		reg(r, text)
		label({Text = text, Size = UDim2.new(1, -60, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = r}, "Dim")
		local holder = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = r})
		return Lib._keybind(holder, default, o.Flag, o.Callback, {name = text, hidden = o.Hidden, noMode = o.NoMode, keyboardOnly = o.KeyboardOnly, onMode = o.OnMode})
	end

	function G:Label(text)
		local r = row(16)
		reg(r, "")
		return label({Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = r}, "Dim")
	end

	function G:Separator()
		local r = row(7)
		reg(r, "")
		local l = new("Frame", {Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = WHITE, Parent = r})
		local g = new("UIGradient", {Transparency = NumberSequence.new(0, 1), Parent = l})
		bind(function() g.Color = ColorSequence.new(T().Line2, T().Line2) end)
	end

	return G
end

---------------------------------------------------------------- window
function Lib:Window(o)
	o = o or {}
	local gui = new("ScreenGui", {Name = "OverTonightUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
	local parent = type(gethui) == "function" and gethui() or Players.LocalPlayer:WaitForChild("PlayerGui")
	gui.Parent = parent
	self.Gui = gui
	self.Overlay = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50, Parent = gui})
	self.Notes = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(240, 400), BackgroundTransparency = 1, Parent = gui})
	new("UIListLayout", {Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder, Parent = self.Notes})
	self.Tip = new("TextLabel", {AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 18), TextSize = 12, ZIndex = 100, Visible = false, BorderSizePixel = 0, Parent = gui})
	skin(self.Tip, "inset") stroke(self.Tip, "Accent2") style(self.Tip, "Text")
	table.insert(Lib._conns, UIS.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement then self.Tip.Position = UDim2.fromOffset(i.Position.X + 14, i.Position.Y + 14) end
	end))

	-- shell holds the glow layers (a CanvasGroup would clip them) and is what gets dragged/scaled
	local shell = new("Frame", {Size = UDim2.fromOffset(530, 430), Position = UDim2.fromOffset(60, 60), BackgroundTransparency = 1, Parent = gui})
	local scale = new("UIScale", {Parent = shell})
	Lib._uiScale = scale
	for i = 1, 8 do
		local g = new("Frame", {Position = UDim2.fromOffset(-i * 4, -i * 4), Size = UDim2.new(1, i * 8, 1, i * 8), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = shell})
		local c = new("UICorner", {Parent = g})
		bind(function() g.BackgroundColor3 = T().Accent c.CornerRadius = UDim.new(0, T().Radius + i * 4) end)
		table.insert(self._winGlow, g)
	end
	local root = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = shell})
	self:_fx()
	self:_startKeys()
	-- FIX: no UIGradient on the CanvasGroup (it multiplied every child's colour = whole menu looked dim).
	-- The 1px border is just the root's flat colour showing around the inset content.
	bind(function() root.BackgroundColor3 = T().Accent2 end)
	corner(root)
	local inner = new("Frame", {Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BorderSizePixel = 0, Parent = root})
	skin(inner, "win") corner(inner)
	accentLine(inner, 2)
	Lib.Logo(inner, 34, UDim2.fromOffset(8, -1))
	label({Text = o.Title or "OverTonight", Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -58, 0, 32), TextXAlignment = Enum.TextXAlignment.Left, Parent = inner}, "Text")

	-- dragging
	local handle = new("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "", Parent = inner})
	handle.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and not Lib.LockPos then
			local start, sp = i.Position, shell.Position
			local mv, en
			mv = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					local d = m.Position - start
					shell.Position = UDim2.fromOffset(sp.X.Offset + d.X, sp.Y.Offset + d.Y)
				end
			end)
			en = UIS.InputEnded:Connect(function(e)
				if e.UserInputType == i.UserInputType then mv:Disconnect() en:Disconnect() end
			end)
		end
	end)

	local body = new("Frame", {Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 1, -78), BorderSizePixel = 0, ClipsDescendants = true, Parent = inner})
	skin(body, "panel") stroke(body) corner(body)
	local tabbar = new("Frame", {Position = UDim2.new(0, 10, 1, -36), Size = UDim2.new(1, -20, 0, 30), BackgroundTransparency = 1, Parent = inner})
	local ind = new("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(0, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3, Parent = tabbar})
	local ig = new("UIGradient", {Parent = ind})
	bind(function() ig.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T().Accent2), ColorSequenceKeypoint.new(.5, T().Accent), ColorSequenceKeypoint.new(1, T().Accent3)}) end)

	local win, tabs, active = {Root = shell}, {}, nil
	local function layout()
		local n = #tabs
		for i, t in ipairs(tabs) do t.btn.Position = UDim2.fromScale((i - 1) / n, 0) t.btn.Size = UDim2.fromScale(1 / n, 1) end
		if active then
			local i = table.find(tabs, active) - 1
			ind.Position = UDim2.new(i / n, 0, 1, 0)
			ind.Size = UDim2.new(1 / n, 0, 0, 2)
		end
	end
	local function show(t)
		active = t
		for _, x in ipairs(tabs) do x.page.Visible = (x == t) end
		t.page.Position = UDim2.fromOffset(8, 18)
		t.page.GroupTransparency = 1
		tw(t.page, 0.22, {Position = UDim2.fromOffset(8, 8), GroupTransparency = 0})
		local n, i = #tabs, table.find(tabs, t) - 1
		tw(ind, 0.25, {Position = UDim2.new(i / n, 0, 1, 0), Size = UDim2.new(1 / n, 0, 0, 2)})
		for _, x in ipairs(tabs) do x.btn.TextColor3 = (x == t) and T().Text or (x.hit and T().Accent3 or T().Dim) end
	end
	-- resizing: drag the bottom-right corner; size is saved in configs
	local function setSize(w, h)
		w, h = math.clamp(w, 440, 1000), math.clamp(h, 330, 760)
		shell.Size = UDim2.fromOffset(w, h)
		Lib.Flags["window.w"], Lib.Flags["window.h"] = w, h
	end
	win.SetSize = setSize
	Lib.Flags["window.w"], Lib.Flags["window.h"] = 530, 430
	Lib._set["window.w"] = function(v) setSize(v, shell.Size.Y.Offset) end
	Lib._set["window.h"] = function(v) setSize(shell.Size.X.Offset, v) end
	local grip = new("TextButton", {Text = "", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -1, 1, -1), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, AutoButtonColor = false, ZIndex = 6, Parent = inner})
	for _, d in ipairs({{8, 8}, {4, 8}, {8, 4}}) do
		local dt = new("Frame", {Position = UDim2.fromOffset(d[1], d[2]), Size = UDim2.fromOffset(2, 2), BorderSizePixel = 0, Parent = grip})
		bind(function() dt.BackgroundColor3 = T().Dim end)
	end
	grip.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and not Lib.LockPos then
			local start, sw, sh = i.Position, shell.Size.X.Offset, shell.Size.Y.Offset
			local mv, en
			mv = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					local d = (m.Position - start) / scale.Scale
					setSize(sw + d.X, sh + d.Y)
				end
			end)
			en = UIS.InputEnded:Connect(function(e)
				if e.UserInputType == i.UserInputType then mv:Disconnect() en:Disconnect() end
			end)
		end
	end)

	-- navigation history (browser style): current -> previous -> current
	local hist, hi = {}, 0
	local navBack, navFwd
	local function navUpdate()
		if navBack then navBack.TextTransparency = hi > 1 and 0 or 0.65 end
		if navFwd then navFwd.TextTransparency = hi < #hist and 0 or 0.65 end
	end
	local function select(t)
		if t == active then return end
		for i = #hist, hi + 1, -1 do hist[i] = nil end
		table.insert(hist, t) hi = #hist
		Lib:Sound("click")
		show(t) navUpdate()
	end
	function win:Back() if hi > 1 then hi = hi - 1 show(hist[hi]) navUpdate() end end
	function win:Forward() if hi < #hist then hi = hi + 1 show(hist[hi]) navUpdate() end end
	local function navBtn(txt, x, fn)
		local b = new("TextButton", {Text = txt, TextSize = 16, Position = UDim2.new(1, x, 0, 7), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, AutoButtonColor = false, ZIndex = 5, Parent = inner})
		style(b, "Dim")
		b.MouseEnter:Connect(function() tw(b, 0.12, {TextColor3 = T().Accent3}) end)
		b.MouseLeave:Connect(function() tw(b, 0.12, {TextColor3 = T().Dim}) end)
		b.MouseButton1Click:Connect(fn)
		return b
	end
	navBack = navBtn("<", -46, function() win:Back() end)
	navFwd = navBtn(">", -24, function() win:Forward() end)
	-- search: hides non-matching controls on every tab, highlights tabs that have matches, jumps to the first match
	local function applySearch(q)
		q = q:lower():gsub("^%s+", ""):gsub("%s+$", "")
		local counts = {}
		for _, e in ipairs(Lib._search) do
			local m = q == "" or (e.own ~= "" and e.own:find(q, 1, true) ~= nil)
			e.r.Visible = m
			if m and q ~= "" and e.tab then counts[e.tab] = true end
		end
		for _, t in ipairs(tabs) do
			t.hit = counts[t]
			tw(t.btn, 0.12, {TextColor3 = (t == active) and T().Text or (t.hit and T().Accent3 or T().Dim)})
		end
		if q ~= "" and active and not counts[active] then
			for _, t in ipairs(tabs) do if counts[t] then select(t) break end end
		end
	end
	local sb = new("TextBox", {Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(1, -190, 0, 6), Size = UDim2.fromOffset(136, 20), BorderSizePixel = 0, ZIndex = 5, Parent = inner})
	new("UIPadding", {PaddingLeft = UDim.new(0, 6), Parent = sb})
	skin(sb, "inset") corner(sb, 2) style(sb, "Text")
	local sbs = stroke(sb)
	bind(function() sb.PlaceholderColor3 = T().Dim end)
	sb.Focused:Connect(function() sbs.Color = T().Accent end)
	sb.FocusLost:Connect(function() sbs.Color = T().Line end)
	local searchGeneration = 0
	sb:GetPropertyChangedSignal("Text"):Connect(function()
		searchGeneration += 1
		local generation, query = searchGeneration, sb.Text
		task.delay(0.15, function()
			if not Lib.Unloaded and generation == searchGeneration then applySearch(query) end
		end)
	end)
	bind(function() for _, x in ipairs(tabs) do x.btn.TextColor3 = (x == active) and T().Text or (x.hit and T().Accent3 or T().Dim) end end)

	function win:Tab(name)
		local page = new("CanvasGroup", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, Parent = body})
		local btn = new("TextButton", {Text = name, TextSize = 13, AutoButtonColor = false, BorderSizePixel = 0, Parent = tabbar})
		skin(btn, "inset") stroke(btn) style(btn, "Dim")
		local t = {page = page, btn = btn}
		table.insert(tabs, t)
		layout()
		btn.MouseEnter:Connect(function() if active ~= t then tw(btn, 0.12, {TextColor3 = T().Text}) end end)
		btn.MouseLeave:Connect(function() if active ~= t then tw(btn, 0.12, {TextColor3 = T().Dim}) end end)
		btn.MouseButton1Click:Connect(function() select(t) end)
		if #tabs == 1 then select(t) end
		local tab, n, colf = {}, 0, {}
		function tab:Group(title, col)
			n = n + 1
			col = col or ((n - 1) % 2 + 1)
			colf[col] = colf[col] or Lib._column(page, col)
			return Lib._group(colf[col], title, t, n)
		end
		return tab
	end

	local modal = new("TextButton", {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Text = "", Modal = true, Parent = gui})
	Lib._menuOpen = true
	local open, base, alpha = true, 1, 0
	function win:Toggle()
		open = not open
		Lib._menuOpen = open
		modal.Modal = open
		if Lib._syncCursor then Lib:_syncCursor() end
		Lib:_syncBlur()
		if open then
			shell.Visible = true
			tw(root, 0.18, {GroupTransparency = alpha}) tw(scale, 0.18, {Scale = base})
		else
			tw(root, 0.18, {GroupTransparency = 1}) tw(scale, 0.18, {Scale = base * 0.97})
			task.delay((Lib.Animated == false and 0 or 0.18 * (Lib.TweenScale or 1)) + 0.01, function() if not open then shell.Visible = false end end)
		end
	end
	function win:SetOpacity(v) alpha = 1 - v if open then root.GroupTransparency = alpha end end
	function win:SetScale(v) base = v if open then scale.Scale = v end end
	function win:ResetPosition() shell.Position = UDim2.fromOffset(60, 60) setSize(530, 430) end
	-- mouse side buttons: 4 = back, 5 = forward (Alt+Left / Alt+Right as keyboard fallback).
	-- Matched by name because Roblox itself does not list MouseButton4/5; this works wherever the client reports them.
	table.insert(Lib._conns, UIS.InputBegan:Connect(function(i)
		if not open or Lib._binding or UIS:GetFocusedTextBox() then return end
		if Lib.EscClose and i.KeyCode == Enum.KeyCode.Escape then win:Toggle() return end
		local n = Lib.InputName(i)
		if n == "MB4" then win:Back() elseif n == "MB5" then win:Forward()
		elseif i.UserInputType == Enum.UserInputType.Keyboard and (UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)) then
			if i.KeyCode == Enum.KeyCode.Left then win:Back() elseif i.KeyCode == Enum.KeyCode.Right then win:Forward() end
		end
	end))
	table.insert(Lib._conns, UIS.InputBegan:Connect(function(i) -- panic key works even with the menu closed
		if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode.Name == Lib.PanicKey and not Lib._binding and not UIS:GetFocusedTextBox() then Lib:Panic() end
	end))
	Lib.MenuKey = Lib.MenuKey or o.Key or Enum.KeyCode.Insert
	table.insert(Lib._conns, UIS.InputBegan:Connect(function(i)
		if i.KeyCode == Lib.MenuKey and not Lib._binding and not UIS:GetFocusedTextBox() then win:Toggle() end
	end))
	return win
end

---------------------------------------------------------------- sounds, blur, panic
function Lib:Sound(kind)
	if not self.Sounds then return end
	local id = self.SoundIds[kind]
	if not id then return end
	pcall(function()
		local snd = Instance.new("Sound")
		snd.SoundId, snd.Volume, snd.Parent = id, self.SoundVolume, game:GetService("SoundService")
		snd:Play()
		game:GetService("Debris"):AddItem(snd, 3)
	end)
end

function Lib:_syncBlur()
	if not self._blurFx then
		if not self.BlurOn then return end
		self._blurFx = new("BlurEffect", {Name = "OverTonightBlur", Size = 0, Parent = game:GetService("Lighting")})
	end
	local want = (self.BlurOn and self._menuOpen ~= false and not self._panic) and 16 or 0
	TweenService:Create(self._blurFx, TweenInfo.new(0.25), {Size = want}):Play()
end

function Lib:Panic() -- hides everything instantly; press again to restore (or unloads if "Panic unloads" is on)
	if self.PanicUnload then self:Destroy() return end
	self._panic = not self._panic
	if self.Gui then self.Gui.Enabled = not self._panic end
	if self.CursorGui then self.CursorGui.Enabled = not self._panic end
	if self._panic then UIS.MouseIconEnabled = true elseif self._syncCursor then self:_syncCursor() end
	self:_syncBlur()
end

---------------------------------------------------------------- keybind engine (toggle / hold / always)
function Lib._active(e)
	if e.mode() == "Always" then return true end
	if e.obj then return e.obj.Value end
	return e.state
end
function Lib:_startKeys()
	if self._keysOn then return end
	self._keysOn = true
	local function matches(i, key)
		if not key or key == "" then return false end
		local t = i.UserInputType
		if t == Enum.UserInputType.Keyboard then return i.KeyCode.Name == key end
		if t == Enum.UserInputType.MouseButton1 then return key == "MB1" end
		if t == Enum.UserInputType.MouseButton2 then return key == "MB2" end
		if t == Enum.UserInputType.MouseButton3 then return key == "MB3" end
		return (t.Name == "MouseButton4" and key == "MB4") or (t.Name == "MouseButton5" and key == "MB5")
	end
	table.insert(self._conns, UIS.InputBegan:Connect(function(i)
		if self._binding or self._panic or UIS:GetFocusedTextBox() then return end
		if i.UserInputType ~= Enum.UserInputType.Keyboard and self._menuOpen ~= false then return end -- mouse binds only with the menu closed
		for _, e in ipairs(self._keys) do
			local m = e.mode()
			if m ~= "Always" and matches(i, e.key()) then
				if m == "Hold" then
					e.state = true if e.obj then e.obj:Set(true) end
				else
					e.state = not e.state if e.obj then e.obj:Set(not e.obj.Value) end
				end
			end
		end
	end))
	table.insert(self._conns, UIS.InputEnded:Connect(function(i)
		for _, e in ipairs(self._keys) do
			if e.mode() == "Hold" and matches(i, e.key()) then
				e.state = false if e.obj then e.obj:Set(false) end
			end
		end
	end))
end

---------------------------------------------------------------- draggable HUD panels
function Lib:_draggable(f, key, dx, dy)
	local function place(x, y)
		local vp, sz = self.Gui.AbsoluteSize, f.AbsoluteSize
		x = math.clamp(x, 0, math.max(0, vp.X - sz.X))
		y = math.clamp(y, 0, math.max(0, vp.Y - sz.Y))
		f.Position = UDim2.fromOffset(x, y)
		self.Flags[key .. ".x"], self.Flags[key .. ".y"] = x, y
	end
	self.Flags[key .. ".x"], self.Flags[key .. ".y"] = dx, dy
	self._set[key .. ".x"] = function(v) place(v, f.AbsolutePosition.Y) end
	self._set[key .. ".y"] = function(v) place(f.AbsolutePosition.X, v) end
	f.InputBegan:Connect(function(i)
		if self._menuOpen == false or self.LockPos then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local start, sx, sy = i.Position, f.AbsolutePosition.X, f.AbsolutePosition.Y
			local mv, en
			mv = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					place(sx + m.Position.X - start.X, sy + m.Position.Y - start.Y)
				end
			end)
			en = UIS.InputEnded:Connect(function(e)
				if e.UserInputType == i.UserInputType then mv:Disconnect() en:Disconnect() end
			end)
		end
	end)
	self._places[f] = place
	return place
end

function Lib:Snap(f, where) -- where: one of Lib.Snaps
	local place = f and self._places[f]
	if not place or not self.Gui then return end
	local vp, sz, m = self.Gui.AbsoluteSize, f.AbsoluteSize, 14
	local x = where:find("left") and m or (where:find("right") and vp.X - sz.X - m or (vp.X - sz.X) / 2)
	local y = where:find("Top") and m or vp.Y - sz.Y - m
	place(x, y)
end

---------------------------------------------------------------- watermark
function Lib:SetWatermark(v) if self.WatermarkFrame then self.WatermarkFrame.Visible = v end end
function Lib:ResetWatermark()
	if self._wmPlace then self._wmPlace(14, 12) end
	if self._klPlace then self._klPlace(14, 48) end
end
function Lib:Watermark(name)
	local Stats = game:GetService("Stats")
	name = name or "OverTonight"
	local f = new("Frame", {Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0, Active = true, Parent = self.Gui})
	skin(f, "inset") stroke(f, "Line2") corner(f, 2) accentLine(f, 2)
	Lib.Logo(f, 30, UDim2.fromOffset(2, -3))
	local t = label({Text = name, Position = UDim2.fromOffset(34, 0), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left, Parent = f}, "Text")
	self._wmPlace = self:_draggable(f, "watermark", 14, 12)
	local acc, frames, fps, ping = 0, 0, 60, 0
	local function build()
		local o, cmp, p = self.WMOpts, self.WMCompact, {}
		if o.Name then table.insert(p, name) end
		if o.User then table.insert(p, Players.LocalPlayer.Name) end
		if o.FPS then table.insert(p, cmp and tostring(fps) or ("fps: " .. fps)) end
		if o.Ping then table.insert(p, cmp and (ping .. "ms") or ("ping: " .. ping .. "ms")) end
		if o.Memory then table.insert(p, cmp and math.floor(Stats:GetTotalMemoryUsageMb()) .. "mb" or string.format("memory: %.2fmb", Stats:GetTotalMemoryUsageMb())) end
		if o.Time then table.insert(p, os.date("%H:%M:%S")) end
		if #p == 0 then p[1] = name end
		t.Text = table.concat(p, " | ") .. "  "
	end
	build()
	self._wmRefresh = build
	table.insert(self._conns, RunService.Heartbeat:Connect(function(dt)
		acc, frames = acc + dt, frames + 1
		if acc < 0.5 then return end
		local ok, pg = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		fps, ping = math.floor(frames / acc + 0.5), ok and math.floor(pg) or 0
		acc, frames = 0, 0
		build()
	end))
	self.WatermarkFrame = f
	return f
end

---------------------------------------------------------------- keybind list (draggable, shows active binds)
function Lib:SetKeyList(v) if self.KeyListFrame then self.KeyListFrame.Visible = v end end
function Lib:KeyList()
	local f = new("Frame", {Position = UDim2.fromOffset(14, 48), Size = UDim2.fromOffset(170, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Active = true, Parent = self.Gui})
	skin(f, "inset") stroke(f, "Line2") corner(f, 2) accentLine(f, 2)
	local list = new("Frame", {Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = f})
	new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = list})
	new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 5), Parent = list})
	label({Text = "Keybinds", Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, TextXAlignment = Enum.TextXAlignment.Left, Parent = list}, "Text")
	self._klPlace = self:_draggable(f, "keylist", 14, 48)
	local sig, acc = "", 0
	table.insert(self._conns, RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc < 0.1 then return end
		acc = 0
		local act, parts = {}, {}
		for _, e in ipairs(self._keys) do
			local k = e.key()
			if k and k ~= "" and Lib._active(e) then table.insert(act, e) table.insert(parts, e.name .. k .. e.mode()) end
		end
		local ns = table.concat(parts, ";")
		if ns == sig then return end
		sig = ns
		for _, c in ipairs(list:GetChildren()) do if c:GetAttribute("row") then c:Destroy() end end
		for n, e in ipairs(act) do
			local r = new("Frame", {Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = n, Parent = list})
			r:SetAttribute("row", true)
			label({Text = e.name, Size = UDim2.new(1, -52, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextSize = 12, Parent = r}, "Dim")
			label({Text = "[" .. e.key() .. "]", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 50, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Parent = r}, "Accent3")
		end
	end))
	self.KeyListFrame = f
	return f
end

-- Custom cursor (shown while the menu is open). CursorHotspot = where the "tip" is inside the image:
-- (0,0) = top-left corner, (.5,.5) = center.
Lib.CursorImage = "rbxassetid://131488895603017"
Lib.CursorSize = 32
Lib.CursorHotspot = Vector2.new(0, 0)
Lib.CursorOn = true
function Lib:SetCursorImage(id)
	id = tostring(id) if not id:find("rbxassetid") then id = "rbxassetid://" .. id end
	Lib.CursorImage = id self.T.Cursor = id self:_apply()
end
function Lib:Cursor()
	local RunService = game:GetService("RunService")
	local g = new("ScreenGui", {Name = "OverTonightCursor", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local img = new("ImageLabel", {BackgroundTransparency = 1, Image = self.CursorImage, Visible = false, Parent = g})
	bind(function() img.Image = T().Cursor or self.CursorImage end)
	self.CursorGui, self.CursorLabel = g, img
	function self:SetCursorSize(n) self.CursorSize = n img.Size = UDim2.fromOffset(n, n) end
	self:SetCursorSize(self.CursorSize)
	table.insert(self._conns, RunService.RenderStepped:Connect(function()
		if not img.Visible then return end
		local p = UIS:GetMouseLocation()
		img.Position = UDim2.fromOffset(p.X - self.CursorHotspot.X * self.CursorSize, p.Y - self.CursorHotspot.Y * self.CursorSize)
	end))
	table.insert(self._conns, UIS.InputBegan:Connect(function(i) -- click pulse
		if img.Visible and i.UserInputType == Enum.UserInputType.MouseButton1 then
			local p = UIS:GetMouseLocation()
			local r = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(p.X, p.Y), Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, Parent = g})
			new("UICorner", {CornerRadius = UDim.new(1, 0), Parent = r})
			local st = new("UIStroke", {Thickness = 2, Color = T().Accent3, Parent = r})
			tw(r, 0.4, {Size = UDim2.fromOffset(38, 38)}) tw(st, 0.4, {Transparency = 1})
			task.delay(0.45, function() r:Destroy() end)
		end
	end))
	function self:_syncCursor()
		local show = self.CursorOn and self._menuOpen ~= false
		img.Visible = show
		UIS.MouseIconEnabled = not show
	end
	function self:SetCursorEnabled(v) self.CursorOn = v self:_syncCursor() end
	self:_syncCursor()
end

-- Intro: logo pops in, then fades; `done` runs afterwards (used to reveal the window).
function Lib:Splash(done)
	local h = Lib.Logo(self.Overlay, 150, UDim2.fromScale(.5, .5))
	h.AnchorPoint = Vector2.new(.5, .5)
	h.Size = UDim2.fromOffset(90, 90)
	local t = label({Text = "OverTonight", TextSize = 18, AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, .5, 70), Size = UDim2.fromOffset(200, 24), TextTransparency = 1, Parent = self.Overlay}, "Text")
	local imgs = {}
	for _, d in ipairs(h:GetDescendants()) do if d:IsA("ImageLabel") then d.ImageTransparency = 1 table.insert(imgs, d) end end
	tw(h, 0.5, {Size = UDim2.fromOffset(150, 150)}) tw(t, 0.5, {TextTransparency = 0})
	for _, d in ipairs(imgs) do tw(d, 0.5, {ImageTransparency = 0}) end
	task.delay(1.3, function()
		for _, d in ipairs(imgs) do tw(d, 0.3, {ImageTransparency = 1}) end
		tw(t, 0.3, {TextTransparency = 1})
		task.delay(0.35, function() h:Destroy() t:Destroy() if done then done() end end)
	end)
end

function Lib:Destroy() -- full unload: connections, GUIs, cursor, hooks, state
	if self.Unloaded then return end
	self.Unloaded = true
	if self._capture then self._capture.cancel() end
	self.AutoSave = false
	for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
	table.clear(self._conns)
	pcall(function() UIS.MouseIconEnabled = true end)
	if self.Gui then pcall(function() self.Gui:Destroy() end) end
	if self.CursorGui then pcall(function() self.CursorGui:Destroy() end) end
	self.Gui, self.CursorGui, self.CursorLabel, self.WatermarkFrame = nil, nil, nil, nil
	self._menuOpen = false
	table.clear(self._binds) table.clear(self._set) table.clear(self.Flags)
	table.clear(self._lines) table.clear(self._logoGlows) table.clear(self._winGlow)
	table.clear(self._search) table.clear(self._keys) table.clear(self._places) table.clear(self._lists)
	if self._blurFx then pcall(function() self._blurFx:Destroy() end) self._blurFx = nil end
	self._fxOn, self._keysOn, self._wmPlace, self._klPlace, self._panic, self._binding = false, false, nil, nil, nil, nil
	self.Rainbow, self._rbConn = false, nil
	self.WatermarkFrame, self.KeyListFrame = nil, nil
end
Lib.Unload = Lib.Destroy

Lib:SetTheme("OverTonight")


-- Demo intentionally excluded; the consumer constructs its own window.
return Lib
