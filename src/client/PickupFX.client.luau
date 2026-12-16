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
-- Switch: script attribute PickupFXEnabled (default true, read at each take). Diagnostic: script PickupFXPlayed (count).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local VERSION = "1.0"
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

local function onTake(char)
	if script:GetAttribute("PickupFXEnabled") == false then return end
	local kind = char:GetAttribute("PickupLastKind")
	local c = COLOURS[kind]
	local root = char:FindFirstChild("HumanoidRootPart")
	if not (c and root) then return end
	script:SetAttribute("PickupFXPlayed", (script:GetAttribute("PickupFXPlayed") or 0) + 1)
	burst(char, root, c)
	stopAura(char)
	local stop, untilT
	if kind == "speed" then
		untilT = tonumber(char:GetAttribute("PickupSpeedUntil")) or now()
		stop = speedAura(char, root, c, untilT)
	elseif kind == "shield" then
		untilT = tonumber(char:GetAttribute("PickupShieldUntil")) or now()
		stop = shieldAura(char, c)
	else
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
