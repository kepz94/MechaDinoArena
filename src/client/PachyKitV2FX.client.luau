-- PachyKitV2FX v1.0 (Mecha Dino Arena) — Pachy Kit v1.0 pass 2: the effects on the new part looks (LocalScript,
-- StarterPlayerScripts). Kepu 2026-12-04 21:54 "Next pachy" -> mockup docs/mockups/pachy_kit_v1.0 -> 22:55 "Looks good,
-- let's build it" -> 2026-12-07 15:03 "Okay move forward". Same approach as RaptorKitV2FX 1.1.
-- Additive and client only: draws on every client, for every character whose part models carry PachyKitV2Server 1.1's
-- "KitV2_<key>" containers (and every Workspace.MedStations "MedPad" with its kit pad). Nothing here changes game state;
-- it reads the replicated attributes the part servers already write. Kit joints (Weld KitJoint_<rig>, attribute
-- KitRestC0) are moved on this client only; kit piece colours go back to their KitBaseColor. The part servers' own
-- effects (HookFX claw and cable, the visor wall, the ink glob, the tether chain and landing ring, the blood spray, the
-- Med-Station deploy, heal waves and +N) are unchanged; this script animates the kit pieces around them.
--   hook    three amber pips on the gauntlet are a ready meter (HookReadyAt / HookCooldown, the filling one blinks), the
--           strip dims while recharging; HookLaunchAt: the claws snap open, an amber muzzle flash and sparks at the bore, the
--           claw head is hidden while the shot runs (HookFX draws the flying claw) and closes back in after HookBusyUntil;
--           HookContactAt .. HookSmashAt: the winch drum spins; HookSmashAt: a flash, a shock ring and dust at the target.
--   legs    the piston rods compress in the leap crouch and punch out at the push (JumpStartedAt / JumpPredictedAt,
--           JumpWindup), again at the double jump (JumpDoubleAt / JumpDoublePredictedAt) and squash at touchdown; the heel
--           vents flare and fire a dust ring at the push, a bigger white shock ring at the double jump; the knees vent steam
--           at touchdown.
--   servo   the coils heat from amber to white-hot through the squat (ServoDashStartedAt .. ServoDashBlastAt), stay hot and
--           flicker through the dash (.. ServoDashUntil) with speed lines, then cool over 1.2 s; the bell glows go
--           white-hot in the dash; ServoDashBlastAt: a ground shockwave and dust; at the end steam puffs off the fins.
--   visor   VisorStartedAt: the lenses flare and the prong tips flash (cyan sparks); while VisorUntil > now the lenses and
--           the bridge slit pulse bright; while recharging (VisorReadyAt) they are dim.
--   ink     two pump strokes from InkStartedAt to InkFireAt (the pump slides, the valve glows), the gauge needle climbs
--           with the pressure; InkFireAt: a violet flash at the bore, the glow ring flares, black droplets, the needle
--           drops and the tank's ink level falls, refilling by InkReadyAt. A dino with a fresh InkedAt drips ink from its
--           head until InkedUntil.
--   tether  TetherStartedAt: the mortar recoils, a yellow muzzle flash and smoke; the loaded spike is hidden until
--           TetherReadyAt (it pops back in); the chain drums spin while the chain is out (to TetherLandAt + 3.6 s); three
--           yellow lights are a ready meter.
--   blood   the kit vials show the Blood Rush charges (vial 1 = left, 2 = right, full while HeadbuttSacrifices < i): a
--           fresh HeadbuttSacrificeAt drains that vial from the tip in 0.3 s (red mist at its nozzle, a red surge ring and
--           sparks at the feet); back at 0 both refill in 0.6 s. The collar's monitor line beats (fast after a sacrifice).
--   med     cradle on the back: the four clamps swing open while the pad is away (MedDroppedAt .. MedReadyAt) and close
--           when it is back; the side lights pulse green when ready and dim while recharging. Pad on the ground: the core
--           lifts and bobs, the ring and the cross pulse once a second, a faint dome over the heal circle (radius read
--           from the pad's dashed edge) and green crosses rise from the core every second.
-- Characters farther than DRAW_DIST (260) studs from the camera are skipped.
-- Switches (script attributes): PachyKitFXEnabled (default true; false = nothing drawn, joints / colours restored),
--   PachyKitFX<Key>Enabled for Hook, Legs, Servo, Visor, Ink, Tether, Blood, Med (default true).
-- Diagnostics (LocalPlayer attributes, this client): PachyKitFXVersion, PachyKitFXChars (kit characters tracked),
--   PachyKitFXEvents (effects started), PachyKitFXLast ("<key>:<event>"), PachyKitFXPads (ground pads drawn).
-- v1.1 (MDA-650; Kepu 2026-12-11 05:05 recording: a filler Pachy "floating up and down through the map as it's walking towards
--   me"). Measured in Play (2026-12-11): an Ink Pachy filler bot sank on the client up to 8 studs under the ground in runs of
--   about 1 s and snapped back up, while the server kept it on the ground (server min gap -1.2, client -7.9); with
--   PachyKitFXInkEnabled false 0 of 136 samples sank, with Hook / Servo / Legs off it still sank. Cause: fluidSet set the
--   IK_InkFluid piece's CFrame; the piece is held by a WeldConstraint to KitGroup_IK_Level, so the whole welded dino moved
--   with it on this client, a little more every frame while the ink level was under full (InkFireAt .. InkReadyAt, 11 s per
--   shot). The Blood Rush vials (BR_BloodFluidL / R) use the same fluidSet. Fix: placeFluid lets the WeldConstraint go,
--   places the piece and welds it again at the new offset. Switch: script attribute PachyKitFXFluidWeldEnabled (default
--   true, read per call; false = 1.0). Diagnostic: LocalPlayer attribute PachyKitFXFluidWeldMoves (pieces placed this way,
--   written at most once a second).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 fluid pieces move on their own weld, not the whole dino
local player = Players.LocalPlayer
player:SetAttribute("PachyKitFXVersion", VERSION)
if script:GetAttribute("PachyKitFXEnabled") == nil then script:SetAttribute("PachyKitFXEnabled", true) end
if script:GetAttribute("PachyKitFXFluidWeldEnabled") == nil then script:SetAttribute("PachyKitFXFluidWeldEnabled", true) end -- v1.1
local KEYS = {"Hook", "Legs", "Servo", "Visor", "Ink", "Tether", "Blood", "Med"}
for _, k in ipairs(KEYS) do
	if script:GetAttribute("PachyKitFX" .. k .. "Enabled") == nil then script:SetAttribute("PachyKitFX" .. k .. "Enabled", true) end
end
local function on(key)
	return script:GetAttribute("PachyKitFXEnabled") ~= false and script:GetAttribute("PachyKitFX" .. key .. "Enabled") ~= false
end

local DRAW_DIST = 260
local MODEL_OF = {hook = "Mecha_HookArm", legs = "Mecha_Legs", servo = "Mecha_ServoDash", visor = "Mecha_DomeVisor",
	ink = "Mecha_InkTank", tether = "Mecha_TetherLauncher", blood = "Mecha_BloodVials", med = "Mecha_MedCradle"}

local C = {
	white = Color3.fromRGB(255, 255, 255), hot = Color3.fromRGB(255, 244, 214), amber = Color3.fromRGB(255, 178, 60),
	orange = Color3.fromRGB(255, 138, 42), dust = Color3.fromRGB(196, 180, 150), steam = Color3.fromRGB(232, 236, 240),
	off = Color3.fromRGB(90, 62, 26), cyan = Color3.fromRGB(95, 227, 255), cyanCore = Color3.fromRGB(214, 250, 255),
	cyanDim = Color3.fromRGB(30, 78, 92), violet = Color3.fromRGB(155, 92, 255), ink = Color3.fromRGB(13, 10, 20),
	yellow = Color3.fromRGB(255, 216, 74), yellowOff = Color3.fromRGB(92, 78, 28), red = Color3.fromRGB(255, 48, 72),
	blood = Color3.fromRGB(200, 16, 46), green = Color3.fromRGB(70, 224, 138), greenCore = Color3.fromRGB(184, 255, 212),
	greenDim = Color3.fromRGB(28, 84, 54), bloodDim = Color3.fromRGB(70, 16, 24),
}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "PachyKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("PachyKitFXEvents", events)
	player:SetAttribute("PachyKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v or nil end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end

local function fxPart(shape, size, cf, color, transp, mat)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.Neon
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = fxFolder
	return p
end
local function tween(inst, t, props, style, dir)
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function flash(pos, color, d0, d1, life)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * d0, CFrame.new(pos), color, 0)
	tween(p, life, {Size = Vector3.one * d1, Transparency = 1})
	Debris:AddItem(p, life + 0.05)
	return p
end
-- a flat disc (cylinder lying flat) that grows and fades
local function disc(pos, color, d0, d1, life, t0, mat)
	local p = fxPart(Enum.PartType.Cylinder, Vector3.new(0.12, d0, d0), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color, t0 or 0.3, mat)
	tween(p, life, {Size = Vector3.new(0.05, d1, d1), Transparency = 1})
	Debris:AddItem(p, life + 0.05)
	return p
end
local function burstAt(pos, colors, n, speed, size, life, texture, accel)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * 0.2, CFrame.new(pos), C.white, 1)
	local a = Instance.new("Attachment")
	a.Parent = p
	local pe = Instance.new("ParticleEmitter")
	pe.Color = colors
	pe.LightEmission = texture and 0 or 1
	if texture then pe.Texture = texture end
	pe.Lifetime = NumberRange.new(life * 0.6, life)
	pe.Speed = NumberRange.new(speed * 0.5, speed)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0)})
	pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, texture and 0.35 or 0), NumberSequenceKeypoint.new(1, 1)})
	pe.Drag = 4
	if accel then pe.Acceleration = accel end
	pe.Rate = 0
	pe.Parent = a
	pe:Emit(n)
	Debris:AddItem(p, life + 0.2)
	return pe
end
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function groundBelow(pos, ignore)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {ignore, fxFolder}
	local r = workspace:Raycast(pos, Vector3.new(0, -40, 0), rp)
	return r and r.Position or (pos - Vector3.new(0, 6, 0))
end

-- kit joints ---------------------------------------------------------------------------------------------------------
local function joint(box, rig)
	local g = box and box:FindFirstChild("KitGroup_" .. rig)
	local w = g and g:FindFirstChild("KitJoint_" .. rig)
	if w and w:IsA("Weld") then return w, w:GetAttribute("KitRestC0"), g end
	return nil
end
local function setJoint(w, rest, offset)
	if not (w and typeof(rest) == "CFrame") then return end
	local c0 = rest * offset
	if w.C0 ~= c0 then w.C0 = c0 end
end
-- the rig's rest frame in world space (Part0's frame * KitRestC0)
local function restFrame(w, rest)
	return w.Part0 and typeof(rest) == "CFrame" and w.Part0.CFrame * rest or nil
end
-- slide a rig along a world direction / turn it about a world axis through its pivot (both in its rest frame)
local function slideRig(box, rig, worldDir, dist)
	local w, rest = joint(box, rig)
	local f = w and restFrame(w, rest)
	if not f then return end
	if dist == 0 or worldDir.Magnitude < 1e-6 then setJoint(w, rest, CFrame.identity) return end
	setJoint(w, rest, CFrame.new(f:VectorToObjectSpace(worldDir.Unit) * dist))
end
local function turnRig(box, rig, worldAxis, angle)
	local w, rest = joint(box, rig)
	local f = w and restFrame(w, rest)
	if not f then return end
	if angle == 0 or worldAxis.Magnitude < 1e-6 then setJoint(w, rest, CFrame.identity) return end
	setJoint(w, rest, CFrame.fromAxisAngle(f:VectorToObjectSpace(worldAxis.Unit), angle))
end
local function scaleOf(box) return tonumber(box:GetAttribute("KitV2Scale")) or 1 end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setMat(p, m) if p and p.Material ~= m then p.Material = m end end
local function setLTM(p, v) if p and p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end end
local function pieces(box, prefix)
	local out = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix then out[#out + 1] = d end
	end
	return out
end
local function centreOf(box, prefix)
	local sum, n = Vector3.zero, 0
	for _, d in ipairs(pieces(box, prefix)) do sum += d.Position n += 1 end
	return n > 0 and sum / n or nil
end
-- v1.1: put a fluid piece at cf. The piece is held to its level group by a WeldConstraint, so setting its CFrame moved the
--   whole dino (every welded part, the HumanoidRootPart too) on this client, a little more every frame while the level was
--   under full; with PachyKitFXFluidWeldEnabled ~= false the weld is let go, the piece placed, and the weld made again at the new
--   offset, so only the piece moves. Switch off (or no enabled WeldConstraint, or an anchored piece) = 1.0 (CFrame set).
local fluidWeldMoves, fluidWeldNoteAt = 0, 0
local function placeFluid(part, cf)
	local wc
	if script:GetAttribute("PachyKitFXFluidWeldEnabled") ~= false and not part.Anchored then
		for _, j in ipairs(part:GetJoints()) do
			if j:IsA("WeldConstraint") and j.Enabled then wc = j break end
		end
	end
	if wc then
		wc.Enabled = false
		part.CFrame = cf
		wc.Enabled = true
		fluidWeldMoves += 1
		local now = os.clock()
		if now - fluidWeldNoteAt >= 1 then
			fluidWeldNoteAt = now
			player:SetAttribute("PachyKitFXFluidWeldMoves", fluidWeldMoves)
		end
	else
		part.CFrame = cf
	end
end
-- a fluid cylinder (long axis = its X) that shortens toward its level pivot: keep its rest offset from the pivot group
local function fluidSet(box, part, rig, level)
	local g = box:FindFirstChild("KitGroup_" .. rig)
	if not (part and g) then return end
	if part:GetAttribute("KitFullLen") == nil then
		part:SetAttribute("KitFullLen", part.Size.X)
		part:SetAttribute("KitRelCF", g.CFrame:ToObjectSpace(part.CFrame))
	end
	local full, rel = part:GetAttribute("KitFullLen"), part:GetAttribute("KitRelCF")
	local cf0 = g.CFrame * rel
	local out = cf0.Position - g.Position -- from the pivot to the full fluid's centre
	local len = math.max(0.01, full * clamp01(level))
	local dir = out.Magnitude > 1e-4 and out.Unit or cf0.RightVector
	local base = cf0.Position - dir * (full / 2) -- the end at the pivot side
	local want = Vector3.new(len, part.Size.Y, part.Size.Z)
	if (part.Size - want).Magnitude > 1e-3 then part.Size = want end
	local cf = cf0 - cf0.Position + base + dir * (len / 2)
	if (part.Position - cf.Position).Magnitude > 1e-3 then placeFluid(part, cf) end -- v1.1 (was part.CFrame = cf)
	setLTM(part, level < 0.02 and 1 or 0)
end
local function resetBox(box)
	if not box then return end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("Weld") and typeof(d:GetAttribute("KitRestC0")) == "CFrame" then d.C0 = d:GetAttribute("KitRestC0") end
		if d:IsA("BasePart") then
			if typeof(d:GetAttribute("KitBaseColor")) == "Color3" then d.Color = d:GetAttribute("KitBaseColor") end
			d.LocalTransparencyModifier = 0
		end
	end
	for _, d in ipairs(box:GetChildren()) do -- fluids back to full
		local full = d:IsA("BasePart") and d:GetAttribute("KitFullLen")
		if full then
			local rig = d.Name:find("^IK_InkFluid") and "IK_Level" or (d.Name == "BR_BloodFluidL" and "BR_LevelL" or "BR_LevelR")
			fluidSet(box, d, rig, 1)
		end
	end
end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild(MODEL_OF[key])
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function rootOf(char)
	local t = char:FindFirstChild("Torso")
	return (t and t:FindFirstChild("Root")) or char:FindFirstChild("HumanoidRootPart")
end
local function findChar(name)
	if type(name) ~= "string" or name == "" then return nil end
	local p = Players:FindFirstChild(name)
	if p and p.Character then return p.Character end
	local bots = workspace:FindFirstChild("DinoIsland") and workspace.DinoIsland:FindFirstChild("Bots")
	return (bots and bots:FindFirstChild(name)) or workspace:FindFirstChild(name)
end
-- a 0..1 recharge (1 = ready) from <name>ReadyAt and <name>Cooldown
local function charge(char, readyA, cdA, t)
	local cd = num(char, cdA) or 0
	local ready = num(char, readyA) or 0
	if cd <= 0 then return 1 end
	return clamp01(1 - (ready - t) / cd)
end
local function meter(parts, frac, t, onC, offC)
	local lit = math.floor(frac * #parts + 1e-6)
	for i, p in ipairs(parts) do
		if i <= lit then setColor(p, onC) setMat(p, Enum.Material.Neon)
		elseif i == lit + 1 and frac < 1 then
			local blink = math.sin(t * 10) > 0
			setColor(p, blink and onC or offC) setMat(p, blink and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		else setColor(p, offC) setMat(p, Enum.Material.SmoothPlastic) end
	end
end

-- HOOK ----------------------------------------------------------------------------------------------------------------
local function hookAxis(box)
	local bore, cuff = box:FindFirstChild("HK_Bore"), box:FindFirstChild("HK_Cuff")
	if not (bore and cuff) then return nil end
	return (bore.Position - cuff.Position).Unit, bore.Position
end
local function hookLaunch(st, box)
	local k = scaleOf(box)
	local ax, pos = hookAxis(box)
	if not ax then return end
	flash(pos + ax * 0.2 * k, C.amber, 0.4 * k, 1.6 * k, 0.18)
	burstAt(pos, ColorSequence.new(C.hot, C.amber), 14, 18 * k, 0.18 * k, 0.35)
	note("hook", "launch")
end
local function hookSmash(st, box)
	local char = st.char
	if char:GetAttribute("HookResult") ~= "hit" then return end
	local tgt = findChar(char:GetAttribute("HookTargetName"))
	local tr = tgt and (tgt:FindFirstChild("HumanoidRootPart") or tgt.PrimaryPart)
	local k = scaleOf(box)
	local head = char:FindFirstChild("Head")
	local hp = head and head:FindFirstChild("Root")
	local pos = (tr and tr.Position) or (hp and hp.Position)
	if not pos then return end
	flash(pos, C.hot, 1 * k, 4 * k, 0.2)
	local g = groundBelow(pos, char)
	disc(g + Vector3.new(0, 0.15, 0), C.amber, 2 * k, 14 * k, 0.45, 0.2)
	burstAt(g + Vector3.new(0, 0.5, 0), ColorSequence.new(C.dust), 18, 14 * k, 1.2 * k, 0.8, SMOKE)
	note("hook", "smash")
end
local function hookStep(st, box, dt, t)
	local char = st.char
	local frac = charge(char, "HookReadyAt", "HookCooldown", t)
	if not st.hkPips then st.hkPips = {box:FindFirstChild("HK_Pip0"), box:FindFirstChild("HK_Pip1"), box:FindFirstChild("HK_Pip2")} end
	meter(st.hkPips, frac, t, C.amber, C.off)
	local strip = box:FindFirstChild("HK_Strip")
	if strip then setColor(strip, frac >= 1 and baseColor(strip) or C.off) end
	local la, busy = num(char, "HookLaunchAt") or -1e9, num(char, "HookBusyUntil") or -1e9
	local out = t >= la and t < busy and busy - la < 12
	if not st.hkHead then st.hkHead = {} for _, n in ipairs({"HK_Claw", "HK_Nose", "HK_Shank"}) do for _, p in ipairs(pieces(box, n)) do st.hkHead[#st.hkHead + 1] = p end end end
	for _, p in ipairs(st.hkHead) do setLTM(p, out and 1 or 0) end
	-- claws: open in the 0.15 s before the launch, closed while out (hidden), snap open then shut after it comes back
	local open = 0
	if t >= la - 0.15 and t < la then open = (t - (la - 0.15)) / 0.15
	elseif not out and t >= busy and t < busy + 0.35 then open = 1 - ease((t - busy) / 0.35) end
	local ax = hookAxis(box)
	local head = box:FindFirstChild("KitGroup_HK_Head")
	if ax and head then
		for i = 0, 2 do
			local claw = box:FindFirstChild("HK_Claw" .. i)
			if claw then
				local r = claw.Position - head.Position
				r = r - ax * r:Dot(ax)
				if r.Magnitude < 1e-3 then r = head.CFrame.UpVector end
				turnRig(box, "HK_ClawHinge" .. i, ax:Cross(r.Unit), math.rad(40) * open)
			end
		end
	end
	-- winch: spin the drum while reeling in
	local ca, sm = num(char, "HookContactAt") or 0, num(char, "HookSmashAt") or -1e9
	local core = box:FindFirstChild("HK_DrumCore")
	if core and ca > 0 and ca >= la and t >= ca and t < math.max(sm, ca) + 0.1 then
		st.hkSpin = (st.hkSpin or 0) + dt * 16
		turnRig(box, "HK_Drum", core.CFrame.RightVector, st.hkSpin)
	elseif st.hkSpin then
		st.hkSpin = nil
		turnRig(box, "HK_Drum", Vector3.xAxis, 0)
	end
end

-- LEGS ----------------------------------------------------------------------------------------------------------------
local function legsStep(st, box, dt, t)
	local char = st.char
	local isOwner = char == player.Character
	local k = scaleOf(box)
	local js = num(char, "JumpStartedAt") or -1e9
	local jp = isOwner and num(char, "JumpPredictedAt") or nil
	if jp and jp > js then js = jp end
	local W0 = num(char, "JumpWindup") or 0.12
	local dj = num(char, "JumpDoubleAt") or -1e9
	local djp = isOwner and num(char, "JumpDoublePredictedAt") or nil
	if djp and djp > dj then dj = djp end
	-- touchdown: the owner's Humanoid Landed (hooked in track) or, for others, the fall speed settling
	local r = char:FindFirstChild("HumanoidRootPart")
	if r and not isOwner then
		local vy = r.AssemblyLinearVelocity.Y
		if (st.lgVy or 0) < -12 and math.abs(vy) < 3 then st.landAt = os.clock() end
		st.lgVy = vy
	end
	local x, d = t - js, t - dj
	local slide = 0 -- + = compressed into the sleeve, - = punched out
	if x >= 0 and x < W0 then slide = x / W0
	elseif x >= W0 and x < W0 + 0.12 then slide = -1 + (x - W0) / 0.12 * 0.5 end
	if d >= 0 and d < 0.15 then slide = -1 + d / 0.15 end
	local landed = st.landAt and os.clock() - st.landAt < 0.25
	if landed then slide = 1 - (os.clock() - st.landAt) / 0.25 end
	for _, s in ipairs({"L", "R"}) do
		local g, foot = box:FindFirstChild("KitGroup_ML_Rod" .. s), box:FindFirstChild("ML_RodFoot" .. s)
		if g and foot then
			local dir = foot.Position - g.Position
			slideRig(box, "ML_Rod" .. s, dir, -slide * 0.38 * k)
		end
		local vent = box:FindFirstChild("ML_VentGlow" .. s)
		if vent then
			local hot = (x >= W0 and x < W0 + 0.4) or (d >= 0 and d < 0.35)
			setColor(vent, hot and C.hot or baseColor(vent))
		end
	end
	-- one-shot effects
	if x >= W0 and x < W0 + 0.3 and st.lgPush ~= js then
		st.lgPush = js
		local c = centreOf(box, "ML_VentGlow")
		if c then
			local g = groundBelow(c, char)
			disc(g + Vector3.new(0, 0.12, 0), C.dust, 1.5 * k, 8 * k, 0.4, 0.35, Enum.Material.SmoothPlastic)
			burstAt(g + Vector3.new(0, 0.4, 0), ColorSequence.new(C.dust), 12, 10 * k, 1 * k, 0.6, SMOKE)
			for _, s in ipairs({"L", "R"}) do
				local v = box:FindFirstChild("ML_VentGlow" .. s)
				if v then burstAt(v.Position, ColorSequence.new(C.hot, C.orange), 8, 9 * k, 0.16 * k, 0.3, nil, Vector3.new(0, -30, 0)) end
			end
			note("legs", "push")
		end
	end
	if d >= 0 and d < 0.3 and st.lgDouble ~= dj then
		st.lgDouble = dj
		local c = centreOf(box, "ML_VentGlow")
		if c then
			disc(c - Vector3.new(0, 0.5 * k, 0), C.white, 1.5 * k, 12 * k, 0.35, 0.1)
			for _, s in ipairs({"L", "R"}) do
				local v = box:FindFirstChild("ML_VentGlow" .. s)
				if v then
					burstAt(v.Position, ColorSequence.new(C.white, C.amber), 16, 14 * k, 0.2 * k, 0.35, nil, Vector3.new(0, -40, 0))
					local line = fxPart(Enum.PartType.Block, Vector3.new(0.08 * k, 3 * k, 0.08 * k), CFrame.new(v.Position - Vector3.new(0, 1.5 * k, 0)), C.white, 0.2)
					tween(line, 0.25, {Transparency = 1, Size = Vector3.new(0.02 * k, 5 * k, 0.02 * k)})
					Debris:AddItem(line, 0.3)
				end
			end
			note("legs", "double")
		end
	end
	if landed and st.lgLand ~= st.landAt then
		st.lgLand = st.landAt
		for _, s in ipairs({"L", "R"}) do
			local kc = box:FindFirstChild("ML_KneeCap" .. s)
			if kc then burstAt(kc.Position, ColorSequence.new(C.steam), 6, 4 * k, 0.8 * k, 0.7, SMOKE, Vector3.new(0, 4, 0)) end
		end
		note("legs", "land")
	end
end

-- SERVO ---------------------------------------------------------------------------------------------------------------
local function servoBlast(st, box)
	local k = scaleOf(box)
	local c = centreOf(box, "SD_BellGlow")
	if not c then return end
	local g = groundBelow(c, st.char)
	disc(g + Vector3.new(0, 0.12, 0), C.hot, 2 * k, 18 * k, 0.5, 0.15)
	burstAt(g + Vector3.new(0, 0.5, 0), ColorSequence.new(C.dust), 22, 16 * k, 1.4 * k, 0.9, SMOKE)
	note("servo", "blast")
end
local function servoStep(st, box, dt, t)
	local char = st.char
	local k = scaleOf(box)
	local s0, b0, u0 = num(char, "ServoDashStartedAt") or -1e9, num(char, "ServoDashBlastAt") or -1e9, num(char, "ServoDashUntil") or -1e9
	local heat = 0
	if t >= s0 and t < b0 and b0 > s0 then heat = ease((t - s0) / (b0 - s0))
	elseif t >= b0 and t < u0 then heat = 0.85 + 0.15 * math.sin(t * 40)
	elseif t >= u0 and t < u0 + 1.2 and u0 > s0 then heat = 1 - ease((t - u0) / 1.2) end
	if not st.sdCoils then
		st.sdCoils = {}
		for _, p in ipairs(pieces(box, "SD_Coil")) do if p.Name:match("^SD_Coil[LR]%d") then st.sdCoils[#st.sdCoils + 1] = p end end
	end
	for _, p in ipairs(st.sdCoils) do setColor(p, baseColor(p):Lerp(C.hot, heat)) end
	local dashing = t >= b0 and t < u0
	for _, s in ipairs({"L", "R"}) do
		local glow = box:FindFirstChild("SD_BellGlow" .. s)
		if glow then setColor(glow, dashing and C.hot:Lerp(C.white, (math.sin(t * 50) + 1) / 2) or baseColor(glow):Lerp(C.hot, heat * 0.6)) end
	end
	-- speed lines in the dash
	if dashing and (st.sdLine or 0) < t then
		st.sdLine = t + 0.05
		local r = rootOf(char)
		if r then
			local v = r.AssemblyLinearVelocity
			if v.Magnitude > 4 then
				local back = -v.Unit
				local off = Vector3.new(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5) * 6 * k
				local p0 = r.Position + off
				local line = fxPart(Enum.PartType.Block, Vector3.new(0.06 * k, 0.06 * k, 4 * k), CFrame.lookAt(p0, p0 + back), C.white, 0.4)
				tween(line, 0.25, {Transparency = 1, CFrame = line.CFrame + back * 3 * k})
				Debris:AddItem(line, 0.3)
			end
		end
	end
	-- end of the dash: steam off the fins (once)
	if u0 > s0 and t >= u0 and t < u0 + 0.5 and st.sdEnd ~= u0 then
		st.sdEnd = u0
		for _, s in ipairs({"L", "R"}) do
			local c = centreOf(box, "SD_Fin" .. s)
			if c then burstAt(c, ColorSequence.new(C.steam), 10, 5 * k, 1 * k, 0.9, SMOKE, Vector3.new(0, 5, 0)) end
		end
		note("servo", "stop")
	end
end

-- VISOR ---------------------------------------------------------------------------------------------------------------
local function visorStart(st, box)
	local k = scaleOf(box)
	for _, s in ipairs({"L", "R"}) do
		local tip = box:FindFirstChild("DV_ProngTip" .. s)
		if tip then
			flash(tip.Position, C.cyanCore, 0.3 * k, 1.8 * k, 0.25)
			burstAt(tip.Position, ColorSequence.new(C.cyanCore, C.cyan), 10, 10 * k, 0.14 * k, 0.4)
		end
	end
	note("visor", "up")
end
local function visorStep(st, box, dt, t)
	local char = st.char
	local up = (num(char, "VisorUntil") or 0) > t
	local s0 = num(char, "VisorStartedAt") or -1e9
	local frac = charge(char, "VisorReadyAt", "VisorCooldown", t)
	local pulse = (math.sin(t * 8) + 1) / 2
	for _, n in ipairs({"DV_LensL", "DV_LensR", "DV_BridgeSlit"}) do
		local p = box:FindFirstChild(n)
		if p then
			local c
			if up then c = (t - s0 < 0.25) and C.white or C.cyan:Lerp(C.cyanCore, pulse)
			elseif frac < 1 then c = C.cyanDim:Lerp(baseColor(p), frac * 0.5)
			else c = baseColor(p) end
			setColor(p, c)
		end
	end
	for _, s in ipairs({"L", "R"}) do
		local tip = box:FindFirstChild("DV_ProngTip" .. s)
		if tip then setColor(tip, up and C.white or baseColor(tip)) end
	end
end

-- INK -----------------------------------------------------------------------------------------------------------------
local function inkFire(st, box)
	local k = scaleOf(box)
	local bore = box:FindFirstChild("IK_Bore")
	if not bore then return end
	local brake = box:FindFirstChild("IK_Brake")
	local fwd = brake and (bore.Position - brake.Position).Unit or bore.CFrame.RightVector
	flash(bore.Position + fwd * 0.2 * k, C.violet, 0.4 * k, 2 * k, 0.2)
	burstAt(bore.Position, ColorSequence.new(C.ink), 10, 12 * k, 0.22 * k, 0.5, nil, Vector3.new(0, -30, 0))
	note("ink", "fire")
end
local function inkStep(st, box, dt, t)
	local char = st.char
	local k = scaleOf(box)
	local s0, f0 = num(char, "InkStartedAt") or -1e9, num(char, "InkFireAt") or -1e9
	local pumping = t >= s0 and t < f0 and f0 > s0
	local u = pumping and (t - s0) / (f0 - s0) or 0
	-- pump: two strokes into the tank
	local plate, bel = box:FindFirstChild("IK_PumpPlate"), box:FindFirstChild("IK_Bellow0")
	if plate and bel then
		local stroke = pumping and (1 - math.cos(u * 4 * math.pi)) / 2 or 0
		slideRig(box, "IK_Pump", bel.Position - plate.Position, stroke * 0.3 * k)
	end
	local valve = box:FindFirstChild("IK_Valve")
	if valve then setColor(valve, pumping and C.white:Lerp(C.violet, (math.sin(t * 20) + 1) / 2) or baseColor(valve)) end
	-- gauge needle: pressure climbs with the strokes, drops at the shot
	local pressure = pumping and u or ((t >= f0 and t < f0 + 0.3) and 1 - (t - f0) / 0.3 or 0)
	local face = box:FindFirstChild("IK_GaugeFace")
	if face then turnRig(box, "IK_Needle", face.CFrame.RightVector, math.rad(-60 + 120 * pressure)) end
	-- ink level: drops to 35% at the shot, refills by InkReadyAt
	local ready = num(char, "InkReadyAt") or 0
	local level = 1
	if t >= f0 and t < ready and ready > f0 then
		local drop = ease((t - f0) / 0.2)
		local fill = clamp01((t - f0 - 0.2) / math.max(0.1, ready - f0 - 0.2))
		level = 1 - 0.65 * drop + 0.65 * fill * drop
	end
	if pumping then level = 1 + 0.03 * math.sin(t * 25) end -- slosh
	fluidSet(box, box:FindFirstChild("IK_InkFluid"), "IK_Level", math.min(level, 1))
	local ring = pieces(box, "IK_GlowRing")
	local hot = t >= f0 and t < f0 + 0.3
	for _, p in ipairs(ring) do setColor(p, hot and C.white or baseColor(p)) end
end
-- a dino hit by ink drips from its head until InkedUntil
local drips = {}
local function inkedStart(char)
	local untilT = num(char, "InkedUntil") or 0
	if untilT <= now() then return end
	local head = char:FindFirstChild("Head")
	local hp = head and (head:FindFirstChild("Root") or head:FindFirstChildWhichIsA("BasePart")) or char:FindFirstChild("HumanoidRootPart")
	if not hp then return end
	local d = drips[char]
	if not d or not d.Parent then
		local a = Instance.new("Attachment")
		a.Name = "PachyKitInkDrip"
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(C.ink)
		pe.LightEmission = 0
		pe.Lifetime = NumberRange.new(0.5, 0.9)
		pe.Speed = NumberRange.new(0.5, 2)
		pe.SpreadAngle = Vector2.new(60, 60)
		pe.Acceleration = Vector3.new(0, -35, 0)
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1)})
		pe.Rate = 30
		pe.Parent = a
		a.Parent = hp
		d = a
		drips[char] = a
	end
	d:SetAttribute("Until", untilT)
	note("ink", "drip")
end

-- TETHER --------------------------------------------------------------------------------------------------------------
local function tetherFire(st, box)
	local k = scaleOf(box)
	local c = centreOf(box, "TS_MuzzleGlow")
	local tube = box:FindFirstChild("TS_Tube")
	if not (c and tube) then return end
	local up = (c - tube.Position).Unit
	flash(c + up * 0.2 * k, C.yellow, 0.5 * k, 2.2 * k, 0.2)
	burstAt(c, ColorSequence.new(C.steam), 10, 6 * k, 0.9 * k, 0.8, SMOKE, Vector3.new(0, 3, 0))
	st.ttRecoil = now()
	note("tether", "fire")
end
local function tetherStep(st, box, dt, t)
	local char = st.char
	local k = scaleOf(box)
	local s0 = num(char, "TetherStartedAt") or -1e9
	local land = num(char, "TetherLandAt") or -1e9
	local ready = num(char, "TetherReadyAt") or 0
	-- recoil: slam back 0.06 s, return 0.3 s
	local tube, muzzle = box:FindFirstChild("TS_Tube"), box:FindFirstChild("TS_Muzzle")
	if tube and muzzle then
		local x = t - (st.ttRecoil or -1e9)
		local back = 0
		if x >= 0 and x < 0.06 then back = x / 0.06 elseif x >= 0.06 and x < 0.36 then back = 1 - ease((x - 0.06) / 0.3) end
		slideRig(box, "TS_Mortar", tube.Position - muzzle.Position, back * 0.35 * k)
	end
	-- the loaded spike: away from the shot until ready again
	local away = t >= s0 and t < ready and ready > s0
	if not st.ttSpike then st.ttSpike = pieces(box, "TS_Spike") end
	for _, p in ipairs(st.ttSpike) do setLTM(p, away and 1 or 0) end
	if not away and st.ttAway then
		local c = centreOf(box, "TS_SpikeTip")
		if c then flash(c, C.yellow, 0.2 * k, 1 * k, 0.2) end
	end
	st.ttAway = away
	-- chain drums spin while the chain is out
	local out = t >= s0 and t < math.max(land, s0) + 3.6
	if out then
		st.ttSpin = (st.ttSpin or 0) + dt * ((t < land) and 18 or 4)
		for _, s in ipairs({"-1", "1"}) do
			local core = box:FindFirstChild("TS_DrumCore" .. s)
			if core then turnRig(box, "TS_Drum" .. s, core.CFrame.RightVector, st.ttSpin) end
		end
	elseif st.ttSpin then
		st.ttSpin = nil
		turnRig(box, "TS_Drum-1", Vector3.xAxis, 0)
		turnRig(box, "TS_Drum1", Vector3.xAxis, 0)
	end
	if not st.ttLights then st.ttLights = {box:FindFirstChild("TS_Light0"), box:FindFirstChild("TS_Light1"), box:FindFirstChild("TS_Light2")} end
	meter(st.ttLights, charge(char, "TetherReadyAt", "TetherCooldown", t), t, C.yellow, C.yellowOff)
end

-- BLOOD ---------------------------------------------------------------------------------------------------------------
local function bloodSacrifice(st, box)
	local char = st.char
	local k = scaleOf(box)
	local n = math.clamp(num(char, "HeadbuttSacrifices") or 1, 1, 2)
	local s = n == 1 and "L" or "R"
	local nz = box:FindFirstChild("BR_Nozzle" .. s)
	if nz then burstAt(nz.Position, ColorSequence.new(C.red, C.blood), 26, 14 * k, 0.5 * k, 0.6, SMOKE, Vector3.new(0, -10, 0)) end
	local r = rootOf(char)
	if r then
		local g = groundBelow(r.Position, char)
		disc(g + Vector3.new(0, 0.12, 0), C.red, 2 * k, 14 * k, 0.5, 0.25)
		burstAt(g + Vector3.new(0, 0.5, 0), ColorSequence.new(C.red, C.white), 18, 10 * k, 0.18 * k, 0.8, nil, Vector3.new(0, 18, 0))
	end
	st.bdBeat = now()
	note("blood", "sacrifice")
end
local function bloodStep(st, box, dt, t)
	local char = st.char
	local used = num(char, "HeadbuttSacrifices") or 0
	st.bdLevel = st.bdLevel or {L = 1, R = 1}
	for i, s in ipairs({"L", "R"}) do
		local want = used < i and 1 or 0
		local cur = st.bdLevel[s]
		if cur > want then cur = math.max(want, cur - dt / 0.3) elseif cur < want then cur = math.min(want, cur + dt / 0.6) end
		st.bdLevel[s] = cur
		fluidSet(box, box:FindFirstChild("BR_BloodFluid" .. s), "BR_Level" .. s, cur)
		local glow = box:FindFirstChild("BR_NozzleGlow" .. s)
		if glow then for _, p in ipairs(pieces(box, "BR_NozzleGlow" .. s)) do setColor(p, cur > 0.5 and baseColor(p) or C.bloodDim) end end
	end
	-- heartbeat on the monitor: 1.2 beats a second, 3 for 1.5 s after a sacrifice
	local line = box:FindFirstChild("BR_MonitorLine")
	if line then
		local fast = t - (st.bdBeat or -1e9) < 1.5
		local ph = (t * (fast and 3 or 1.2)) % 1
		setColor(line, (ph < 0.12) and C.white or baseColor(line))
	end
end

-- MED -----------------------------------------------------------------------------------------------------------------
local function medStep(st, box, dt, t)
	local char = st.char
	local dropped = num(char, "MedDroppedAt") or -1
	local ready = num(char, "MedReadyAt") or 0
	local away = dropped > 0 and t < ready
	-- clamps: open 0.12 s after the drop, shut 0.25 s once the pad is back
	local open
	if away then open = ease((t - dropped) / 0.12) else open = 1 - ease((t - ready) / 0.25) end
	if dropped <= 0 then open = 0 end
	local body = box:FindFirstChild("MS_Pad_Body")
	local padC = box:FindFirstChild("KitGroup_MS_Pad")
	if body and padC then
		local n = body.CFrame.RightVector -- the pad's axis (its normal)
		for i = 0, 3 do
			local clamp = box:FindFirstChild("MS_Clamp" .. i)
			if clamp then
				local r = clamp.Position - padC.Position
				r = r - n * r:Dot(n)
				if r.Magnitude > 1e-3 then turnRig(box, "MS_ClampHinge" .. i, n:Cross(r.Unit), math.rad(55) * open) end
			end
		end
	end
	local frac = charge(char, "MedReadyAt", "MedCooldown", t)
	local pulse = (math.sin(t * 4) + 1) / 2
	for _, n in ipairs({"MS_Light-1", "MS_Light1"}) do
		local p = box:FindFirstChild(n)
		if p then setColor(p, frac >= 1 and C.green:Lerp(C.greenCore, pulse) or C.greenDim) end
	end
end
-- the kit pad on the ground
local pads = {} -- [MedPad model] = st
local function padDome(pad, box)
	local base = pad:FindFirstChild("Base")
	local e = pad:FindFirstChild("Edge_1")
	if not (base and e) then return nil end
	local flat = (e.Position - base.Position) * Vector3.new(1, 0, 1)
	local radius = flat.Magnitude
	if radius < 1 then return nil end
	local dome = fxPart(Enum.PartType.Ball, Vector3.one * radius * 2, CFrame.new(base.Position), C.green, 0.93, Enum.Material.ForceField)
	dome.Name = "PachyKitMedDome"
	return dome
end
local function padStep(pad, st, t)
	local box = pad:FindFirstChild("KitV2_med")
	if not box then return end
	if not st.rest then
		st.rest = {}
		for _, p in ipairs(box:GetChildren()) do
			if p:IsA("BasePart") and (p.Name:find("^MS_Pad_Core") or p.Name:find("^MS_Pad_Cross")) then st.rest[p] = p.CFrame end
		end
		local base = pad:FindFirstChild("Base")
		st.baseD = base and math.max(base.Size.Y, base.Size.Z) or 1.9
		st.k = st.baseD / 1.9 -- PachyKitV2Server 1.1 builds the pad at k = diameter / 1.9
		st.dome = padDome(pad, box)
		st.born = t
		note("med", "pad")
	end
	local k = st.k or 1
	local lift = ease((t - st.born) / 0.4) * 0.25 * k + math.sin(t * 3) * 0.05 * k
	for p, cf in pairs(st.rest) do
		if p.Parent then
			local want = cf + Vector3.new(0, lift, 0)
			if (p.Position - want.Position).Magnitude > 1e-3 then p.CFrame = want end
		end
	end
	local beat = (t - st.born) % 1
	local hot = beat < 0.2
	for _, p in ipairs(box:GetChildren()) do
		if p:IsA("BasePart") and (p.Name:find("^MS_Pad_Ring") or p.Name:find("^MS_Pad_Cross")) then setColor(p, hot and C.greenCore or baseColor(p)) end
	end
	if hot and st.lastBeat ~= math.floor(t - st.born) then
		st.lastBeat = math.floor(t - st.born)
		local c = centreOf(box, "MS_Pad_Cross")
		if c then
			for i = 1, 3 do
				local p0 = c + Vector3.new((math.random() - 0.5) * 3 * k, 0.3 * k, (math.random() - 0.5) * 3 * k)
				local a = fxPart(Enum.PartType.Block, Vector3.new(0.5, 0.14, 0.14) * k, CFrame.new(p0), C.greenCore, 0.1)
				local b = fxPart(Enum.PartType.Block, Vector3.new(0.14, 0.5, 0.14) * k, CFrame.new(p0), C.greenCore, 0.1)
				for _, x in ipairs({a, b}) do
					tween(x, 0.9, {CFrame = x.CFrame + Vector3.new(0, 3 * k, 0), Transparency = 1})
					Debris:AddItem(x, 1)
				end
			end
		end
	end
	if st.dome then
		local base = pad:FindFirstChild("Base")
		local fading = pad:GetAttribute("MedState") ~= "running" or not base or math.max(base.Size.Y, base.Size.Z) < st.baseD * 0.5
		st.dome.Transparency = fading and 1 or 0.93
	end
end
local function dropPad(pad)
	local st = pads[pad]
	if not st then return end
	if st.dome then st.dome:Destroy() end
	pads[pad] = nil
	player:SetAttribute("PachyKitFXPads", 0)
	for _ in pairs(pads) do player:SetAttribute("PachyKitFXPads", (player:GetAttribute("PachyKitFXPads") or 0) + 1) end
end

-- tracking ------------------------------------------------------------------------------------------------------------
local WATCH = {
	HookLaunchAt = function(st) local b = boxOf(st, "hook") if b and on("Hook") then hookLaunch(st, b) end end,
	HookSmashAt = function(st) local b = boxOf(st, "hook") if b and on("Hook") then hookSmash(st, b) end end,
	ServoDashBlastAt = function(st) local b = boxOf(st, "servo") if b and on("Servo") then servoBlast(st, b) end end,
	VisorStartedAt = function(st) local b = boxOf(st, "visor") if b and on("Visor") then visorStart(st, b) end end,
	InkFireAt = function(st) local b = boxOf(st, "ink") if b and on("Ink") then inkFire(st, b) end end,
	TetherStartedAt = function(st) local b = boxOf(st, "tether") if b and on("Tether") then tetherFire(st, b) end end,
	HeadbuttSacrificeAt = function(st) local b = boxOf(st, "blood") if b and on("Blood") then bloodSacrifice(st, b) end end,
}
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	local st = {char = char, boxes = {}, last = {}}
	chars[char] = st
	for a, fn in pairs(WATCH) do
		st.last[a] = char:GetAttribute(a)
		char:GetAttributeChangedSignal(a):Connect(function()
			local old = st.last[a]
			local new = char:GetAttribute(a)
			st.last[a] = new
			if script:GetAttribute("PachyKitFXEnabled") == false then return end
			if type(new) == "number" and (new <= 0 or (type(old) == "number" and new <= old)) then return end
			local function run()
				if script:GetAttribute("PachyKitFXEnabled") == false then return end
				local ok, err = pcall(fn, st, old, new)
				if not ok then warn("PachyKitV2FX " .. a .. ": " .. tostring(err)) end
			end
			-- several parts stamp the moment ahead (HookLaunchAt = start + windup, HookSmashAt, ServoDashBlastAt, InkFireAt):
			-- play it then, if the stamp has not changed meanwhile
			local wait = type(new) == "number" and new - now() or 0
			if wait > 0.02 and wait < 10 then
				task.delay(wait, function() if char:GetAttribute(a) == new then run() end end)
			else
				run()
			end
		end)
	end
	-- any dino inked by a pachy drips (the kit does not need to be on this one)
	char:GetAttributeChangedSignal("InkedAt"):Connect(function()
		if on("Ink") then pcall(inkedStart, char) end
	end)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and char == player.Character then
		hum.StateChanged:Connect(function(_, new)
			if new == Enum.HumanoidStateType.Landed then st.landAt = os.clock() end
		end)
	end
	char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then
			chars[char] = nil
			if drips[char] then drips[char]:Destroy() drips[char] = nil end
		end
	end)
end
local function scanHumanoid(h)
	task.defer(function()
		local ch = h.Parent
		if ch and ch:IsA("Model") then track(ch) end
	end)
end
local function watchPad(pad)
	if pads[pad] or not (pad:IsA("Model") and pad.Name == "MedPad") then return end
	pads[pad] = {}
	player:SetAttribute("PachyKitFXPads", (player:GetAttribute("PachyKitFXPads") or 0) + 1)
	pad.AncestryChanged:Connect(function() if not pad:IsDescendantOf(workspace) then dropPad(pad) end end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then scanHumanoid(d)
	elseif d:IsA("Model") and d.Name == "MedPad" and d.Parent and d.Parent.Name == "MedStations" then task.defer(watchPad, d) end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end
local medFolder = workspace:FindFirstChild("MedStations")
if medFolder then for _, c in ipairs(medFolder:GetChildren()) do watchPad(c) end end

local STEPS = {
	{key = "hook", flag = "Hook", fn = hookStep},
	{key = "legs", flag = "Legs", fn = legsStep},
	{key = "servo", flag = "Servo", fn = servoStep},
	{key = "visor", flag = "Visor", fn = visorStep},
	{key = "ink", flag = "Ink", fn = inkStep},
	{key = "tether", flag = "Tether", fn = tetherStep},
	{key = "blood", flag = "Blood", fn = bloodStep},
	{key = "med", flag = "Med", fn = medStep},
}
local wasOn = {}
local lastCount = -1
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero
	local count = 0
	for char, st in pairs(chars) do
		local r = rootOf(char)
		local any = false
		if r and (r.Position - camPos).Magnitude < DRAW_DIST then
			for _, s in ipairs(STEPS) do
				local box = boxOf(st, s.key)
				if box then
					any = true
					if on(s.flag) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok and not st.warned then st.warned = true warn("PachyKitV2FX " .. s.key .. ": " .. tostring(err)) end
					elseif wasOn[box] then
						wasOn[box] = nil
						resetBox(box)
					end
				end
			end
		end
		if any then count += 1 end
	end
	if count ~= lastCount then
		lastCount = count
		player:SetAttribute("PachyKitFXChars", count)
	end
	for pad, st in pairs(pads) do
		if not pad.Parent then dropPad(pad)
		elseif on("Med") then
			local ok, err = pcall(padStep, pad, st, t)
			if not ok and not st.warned then st.warned = true warn("PachyKitV2FX pad: " .. tostring(err)) end
		elseif st.dome then st.dome.Transparency = 1 end
	end
	for char, a in pairs(drips) do
		if not a.Parent or (tonumber(a:GetAttribute("Until")) or 0) < t then a:Destroy() drips[char] = nil end
	end
end)
