-- TheriKitV2FX v1.0 (Mecha Dino Arena) — Therizino Kit v1.0 pass 2: the effects of the new Therizino part looks (LocalScript
-- in StarterPlayerScripts; every client draws every Therizino within DRAW_DIST). Kepu 2026-12-08 14:58 "Okay looks good"
-- (mockup docs/mockups/theri_kit_v1.0, artifact 8jZAL3A5zpZPY5prUrajgB). Same approach as TenoKitV2FX 1.0. Additive: it only
-- moves the KitV2_<key> rigs (KitJoint_<rig> welds, from KitRestC0) and recolours / hides kit pieces locally; every move
-- script, TheriMovesFX / FX2 and TheriPartsAnim run as before. Reads the character stamps of TheriMovesServer 1.14 (the
-- timings are TheriMovesFX2 1.3's):
--   zhook (Reaper Winch, Reaper Reel): TheriReelAt (+ TheriReelBrace / Fly / Time / Result / End / Target) -> the lamps and
--     the muzzle ring heat red; after the brace the claw (rig ZH_Head) flies from the muzzle to the target (or TheriReelEnd)
--     on TheriMovesFX2's chain, stays on it while it reels, then comes back into the muzzle (same path and times as
--     TheriMovesFX2). TheriMovesFX2's copy of the old claw ("hookhead_*" parts near the claw) is held at
--     LocalTransparencyModifier 1 so only the new claw flies. TheriReelHitAt -> a red flash at the claw.
--   zfeather (Blade Wings, Wing Volley): TheriFeatherAt with TheriFeatherVolley true -> the 6 blades per wing flip up about
--     their hinge (rig ZF_Bl<side><k>, local Z, +(75 + 4k) deg on both sides, one after the other) and the edges heat cyan until the
--     release (TheriVolleyRelease); at the release a cyan flash at each rack, the blades fold back over 0.35 s.
--   zharvest (Reaper Sleeves, Reaper Vortex): TheriVortexAt -> the sheath edges, knuckle plates and cuff rings heat orange
--     up to the stab (+ 0.48 s), an orange flash at both knuckles, then they pulse while the vortex lasts (TheriVortexStart ..
--     TheriFieldUntil).
--   zgrapple (Storm Core, Dash): TheriDashAt with TheriDashResult "dash" -> the coils, halos, capacitor core and cap rings
--     charge violet over TheriDashDelay, a violet flash at the core at the jolt, cooling over 0.5 s.
--   zdeflect (Mane Rotor, Shield Wall): the elbow rotors (ZD_RotorL / R, local X) turn at 72 deg/s; TheriDeflectAt ..
--     TheriDeflectUntil -> they spin at 1440 deg/s and the rings, vane tips and mane tips burn blue; each TheriDeflectBlockAt ->
--     full glow and a blue flash at the mane.
--   zclock (Piston Legs, Overclock passive): the knee gears (ZC_GearL / R, local X) turn with the flat root speed (-22 deg per
--     stud); while TheriClockPassive and running the springs / seals / gear rings pulse yellow; a jump (JumpStartedAt) while
--     TheriClockJumpAdded -> the springs flash.
--   zsnare (Tail Spool Rig, Bola): TheriBolaAt -> the lamp and wire heat lime while it whirls (0.6 s); the bola in the cradle
--     (ZS_Cord / ZS_WRing / ZS_Weight) hides from + 0.05 s until + 0.6 + TheriBolaFlight + 1.2 s (TheriMovesFX2 draws the
--     thrown one); a lime flash at the cradle at the throw.
--   Hide: every old piece marked KitV2Hidden by TheriKitV2Server is held at LocalTransparencyModifier 1 every frame
--     (TheriPartsAnim sets some old pieces' Transparency locally).
-- Switches (script attributes, default true, read every frame): TheriKitFXEnabled, TheriKitFX<Key>Enabled (Zhook, Zfeather,
--   Zharvest, Zgrapple, Zdeflect, Zclock, Zsnare, Hide); a part turned off puts its kit back to the rest look.
-- Diagnostics (LocalPlayer): TheriKitFXVersion, TheriKitFXChars (Therizinos drawn), TheriKitFXEvents (count), TheriKitFXLast
--   ("<key>:<event>").
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
local player = Players.LocalPlayer
player:SetAttribute("TheriKitFXVersion", VERSION)
if script:GetAttribute("TheriKitFXEnabled") == nil then script:SetAttribute("TheriKitFXEnabled", true) end
local FLAGS = {"Zhook", "Zfeather", "Zharvest", "Zgrapple", "Zdeflect", "Zclock", "Zsnare", "Hide"}
for _, k in ipairs(FLAGS) do
	if script:GetAttribute("TheriKitFX" .. k .. "Enabled") == nil then script:SetAttribute("TheriKitFX" .. k .. "Enabled", true) end
end
local function on(flag)
	return script:GetAttribute("TheriKitFXEnabled") ~= false and script:GetAttribute("TheriKitFX" .. flag .. "Enabled") ~= false
end

local DRAW_DIST = 260
local C = {
	white = Color3.fromRGB(255, 255, 255),
	red = Color3.fromRGB(255, 59, 48), redHot = Color3.fromRGB(255, 205, 196),
	cyan = Color3.fromRGB(111, 230, 255), cyanHot = Color3.fromRGB(224, 252, 255),
	orange = Color3.fromRGB(255, 106, 42), orangeHot = Color3.fromRGB(255, 222, 190),
	violet = Color3.fromRGB(180, 140, 255), violetHot = Color3.fromRGB(240, 228, 255),
	blue = Color3.fromRGB(61, 155, 255), blueHot = Color3.fromRGB(214, 236, 255),
	yellow = Color3.fromRGB(255, 211, 77), yellowHot = Color3.fromRGB(255, 248, 210),
	lime = Color3.fromRGB(156, 255, 58), limeHot = Color3.fromRGB(232, 255, 206),
}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "TheriKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("TheriKitFXEvents", events)
	player:SetAttribute("TheriKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v or nil end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end
local function easeOut(t) t = clamp01(t) return 1 - (1 - t) * (1 - t) end
local function easeIn(t) t = clamp01(t) return t * t end

local function fxPart(shape, size, cf, color, transp)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transp or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = fxFolder
	return p
end
local function flash(pos, color, d0, d1, life)
	local p = fxPart(Enum.PartType.Ball, Vector3.one * d0, CFrame.new(pos), color, 0)
	TweenService:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.one * d1, Transparency = 1}):Play()
	Debris:AddItem(p, life + 0.05)
	return p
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
local function restFrame(w, rest)
	return w.Part0 and typeof(rest) == "CFrame" and w.Part0.CFrame * rest or nil
end
-- a rig turned / moved in its own rest frame
local function localRig(box, rig, offset)
	local w, rest = joint(box, rig)
	if w then setJoint(w, rest, offset) end
end
-- a rig placed at a world CFrame (offset from its rest frame)
local function placeRig(box, rig, world)
	local w, rest = joint(box, rig)
	local f = w and restFrame(w, rest)
	if f then setJoint(w, rest, f:ToObjectSpace(world)) end
	return f
end
local function rigFrame(box, rig)
	local w, rest = joint(box, rig)
	return w and restFrame(w, rest)
end
local function scaleOf(box) return tonumber(box:GetAttribute("KitV2Scale")) or 1 end
local function baseColor(p) return typeof(p:GetAttribute("KitBaseColor")) == "Color3" and p:GetAttribute("KitBaseColor") or p.Color end
local function setColor(p, c) if p and p.Color ~= c then p.Color = c end end
local function setLTM(p, v) if p and p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end end
local function pieces(box, prefix)
	local out = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix then out[#out + 1] = d end
	end
	return out
end
local function many(box, prefixes)
	local out = {}
	for _, pre in ipairs(prefixes) do
		for _, p in ipairs(pieces(box, pre)) do out[#out + 1] = p end
	end
	return out
end
local function centreOf(list)
	local sum, n = Vector3.zero, 0
	for _, p in ipairs(list) do sum += p.Position n += 1 end
	return n > 0 and sum / n or nil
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
end

-- per character state -----------------------------------------------------------------------------------------------
local chars = {} -- [char] = st
local function cached(st, box, name, prefixes) -- piece lists, rebuilt when the box changes
	local c = st.lists[name]
	if c and c.box == box then return c.list end
	local list = many(box, prefixes)
	st.lists[name] = {box = box, list = list}
	return list
end
local function boxOf(st, key)
	local b = st.boxes[key]
	if b and b.Parent then return b end
	local m = st.char:FindFirstChild("ZPart_" .. key)
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hrpOf(char) return char:FindFirstChild("HumanoidRootPart") end
local function since(char, a) local v = num(char, a) return v or -1e9 end
local function glow(list, hot, u)
	for _, p in pairs(list) do if p then setColor(p, baseColor(p):Lerp(hot, clamp01(u))) end end
end

-- REAPER REEL (Reaper Winch): the lamps heat, the claw flies out on the chain, holds, reels back ----------------------------
local function muzzleOf(char)
	local m = char:FindFirstChild("ZPart_zhook")
	if m then
		for _, p in ipairs(m:GetChildren()) do
			if p:IsA("BasePart") and p:GetAttribute("ZPartRole") == "muzzle" then return p end
		end
	end
	return nil
end
local function findModel(name)
	if type(name) ~= "string" or name == "" then return nil end
	local p = Players:FindFirstChild(name)
	if p and p.Character then return p.Character end
	local island = workspace:FindFirstChild("DinoIsland")
	local bots = island and island:FindFirstChild("Bots")
	local b = bots and bots:FindFirstChild(name)
	if b then return b end
	return workspace:FindFirstChild(name)
end
local function hideOldClaw(tip, radius)
	local root = workspace:FindFirstChild("DinoFX_Local")
	local f = root and root:FindFirstChild("TheriMovesFX2")
	if not f then return end
	for _, p in ipairs(f:GetChildren()) do
		if p:IsA("BasePart") and p.Name:sub(1, 9) == "hookhead_" and (p.Position - tip).Magnitude < radius then setLTM(p, 1) end
	end
end
local function hookStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriReelAt")
	local k = scaleOf(box)
	local brace, fly = num(char, "TheriReelBrace") or 0.3, num(char, "TheriReelFly") or 0.2
	local result = char:GetAttribute("TheriReelResult")
	local isHit = result == "hit"
	local finish = brace + fly + (isHit and (num(char, "TheriReelTime") or 0.5) or 0)
	local outEnd = isHit and finish + 0.22 or brace + fly + (result == "shielded" and 0.1 or 0)
	local backEnd = outEnd + (isHit and 0.28 or fly)
	local u = t - at
	local live = u >= 0 and u < math.max(backEnd, finish + 0.65) + 0.05
	-- glow: the lamps and the muzzle ring heat at the fire and stay warm while the claw is out
	local heat = 0
	if live then heat = math.max(ease(u / math.max(0.05, brace)) * 0.7, (u >= brace and u < brace + 0.15) and 1 or 0) end
	if live and u >= brace + fly and u < backEnd then heat = 0.6 + 0.4 * math.sin(t * 14) end
	glow(cached(st, box, "zhGlow", {"ZH_Lamp", "ZH_Glow", "ZH_Tip"}), C.redHot, heat)
	-- the claw
	local tip
	local root = hrpOf(char)
	local aimEnd = char:GetAttribute("TheriReelEnd")
	if live and root and typeof(aimEnd) == "Vector3" and u >= brace and u < backEnd then
		local m = muzzleOf(char)
		local from = m and m.Position or root.Position
		local tm = findModel(char:GetAttribute("TheriReelTarget"))
		local troot = tm and tm:FindFirstChild("HumanoidRootPart")
		local grip = (troot and (isHit or result == "shielded")) and troot.Position or aimEnd
		if u < brace + fly then tip = from:Lerp(grip, easeOut((u - brace) / fly))
		elseif u < outEnd then tip = grip
		else tip = grip:Lerp(from, easeIn((u - outEnd) / math.max(0.01, backEnd - outEnd))) end
		local f = rigFrame(box, "ZH_Head")
		if f then
			local dir = (grip - from).Magnitude > 0.01 and (grip - from).Unit or root.CFrame.LookVector
			local rel = root.CFrame.Rotation:Inverse() * f.Rotation
			placeRig(box, "ZH_Head", CFrame.new(tip) * CFrame.lookAt(Vector3.zero, dir).Rotation * rel)
		end
		hideOldClaw(tip, 6 * k)
	else
		localRig(box, "ZH_Head", CFrame.identity)
	end
	if live and st.zhA ~= at then
		st.zhA = at
		note("zhook", "reel:" .. tostring(result))
	end
	local h0 = since(char, "TheriReelHitAt")
	if h0 >= at and at > 0 and st.zhH ~= h0 and t >= h0 and t < h0 + 1 then
		st.zhH = h0
		note("zhook", "hit")
		local c = centreOf(cached(st, box, "zhHead", {"ZH_Hub", "ZH_Prong"}))
		if c then flash(c, C.red, 1.5 * k, 7 * k, 0.3) end
	end
end

-- WING VOLLEY (Blade Wings): the blades flip up one after the other, the edges heat, a flash at the release -------------
local function featherStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriFeatherAt")
	local volley = char:GetAttribute("TheriFeatherVolley") == true
	local rel = num(char, "TheriVolleyRelease") or 0.42
	local u = t - at
	local live = volley and u >= 0 and u < rel + 0.8
	local cancelled = char:GetAttribute("TheriVolleyResult") == "cancelled"
	for _, s in ipairs({{"L", 1}, {"R", 1}}) do -- the R rigs' Z axes are the mirrored L ones reversed: the same sign mirrors the swing
		for i = 0, 5 do
			local a = 0
			if live then
				local up = ease((u - 0.05 - 0.02 * i) / 0.17)
				local down = 1 - ease((u - rel - 0.25) / 0.35)
				a = (75 + 4 * i) * math.min(up, down)
			end
			localRig(box, "ZF_Bl" .. s[1] .. i, CFrame.Angles(0, 0, math.rad(s[2] * a)))
		end
	end
	local heat = 0
	if live then
		heat = ease((u - 0.05) / 0.3) * 0.8
		if u >= rel and u < rel + 0.15 and not cancelled then heat = 1 end
		if u >= rel + 0.15 then heat = 0.8 * (1 - ease((u - rel - 0.15) / 0.5)) end
	end
	glow(cached(st, box, "zfGlow", {"ZF_Edge", "ZF_Strip"}), C.cyanHot, heat)
	if live and st.zfA ~= at then st.zfA = at note("zfeather", "flip") end
	if live and u >= rel and st.zfR ~= at and not cancelled then
		st.zfR = at
		note("zfeather", "release")
		local k = scaleOf(box)
		for _, side in ipairs({"L", "R"}) do
			local h = box:FindFirstChild("ZF_Housing" .. side)
			if h then flash(h.Position, C.cyan, 1.2 * k, 6 * k, 0.3) end
		end
	end
end

-- REAPER VORTEX (Reaper Sleeves): the sheath edges heat to the stab, a flash at the knuckles, a pulse while it lasts -----
local STAB = 0.48
local function harvestStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriVortexAt")
	local start = num(char, "TheriVortexStart") or (at + 0.95)
	local stop = math.max(num(char, "TheriFieldUntil") or (start + 3), at + STAB + 0.5)
	local u = t - at
	local heat = 0
	if u >= 0 and t < stop + 0.4 then
		heat = ease(u / STAB) * 0.85
		if u >= STAB and u < STAB + 0.2 then heat = 1 end
		if u >= STAB + 0.2 then heat = 0.55 + 0.3 * math.sin(t * 7) end
		if t >= stop then heat *= 1 - ease((t - stop) / 0.4) end
	end
	glow(cached(st, box, "zvGlow", {"ZV_Edge", "ZV_KnuckleGlow", "ZV_CuffRing"}), C.orangeHot, heat)
	if u >= 0 and t < stop and st.zvA ~= at then st.zvA = at note("zharvest", "vortex") end
	if u >= STAB and u < STAB + 1 and st.zvS ~= at then
		st.zvS = at
		note("zharvest", "stab")
		local k = scaleOf(box)
		for _, side in ipairs({"L", "R"}) do
			local p = box:FindFirstChild("ZV_Knuckle" .. side)
			if p then flash(p.Position, C.orange, 1.2 * k, 6 * k, 0.3) end
		end
	end
end

-- DASH (Storm Core): the coils and the core charge violet over the delay, a flash at the jolt -------------------------
local function grappleStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriDashAt")
	local dash = char:GetAttribute("TheriDashResult") == "dash"
	local D = num(char, "TheriDashDelay") or 0.16
	local T = num(char, "TheriDashTime") or 0.12
	local u = t - at
	local heat = 0
	if dash and u >= 0 and u < D + T + 0.5 then
		heat = ease(u / math.max(0.05, D)) * (0.75 + 0.25 * math.sin(t * 40))
		if u >= D then heat = u < D + T + 0.05 and 1 or 1 - ease((u - D - T - 0.05) / 0.45) end
	end
	glow(cached(st, box, "zgGlow", {"ZG_CoilL0", "ZG_CoilL2", "ZG_CoilL4", "ZG_CoilR0", "ZG_CoilR2", "ZG_CoilR4", "ZG_Halo",
		"ZG_Core", "ZG_CapRing"}), C.violetHot, heat)
	if dash and u >= D and u < D + 1 and st.zgJ ~= at then
		st.zgJ = at
		note("zgrapple", "jolt")
		local c = box:FindFirstChild("ZG_Core")
		local k = scaleOf(box)
		if c then flash(c.Position, C.violet, 1.5 * k, 8 * k, 0.3) end
	end
end

-- SHIELD WALL (Mane Rotor): the rotors turn, spin up while the wall is up, the tips burn blue, a flash at each block ----
local function deflectStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriDeflectAt")
	local stop = math.max(num(char, "TheriDeflectUntil") or (at + 1), at + 0.3)
	local up = 0
	if t >= at and t < stop + 0.4 then
		up = ease((t - at) / 0.2)
		if t >= stop then up *= 1 - ease((t - stop) / 0.4) end
	end
	st.zdA = ((st.zdA or 0) + dt * math.rad(72 + 1368 * up)) % (2 * math.pi)
	localRig(box, "ZD_RotorL", CFrame.Angles(st.zdA, 0, 0))
	localRig(box, "ZD_RotorR", CFrame.Angles(-st.zdA, 0, 0))
	local b0 = since(char, "TheriDeflectBlockAt")
	local u = up * (0.75 + 0.25 * math.sin(t * 9))
	if b0 >= at and t >= b0 and t < b0 + 0.3 then u = 1 end
	glow(cached(st, box, "zdGlow", {"ZD_Ring", "ZD_VaneTip", "ZD_ManeTip"}), C.blueHot, u)
	if up > 0 and st.zdW ~= at then st.zdW = at note("zdeflect", "wall") end
	if b0 >= at and b0 > 0 and st.zdB ~= b0 and t >= b0 and t < b0 + 1 then
		st.zdB = b0
		note("zdeflect", "block")
		local p = box:FindFirstChild("ZD_ManeBase2")
		local k = scaleOf(box)
		if p then flash(p.Position, C.blue, 1.5 * k, 8 * k, 0.3) end
	end
end

-- OVERCLOCK (Piston Legs, passive): the knee gears turn with the run, the springs pulse, a flash at an extra jump -------
local function clockStep(st, box, dt, t)
	local char = st.char
	local r = hrpOf(char)
	local speed = 0
	if r then
		local v = r.AssemblyLinearVelocity
		speed = Vector3.new(v.X, 0, v.Z).Magnitude
	end
	st.zcA = ((st.zcA or 0) - dt * math.rad(22 * speed)) % (2 * math.pi)
	localRig(box, "ZC_GearL", CFrame.Angles(st.zcA, 0, 0))
	localRig(box, "ZC_GearR", CFrame.Angles(st.zcA, 0, 0))
	local passive = char:GetAttribute("TheriClockPassive") == true
	local run = passive and clamp01((speed - 4) / 12) or 0
	local u = run * (0.5 + 0.5 * math.sin(t * 13))
	local j0 = since(char, "JumpStartedAt")
	local jumpFlash = passive and char:GetAttribute("TheriClockJumpAdded") == true and t >= j0 and t < j0 + 0.5
	if jumpFlash then u = 1 - ease((t - j0) / 0.5) end
	glow(cached(st, box, "zcGlow", {"ZC_SpringL0", "ZC_SpringL2", "ZC_SpringL4", "ZC_SpringR0", "ZC_SpringR2", "ZC_SpringR4",
		"ZC_Seal", "ZC_GearGlow", "ZC_CanBand", "ZC_AnkleGlow"}), C.yellowHot, u)
	if jumpFlash and st.zcJ ~= j0 then
		st.zcJ = j0
		note("zclock", "jump")
		local k = scaleOf(box)
		for _, side in ipairs({"L", "R"}) do
			local p = box:FindFirstChild("ZC_GearDisc" .. side)
			if p then flash(p.Position, C.yellow, 1 * k, 5 * k, 0.3) end
		end
	end
end

-- BOLA (Tail Spool Rig): the lamp and wire heat while it whirls, the cradle's bola hides while TheriMovesFX2 throws it --
local BOLA_WIND = 0.6
local function snareStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "TheriBolaAt")
	local flight = num(char, "TheriBolaFlight") or 0.4
	local u = t - at
	local gone = u >= 0.05 and u < BOLA_WIND + flight + 1.2
	for _, p in ipairs(cached(st, box, "zsBola", {"ZS_Cord", "ZS_WRing", "ZS_Weight"})) do setLTM(p, gone and 1 or 0) end
	local heat = 0
	if u >= 0 and u < BOLA_WIND + 0.5 then
		heat = ease(u / 0.2) * (0.7 + 0.3 * math.sin(t * 30))
		if u >= BOLA_WIND then heat = 1 - ease((u - BOLA_WIND) / 0.5) end
	end
	glow(cached(st, box, "zsGlow", {"ZS_Lamp", "ZS_Wire"}), C.limeHot, heat)
	if u >= 0 and u < 1 and st.zsA ~= at then st.zsA = at note("zsnare", "whirl") end
	if u >= BOLA_WIND and u < BOLA_WIND + 1 and st.zsT ~= at then
		st.zsT = at
		note("zsnare", "throw")
		local p = box:FindFirstChild("ZS_Cradle")
		local k = scaleOf(box)
		if p then flash(p.Position, C.lime, 1 * k, 5 * k, 0.3) end
	end
end

-- the old look: keep every hidden old piece hidden on this client ------------------------------------------------------
local function hideOld(st, key, box)
	local model = box.Parent
	if not model then return end
	local list = st.hidden[key]
	if not list or list.model ~= model then
		list = {model = model}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("KitV2Hidden") == true then list[#list + 1] = d end
		end
		st.hidden[key] = list
	end
	for _, p in ipairs(list) do setLTM(p, 1) end
end

-- tracking -----------------------------------------------------------------------------------------------------------
local function track(char)
	if chars[char] or not char:IsA("Model") then return end
	chars[char] = {char = char, boxes = {}, hidden = {}, lists = {}}
	char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then chars[char] = nil end
	end)
end
local function scanHumanoid(h)
	task.defer(function()
		local ch = h.Parent
		if ch and ch:IsA("Model") then track(ch) end
	end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then scanHumanoid(d) end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then scanHumanoid(d) end
end

local STEPS = {
	{key = "zhook", flag = "Zhook", fn = hookStep},
	{key = "zfeather", flag = "Zfeather", fn = featherStep},
	{key = "zharvest", flag = "Zharvest", fn = harvestStep},
	{key = "zgrapple", flag = "Zgrapple", fn = grappleStep},
	{key = "zdeflect", flag = "Zdeflect", fn = deflectStep},
	{key = "zclock", flag = "Zclock", fn = clockStep},
	{key = "zsnare", flag = "Zsnare", fn = snareStep},
}
local wasOn = {}
local lastCount = -1
RunService.RenderStepped:Connect(function(dt)
	local t = now()
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero
	local count = 0
	for char, st in pairs(chars) do
		local r = hrpOf(char)
		local any = false
		if r and (r.Position - camPos).Magnitude < DRAW_DIST then
			for _, s in ipairs(STEPS) do
				local box = boxOf(st, s.key)
				if box then
					any = true
					if on("Hide") then
						local ok, err = pcall(hideOld, st, s.key, box)
						if not ok and not st.warnedHide then st.warnedHide = true warn("TheriKitV2FX hide: " .. tostring(err)) end
					end
					if on(s.flag) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok and not st.warned then st.warned = true warn("TheriKitV2FX " .. s.key .. ": " .. tostring(err)) end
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
		player:SetAttribute("TheriKitFXChars", count)
	end
end)
