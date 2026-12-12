-- TrooNewPartsFX v1.0 (Mecha Dino Arena) — the Troodon's new parts on screen: Orbit Pods (effect C "Spore bulbs") and Swap Pod
-- (effect B "Warp streak"), plus the hit marks on whoever they land on. Plan docs/plans/TROODON_NEW_PARTS_v1.0.md Task 6
-- (MDA-669); mockups docs/mockups/troodon_orbit_swap_v0.1.html (Kepu 2026-12-11 19:36 picks: Orbit look B / animation B / effect
-- C, Swap look C / animation B / effect B; source tools/troodon_orbit_swap_mockup/np.js DRAW2) and
-- docs/mockups/troodon_part_mounts_v0.1.html (the hardware: TrooNewPartLooks 1.0 rows dressed by TrooKitV2Server 1.1).
-- StarterPlayerScripts (LocalScript). Reads only the server's stamps (TrooSlotServer 1.6); draws in Workspace.TrooNewPartsFX
-- (this client only); changes nothing the server reads.
-- Orbit Pods (any Troodon, players and filler / practice bots through BotChars):
--   * TrooOrbitAt (press): the drum (KitV2_oorbit's KitJoint_OR_Drum) turns twice from +0.12 to +0.62 s (ease out), then
--     1.5 rad/s while pods circle, back to rest at the end. The drum's bulbs (OR_Bulb0-3 + tips) are hidden (LocalTransparency
--     Modifier) from +0.32 (the release) until TrooPartOrbitReadyAt (recharged), with a lime flash when they come back.
--   * pods: from +0.32 each pod flies from its bulb to the circle (arc, ease out) by TrooOrbitDepAt, then circles on the
--     server's clock: angle -pi/2 + 2pi (now - TrooOrbitDepAt) / TrooOrbitTurn + k 2pi / TrooOrbitPods, TrooOrbitRadius studs
--     around the root, 1.2 studs over it with a 0.5-stud bob; only the pods TrooOrbitAlive marks "1". A pod = a lime Neon ball
--     1.7 studs wide pulsing 18 % at 9 rad/s, a lime PointLight (brightness 1.2, range 8) and spores (ParticleEmitter: lime to
--     teal, rising, 22 / s). A faint lime ring of 32 Neon bits marks the reach on the ground. All end at TrooOrbitUntil.
--   * TrooOrbitPopAt: at TrooOrbitPopPos a spore puff (16 smoke particles, pale lime) and a lime splash disc (3 -> 8 studs over
--     0.6 s, fading).
--   * TrooOrbitFlingAt: each pod marked in TrooOrbitFlingPods flies 0.3 s from where it is to its TrooOrbitFling<k>To.
-- Swap Pod:
--   * TrooSwapAt: the beacon's loaded pod (OW_PodBody / OW_PodBand) is hidden from +0.06 and a violet pod pops up from it into
--     the right hand (ArmR_hand) by +0.26, held there until the throw; the beacon's pod glows back in at +1.6.
--   * TrooSwapFireAt: the pod flies TrooSwapFrom -> TrooSwapTo in TrooSwapFlight (a low arc) with a twin spiral trail (teal +
--     violet dots, 0.25 s each).
--   * TrooSwapDoneAt: the Warp streak: the Troodon (TrooSwapMeFrom -> TrooSwapMeTo) and its target (the other way) are drawn
--     as two streaks of light (teal / violet) flying past each other on curved paths for 0.18 s (both bodies hidden on this
--     client for those 0.18 s), then a ring burst at each spot.
-- Hit marks (on the model that was hit, any player / bot): TrooOrbitHitAt -> a white Highlight flash (0.15 s) + "POP" + "-<dmg>"
--   (red) + "SLOW" (blue, 1 s); kind "blocked" -> "BLOCKED" (purple). TrooSwappedAt -> the flash + "DAZED" (yellow) when its
--   DazedUntil is ahead, else "SWAP" (teal). TrooSwapBlockedAt -> "BLOCKED".
-- Switches (script attributes, default true, read at each event / frame): TrooNewPartsFXEnabled, TrooNewPartsFXOrbitEnabled,
--   TrooNewPartsFXSwapEnabled, TrooNewPartsFXHitMarksEnabled; lights TrooNewPartsFXLightMax (1.2, every PointLight's brightness).
-- Diagnostics (LocalPlayer): TrooNewPartsFXVersion, TrooNewPartsFXEvents, TrooNewPartsFXLast ("<part>:<event>").
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local BC = (function()
	local ok, m = pcall(function() return require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("BotChars", 5)) end)
	return ok and m or nil
end)()

local VERSION = "1.0"
local LP = Players.LocalPlayer
LP:SetAttribute("TrooNewPartsFXVersion", VERSION)
LP:SetAttribute("TrooNewPartsFXEvents", 0)
for _, k in ipairs({"TrooNewPartsFXEnabled", "TrooNewPartsFXOrbitEnabled", "TrooNewPartsFXSwapEnabled", "TrooNewPartsFXHitMarksEnabled"}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, true) end
end
if script:GetAttribute("TrooNewPartsFXLightMax") == nil then script:SetAttribute("TrooNewPartsFXLightMax", 1.2) end
local function on(k) return script:GetAttribute("TrooNewPartsFXEnabled") ~= false and (k == nil or script:GetAttribute(k) ~= false) end
local function event(name)
	LP:SetAttribute("TrooNewPartsFXEvents", (LP:GetAttribute("TrooNewPartsFXEvents") or 0) + 1)
	LP:SetAttribute("TrooNewPartsFXLast", name)
end
local function now() return workspace:GetServerTimeNow() end
local function num(m, k, d) local v = m:GetAttribute(k) return typeof(v) == "number" and v or d end
local function fresh(m, k) local v = num(m, k, nil) return v ~= nil and math.abs(now() - v) < 1.5 end
local function ease(u) u = math.clamp(u, 0, 1) return 1 - (1 - u) ^ 2 end

local LIME, TEAL, VIOLET, HOTV, WHITE = Color3.fromHex("a8ff3c"), Color3.fromHex("5fe8ff"), Color3.fromHex("a66bff"), Color3.fromHex("d9c2ff"), Color3.new(1, 1, 1)
local BULB, RED, BLUE, PURPLE, YELLOW = Color3.fromHex("7be0a0"), Color3.fromHex("ff6b5b"), Color3.fromHex("7cc4ff"), Color3.fromHex("c78bff"), Color3.fromHex("ffe27a")
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

local folder
local function fx()
	if folder and folder.Parent then return folder end
	folder = workspace:FindFirstChild("TrooNewPartsFX") or Instance.new("Folder")
	folder.Name = "TrooNewPartsFX"
	folder.Parent = workspace
	return folder
end
local function part(name, shape, size, cf, color, transp)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transp or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = fx()
	return p
end
local function light(p, color, range)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = math.min(1.2, tonumber(script:GetAttribute("TrooNewPartsFXLightMax")) or 1.2)
	l.Parent = p
	return l
end
local function disc(pos, color, r0, r1, life, transp0)
	local p = part("TrooNPDisc", Enum.PartType.Cylinder, Vector3.new(0.12, r0 * 2, r0 * 2), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, transp0 or 0.5)
	TweenService:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.new(0.12, r1 * 2, r1 * 2), Transparency = 1}):Play()
	Debris:AddItem(p, life + 0.05)
end
local function puff(pos, color, n, tex, size, speed, life)
	local a = part("TrooNPPuff", Enum.PartType.Block, Vector3.one * 0.2, CFrame.new(pos), color, 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture = tex
	e.Color = ColorSequence.new(color)
	e.LightEmission = tex == SPARK and 1 or 0.3
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, size * 2)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)})
	e.Lifetime = NumberRange.new(life * 0.7, life)
	e.Speed = NumberRange.new(speed * 0.5, speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 2.5
	e.Rate = 0
	e.Parent = a
	e:Emit(n)
	Debris:AddItem(a, life + 0.2)
end
local function dot(pos, color, size, life)
	local p = part("TrooNPDot", Enum.PartType.Ball, Vector3.one * size, CFrame.new(pos), color, 0.15)
	TweenService:Create(p, TweenInfo.new(life), {Size = Vector3.one * size * 0.3, Transparency = 1}):Play()
	Debris:AddItem(p, life + 0.05)
end
local function arcP(a, b, u, h)
	local p = a:Lerp(b, u)
	return p + Vector3.new(0, 4 * h * u * (1 - u), 0)
end
local function arcSide(a, b, u, s)
	local p = a:Lerp(b, u)
	local d = b - a
	local side = Vector3.new(-d.Z, 0, d.X)
	side = side.Magnitude > 1e-3 and side.Unit or Vector3.xAxis
	return p + side * s * 9 * math.sin(math.pi * u) + Vector3.new(0, 3 * math.sin(math.pi * u), 0)
end
local function kitPiece(char, box, name)
	local b = char:FindFirstChild(box, true)
	return b and b:FindFirstChild(name, true)
end
local function ltm(char, box, prefixes, v)
	local b = char:FindFirstChild(box, true)
	if not b then return end
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("BasePart") then
			for _, pre in ipairs(prefixes) do
				if d.Name:sub(1, #pre) == pre then d.LocalTransparencyModifier = v end
			end
		end
	end
end
local function modelNamed(name)
	if type(name) ~= "string" or name == "" then return nil end
	local pl = Players:FindFirstChild(name)
	if pl and pl:IsA("Player") and pl.Character then return pl.Character end
	local isl = workspace:FindFirstChild("DinoIsland")
	local b = isl and isl:FindFirstChild("Bots")
	local m = b and b:FindFirstChild(name)
	if m and m:IsA("Model") then return m end
	return nil
end

-- ---------- hit marks ----------
local function tag(model, text, color, rise, life, up)
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local h = model:GetExtentsSize().Y
	local anchor = part("TrooNPTag", Enum.PartType.Block, Vector3.one * 0.2, CFrame.new(root.Position + Vector3.new(0, h * 0.6 + (up or 0), 0)), WHITE, 1)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(120, 40)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.Adornee = anchor
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.Text = text
	l.TextColor3 = color
	l.TextStrokeTransparency = 0.2
	l.Parent = g
	g.Parent = anchor
	TweenService:Create(anchor, TweenInfo.new(life), {Position = anchor.Position + Vector3.new(0, rise, 0)}):Play()
	TweenService:Create(l, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
	Debris:AddItem(anchor, life + 0.05)
end
local function flash(model)
	local h = Instance.new("Highlight")
	h.Name = "TrooNPHitFlash"
	h.Adornee = model
	h.FillColor, h.OutlineColor = WHITE, WHITE
	h.FillTransparency, h.OutlineTransparency = 0, 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = fx()
	TweenService:Create(h, TweenInfo.new(0.15), {FillTransparency = 1, OutlineTransparency = 1}):Play()
	Debris:AddItem(h, 0.2)
end
local marked = setmetatable({}, {__mode = "k"})
local function watchTarget(m)
	if marked[m] then return end
	marked[m] = true
	m:GetAttributeChangedSignal("TrooOrbitHitAt"):Connect(function()
		if not (on("TrooNewPartsFXHitMarksEnabled") and fresh(m, "TrooOrbitHitAt")) then return end
		if m:GetAttribute("TrooOrbitHitKind") == "blocked" then
			tag(m, "BLOCKED", PURPLE, 3, 0.6)
			event("orbit:blocked")
			return
		end
		flash(m)
		local by = modelNamed(m:GetAttribute("TrooOrbitHitBy"))
		local dmg = by and num(by, "TrooPartOrbitDamage", 10) or 10
		tag(m, "POP", WHITE, 3, 0.9, 3)
		tag(m, "-" .. math.floor(dmg + 0.5), RED, 2, 0.9, 1.5)
		tag(m, "SLOW", BLUE, 0.5, by and num(by, "TrooPartOrbitSlowTime", 1) + 0.3 or 1.3)
		event("orbit:hit")
	end)
	m:GetAttributeChangedSignal("TrooSwappedAt"):Connect(function()
		if not (on("TrooNewPartsFXHitMarksEnabled") and fresh(m, "TrooSwappedAt")) then return end
		task.delay(0.18, function()
			flash(m)
			if num(m, "DazedUntil", 0) > now() + 0.1 then tag(m, "DAZED", YELLOW, 2.5, 0.7) else tag(m, "SWAP", TEAL, 2.5, 0.7) end
		end)
		event("swap:hit")
	end)
	m:GetAttributeChangedSignal("TrooSwapBlockedAt"):Connect(function()
		if not (on("TrooNewPartsFXHitMarksEnabled") and fresh(m, "TrooSwapBlockedAt")) then return end
		tag(m, "BLOCKED", PURPLE, 3, 0.6)
		event("swap:blocked")
	end)
end

-- ---------- Orbit Pods ----------
local orbits = {} -- char -> state
local function podsEnd(st)
	for _, p in ipairs(st.pods) do p:Destroy() end
	for _, p in ipairs(st.ring) do p:Destroy() end
	st.pods, st.ring = {}, {}
end
local function startOrbit(char)
	local old = orbits[char]
	if old then podsEnd(old) end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local n = math.max(1, math.floor(num(char, "TrooOrbitPods", 4) + 0.5))
	local st = {t0 = num(char, "TrooOrbitAt", now()), n = n, pods = {}, ring = {}, from = {}, hidden = true}
	for k = 1, n do
		local p = part("TrooNPPod", Enum.PartType.Ball, Vector3.one * 1.7, root.CFrame, BULB, 0.05)
		p.Transparency = 1
		light(p, LIME, 8)
		local a = Instance.new("Attachment")
		a.Parent = p
		local e = Instance.new("ParticleEmitter")
		e.Texture = SPARK
		e.Color = ColorSequence.new(LIME, TEAL)
		e.LightEmission = 1
		e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.12)})
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
		e.Lifetime = NumberRange.new(0.8, 1.4)
		e.Speed = NumberRange.new(0.3, 1.2)
		e.Acceleration = Vector3.new(0, 2.5, 0)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Rate = 22
		e.Enabled = false
		e.Parent = a
		st.pods[k] = p
	end
	orbits[char] = st
	event("orbit:start")
end
local function drumJoint(char)
	local g = kitPiece(char, "KitV2_oorbit", "KitGroup_OR_Drum")
	local w = g and g:FindFirstChild("KitJoint_OR_Drum")
	return w
end
local function orbitFrame(char, st, u)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root or not char.Parent then podsEnd(st) orbits[char] = nil return end
	local untilT = num(char, "TrooOrbitUntil", 0)
	local dep, turn, R = num(char, "TrooOrbitDepAt", st.t0 + 0.56), num(char, "TrooOrbitTurn", 1.6), num(char, "TrooOrbitRadius", 12)
	local alive = tostring(char:GetAttribute("TrooOrbitAlive") or "")
	local rel = st.t0 + 0.32
	-- the drum turns
	local w = drumJoint(char)
	local rest = w and w:GetAttribute("KitRestC0")
	if w and typeof(rest) == "CFrame" then
		local a = 4 * math.pi * ease((u - st.t0 - 0.12) / 0.5) + math.max(0, math.min(u, untilT) - st.t0 - 0.62) * 1.5
		w.C0 = u < untilT + 0.2 and rest * CFrame.Angles(0, a, 0) or rest
	end
	-- the bulbs leave the drum
	if u >= rel and st.hidden then
		for k = 1, st.n do
			local b = kitPiece(char, "KitV2_oorbit", "OR_Bulb" .. (k - 1))
			st.from[k] = b and b.Position or root.Position
		end
		ltm(char, "KitV2_oorbit", {"OR_Bulb"}, 1)
		st.hidden = false
	end
	local fling = num(char, "TrooOrbitFlingAt", 0)
	local flingOn = fling >= untilT - 0.05 and fling > st.t0
	if u >= untilT and not (flingOn and u < fling + 0.35) then
		podsEnd(st)
		if u >= untilT + 0.3 then
			if w and typeof(rest) == "CFrame" then w.C0 = rest end
			orbits[char] = nil
		end
		return
	end
	-- the ring on the ground
	if u >= dep and u < untilT and #st.ring == 0 and #st.pods > 0 then
		for i = 0, 31 do
			local a = i / 32 * 2 * math.pi
			st.ring[#st.ring + 1] = part("TrooNPRing", Enum.PartType.Block, Vector3.new(0.25, 0.08, 2 * math.pi * R / 32 * 0.7), CFrame.identity, LIME, 0.65)
		end
	end
	if u >= untilT then
		for _, p in ipairs(st.ring) do p:Destroy() end
		st.ring = {}
	end
	local floorY = root.Position.Y - 2.6
	for i, p in ipairs(st.ring) do
		local a = (i - 1) / 32 * 2 * math.pi
		p.CFrame = CFrame.new(root.Position.X + math.cos(a) * R, floorY, root.Position.Z + math.sin(a) * R) * CFrame.Angles(0, -a, 0)
	end
	for k, p in ipairs(st.pods) do
		local live = alive:sub(k, k) == "1" or (flingOn and tostring(char:GetAttribute("TrooOrbitFlingPods") or ""):sub(k, k) == "1")
		local e = p:FindFirstChildWhichIsA("Attachment") and p:FindFirstChildWhichIsA("Attachment"):FindFirstChildWhichIsA("ParticleEmitter")
		if u < rel or not live then
			p.Transparency = 1
			if e then e.Enabled = false end
			if p:FindFirstChildWhichIsA("PointLight") then p:FindFirstChildWhichIsA("PointLight").Enabled = false end
		else
			local y = root.Position.Y + 1.2 + 0.5 * math.sin(u * 5 + k * 2)
			local a = -math.pi / 2 + 2 * math.pi * (math.max(u, dep) - dep) / turn + (k - 1) * 2 * math.pi / st.n
			local orbit = Vector3.new(root.Position.X + math.cos(a) * R, y, root.Position.Z + math.sin(a) * R)
			local pos = orbit
			if u < dep then
				local q = ease((u - rel) / math.max(0.05, dep - rel))
				pos = (st.from[k] or root.Position):Lerp(orbit, q) + Vector3.new(0, 3 * math.sin(math.pi * q), 0)
			end
			if flingOn and u >= fling then
				local to = char:GetAttribute("TrooOrbitFling" .. (k - 1) .. "To")
				if typeof(to) == "Vector3" then
					local af = -math.pi / 2 + 2 * math.pi * (fling - dep) / turn + (k - 1) * 2 * math.pi / st.n
					local start = Vector3.new(root.Position.X + math.cos(af) * R, y, root.Position.Z + math.sin(af) * R)
					local q = math.clamp((u - fling) / 0.3, 0, 1)
					pos = arcP(start, to, q, 1.5)
					if q >= 1 then p.Transparency = 1 end
				end
			end
			local pul = 1 + 0.18 * math.sin(u * 9 + k)
			p.Size = Vector3.one * 1.7 * pul
			p.CFrame = CFrame.new(pos)
			if not (flingOn and u >= fling + 0.3) then p.Transparency = 0.05 end
			if e then e.Enabled = true end
			if p:FindFirstChildWhichIsA("PointLight") then p:FindFirstChildWhichIsA("PointLight").Enabled = true end
		end
	end
end
local back = setmetatable({}, {__mode = "k"})
local function bulbsBack(char, u)
	if back[char] or orbits[char] then return end
	local ready = num(char, "TrooPartOrbitReadyAt", 0)
	if u >= ready and num(char, "TrooOrbitAt", 0) > 0 then
		local b = char:FindFirstChild("KitV2_oorbit", true)
		if b then
			local was = false
			for _, d in ipairs(b:GetDescendants()) do
				if d:IsA("BasePart") and d.Name:sub(1, 7) == "OR_Bulb" and d.LocalTransparencyModifier > 0 then was = true end
			end
			if was then
				ltm(char, "KitV2_oorbit", {"OR_Bulb"}, 0)
				local c = kitPiece(char, "KitV2_oorbit", "OR_Barrel")
				if c then puff(c.Position, LIME, 10, SPARK, 0.6, 3, 0.5) end
				event("orbit:back")
			end
		end
		back[char] = true
	end
end

-- ---------- Swap Pod ----------
local function hand(char)
	local h = char:FindFirstChild("ArmR_hand", true)
	if h and h:IsA("BasePart") then return h.Position end
	local r = char:FindFirstChild("HumanoidRootPart")
	return r and r.Position + Vector3.new(0, 1.5, 0) or Vector3.zero
end
local function swapPress(char)
	local t0 = num(char, "TrooSwapAt", now())
	local beacon = kitPiece(char, "KitV2_oswap", "OW_PodBody")
	local from = beacon and beacon.Position
	local pod
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local u = now() - t0
		if u >= 0.06 and not pod then
			ltm(char, "KitV2_oswap", {"OW_Pod"}, 1)
			pod = part("TrooNPSwapPod", Enum.PartType.Ball, Vector3.new(0.9, 0.9, 0.9), CFrame.new(from or hand(char)), HOTV, 0)
			light(pod, VIOLET, 6)
			if from then dot(from, TEAL, 1.2, 0.25) end
		end
		if pod then
			local fire = num(char, "TrooSwapFireAt", 0)
			if u < 0.26 and from then
				pod.CFrame = CFrame.new(arcP(from, hand(char), ease((u - 0.06) / 0.2), 1.4))
			else
				pod.CFrame = CFrame.new(hand(char))
			end
			if (fire >= t0 and now() >= fire) or u > 0.7 or not char.Parent then
				pod:Destroy()
				conn:Disconnect()
			end
		end
	end)
	task.delay(1.6, function()
		if not char.Parent then return end
		ltm(char, "KitV2_oswap", {"OW_Pod"}, 0)
		local b = kitPiece(char, "KitV2_oswap", "OW_PodBody")
		if b then dot(b.Position, VIOLET, 1.4, 0.3) end
	end)
	event("swap:press")
end
local function swapFire(char)
	local a, b = char:GetAttribute("TrooSwapFrom"), char:GetAttribute("TrooSwapTo")
	local t0, fl = num(char, "TrooSwapFireAt", now()), math.max(0.05, num(char, "TrooSwapFlight", 0.3))
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then return end
	local pod = part("TrooNPSwapFly", Enum.PartType.Ball, Vector3.new(0.9, 0.9, 0.9), CFrame.new(a), HOTV, 0)
	light(pod, VIOLET, 8)
	local conn
	local lastDot = 0
	conn = RunService.RenderStepped:Connect(function()
		local u = (now() - t0) / fl
		if u >= 1 or not char.Parent then
			pod:Destroy()
			conn:Disconnect()
			dot(b, HOTV, 4, 0.2)
			return
		end
		local p = arcP(a, b, math.max(0, u), 0.5)
		pod.CFrame = CFrame.new(p)
		if os.clock() - lastDot > 0.02 then
			lastDot = os.clock()
			local ang = u * 40
			local d = b - a
			local s1 = Vector3.new(-d.Z, 0, d.X)
			s1 = s1.Magnitude > 1e-3 and s1.Unit or Vector3.xAxis
			local off = s1 * math.cos(ang) * 0.9 + Vector3.new(0, math.sin(ang) * 0.9, 0)
			dot(p + off, TEAL, 0.5, 0.25)
			dot(p - off, VIOLET, 0.5, 0.25)
		end
	end)
	event("swap:fire")
end
local function hideBody(m, t)
	local saved = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Decal") then saved[d] = d.LocalTransparencyModifier; d.LocalTransparencyModifier = 1 end
	end
	task.delay(t, function()
		for d, v in pairs(saved) do if d.Parent then d.LocalTransparencyModifier = v end end
	end)
end
local function swapDone(char)
	local a, b = char:GetAttribute("TrooSwapMeFrom"), char:GetAttribute("TrooSwapMeTo")
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then return end
	local target = modelNamed(char:GetAttribute("TrooSwapTarget"))
	local t0 = num(char, "TrooSwapDoneAt", now())
	hideBody(char, 0.18)
	if target then hideBody(target, 0.18) end
	local heads = {part("TrooNPStreak", Enum.PartType.Ball, Vector3.one * 2.2, CFrame.new(a), TEAL, 0), part("TrooNPStreak", Enum.PartType.Ball, Vector3.one * 2.2, CFrame.new(b), VIOLET, 0)}
	light(heads[1], TEAL, 10)
	light(heads[2], VIOLET, 10)
	local tails = {part("TrooNPStreakTail", Enum.PartType.Cylinder, Vector3.new(1, 1, 1), CFrame.new(a), TEAL, 0.25), part("TrooNPStreakTail", Enum.PartType.Cylinder, Vector3.new(1, 1, 1), CFrame.new(b), VIOLET, 0.25)}
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local q = ease((now() - t0) / 0.18)
		local ends = {{a, b, 1}, {b, a, -1}}
		for i = 1, 2 do
			local e = ends[i]
			local h = arcSide(e[1], e[2], q, e[3])
			local t = arcSide(e[1], e[2], math.max(0, q - 0.25), e[3])
			heads[i].CFrame = CFrame.new(h)
			local L = (h - t).Magnitude
			if L > 0.05 then
				tails[i].Size = Vector3.new(L, 0.9, 0.9)
				tails[i].CFrame = CFrame.lookAt((h + t) / 2, h) * CFrame.Angles(0, math.rad(90), 0)
			end
		end
		if q >= 1 then
			conn:Disconnect()
			for _, p in ipairs(heads) do p:Destroy() end
			for _, p in ipairs(tails) do p:Destroy() end
			for _, e in ipairs({{a, TEAL}, {b, VIOLET}}) do
				disc(e[1] - Vector3.new(0, 2.4, 0), e[2], 2, 12, 0.35, 0.3)
				puff(e[1], e[2], 12, SPARK, 0.8, 10, 0.4)
			end
		end
	end)
	event("swap:done")
end

-- ---------- watching every Troodon (players + bots) ----------
local watched = setmetatable({}, {__mode = "k"})
local function watchChar(char)
	if watched[char] then return end
	watched[char] = true
	watchTarget(char)
	char:GetAttributeChangedSignal("TrooOrbitAt"):Connect(function()
		if on("TrooNewPartsFXOrbitEnabled") and fresh(char, "TrooOrbitAt") then back[char] = nil startOrbit(char) end
	end)
	char:GetAttributeChangedSignal("TrooOrbitPopAt"):Connect(function()
		if not (on("TrooNewPartsFXOrbitEnabled") and fresh(char, "TrooOrbitPopAt")) then return end
		local p = char:GetAttribute("TrooOrbitPopPos")
		if typeof(p) ~= "Vector3" then return end
		puff(p, Color3.fromHex("c8ff9a"), 16, SMOKE, 2.2, 6, 1.1)
		local root = char:FindFirstChild("HumanoidRootPart")
		disc(Vector3.new(p.X, root and root.Position.Y - 2.55 or p.Y - 2, p.Z), LIME, 3, 8, 0.6, 0.55)
		event("orbit:pop")
	end)
	char:GetAttributeChangedSignal("TrooSwapAt"):Connect(function()
		if on("TrooNewPartsFXSwapEnabled") and fresh(char, "TrooSwapAt") then swapPress(char) end
	end)
	char:GetAttributeChangedSignal("TrooSwapFireAt"):Connect(function()
		if on("TrooNewPartsFXSwapEnabled") and fresh(char, "TrooSwapFireAt") then swapFire(char) end
	end)
	char:GetAttributeChangedSignal("TrooSwapDoneAt"):Connect(function()
		if on("TrooNewPartsFXSwapEnabled") and fresh(char, "TrooSwapDoneAt") then swapDone(char) end
	end)
end
local function onPlayer(p)
	p.CharacterAdded:Connect(watchChar)
	if p.Character then watchChar(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
if BC then BC.watch(script, onPlayer) end
task.spawn(function()
	local isl = workspace:WaitForChild("DinoIsland", 1e9)
	local bots = isl and isl:WaitForChild("Bots", 1e9)
	if not bots then return end
	bots.ChildAdded:Connect(function(m) if m:IsA("Model") then watchChar(m) end end)
	for _, m in ipairs(bots:GetChildren()) do if m:IsA("Model") then watchChar(m) end end
end)
RunService.RenderStepped:Connect(function()
	local u = now()
	for char, st in pairs(orbits) do
		if not on("TrooNewPartsFXOrbitEnabled") then podsEnd(st) orbits[char] = nil else orbitFrame(char, st, u) end
	end
	for char in pairs(watched) do
		if char.Parent and num(char, "TrooOrbitAt", 0) > 0 then bulbsBack(char, u) end
	end
end)
