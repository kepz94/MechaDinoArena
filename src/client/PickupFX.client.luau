-- PickupFX v1.0 (Mecha Dino Arena) — the grab animation for island pickups (PickupServer 1.0; Kepu 2026-12-15 18:58 "C" on
-- docs/mockups/pickup_grab_anim_v0.1.html "C · Burst + aura"). Looks only, on every client, for every player's dino (enemies see
-- who has a buff). Nothing collides, is queried or touched; into a character go only the speed Trail and its two Attachments
-- on its HumanoidRootPart (no parts, so its size and hit boxes do not change).
-- Trigger: a character's PickupLastAt (server time, written last by PickupServer) changes; PickupLastKind says the buff.
--   * burst (every buff), at the HumanoidRootPart: a Neon ball "PickupBurst" growing 2 -> 14 studs and fading over BURST_T (0.45) s;
--     a flat Neon ring "PickupRing" (a Part with a CylinderMesh, 0.2 tall) at the feet growing 4 -> 26 studs and fading over
--     RING_T (0.6) s; a Highlight "PickupFlash" on the dino, fill in the buff colour from FillTransparency 0.35 to 1 over 0.35 s.
--   * aura, while the buff lasts:
--     speed  (until PickupSpeedUntil): a Trail "PickupSpeedTrail" between two Attachments on the HumanoidRootPart (0.6 x the
--            root's height apart), Lifetime 0.25, yellow, transparency 0.3 -> 1: streaks behind the dino while it moves.
--     shield (until PickupShieldUntil): a bubble "PickupBubble": an anchored Part with a SpecialMesh Sphere around the dino's
--            bounding box x 1.15, ForceField material, blue, Transparency 0.35, moved to the box every frame, with an inner
--            tint "PickupBubbleTint" (same ellipsoid x 0.97, SmoothPlastic blue, Transparency 0.8) so it reads as a solid bubble
--            (Studio recording 2026-12-15: the ForceField shell alone was faint).
--     heal   (HEAL_T 1.2 s): three green Neon 3D plus signs (3 crossed bars each, "PickupPlus") from just above the dino,
--            side by side along the camera's right, rising 8 studs and fading.
--   A newer take replaces the aura. Everything is removed at the buff end, on the character's removal or death.
-- Colours: heal 5FD38A, speed FFD23C, shield 58B8FF (PickupServer COLOURS).
-- 1.1 (Kepu 2026-12-15 20:38 "Yes" on docs/reference/island_v4/gen/pickup_preview_v0.1.mp4): textured particles. When script
--   attribute PickupFXTextured (default true, read at each take) is on, burst and aura are ParticleEmitters with the textures
--   uploaded 2026-12-15 (assets/fx: glow 95628679908516, spark 85866237771263, ring 111337201576645, streak 81548375300058,
--   plus 83439742335474, hex 71709573112271) instead of the 1.0 Neon parts / Trail / bubble:
--   * burst: an anchored invisible part at the HumanoidRootPart emitting once: a colour flash (glow 2 -> 16, 0.35 s), a white
--     core (glow 1 -> 7, 0.2 s), a flat shock ring (ring 3 -> 26, 0.5 s, lying flat), 30 sparks out (18-30 studs/s, drag 4);
--     plus the 1.0 Highlight flash. The part goes after 2 s.
--   * aura: one anchored invisible "PickupAuraShell" in Workspace, the dino's bounding box x 1.15, moved onto the box every
--     frame (nothing goes into the character), with one emitter: speed = streaks flying backwards (rate 45, 0.3-0.45 s);
--     shield = hex tiles on the shell's surface (sphere shape, locked to it, rate 90); heal = plus signs rising from the box
--     (rate 28, 0.9-1.2 s). Same timing as 1.0 (buff end / HEAL_T, a newer take, death or removal end it); the emitter stops
--     and the shell goes 1.5 s later so the last particles fade.
--   Off = 1.0 exactly.
--   Cells (PickupServer 1.1 "PickupCell" with attribute PickupCellPos): every frame each visible cell is spun (1.5 rad/s) and
--   bobbed (0.4 studs, 2 rad/s) around PickupCellPos on this client. Switch: PickupCellSpin (default true).
-- Switch: script attribute PickupFXEnabled (default true, read at each take). Diagnostic: script PickupFXPlayed (count).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local VERSION = "1.1"
local BURST_T, RING_T, HEAL_T = 0.45, 0.6, 1.2
local COLOURS = {heal = Color3.fromHex("5FD38A"), speed = Color3.fromHex("FFD23C"), shield = Color3.fromHex("58B8FF")}
script:SetAttribute("PickupFXVersion", VERSION)
if script:GetAttribute("PickupFXEnabled") == nil then script:SetAttribute("PickupFXEnabled", true) end
script:SetAttribute("PickupFXPlayed", 0)

local function now() return workspace:GetServerTimeNow() end

local function fxPart(name, size, cf, color, mat, alpha)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.Neon
	p.Transparency = alpha or 0
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Parent = workspace
	return p
end

local function burst(char, root, c)
	local ball = fxPart("PickupBurst", Vector3.new(2, 2, 2), root.CFrame, c, nil, 0.1)
	ball.Shape = Enum.PartType.Ball
	TweenService:Create(ball, TweenInfo.new(BURST_T, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.new(14, 14, 14), Transparency = 1}):Play()
	local cf, size = char:GetBoundingBox()
	local feet = Vector3.new(root.Position.X, cf.Position.Y - size.Y / 2 + 0.2, root.Position.Z)
	local ring = fxPart("PickupRing", Vector3.new(4, 0.2, 4), CFrame.new(feet), c, nil, 0.15)
	local m = Instance.new("CylinderMesh")
	m.Parent = ring
	TweenService:Create(ring, TweenInfo.new(RING_T, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.new(26, 0.2, 26), Transparency = 1}):Play()
	local hl = Instance.new("Highlight")
	hl.Name = "PickupFlash"
	hl.FillColor, hl.OutlineColor = c, c
	hl.FillTransparency, hl.OutlineTransparency = 0.35, 0.2
	hl.Adornee = char
	hl.Parent = workspace
	TweenService:Create(hl, TweenInfo.new(0.35), {FillTransparency = 1, OutlineTransparency = 1}):Play()
	task.delay(math.max(BURST_T, RING_T, 0.35) + 0.05, function()
		ball:Destroy()
		ring:Destroy()
		hl:Destroy()
	end)
end

local auras = {} -- [char] = {stop = fn}
local function stopAura(char)
	local a = auras[char]
	if a then
		auras[char] = nil
		a.stop()
	end
end

local function speedAura(char, root, c, untilT)
	local h = root.Size.Y
	local a0 = Instance.new("Attachment")
	a0.Name = "PickupTrailA0"
	a0.Position = Vector3.new(0, h * 0.3, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Name = "PickupTrailA1"
	a1.Position = Vector3.new(0, -h * 0.3, 0)
	a1.Parent = root
	local tr = Instance.new("Trail")
	tr.Name = "PickupSpeedTrail"
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Lifetime = 0.25
	tr.Color = ColorSequence.new(c)
	tr.Transparency = NumberSequence.new(0.3, 1)
	tr.LightEmission = 0.6
	tr.FaceCamera = true
	tr.Parent = root
	return function()
		tr:Destroy()
		a0:Destroy()
		a1:Destroy()
	end
end

local function shieldAura(char, c)
	local bubble = fxPart("PickupBubble", Vector3.new(1, 1, 1), CFrame.new(), c, Enum.Material.ForceField, 0.35)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = bubble
	local tint = fxPart("PickupBubbleTint", Vector3.new(1, 1, 1), CFrame.new(), c, Enum.Material.SmoothPlastic, 0.8)
	local tm = Instance.new("SpecialMesh")
	tm.MeshType = Enum.MeshType.Sphere
	tm.Parent = tint
	local conn = RunService.RenderStepped:Connect(function()
		if not char.Parent then return end
		local cf, size = char:GetBoundingBox()
		local s = size * 1.15
		local w = math.max(s.X, s.Z)
		bubble.Size = Vector3.new(w, math.max(s.Y, w * 0.6), w)
		bubble.CFrame = CFrame.new(cf.Position)
		tint.Size = bubble.Size * 0.97
		tint.CFrame = bubble.CFrame
	end)
	return function()
		conn:Disconnect()
		bubble:Destroy()
		tint:Destroy()
	end
end

local function healAura(char, c)
	-- 1.0 (Studio recording 2026-12-15: "+" BillboardGuis on the HumanoidRootPart did not show in the capture at all) -> three
	-- 3D Neon plus signs (3 crossed bars each) from just above the dino's bounding box, rising 8 studs and fading
	local cf, size = char:GetBoundingBox()
	local top = cf.Position + Vector3.new(0, size.Y / 2 + 1.5, 0)
	local right = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.RightVector or Vector3.xAxis
	right = Vector3.new(right.X, 0, right.Z).Magnitude > 1e-3 and Vector3.new(right.X, 0, right.Z).Unit or Vector3.xAxis
	local parts = {}
	for k = 1, 3 do
		local at = top + right * ((k - 2) * 3.2)
		local bars = {
			fxPart("PickupPlus", Vector3.new(0.6, 2.6, 0.6), CFrame.new(at), c),
			fxPart("PickupPlus", Vector3.new(2.6, 0.6, 0.6), CFrame.new(at), c),
			fxPart("PickupPlus", Vector3.new(0.6, 0.6, 2.6), CFrame.new(at), c),
		}
		local delay = (k - 1) * 0.15
		for _, b in ipairs(bars) do
			b.Transparency = 1
			table.insert(parts, b)
			task.delay(delay, function()
				if not b.Parent then return end
				b.Transparency = 0.05
				TweenService:Create(b, TweenInfo.new(HEAL_T - delay, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{CFrame = b.CFrame + Vector3.new(0, 8, 0), Transparency = 1}):Play()
			end)
		end
	end
	return function() for _, b in ipairs(parts) do b:Destroy() end end
end

-- 1.1 textured particles ------------------------------------------------------------------------------------------------
if script:GetAttribute("PickupFXTextured") == nil then script:SetAttribute("PickupFXTextured", true) end
if script:GetAttribute("PickupCellSpin") == nil then script:SetAttribute("PickupCellSpin", true) end
local TEX = {glow = "rbxassetid://95628679908516", spark = "rbxassetid://85866237771263", ring = "rbxassetid://111337201576645",
	streak = "rbxassetid://81548375300058", plus = "rbxassetid://83439742335474", hex = "rbxassetid://71709573112271"}
local function seq(a, b) return NumberSequence.new(a, b) end
local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.LightEmission = 1
	for k, v in pairs(props) do e[k] = v end
	e.Parent = parent
	return e
end

local function burstTextured(char, root, c)
	local p = fxPart("PickupBurstFX", Vector3.new(1, 1, 1), root.CFrame, c, nil, 1)
	local a = Instance.new("Attachment")
	a.Parent = p
	emitter(a, {Texture = TEX.glow, Color = ColorSequence.new(c), Size = seq(2, 16), Transparency = seq(0, 1),
		Lifetime = NumberRange.new(0.35), Speed = NumberRange.new(0)}):Emit(1)
	emitter(a, {Texture = TEX.glow, Color = ColorSequence.new(Color3.new(1, 1, 1)), Size = seq(1, 7), Transparency = seq(0, 1),
		Lifetime = NumberRange.new(0.2), Speed = NumberRange.new(0)}):Emit(1)
	emitter(a, {Texture = TEX.ring, Color = ColorSequence.new(c), Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01), Size = seq(3, 26), Transparency = seq(0, 1),
		Lifetime = NumberRange.new(0.5)}):Emit(1)
	emitter(a, {Texture = TEX.spark, Color = ColorSequence.new(c), Size = seq(0.8, 0), Lifetime = NumberRange.new(0.5, 0.8),
		Speed = NumberRange.new(18, 30), SpreadAngle = Vector2.new(180, 180), Drag = 4}):Emit(30)
	local hl = Instance.new("Highlight")
	hl.Name = "PickupFlash"
	hl.FillColor, hl.OutlineColor = c, c
	hl.FillTransparency, hl.OutlineTransparency = 0.35, 0.2
	hl.Adornee = char
	hl.Parent = workspace
	TweenService:Create(hl, TweenInfo.new(0.35), {FillTransparency = 1, OutlineTransparency = 1}):Play()
	task.delay(0.4, function() hl:Destroy() end)
	task.delay(2, function() p:Destroy() end)
end

local function auraTextured(char, kind, c)
	local shell = fxPart("PickupAuraShell", Vector3.new(1, 1, 1), CFrame.new(), c, nil, 1)
	local function place()
		if not char.Parent then return end
		local cf, size = char:GetBoundingBox()
		shell.Size = size * 1.15
		shell.CFrame = cf
	end
	place()
	local e
	if kind == "speed" then
		e = emitter(shell, {Texture = TEX.streak, Color = ColorSequence.new(c), Orientation = Enum.ParticleOrientation.VelocityParallel,
			EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(6, 10), Size = seq(1.4, 0.4), Transparency = seq(0.2, 1),
			Lifetime = NumberRange.new(0.3, 0.45), Rate = 45, Shape = Enum.ParticleEmitterShape.Box})
	elseif kind == "shield" then
		e = emitter(shell, {Texture = TEX.hex, Color = ColorSequence.new(c), Shape = Enum.ParticleEmitterShape.Sphere,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, LockedToPart = true, Speed = NumberRange.new(0), Size = seq(1.6, 1.2),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35),
				NumberSequenceKeypoint.new(1, 1)}), Lifetime = NumberRange.new(0.5), Rate = 90})
	else
		e = emitter(shell, {Texture = TEX.plus, Color = ColorSequence.new(c), Shape = Enum.ParticleEmitterShape.Box,
			EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(4, 7), Size = seq(1.2, 0.6), Transparency = seq(0, 1),
			Lifetime = NumberRange.new(0.9, 1.2), Rate = 28, Acceleration = Vector3.new(0, 2, 0)})
	end
	local conn = RunService.RenderStepped:Connect(place)
	return function()
		e.Enabled = false
		task.delay(1.5, function()
			conn:Disconnect()
			shell:Destroy()
		end)
	end
end

-- cells spin + bob on this client (PickupServer 1.1 does not move them)
local spinT0 = os.clock()
RunService.RenderStepped:Connect(function()
	if script:GetAttribute("PickupCellSpin") == false then return end
	local isl = workspace:FindFirstChild("DinoIsland")
	local f = isl and isl:FindFirstChild("Pickups")
	if not f then return end
	local t = os.clock() - spinT0
	for _, cell in ipairs(f:GetChildren()) do
		local pos = cell.Name == "PickupCell" and cell:GetAttribute("PickupCellPos")
		if pos and cell.Transparency < 1 then
			cell.CFrame = CFrame.new(pos + Vector3.new(0, math.sin(t * 2) * 0.4, 0)) * CFrame.Angles(0, t * 1.5, 0)
		end
	end
end)

local function onTake(char)
	if script:GetAttribute("PickupFXEnabled") == false then return end
	local kind = char:GetAttribute("PickupLastKind")
	local c = COLOURS[kind]
	local root = char:FindFirstChild("HumanoidRootPart")
	if not (c and root) then return end
	script:SetAttribute("PickupFXPlayed", (script:GetAttribute("PickupFXPlayed") or 0) + 1)
	stopAura(char)
	local stop, untilT
	if script:GetAttribute("PickupFXTextured") ~= false then
		-- 1.1
		burstTextured(char, root, c)
		if kind == "speed" then
			untilT = tonumber(char:GetAttribute("PickupSpeedUntil")) or now()
		elseif kind == "shield" then
			untilT = tonumber(char:GetAttribute("PickupShieldUntil")) or now()
		else
			untilT = now() + HEAL_T
		end
		stop = auraTextured(char, kind, c)
	elseif kind == "speed" then
		burst(char, root, c)
		untilT = tonumber(char:GetAttribute("PickupSpeedUntil")) or now()
		stop = speedAura(char, root, c, untilT)
	elseif kind == "shield" then
		burst(char, root, c)
		untilT = tonumber(char:GetAttribute("PickupShieldUntil")) or now()
		stop = shieldAura(char, c)
	else
		burst(char, root, c)
		untilT = now() + HEAL_T
		stop = healAura(char, c)
	end
	local rec = {stop = stop}
	auras[char] = rec
	task.delay(math.max(0, untilT - now()), function()
		if auras[char] == rec then stopAura(char) end
	end)
end

local function watch(char)
	char:GetAttributeChangedSignal("PickupLastAt"):Connect(function() onTake(char) end)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then hum.Died:Connect(function() stopAura(char) end) end
	char.AncestryChanged:Connect(function(_, parent) if not parent then stopAura(char) end end)
end
local function onPlayer(pl)
	if pl.Character then task.spawn(watch, pl.Character) end
	pl.CharacterAdded:Connect(watch)
end
for _, pl in ipairs(Players:GetPlayers()) do onPlayer(pl) end
Players.PlayerAdded:Connect(onPlayer)
