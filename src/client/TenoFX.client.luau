-- TenoFX v1.5 (Mecha Dino Arena) — the Tenontosaurus' scratch, tail-slam and leap effects on this client (LocalScript,
-- StarterPlayerScripts). MDA-172, plan docs/plans/TENO_KIT_v1.0.md Task 8, mockup docs/mockups/teno_attacks_options.html
-- v0.2 (Kepu 2026-10-31: "way more animated with more effects to really sell the power of the slam"). Every size below is
-- the mockup's (studs at scale 2) x (character scale / 2). Runs for every player character with TenoAttackEnabled (yours and
-- others'). Everything is local (Workspace "TenoFX"), nothing is replicated.
-- Owner vs others: on your own teno the scratch / slam effects start from TenoAttackTest's local state (TenoLocalState
--   "scratch" / "slam", TenoLocalAt); on others' from TenoAttackServer's TenoScratchAt / TenoSlamAt. Damage pops always
--   come from the server (TenoScratchTargets at TenoScratchHitAt, TenoSlamTargets / TenoSlamBuckedNames at
--   TenoSlamImpactAt).
-- Hold (the model's TenoPoseState "hold", IdleAnimation 1.37): g = clamp((held - TenoSlamHoldMin) / 0.5); the tail
--   segments (Tail1..Tail5 models) glow GLOW (Highlights, fill transparency 1 - g x (0.55 + 0.225 x sin(18 t))) and a
--   GLOW ring lies on the ground under the hips (radius 6 + 6 g + 0.6 sin(10 t), transparency 1 - 0.8 g).
-- Scratch (0.17 s after the start): 3 claw streaks (0.25 x 0.25 x 6, colour FFF0B0, 0.3 s, 0.03 s apart) at the ArmR
--   claw, pointing forward and down; camera shake 0.25.
-- Slam impact (TenoSlamDropTime after the start; point = ground below the Tail4 joint): white flash sphere (size 7,
--   0.22 s); ring FFF1C8 2 -> 24 studs (0.7 s) and ring GLOW 1 -> 16 (0.9 s), each with a wall cylinder; 26 dust balls
--   (spread 18, up 7, size 1.8, CBB487); 18 rocks (speed 26, gravity 60, 1.6 s); 9 ground cracks (3 segments each, 14
--   studs, inside a 3.4 rad cone behind, 3A2E22, 2.4 s); camera shake 1.3 within SHAKE_RANGE; on your own teno a hit-stop
--   punch (the camera holds still 0.09 s, then shakes) and a field-of-view kick.
-- Leap: takeoff (JumpState crouch -> push / rise) 8 dust balls behind; landing (JumpState -> "land") ring FFF1C8 2 -> 14
--   (0.55 s), 16 dust balls, 6 rocks, camera shake 0.8 (only when you are within SHAKE_RANGE).
-- Pops: "-N" over each hit target (N = the teno's TenoScratchDamage / TenoSlamDamage; "BLOCKED" when its Energy Shield is
--   up), "-N BUCKED OFF" over a bucked raptor; 1 s, rising.
-- Switch: script attribute TenoFXEnabled (default true, read each event; false = no effects).
-- Diagnostics: script TenoFXVersion, TenoFXEvents (count), TenoFXLast ("scratch" / "slam" / "land" / "launch").
-- v1.1 (Kepu 2026-10-31 after v302: "take away all the extra dust and seismic effects when jumping keep that consistent
--   with other models"): the leap's takeoff dust and landing ring / dust / rocks / camera shake are off, like every other
--   dino's jump (no jump effects). Switch: script attribute TenoFXLeapEnabled (default false, read each jump; true = 1.0).
-- v1.2 (Kepu 2026-11-02: "remove the yellow circle when you hold the tail slam"): the GLOW ring under the hips during the hold
--   is not drawn (its segments stay transparent); the tail glow stays. Switch: script attribute TenoFXHoldRingEnabled
--   (default false, read each frame; true = 1.1 ring).
-- v1.3 (MDA-326, plan docs/plans/FIXES_2026-11-06_v1.0.md Fix 4, mockup docs/mockups/teno_grab_attack_options.html v0.1;
--   Kepu 2026-11-06 "A" rake marks + both legs):
--   * the scratch streaks start at the scratching arm: TenoAttackServer 1.6's TenoScratchArm ("L" -> the ArmL joint); on your
--     own teno, while your local scratch is newer than the server's TenoScratchAt and TenoScratchAlternate is true, the
--     other arm than the last stamped one (as TenoPose 1.13).
--   * rake marks on every hit target (TenoScratchTargets at TenoScratchHitAt): three thick bars (0.45 x 7 x 0.45 x k,
--     k = the teno's scale / 2, 1.4 x k apart, tilted 0.6 rad, colour RAKE FF3B2F with a white core look from Neon) on
--     the target's side that faces the teno, at mid height; they grow in over the first 1/6 and fade over RAKE_TIME
--     (0.45 s); plus a Highlight on the target: white for 0.08 s, then red, gone at 0.25 s. The pops stay.
--   Switch: script attribute TenoFXRakeMarksEnabled (default true, read at each scratch / hit; false = 1.2).
--   Studio 2026-11-06: a raptor facing the teno has its near side at its snout (~12 studs out), not at half its width, so
--   the bars sat inside its body; they now go where the line from the box centre toward the teno leaves the target's
--   oriented bounding box (x 0.9). Switch: script attribute TenoFXRakeSurfaceEnabled (default true; false = the half-width).
-- v1.4 (filler bots, plan docs/plans/FILLER_BOTS_v1.0.md T3, MDA-576): bot models in Workspace.DinoIsland.Bots (practice and
--   filler bots) get the same effects as players through the client module BotChars 1.0 (a stand-in "player" per bot).
--   Switch: script attribute BotFXEnabled (default true; false = 1.3).
local Players = game:GetService("Players")
local BC = (function() -- v1.4 filler bots
	if script:GetAttribute("BotFXEnabled") == nil then script:SetAttribute("BotFXEnabled", true) end
	local ok, m = pcall(function() return require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("BotChars", 5)) end)
	return ok and m or nil
end)()
local RunService = game:GetService("RunService")

local VERSION = "1.2"
VERSION = "1.3" -- v1.3 rake marks + scratching arm
VERSION = "1.4" -- v1.4 filler bots: bots drawn too (BotChars)
VERSION = "1.5" -- v1.5 Teno Bruiser: the Claw Slam effects (see the v1.5 block at the end)
if script:GetAttribute("TenoFXRakeMarksEnabled") == nil then script:SetAttribute("TenoFXRakeMarksEnabled", true) end -- v1.3
if script:GetAttribute("TenoFXRakeSurfaceEnabled") == nil then script:SetAttribute("TenoFXRakeSurfaceEnabled", true) end -- v1.3
local RAKE, RAKE_TIME = Color3.fromHex("FF3B2F"), 0.45 -- v1.3
local function rakeOn() return script:GetAttribute("TenoFXRakeMarksEnabled") ~= false end -- v1.3
if script:GetAttribute("TenoFXHoldRingEnabled") == nil then script:SetAttribute("TenoFXHoldRingEnabled", false) end -- v1.2
local SHAKE_RANGE = 90
local DUST, ROCK, ROCK2, CRACK = Color3.fromHex("CBB487"), Color3.fromHex("7A6A50"), Color3.fromHex("5C4E3A"), Color3.fromHex("3A2E22")
local WAVE, GLOW, STREAK = Color3.fromHex("FFF1C8"), Color3.fromHex("FFD24A"), Color3.fromHex("FFF0B0")
local RING_SEGS = 28

script:SetAttribute("TenoFXVersion", VERSION)
script:SetAttribute("TenoFXEvents", 0)
if script:GetAttribute("TenoFXEnabled") == nil then script:SetAttribute("TenoFXEnabled", true) end
if script:GetAttribute("TenoFXLeapEnabled") == nil then script:SetAttribute("TenoFXLeapEnabled", false) end -- v1.1
local function on() return script:GetAttribute("TenoFXEnabled") ~= false end
local function note(what)
	script:SetAttribute("TenoFXEvents", (script:GetAttribute("TenoFXEvents") or 0) + 1)
	script:SetAttribute("TenoFXLast", what)
end

local player = Players.LocalPlayer
local folder = workspace:FindFirstChild("TenoFX")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "TenoFX"
	folder.Parent = workspace
end
local function now() return workspace:GetServerTimeNow() end

-- effect list ----------------------------------------------------------------------------------------------------------------
local fx = {}
local function add(f) f.t = 0; table.insert(fx, f); return f end
local function part(shape, size, color, transp, material)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundAt(pos)
	local ex = {folder}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	local isl = workspace:FindFirstChild("DinoIsland")
	for _, n in ipairs({"Bots", "TallGrass"}) do
		local f = isl and isl:FindFirstChild(n)
		if f then table.insert(ex, f) end
	end
	rayParams.FilterDescendantsInstances = ex
	local g = workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -120, 0), rayParams)
	return g and Vector3.new(pos.X, g.Position.Y, pos.Z) or pos
end

local function dust(pos, n, spread, up, size, k)
	for _ = 1, n do
		local a = math.random() * math.pi * 2
		local r = math.random() * spread * 0.4 * k
		local d = size * (0.6 + math.random() * 0.8) * k * 2
		local p = part(Enum.PartType.Ball, Vector3.new(d, d, d), DUST, 0.15)
		p.Position = pos + Vector3.new(math.cos(a) * r, 0.5 * k, math.sin(a) * r)
		add({kind = "dust", p = p, d = d, life = 1.1 + math.random() * 0.6,
			v = Vector3.new(math.cos(a) * spread * (0.6 + math.random()), up * (0.5 + math.random()), math.sin(a) * spread * (0.6 + math.random())) * k})
	end
end
local function rocks(pos, n, speed, k)
	for i = 1, n do
		local s = (0.4 + math.random() * 0.9) * k
		local p = part(Enum.PartType.Block, Vector3.new(s, s, s), i % 2 == 1 and ROCK or ROCK2, 0)
		p.Position = pos + Vector3.new(0, 0.5 * k, 0)
		local a = math.random() * math.pi * 2
		add({kind = "rock", p = p, life = 1.6, floor = pos.Y + 0.3 * k, g = 60 * k,
			v = Vector3.new(math.cos(a) * speed * math.random(), speed * (0.8 + math.random()), math.sin(a) * speed * math.random()) * k,
			spin = Vector3.new(math.random() * 10, math.random() * 10, 0)})
	end
end
-- a flat ring of RING_SEGS neon blocks + a see-through wall cylinder
local function ring(pos, r0, r1, life, color, h, k)
	local segs = {}
	for i = 1, RING_SEGS do
		segs[i] = part(Enum.PartType.Block, Vector3.new(1, 0.12, 1), color, 0.1, Enum.Material.Neon)
	end
	add({kind = "ring", segs = segs, pos = pos + Vector3.new(0, (h or 0.15) * k, 0), r0 = r0 * k, r1 = r1 * k, life = life})
	local wall = part(Enum.PartType.Cylinder, Vector3.new(1, 1, 1), color, 0.65, Enum.Material.Neon)
	add({kind = "wall", p = wall, pos = pos, r0 = r0 * k, r1 = r1 * k, life = life * 0.8, k = k})
end
local function cracks(pos, n, len, coneDir, coneWidth, k)
	local base = math.atan2(coneDir.X, coneDir.Z)
	for _ = 1, n do
		local ang = base + (math.random() - 0.5) * coneWidth
		local p0 = pos
		for s = 1, 3 do
			local L = len * (0.4 + math.random() * 0.4) / s * k
			local dir = Vector3.new(math.sin(ang), 0, math.cos(ang))
			local w = (0.45 / s + 0.15) * k
			local c = part(Enum.PartType.Block, Vector3.new(w, 0.08, L), CRACK, 1)
			local mid = groundAt(p0 + dir * (L / 2))
			c.CFrame = CFrame.lookAt(mid + Vector3.new(0, 0.05, 0), mid + Vector3.new(0, 0.05, 0) + dir)
			add({kind = "crack", p = c, life = 2.4, delay = (s - 1) * 0.04})
			p0 += dir * L
			ang += (math.random() - 0.5) * 0.9
		end
	end
end
local function flash(pos, size, k)
	local p = part(Enum.PartType.Ball, Vector3.new(1, 1, 1), Color3.new(1, 1, 1), 0.1, Enum.Material.Neon)
	p.Position = pos + Vector3.new(0, k, 0)
	add({kind = "flash", p = p, size = size * k, life = 0.22})
end
local function claws(from, dir, k)
	for i = 1, 3 do
		local p = part(Enum.PartType.Block, Vector3.new(0.25 * k, 0.25 * k, 6 * k), STREAK, 1, Enum.Material.Neon)
		local at = from + Vector3.new(0, (2 + (i - 1) * 1.1) * k * 0.5, 0)
		p.CFrame = CFrame.lookAt(at, at + dir) * CFrame.Angles(-0.6, (i - 2) * 0.1, 0)
		add({kind = "streak", p = p, life = 0.3, delay = (i - 1) * 0.03, len = 6 * k})
	end
end
local function pop(model, text, big)
	local root = model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	if not root then return end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(big and 260 or 160, big and 60 or 40)
	bb.StudsOffsetWorldSpace = Vector3.new(0, model:GetExtentsSize().Y * 0.6 + 2, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = root
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = text
	l.TextColor3 = big and GLOW or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	l.Parent = bb
	bb.Parent = folder
	add({kind = "pop", bb = bb, l = l, life = 1, y0 = bb.StudsOffsetWorldSpace.Y})
end

-- camera shake (+ hit-stop for the owner)
local shake, holdCam, holdCF, fovKick, fovBase = 0, 0, nil, 0, nil
local function shakeAt(pos, amount)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if r and (r.Position - pos).Magnitude > SHAKE_RANGE then return end
	shake = math.max(shake, amount)
end
RunService:BindToRenderStep("TenoFXCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	if holdCam > 0 and holdCF then
		holdCam -= dt
		cam.CFrame = holdCF
		return
	end
	if shake > 0.01 then
		local s = shake * 0.6
		cam.CFrame *= CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
			* CFrame.Angles((math.random() - 0.5) * s * 0.02, (math.random() - 0.5) * s * 0.02, 0)
		shake *= math.max(0, 1 - dt * 6)
	else
		shake = 0
	end
	if fovBase then
		if fovKick > 0.05 then
			cam.FieldOfView = fovBase - fovKick
			fovKick *= math.max(0, 1 - dt * 8)
		else
			cam.FieldOfView, fovBase, fovKick = fovBase, nil, 0
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	for i = #fx, 1, -1 do
		local f = fx[i]
		local alive = true
		if f.delay and f.delay > 0 then
			f.delay -= dt
		else
			f.t += dt
			local u = f.t / f.life
			if u >= 1 then
				alive = false
			elseif f.kind == "dust" then
				f.p.Position += f.v * dt
				f.v *= math.max(0, 1 - dt * 2.2)
				local d = f.d * (1 + u * 1.8)
				f.p.Size = Vector3.new(d, d, d)
				f.p.Transparency = 0.15 + 0.85 * u
			elseif f.kind == "rock" then
				f.v -= Vector3.new(0, f.g * dt, 0)
				local p = f.p.Position + f.v * dt
				if p.Y < f.floor then
					p = Vector3.new(p.X, f.floor, p.Z)
					f.v = Vector3.new(f.v.X * 0.4, math.abs(f.v.Y) * 0.12, f.v.Z * 0.4)
				end
				f.p.CFrame = CFrame.new(p) * (f.p.CFrame - f.p.Position) * CFrame.Angles(f.spin.X * dt, f.spin.Y * dt, 0)
				if u > 0.75 then f.p.Transparency = (u - 0.75) / 0.25 end
			elseif f.kind == "ring" then
				local r = f.r0 + (f.r1 - f.r0) * (1 - (1 - u) ^ 3)
				local seg = 2 * math.pi * r / RING_SEGS * 1.05
				for j, s in ipairs(f.segs) do
					local a = (j - 1) / RING_SEGS * 2 * math.pi
					local at = f.pos + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
					s.Size = Vector3.new(math.max(0.3, r * 0.08), 0.12, seg)
					s.CFrame = CFrame.lookAt(at, at + Vector3.new(-math.sin(a), 0, math.cos(a)))
					s.Transparency = 0.1 + 0.9 * u
				end
			elseif f.kind == "wall" then
				local r = f.r0 + (f.r1 - f.r0) * (1 - (1 - u) ^ 3)
				local h = (6 * (1 - u) + 0.5) * f.k
				f.p.Size = Vector3.new(h, r * 2, r * 2)
				f.p.CFrame = CFrame.new(f.pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
				f.p.Transparency = 1 - 0.35 * (1 - u)
			elseif f.kind == "crack" then
				f.p.Transparency = u < 0.7 and 0 or (u - 0.7) / 0.3
			elseif f.kind == "flash" then
				local s = f.size * (0.4 + u) * 2
				f.p.Size = Vector3.new(s, s, s)
				f.p.Transparency = 0.1 + 0.9 * u
			elseif f.kind == "streak" then
				f.p.Transparency = u
				f.p.Size = Vector3.new(f.p.Size.X, f.p.Size.Y, f.len * (0.4 + u))
			elseif f.kind == "rake" then -- v1.3: grow in over the first 1/6, then fade
				local g = math.min(1, u * 6)
				f.p.Size = Vector3.new(f.w, f.len * g, f.w)
				f.p.CFrame = f.cf
				f.p.Transparency = u < 1 / 6 and 0 or (u - 1 / 6) / (5 / 6)
			elseif f.kind == "hl" then -- v1.3: white, then red
				if f.h.Parent then
					f.h.FillColor = (u * f.life) < 0.08 and Color3.new(1, 1, 1) or RAKE
					f.h.FillTransparency = 0.35 + 0.65 * u
				end
			elseif f.kind == "pop" then
				f.bb.StudsOffsetWorldSpace = Vector3.new(0, f.y0 + u * 5, 0)
				local tr = u < 0.7 and 0 or (u - 0.7) / 0.3
				f.l.TextTransparency, f.l.TextStrokeTransparency = tr, 0.2 + 0.8 * tr
			end
		end
		if not alive then
			if f.p then f.p:Destroy() end
			if f.segs then for _, s in ipairs(f.segs) do s:Destroy() end end
			if f.bb then f.bb:Destroy() end
			if f.h then f.h:Destroy() end -- v1.3
			table.remove(fx, i)
		end
	end
end)

-- per-teno -----------------------------------------------------------------------------------------------------------------
local function jointPos(char, name)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("Motor6D") and d.Name == name and d.Part0 then return (d.Part0.CFrame * d.C0).Position end
	end
	return nil
end
local function scaleK(char) return char:GetScale() / 2 end
local function findModel(name)
	local pl = Players:FindFirstChild(name)
	if pl and pl:IsA("Player") and pl.Character then return pl.Character end
	local isl = workspace:FindFirstChild("DinoIsland")
	local bots = isl and isl:FindFirstChild("Bots")
	return bots and bots:FindFirstChild(name) or nil
end
local function pops(list, text, big)
	if typeof(list) ~= "string" or list == "" then return end
	for name in string.gmatch(list, "[^|]+") do
		local m = findModel(name)
		if m then
			local blocked = (tonumber(m:GetAttribute("EnergyShieldUntil")) or 0) > now()
			pop(m, blocked and "BLOCKED" or text, big)
		end
	end
end

-- v1.3: three thick claw bars across each hit target's side facing the teno + a white / red Highlight
local function rakeMarks(char, list)
	if typeof(list) ~= "string" or list == "" then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	for name in string.gmatch(list, "[^|]+") do
		local m = findModel(name)
		local mr = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
		if mr then
			local cf, size = m:GetBoundingBox()
			local to = Vector3.new(root.Position.X - cf.Position.X, 0, root.Position.Z - cf.Position.Z)
			to = to.Magnitude > 1e-3 and to.Unit or Vector3.xAxis
			local half = math.min(size.X, size.Z) * 0.5 * 0.6
			if script:GetAttribute("TenoFXRakeSurfaceEnabled") ~= false then -- where the line toward the teno leaves the box
				local d = cf:VectorToObjectSpace(to)
				local ex = math.huge
				for _, ax in ipairs({{d.X, size.X}, {d.Y, size.Y}, {d.Z, size.Z}}) do
					if math.abs(ax[1]) > 1e-3 then ex = math.min(ex, ax[2] * 0.5 / math.abs(ax[1])) end
				end
				if ex < math.huge then half = ex * 0.9 end
			end
			local face = cf.Position + to * half + Vector3.new(0, size.Y * 0.08, 0)
			local across = Vector3.yAxis:Cross(to).Unit
			for i = 1, 3 do
				local at = face + across * ((i - 2) * 1.4 * k)
				local bcf = CFrame.lookAt(at, at + to) * CFrame.Angles(0, 0, 0.6)
				local p = part(Enum.PartType.Block, Vector3.new(0.45 * k, 0.1, 0.45 * k), RAKE, 1, Enum.Material.Neon) -- shown by the step
				p.CFrame = bcf
				add({kind = "rake", p = p, cf = bcf, w = 0.45 * k, len = 7 * k, life = RAKE_TIME, delay = (i - 1) * 0.02})
			end
			local h = Instance.new("Highlight")
			h.FillColor, h.FillTransparency, h.OutlineTransparency = Color3.new(1, 1, 1), 0.35, 1
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Adornee = m
			h.Parent = folder
			add({kind = "hl", h = h, life = 0.25})
		end
	end
	note("rake")
end

local function scratchFX(char)
	if not on() or not char.Parent then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
	local arm = "ArmR"
	if rakeOn() then -- v1.3: the scratching arm
		local a = char:GetAttribute("TenoScratchArm")
		if char == player.Character and char:GetAttribute("TenoScratchAlternate") == true and char:GetAttribute("TenoLocalState") == "scratch" then
			local la, sa = tonumber(char:GetAttribute("TenoLocalAt")) or 0, tonumber(char:GetAttribute("TenoScratchAt")) or 0
			if la > sa + 0.05 then a = (a == "L") and "R" or "L" end
		end
		if a == "L" then arm = "ArmL" end
	end
	local claw = jointPos(char, arm) or (root.Position + fwd * 4.7 * k * 2)
	claws(claw + fwd * 2 * k, fwd, k)
	shakeAt(claw, 0.25)
	note("scratch")
end

local function slamFX(char, owner)
	if not on() or not char.Parent then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	local back = -Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	back = back.Magnitude > 1e-3 and back.Unit or -Vector3.zAxis
	local tp = jointPos(char, "Tail4") or (root.Position + back * 15 * k)
	local point = groundAt(tp)
	flash(point, 7, k)
	ring(point, 2, 24, 0.7, WAVE, 0.15, k)
	ring(point, 1, 16, 0.9, GLOW, 0.25, k)
	dust(point, 26, 18, 7, 1.8, k)
	rocks(point, 18, 26, k)
	cracks(point, 9, 14, back, 3.4, k)
	if owner then
		local cam = workspace.CurrentCamera
		holdCF, holdCam = cam and cam.CFrame or nil, 0.09
		if cam and not fovBase then fovBase = cam.FieldOfView end
		fovKick = 6
		shake = math.max(shake, 1.3)
	else
		shakeAt(point, 1.3)
	end
	note("slam")
end

local function landFX(char)
	if not on() or not char.Parent then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
	local point = groundAt(root.Position + fwd * 2 * k)
	ring(point, 2, 14, 0.55, WAVE, 0.15, k)
	dust(point, 16, 10, 3, 1.5, k)
	rocks(point, 6, 14, k)
	shakeAt(point, 0.8)
	note("land")
end

local function launchFX(char)
	if not on() or not char.Parent then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	local back = -Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	back = back.Magnitude > 1e-3 and back.Unit or -Vector3.zAxis
	dust(groundAt(root.Position + back * 4 * k), 8, 7, 3, 1.3, k)
	note("launch")
end

-- hold glow
local glows = {} -- [char] = {hl = {Highlight...}, ring = {segs}}
local function clearGlow(char)
	local g = glows[char]
	if not g then return end
	for _, h in ipairs(g.hl) do h:Destroy() end
	for _, s in ipairs(g.segs) do s:Destroy() end
	glows[char] = nil
end
local function glowStep(char, owner)
	local st = char:GetAttribute("TenoPoseState")
	if st ~= "hold" or not on() then
		clearGlow(char)
		return
	end
	local start = owner and tonumber(char:GetAttribute("TenoLocalAt")) or tonumber(char:GetAttribute("TenoHoldSince"))
	if not start then return clearGlow(char) end
	local held = now() - start
	local holdMin = tonumber(char:GetAttribute("TenoSlamHoldMin")) or 0.22
	local g = math.clamp((held - holdMin) / 0.5, 0, 1)
	local gl = glows[char]
	if not gl then
		gl = {hl = {}, segs = {}}
		for i = 1, 5 do
			local seg = char:FindFirstChild("Tail" .. i)
			if seg then
				local h = Instance.new("Highlight")
				h.Name = "TenoTailGlow"
				h.Adornee = seg
				h.FillColor = GLOW
				h.OutlineTransparency = 1
				h.FillTransparency = 1
				h.DepthMode = Enum.HighlightDepthMode.Occluded
				h.Parent = folder
				table.insert(gl.hl, h)
			end
		end
		for i = 1, RING_SEGS do
			table.insert(gl.segs, part(Enum.PartType.Block, Vector3.new(1, 0.1, 1), GLOW, 1, Enum.Material.Neon))
		end
		glows[char] = gl
	end
	local t = os.clock()
	for _, h in ipairs(gl.hl) do h.FillTransparency = 1 - g * (0.55 + 0.225 * math.sin(t * 18)) end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local k = scaleK(char)
	local c = groundAt(root.Position) + Vector3.new(0, 0.2 * k, 0)
	local r = (6 + g * 6 + math.sin(t * 10) * 0.6) * k
	local seg = 2 * math.pi * r / RING_SEGS * 1.05
	for j, s in ipairs(gl.segs) do
		local a = (j - 1) / RING_SEGS * 2 * math.pi
		local at = c + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		s.Size = Vector3.new(0.5 * k, 0.1, seg)
		s.CFrame = CFrame.lookAt(at, at + Vector3.new(-math.sin(a), 0, math.cos(a)))
		s.Transparency = script:GetAttribute("TenoFXHoldRingEnabled") == true and 1 - 0.8 * g or 1 -- v1.2: no ring by default
	end
end

local clawOwnsScratchHit = nil -- v1.5: set by the v1.5 block (the scratch hit pops skip a Claw Slam hit)
local watched = setmetatable({}, {__mode = "k"})
local function watch(char, pl)
	if watched[char] then return end
	watched[char] = true
	local owner = pl == player
	local conns = {}
	local function c(sig, fn) table.insert(conns, sig:Connect(fn)) end
	local function isTeno() return char:GetAttribute("TenoAttackEnabled") == true end
	local function slamDrop() return math.max(0, tonumber(char:GetAttribute("TenoSlamDropTime")) or 0.13) end
	if owner then
		c(char:GetAttributeChangedSignal("TenoLocalState"), function()
			if not isTeno() then return end
			local st = char:GetAttribute("TenoLocalState")
			local at = char:GetAttribute("TenoLocalAt")
			if st == "scratch" then
				task.delay(0.17, function()
					if char:GetAttribute("TenoLocalState") == "scratch" and char:GetAttribute("TenoLocalAt") == at then scratchFX(char) end
				end)
			elseif st == "slam" then
				task.delay(slamDrop(), function()
					if char:GetAttribute("TenoLocalState") == "slam" and char:GetAttribute("TenoLocalAt") == at then slamFX(char, true) end
				end)
			end
		end)
	else
		c(char:GetAttributeChangedSignal("TenoScratchAt"), function()
			if not isTeno() then return end
			local at = tonumber(char:GetAttribute("TenoScratchAt")) or 0
			task.delay(math.clamp(at + 0.17 - now(), 0, 0.17), function() scratchFX(char) end)
		end)
		c(char:GetAttributeChangedSignal("TenoSlamAt"), function()
			if not isTeno() then return end
			local at = tonumber(char:GetAttribute("TenoSlamAt")) or 0
			task.delay(math.clamp(at + slamDrop() - now(), 0, slamDrop()), function() slamFX(char, false) end)
		end)
	end
	c(char:GetAttributeChangedSignal("TenoScratchHitAt"), function()
		if not on() or not isTeno() then return end
		if clawOwnsScratchHit and clawOwnsScratchHit(char) then return end -- v1.5: the Claw Slam draws its own hit
		local d = math.floor((tonumber(char:GetAttribute("TenoScratchDamage")) or 8) + 0.5)
		pops(char:GetAttribute("TenoScratchTargets"), "-" .. d, false)
		if rakeOn() then rakeMarks(char, char:GetAttribute("TenoScratchTargets")) end -- v1.3
	end)
	c(char:GetAttributeChangedSignal("TenoSlamImpactAt"), function()
		if not on() or not isTeno() then return end
		local d = math.floor((tonumber(char:GetAttribute("TenoSlamDamage")) or 40) + 0.5)
		pops(char:GetAttribute("TenoSlamTargets"), "-" .. d, true)
		pops(char:GetAttribute("TenoSlamBuckedNames"), "-" .. d .. " BUCKED OFF", true)
	end)
	local lastJump = "none"
	c(char:GetAttributeChangedSignal("JumpState"), function()
		if not isTeno() then return end
		local js = char:GetAttribute("JumpState")
		if script:GetAttribute("TenoFXLeapEnabled") ~= true then lastJump = js return end -- v1.1: no jump effects
		if (js == "push" or js == "rise") and lastJump == "crouch" then launchFX(char) end
		if js == "land" and lastJump ~= "land" then landFX(char) end
		lastJump = js
	end)
	c(RunService.Heartbeat, function()
		if isTeno() then glowStep(char, owner) elseif glows[char] then clearGlow(char) end
	end)
	char.AncestryChanged:Connect(function(_, parent)
		if parent then return end
		clearGlow(char)
		for _, cn in ipairs(conns) do cn:Disconnect() end
	end)
end
local function onPlayer(pl)
	pl.CharacterAdded:Connect(function(ch) watch(ch, pl) end)
	if pl.Character then watch(pl.Character, pl) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, pl in ipairs(Players:GetPlayers()) do onPlayer(pl) end
if BC then BC.watch(script, onPlayer) end -- v1.4 filler bots

-- v1.5 Teno Bruiser v1.0: the Claw Slam effects (MDA-627, ADR-017, plan docs/plans/TENO_BRUISER_v1.0.md Task 5; mockup
--   docs/mockups/teno_bruiser_v0.2 clip A2, scripts/b_A2.py; sizes are the clip's studs at scale 2 x k, k = scale / 2).
--   While script attribute TenoClawSlamFxEnabled ~= false (default true, read each event), TenoFXEnabled ~= false and the
--   character's TenoClawSlamEnabled == true:
--   * clock: your own teno TenoLocalState "claw" at TenoLocalAt (TenoAttackTest 1.7); others and bots TenoClawSlamAt
--     (TenoAttackServer 1.13). W / S = TenoClawSlamWindup (0.22) / TenoClawSlamTime (0.14).
--   * streaks: a Trail on each of the 6 claw parts (ArmL_hoof1..3, ArmR_hoof1..3; made once per character, this client
--     only), on from W x 0.55 to W + S + 0.04 s after the clock: the middle claw FFF5E0 0.5 x k wide, the side claws F9B248
--     0.35 x k; lifetime 0.15 s, fading out, facing the camera.
--   * impact: your own teno at W + S on the local clock (still "claw" at the same TenoLocalAt), at the ground under
--     root + flat facing x TenoClawSlamAhead (4) x scale; others' at TenoClawSlamHitAt, at TenoClawSlamLand (the server's
--     ground point). 2 x 3 gouges (3A2A1C, 0.26 x 0.06 x 4.2 x k, at +-1.7 x k sideways, +-0.6 x k apart, 6 degrees
--     outward, on the ground; solid 1.3 s, fade 0.6 s) with a Neon FFCC73 strip on each (0.12 x k wide, 0.6 s), a thin
--     FFD980 ring 0.5 -> 7 x k over 0.5 s, 10 dust puffs, 8 sparks; camera shake 0.35 (yours: always; others: within
--     SHAKE_RANGE).
--   * pops: "-N" (N = TenoClawSlamDamage) over each TenoClawSlamTargets name at TenoClawSlamHitAt ("BLOCKED" behind an Energy
--     Shield). The scratch hit pops / rake marks skip a hit that belongs to a Claw Slam (TenoClawSlamAt > TenoScratchAt; the
--     server writes TenoScratchHitAt for the tutorial too).
--   Off (the switch false or TenoClawSlamEnabled not true): nothing here; 1.4 unchanged.
--   Diagnostics: TenoFXLast "claw" / "clawhit" (+ TenoFXEvents).
if script:GetAttribute("TenoClawSlamFxEnabled") == nil then script:SetAttribute("TenoClawSlamFxEnabled", true) end
script:SetAttribute("TenoFXVersion", VERSION)
do
	local CL_MID, CL_SIDE = Color3.fromHex("FFF5E0"), Color3.fromHex("F9B248")
	local GOUGE, GOUGE_GLOW, CL_RING = Color3.fromHex("3A2A1C"), Color3.fromHex("FFCC73"), Color3.fromHex("FFD980")
	local function clawOn(char)
		return on() and script:GetAttribute("TenoClawSlamFxEnabled") ~= false and char:GetAttribute("TenoClawSlamEnabled") == true
	end
	local function an(char, k, d) local v = tonumber(char:GetAttribute(k)) return v and math.max(0, v) or d end
	clawOwnsScratchHit = function(char)
		if not clawOn(char) then return false end
		return (tonumber(char:GetAttribute("TenoClawSlamAt")) or 0) > (tonumber(char:GetAttribute("TenoScratchAt")) or 0)
	end
	local trails = setmetatable({}, {__mode = "k"}) -- [char] = {Trail...}
	local function trailsOf(char)
		local list = trails[char]
		if list and #list > 0 and list[1].Parent then return list end
		list = {}
		local root = char:FindFirstChild("HumanoidRootPart")
		local k = scaleK(char)
		for _, side in ipairs({"L", "R"}) do
			for i = 1, 3 do
				local hoof = char:FindFirstChild("Arm" .. side .. "_hoof" .. i, true)
				if hoof and hoof:IsA("BasePart") then
					local w = (i == 2 and 0.5 or 0.35) * k
					local across = root and hoof.CFrame:VectorToObjectSpace(root.CFrame.RightVector) or Vector3.xAxis
					local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
					a0.Name, a1.Name = "TenoClawTrail0", "TenoClawTrail1"
					a0.Position, a1.Position = -across * w / 2, across * w / 2
					a0.Parent, a1.Parent = hoof, hoof
					local tr = Instance.new("Trail")
					tr.Name = "TenoClawTrail"
					tr.Attachment0, tr.Attachment1 = a0, a1
					tr.Color = ColorSequence.new(i == 2 and CL_MID or CL_SIDE)
					tr.Transparency = NumberSequence.new(0, 1)
					tr.Lifetime = 0.15
					tr.LightEmission, tr.LightInfluence = 1, 0
					tr.FaceCamera = true
					tr.Enabled = false
					tr.Parent = hoof
					table.insert(list, tr)
				end
			end
		end
		trails[char] = list
		return list
	end
	local function setTrails(char, v)
		for _, tr in ipairs(trailsOf(char)) do
			if tr.Parent then
				tr.Enabled = v
				if v then pcall(function() tr:Clear() end) end
			end
		end
	end
	local function streaks(char, at, valid) -- at: the clock's start (server time)
		local W, S = an(char, "TenoClawSlamWindup", 0.22), an(char, "TenoClawSlamTime", 0.14)
		local t0, t1 = at + W * 0.55, at + W + S + 0.04
		task.delay(math.max(0, t0 - now()), function()
			if not char.Parent or not valid() or now() > t1 then return end
			setTrails(char, true)
			task.delay(math.max(0, t1 - now()), function() if char.Parent then setTrails(char, false) end end)
		end)
		note("claw")
	end
	local function strip(at, fwd, w, len, color, life, material, y)
		local p = part(Enum.PartType.Block, Vector3.new(w, 0.06, len), color, 1, material)
		p.CFrame = CFrame.lookAt(at + Vector3.new(0, y, 0), at + Vector3.new(0, y, 0) + fwd)
		add({kind = "crack", p = p, life = life}) -- solid, then fades over the last 30 %
	end
	local function impact(char, point, owner)
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root or not clawOn(char) then return end
		local k = scaleK(char)
		local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
		local right = Vector3.new(-fwd.Z, 0, fwd.X)
		for _, side in ipairs({1, -1}) do
			local yaw = CFrame.Angles(0, math.rad(6) * side, 0)
			local dir = (yaw:VectorToWorldSpace(fwd)) -- 6 degrees outward
			for _, dx in ipairs({-0.6, 0, 0.6}) do
				local at = groundAt(point + right * ((1.7 * side + dx) * k))
				strip(at, dir, 0.26 * k, 4.2 * k, GOUGE, 1.9, Enum.Material.SmoothPlastic, 0.03)
				strip(at, dir, 0.12 * k, 4.2 * k, GOUGE_GLOW, 0.6, Enum.Material.Neon, 0.06)
			end
		end
		local segs = {}
		for i = 1, RING_SEGS do segs[i] = part(Enum.PartType.Block, Vector3.new(1, 0.12, 1), CL_RING, 0.1, Enum.Material.Neon) end
		add({kind = "ring", segs = segs, pos = point + Vector3.new(0, 0.1 * k, 0), r0 = 0.5 * k, r1 = 7 * k, life = 0.5})
		dust(point, 10, 6, 2, 1.0, k)
		for _ = 1, 8 do
			local sz = 0.25 * k
			local p = part(Enum.PartType.Block, Vector3.new(sz, sz, sz), GOUGE_GLOW, 0, Enum.Material.Neon)
			p.Position = point + right * ((math.random() * 4 - 2) * k) + Vector3.new(0, 0.4 * k, 0)
			add({kind = "rock", p = p, life = 0.5, floor = point.Y + 0.1 * k, g = 60 * k,
				v = (right * (math.random() * 12 - 6) + fwd * (2 + math.random() * 7) + Vector3.new(0, 4 + math.random() * 6, 0)) * k,
				spin = Vector3.new(math.random() * 10, math.random() * 10, 0)})
		end
		if owner then shake = math.max(shake, 0.35) else shakeAt(point, 0.35) end
		note("clawhit")
	end
	local cwatched = setmetatable({}, {__mode = "k"})
	local function cwatch(char, pl)
		if not char or cwatched[char] then return end
		cwatched[char] = true
		local owner = pl == player
		local conns = {}
		local function c(sig, fn) table.insert(conns, sig:Connect(fn)) end
		if owner then
			c(char:GetAttributeChangedSignal("TenoLocalState"), function()
				if not clawOn(char) or char:GetAttribute("TenoLocalState") ~= "claw" then return end
				local at = tonumber(char:GetAttribute("TenoLocalAt"))
				if not at then return end
				local function same() return char:GetAttribute("TenoLocalState") == "claw" and char:GetAttribute("TenoLocalAt") == at end
				streaks(char, at, same)
				local hitIn = an(char, "TenoClawSlamWindup", 0.22) + an(char, "TenoClawSlamTime", 0.14)
				task.delay(math.max(0, at + hitIn - now()), function()
					if not char.Parent or not same() then return end
					local root = char:FindFirstChild("HumanoidRootPart")
					if not root then return end
					local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
					fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
					impact(char, groundAt(root.Position + fwd * an(char, "TenoClawSlamAhead", 4) * char:GetScale()), true)
				end)
			end)
		else
			c(char:GetAttributeChangedSignal("TenoClawSlamAt"), function()
				if not clawOn(char) then return end
				local at = tonumber(char:GetAttribute("TenoClawSlamAt")) or 0
				streaks(char, at, function() return char:GetAttribute("TenoClawSlamAt") == at end)
			end)
		end
		c(char:GetAttributeChangedSignal("TenoClawSlamHitAt"), function()
			if not clawOn(char) then return end
			if not owner then
				local land = char:GetAttribute("TenoClawSlamLand")
				if typeof(land) == "Vector3" then impact(char, land, false) end
			end
			local d = math.floor(an(char, "TenoClawSlamDamage", 14) + 0.5)
			pops(char:GetAttribute("TenoClawSlamTargets"), "-" .. d, false)
		end)
		char.AncestryChanged:Connect(function(_, parent)
			if parent then return end
			for _, cn in ipairs(conns) do cn:Disconnect() end
		end)
	end
	local function cPlayer(pl)
		if pl.CharacterAdded then pl.CharacterAdded:Connect(function(ch) cwatch(ch, pl) end) end
		if pl.Character then cwatch(pl.Character, pl) end
	end
	Players.PlayerAdded:Connect(cPlayer)
	for _, pl in ipairs(Players:GetPlayers()) do cPlayer(pl) end
	if BC then BC.watch(script, cPlayer) end
end
