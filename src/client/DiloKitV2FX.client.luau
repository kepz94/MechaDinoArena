-- DiloKitV2FX v1.0 (Mecha Dino Arena) — Dilo Kit v1.0 pass 2: the effects of the new Dilo part looks (LocalScript in
-- StarterPlayerScripts; every client draws every Dilo within DRAW_DIST). Kepu 2026-12-08 16:07 "All good" (mockup
-- docs/mockups/dilo_kit_v1.0, artifact RW9rreCaxk8ecfDzW5pBdG). Same approach as TheriKitV2FX 1.0. Additive: it only moves
-- the KitV2_<key> rigs (KitJoint_<rig> welds, from KitRestC0), recolours / hides kit pieces locally and re-adorns
-- DiloMovesFX's scope glint; every move script, DiloMovesFX, DiloPartsVFX and DiloPose run as before. Reads the character
-- stamps of DiloMovesServer:
--   dgatling (Twin Venom Repeaters, Venom Gatling): DiloGatlingAt (+ Windup / Time) -> both barrel clusters (rigs DG_SpinL /
--     R, local Z, opposite ways) spin up over the wind-up to 1440 deg/s, hold while it fires, wind down over 0.8 s; the collars,
--     lamps and drum rings heat green; each new DiloGatlingShot -> full glow for 0.08 s and a small green flash at the bores
--     of its side (shot i: odd = the "L" side).
--   dmortar (Shoulder Mortar, Toxin Mortar): DiloMortarAt -> the tube (rig DM_Tube) tips up 10 deg (local X) to the fire
--     (DiloMortarFireAt), kicks back 0.55 x k along its +Z at the fire and settles over 0.3 s; the bands heat yellow; the front
--     rack canister (DM_Can1 pieces) hides from the fire for 2.4 s (DiloMovesFX / DiloPartsVFX draw the flying one); a yellow
--     flash at the bore.
--   dhiss (Speaker Hood, Hiss): DiloHissAt -> the speaker rings and vents flicker pink up to DiloHissBlastAt, a pink flash at
--     the middle speaker of each side at the blast, then cool over 0.5 s.
--   dspine (Barb Crown, Spine Burst): DiloSpineAt -> the barbs (rigs DS_Barb<side><n>) slide out 0.25 x k along their -Z over
--     DiloSpineWindup, the tips and magazine windows heat cyan; at DiloSpineBurstAt a cyan flash at each tip and the barbs
--     hide for 1.2 s (as DiloMovesFX's), a cyan pulse when they come back.
--   dpump (Back Pump, Antivenom Pump): DiloPumpAt -> the plunger (rig DP_Plunger) rises 0.55 x k (local Y) to the jolt
--     (DiloPumpJoltAt), slams to -0.12 x k and settles; the column, handle and needles heat blue; a blue flash at the column at
--     the jolt; while DiloImmuneUntil the column pulses; each DiloImmuneBlockAt -> full glow for 0.15 s.
--   djets (Tail Booster, Spring Jets): DiloJetsAt with DiloJetsResult "dash" -> the mouth rings and springs heat orange over
--     DiloJetsDelay, full while it dashes (DiloJetsTime), cool over 0.5 s.
--   dover (Venom Reactor, Overdrive): DiloOverdriveAt -> the 3 fins (rigs DO_Fin0-2, local X) flare -28 deg one after the
--     other up to DiloOverdriveStartAt and flutter while it runs (to DiloOverdriveUntil), fold back over 0.6 s; the core, fin
--     edges and lines heat violet and pulse; a violet flash at the core at the start.
--   dscope (Head Scope, Sniper Scope): DiloScoping (or, on the owner's client, DiloScopeAim) -> the arm (rig DC_Arm, local Z)
--     swings -50 deg over 0.2 s and back after; the lens and laser dot heat red with the charge (DiloScopeStartAt, 1 s; up to 0.55 toward white, so the lens stays red); a red
--     flash at the lens at DiloScopeShotAt. DiloMovesFX's glint (BillboardGui "DiloScopeGlint" + its PointLight, other
--     players' dilos) is moved from the old hidden lens to the new lens DC_Lens.
--   Hood: the speaker rigs (DH_Spk*) and barb rigs (DS_Barb*) ride the hood plates (DiloKitV2Server mounts); their pieces copy
--     the plate's LocalTransparencyModifier every frame (DiloPose hides the open hood locally), as DiloMovesFX does for the old
--     hood pieces (DPartFrill).
--   Hide: every old piece marked KitV2Hidden by DiloKitV2Server is held at LocalTransparencyModifier 1 every frame.
-- Switches (script attributes, default true, read every frame): DiloKitFXEnabled, DiloKitFX<Key>Enabled (Dgatling, Dmortar,
--   Dhiss, Dspine, Dpump, Djets, Dover, Dscope, Hood, Hide); a part turned off puts its kit back to the rest look.
-- Diagnostics (LocalPlayer): DiloKitFXVersion, DiloKitFXChars (Dilos drawn), DiloKitFXEvents (count), DiloKitFXLast
--   ("<key>:<event>").
-- v1.1 (Dilo Parts Rework v1.0, MDA-643, plan docs/plans/DILO_PARTS_REWORK_v1.0.md "Stamp contract"): Venom Wake keeps the jets
--   stamps (DiloJetsAt / From / To / Time), so while the Dilo's DiloWakeOn is true (written before each Venom Wake dash's
--   DiloJetsAt) the Tail Booster's heat-up and its "djets:dash" note are skipped for that dash (DiloReworkFX 1.0 draws the Venom
--   Ramjets). Switch: script attribute DiloKitFXWakeSkipEnabled (default true, read every frame; false = 1.0).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 skip the Tail Booster heat while DiloWakeOn (Venom Wake)
local player = Players.LocalPlayer
player:SetAttribute("DiloKitFXVersion", VERSION)
if script:GetAttribute("DiloKitFXEnabled") == nil then script:SetAttribute("DiloKitFXEnabled", true) end
local FLAGS = {"Dgatling", "Dmortar", "Dhiss", "Dspine", "Dpump", "Djets", "Dover", "Dscope", "Hood", "Hide"}
for _, k in ipairs(FLAGS) do
	if script:GetAttribute("DiloKitFX" .. k .. "Enabled") == nil then script:SetAttribute("DiloKitFX" .. k .. "Enabled", true) end
end
if script:GetAttribute("DiloKitFXWakeSkipEnabled") == nil then script:SetAttribute("DiloKitFXWakeSkipEnabled", true) end -- v1.1
local function on(flag)
	return script:GetAttribute("DiloKitFXEnabled") ~= false and script:GetAttribute("DiloKitFX" .. flag .. "Enabled") ~= false
end

local DRAW_DIST = 260
local C = {
	green = Color3.fromRGB(156, 240, 90), greenHot = Color3.fromRGB(232, 255, 206),
	yellow = Color3.fromRGB(255, 210, 26), yellowHot = Color3.fromRGB(255, 248, 210),
	pink = Color3.fromRGB(255, 79, 216), pinkHot = Color3.fromRGB(255, 222, 248),
	cyan = Color3.fromRGB(95, 232, 255), cyanHot = Color3.fromRGB(224, 252, 255),
	blue = Color3.fromRGB(77, 163, 255), blueHot = Color3.fromRGB(214, 236, 255),
	orange = Color3.fromRGB(255, 122, 26), orangeHot = Color3.fromRGB(255, 226, 190),
	violet = Color3.fromRGB(166, 107, 255), violetHot = Color3.fromRGB(240, 228, 255),
	red = Color3.fromRGB(255, 48, 64), redHot = Color3.fromRGB(255, 205, 200),
}

local fxFolder = Instance.new("Folder")
fxFolder.Name = "DiloKitFX_" .. player.Name
fxFolder.Parent = workspace

local events = 0
local function note(key, what)
	events += 1
	player:SetAttribute("DiloKitFXEvents", events)
	player:SetAttribute("DiloKitFXLast", key .. ":" .. what)
end
local function now() return workspace:GetServerTimeNow() end
local function num(inst, a) local v = inst:GetAttribute(a) return type(v) == "number" and v or nil end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function ease(t) t = clamp01(t) return t * t * (3 - 2 * t) end
local function easeOut(t) t = clamp01(t) return 1 - (1 - t) * (1 - t) end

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
-- a rig turned / moved in its own rest frame
local function localRig(box, rig, offset)
	local w, rest = joint(box, rig)
	if w then setJoint(w, rest, offset) end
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
	local m = st.char:FindFirstChild("DPart_" .. key)
	b = m and m:FindFirstChild("KitV2_" .. key)
	st.boxes[key] = b
	return b
end
local function hrpOf(char) return char:FindFirstChild("HumanoidRootPart") end
local function since(char, a) local v = num(char, a) return v or -1e9 end
local function glow(list, hot, u)
	for _, p in pairs(list) do if p then setColor(p, baseColor(p):Lerp(hot, clamp01(u))) end end
end
-- the hood rigs' pieces: {piece, rig group} (a piece's rig is named by its side + number: DH_CapL3 -> DH_SpkL3)
local function hoodList(st, box, key)
	local c = st.lists["hood_" .. key]
	if c and c.box == box then return c.list end
	local list = {}
	local pre, rigPre = key == "dhiss" and "DH_" or "DS_", key == "dhiss" and "DH_Spk" or "DS_Barb"
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") and d.Name:sub(1, 3) == pre then
			local tag = d.Name:match("^" .. pre .. "%a-([LR]%d)")
			local w = tag and joint(box, rigPre .. tag)
			if w then list[#list + 1] = {p = d, w = w, tag = tag} end
		end
	end
	st.lists["hood_" .. key] = {box = box, list = list}
	return list
end
local function hoodLTM(st, box, key, extra)
	local hood = on("Hood")
	for _, e in ipairs(hoodList(st, box, key)) do
		local v = 0
		if hood then
			local p0 = e.w.Part0
			if p0 and p0.Name:find("frill") then v = p0.LocalTransparencyModifier end
		end
		if extra and extra > v then v = extra end
		setLTM(e.p, v)
	end
end

-- VENOM GATLING (Twin Venom Repeaters): the barrels spin up, the collars heat, a flash per shot ---------------------------
local function gatlingStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloGatlingAt")
	local W = num(char, "DiloGatlingWindup") or 0.25
	local T = num(char, "DiloGatlingTime") or 1
	local u = t - at
	local rate, heat = 0, 0
	if u >= 0 and u < W + T + 0.8 then
		if u < W then rate, heat = 1440 * ease(u / math.max(0.05, W)), 0.6 * ease(u / math.max(0.05, W))
		elseif u < W + T then rate, heat = 1440, 0.6
		else
			local v = 1 - ease((u - W - T) / 0.8)
			rate, heat = 1440 * v, 0.6 * v
		end
	end
	st.dgAng = ((st.dgAng or 0) + rate * dt) % 360
	localRig(box, "DG_SpinL", CFrame.Angles(0, 0, math.rad(-st.dgAng)))
	localRig(box, "DG_SpinR", CFrame.Angles(0, 0, math.rad(st.dgAng)))
	local shot = char:GetAttribute("DiloGatlingShot")
	if type(shot) == "string" and shot ~= st.dgShot then
		local first = st.dgShot == nil
		st.dgShot = shot
		local i = tonumber(shot:match("^(%d+)"))
		if not first and i and u >= 0 and u < W + T + 0.5 then
			st.dgShotT = t
			local k = scaleOf(box)
			local c = centreOf(cached(st, box, i % 2 == 1 and "dgBoreL" or "dgBoreR", {i % 2 == 1 and "DG_BoreL" or "DG_BoreR"}))
			if c then flash(c, C.green, 0.6 * k, 2.2 * k, 0.12) end
			note("dgatling", "shot")
		end
	end
	if st.dgShotT and t - st.dgShotT < 0.08 then heat = 1 end
	glow(cached(st, box, "dgGlow", {"DG_Collar", "DG_Lamp", "DG_DrumGlow"}), C.greenHot, heat)
end

-- TOXIN MORTAR (Shoulder Mortar): the tube tips up, kicks back at the fire, the rack canister leaves -----------------------
local MORTAR_RELOAD = 2.4
local function mortarStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloMortarAt")
	local fire = num(char, "DiloMortarFireAt")
	if not fire or fire < at then fire = at + (num(char, "DiloMortarWindup") or 0.55) end
	local k = scaleOf(box)
	local tilt, kick, heat = 0, 0, 0
	local u = t - at
	if u >= 0 and u < 6 then
		local wind = math.max(0.05, fire - at)
		if t < fire then tilt, heat = ease(u / wind), 0.7 * ease(u / wind)
		elseif t < fire + 0.35 then tilt, heat = 1, 1 - (t - fire) / 0.35 * 0.3
		elseif t < fire + 0.65 then tilt, heat = 1 - ease((t - fire - 0.35) / 0.3), 0.7 * (1 - ease((t - fire - 0.35) / 0.3)) end
		local f = t - fire
		if f >= 0 and f < 0.3 then kick = f < 0.04 and f / 0.04 or 1 - ease((f - 0.04) / 0.26) end
	end
	localRig(box, "DM_Tube", CFrame.Angles(math.rad(10 * tilt), 0, 0) * CFrame.new(0, 0, 0.55 * k * kick))
	glow(cached(st, box, "dmGlow", {"DM_Band0", "DM_CanBand0", "DM_CanCap0"}), C.yellowHot, heat)
	local gone = u >= 0 and t >= fire and t < fire + MORTAR_RELOAD
	for _, p in ipairs(cached(st, box, "dmCan1", {"DM_CanBand1", "DM_CanBody1", "DM_CanCap1"})) do setLTM(p, gone and 1 or 0) end
	if u >= 0 and t >= fire and t < fire + 1 and st.dmF ~= fire then
		st.dmF = fire
		note("dmortar", "fire")
		local b = box:FindFirstChild("DM_Bore")
		if b then flash(b.Position, C.yellow, 1 * k, 4.5 * k, 0.25) end
	end
end

-- HISS (Speaker Hood): the speakers flicker pink in the wind-up, a flash at each side's middle speaker at the blast --------
local function hissStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloHissAt")
	local blast = num(char, "DiloHissBlastAt")
	if not blast or blast < at then blast = at + (num(char, "DiloHissWindup") or 0.5) end
	local heat = 0
	if t >= at and t < blast then heat = ease((t - at) / math.max(0.05, blast - at)) * (0.65 + 0.35 * math.sin(t * 52))
	elseif t >= blast and t < blast + 0.6 then heat = t < blast + 0.1 and 1 or 1 - ease((t - blast - 0.1) / 0.5) end
	glow(cached(st, box, "dhGlow", {"DH_Glow", "DH_Vent0", "DH_Vent2"}), C.pinkHot, heat)
	if t >= blast and t < blast + 1 and st.dhB ~= blast and t - at < 5 then
		st.dhB = blast
		note("dhiss", "blast")
		local k = scaleOf(box)
		for _, n in ipairs({"DH_CapL3", "DH_CapR3"}) do
			local p = box:FindFirstChild(n)
			if p and p.LocalTransparencyModifier < 1 then flash(p.Position, C.pink, 1 * k, 4 * k, 0.25) end
		end
	end
	if box.Parent then hoodLTM(st, box, "dhiss") end
end

-- SPINE BURST (Barb Crown): the barbs slide out and heat cyan, a flash at each tip, they hide while they reload ----------
local SPINE_RELOAD = 1.2
local function spineStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloSpineAt")
	local burst = num(char, "DiloSpineBurstAt")
	if not burst or burst < at then burst = at + (num(char, "DiloSpineWindup") or 0.42) end
	local k = scaleOf(box)
	local ext, heat = 0, 0
	if t >= at and t < burst then
		ext = ease((t - at) / math.max(0.05, burst - at))
		heat = ext
	elseif t >= burst + SPINE_RELOAD and t < burst + SPINE_RELOAD + 0.5 then
		heat = 1 - ease((t - burst - SPINE_RELOAD) / 0.5)
	end
	for _, side in ipairs({"L", "R"}) do
		for n = 1, 6 do localRig(box, "DS_Barb" .. side .. n, CFrame.new(0, 0, -0.25 * k * ext)) end
	end
	glow(cached(st, box, "dsGlow", {"DS_Tip", "DS_MagWin"}), C.cyanHot, heat)
	local hidden = t >= burst and t < burst + SPINE_RELOAD and t - at < 5
	if t >= burst and t < burst + 1 and st.dsB ~= burst and t - at < 5 then
		st.dsB = burst
		note("dspine", "burst")
		for _, side in ipairs({"L", "R"}) do
			for n = 1, 6 do
				local tip = cached(st, box, "dsTip" .. side .. n, {"DS_Tip" .. side .. n .. "_"})
				local c = centreOf(tip)
				if c and tip[1].LocalTransparencyModifier < 1 then flash(c, C.cyan, 0.5 * k, 2.2 * k, 0.2) end
			end
		end
	end
	hoodLTM(st, box, "dspine", hidden and 1 or 0)
end

-- ANTIVENOM PUMP (Back Pump): the plunger primes up, slams at the jolt, the column glows; it pulses while immune ---------
local function pumpStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloPumpAt")
	local jolt = num(char, "DiloPumpJoltAt")
	if not jolt or jolt < at then jolt = at + (num(char, "DiloPumpWindup") or 0.6) end
	local k = scaleOf(box)
	local up, heat = 0, 0
	if t >= at and t < jolt then
		local p = clamp01((t - at) / math.max(0.05, jolt - at - 0.06))
		up = 0.55 * easeOut(p)
		if t > jolt - 0.06 then up = 0.55 * (1 - (t - (jolt - 0.06)) / 0.06) end
		heat = 0.75 * ease(p)
	elseif t >= jolt and t < jolt + 0.3 then
		up = -0.12 * (1 - ease((t - jolt) / 0.3))
		heat = 1 - 0.4 * ease((t - jolt) / 0.3)
	end
	local imm = num(char, "DiloImmuneUntil")
	if imm and t < imm and t >= jolt then heat = math.max(heat, 0.35 + 0.25 * math.sin(t * 6)) end
	local blk = num(char, "DiloImmuneBlockAt")
	if blk and t >= blk and t < blk + 0.15 then heat = 1 end
	localRig(box, "DP_Plunger", CFrame.new(0, up * k, 0))
	glow(cached(st, box, "dpGlow", {"DP_Fluid", "DP_HandleGlow", "DP_GaugeNeedle"}), C.blueHot, heat)
	if t >= jolt and t < jolt + 1 and st.dpJ ~= jolt and t - at < 5 then
		st.dpJ = jolt
		note("dpump", "jolt")
		local f = box:FindFirstChild("DP_Fluid")
		if f then flash(f.Position, C.blue, 1.2 * k, 5 * k, 0.3) end
	end
end

-- SPRING JETS (Tail Booster): the mouths and springs heat orange over the delay, full while it dashes -------------------
local function jetsStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloJetsAt")
	local dash = char:GetAttribute("DiloJetsResult") == "dash"
	if dash and char:GetAttribute("DiloWakeOn") == true and script:GetAttribute("DiloKitFXWakeSkipEnabled") ~= false then dash = false end -- v1.1
	local D = num(char, "DiloJetsDelay") or 0.1
	local T = num(char, "DiloJetsTime") or 0.3
	local u = t - at
	local heat = 0
	if dash and u >= 0 and u < D + T + 0.5 then
		if u < D then heat = 0.6 * ease(u / math.max(0.03, D))
		elseif u < D + T then heat = 1
		else heat = 1 - ease((u - D - T) / 0.5) end
	end
	glow(cached(st, box, "djGlow", {"DJ_Glow", "DJ_Spring0", "DJ_Spring2"}), C.orangeHot, heat)
	if dash and u >= D and u < D + 1 and st.djA ~= at then
		st.djA = at
		note("djets", "dash")
	end
end

-- OVERDRIVE (Venom Reactor): the fins flare one after the other, the core heats violet, a flash at the start -----------
local function overStep(st, box, dt, t)
	local char = st.char
	local at = since(char, "DiloOverdriveAt")
	local start = num(char, "DiloOverdriveStartAt")
	local untl = num(char, "DiloOverdriveUntil")
	local k = scaleOf(box)
	local active = start ~= nil and untl ~= nil and t >= at and t < untl + 0.6 and start >= at
	for i = 0, 2 do
		local a = 0
		if active then
			local w = math.max(0.05, start - at)
			if t < start then a = ease((t - at - w * 0.15 * i) / math.max(0.05, w * 0.7))
			elseif t < untl then a = 1
			else a = 1 - ease((t - untl) / 0.6) end
		end
		local flutter = (active and t >= start and t < untl) and 4 * math.sin(t * 14 + i) or 0
		localRig(box, "DO_Fin" .. i, CFrame.Angles(math.rad(-28 * a + flutter), 0, 0))
	end
	local heat = 0
	if active then
		if t < start then heat = 0.7 * ease((t - at) / math.max(0.05, start - at))
		elseif t < untl then heat = t < start + 0.15 and 1 or 0.6 + 0.3 * math.sin(t * 7)
		else heat = 0.6 * (1 - ease((t - untl) / 0.6)) end
	end
	glow(cached(st, box, "doGlow", {"DO_Core", "DO_FinEdge", "DO_Line"}), C.violetHot, heat)
	if active and t >= start and t < start + 1 and st.doS ~= start then
		st.doS = start
		note("dover", "start")
		local c = box:FindFirstChild("DO_Core")
		if c then flash(c.Position, C.violet, 1.2 * k, 6 * k, 0.3) end
	end
end

-- SNIPER SCOPE (Head Scope): the arm swings down while scoping, the lens heats with the charge, a flash at the shot ------
local SCOPE_SWING = 0.2
local function oldLens(st, box)
	local m = box.Parent
	if st.oldLens and st.oldLens.Parent and st.oldLensModel == m then return st.oldLens end
	st.oldLens, st.oldLensModel = nil, m
	if not m then return nil end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("DPartRole") == "lens" and not d:IsDescendantOf(box) then st.oldLens = d break end
	end
	return st.oldLens
end
local function scopeStep(st, box, dt, t)
	local char = st.char
	local scoping = char:GetAttribute("DiloScoping") == true
		or (char == player.Character and char:GetAttribute("DiloScopeAim") == true)
	st.dcS = clamp01((st.dcS or 0) + (scoping and dt or -dt) / SCOPE_SWING)
	localRig(box, "DC_Arm", CFrame.Angles(0, 0, math.rad(-50 * ease(st.dcS))))
	local heat = 0
	local sa = num(char, "DiloScopeStartAt")
	if scoping and sa then heat = 0.3 + 0.7 * ease((t - sa) / 1) end
	local shotAt = num(char, "DiloScopeShotAt")
	if shotAt and t >= shotAt and t < shotAt + 0.2 then heat = 1 end
	glow(cached(st, box, "dcGlow", {"DC_Lens", "DC_Dot"}), C.redHot, 0.55 * heat * (scoping and (0.85 + 0.15 * math.sin(t * 30)) or 1))
	local lens = box:FindFirstChild("DC_Lens")
	if shotAt and t >= shotAt and t < shotAt + 1 and st.dcShot ~= shotAt then
		st.dcShot = shotAt
		note("dscope", "shot")
		if lens then flash(lens.Position, C.red, 0.5 * scaleOf(box), 2.5 * scaleOf(box), 0.15) end
	end
	-- DiloMovesFX's glint: from the old hidden lens to the new one
	local old = lens and oldLens(st, box)
	if old then
		for _, d in ipairs(old:GetChildren()) do
			if d:IsA("PointLight") then d.Parent = lens end
		end
		local folder = workspace:FindFirstChild("DiloMovesFX_Local")
		if folder then
			for _, g in ipairs(folder:GetChildren()) do
				if g:IsA("BillboardGui") and g.Name == "DiloScopeGlint" and g.Adornee == old then
					g.Adornee = lens
					note("dscope", "glint")
				end
			end
		end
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
	{key = "dgatling", flag = "Dgatling", fn = gatlingStep},
	{key = "dmortar", flag = "Dmortar", fn = mortarStep},
	{key = "dhiss", flag = "Dhiss", fn = hissStep},
	{key = "dspine", flag = "Dspine", fn = spineStep},
	{key = "dpump", flag = "Dpump", fn = pumpStep},
	{key = "djets", flag = "Djets", fn = jetsStep},
	{key = "dover", flag = "Dover", fn = overStep},
	{key = "dscope", flag = "Dscope", fn = scopeStep},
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
						if not ok and not st.warnedHide then st.warnedHide = true warn("DiloKitV2FX hide: " .. tostring(err)) end
					end
					if on(s.flag) then
						wasOn[box] = true
						local ok, err = pcall(s.fn, st, box, dt, t)
						if not ok and not st.warned then st.warned = true warn("DiloKitV2FX " .. s.key .. ": " .. tostring(err)) end
					else
						if wasOn[box] then
							wasOn[box] = nil
							resetBox(box)
						end
						if s.key == "dhiss" or s.key == "dspine" then pcall(hoodLTM, st, box, s.key) end -- the hood still hides them
					end
				end
			end
		end
		if any then count += 1 end
	end
	if count ~= lastCount then
		lastCount = count
		player:SetAttribute("DiloKitFXChars", count)
	end
end)
