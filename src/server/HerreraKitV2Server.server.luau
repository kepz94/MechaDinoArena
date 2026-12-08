-- HerreraKitV2Server v1.1 (Mecha Dino Arena) — v1.1: hip mount (Kepu 2026-12-07 18:51 "Hip mount", mockup
-- docs/mockups/herrera_kit_v1.1_picks option B, artifact SF7CCoAfBS95MGtdasaffa): while a Herrera has both the smoke and
-- the plating kits, the two smoke canisters (every SP_ piece left / right of the centre line, the louvre hinges, and the
-- moved "nozzle") sit 0.6 out to their side and 0.35 lower, on the hips, clear of plates 4 and 5; the saddle and gauge stay.
-- Back to the 1.0 spot when the plating model goes. Switch HerreraKitV2HipMountEnabled (default true; read at each check);
-- diagnostics: script HerreraKitV2HipMounts (shifts), character + box KitV2HipMount.
-- v1.0 — Herrera Kit v1.0 pass 1: the new part looks on the Herrera. Kepu 2026-12-07
-- 15:44 "Okay next" -> mockup docs/mockups/herrera_kit_v1.0 (artifact CmWNKJ7LaFdBcjtC2bcGWM) -> 18:07 "Publish then build
-- Herrera kit". Additive: no part script changed; HerreraPartsServer still builds every "HPart_<id>" model and every move
-- script runs as before. Same approach as PachyKitV2Server 1.1 / RaptorKitV2Server 1.0.
-- When one of these models appears on a Herrera (a character with Species "Herrera"), ServerStorage.DinoArcade.HerreraKitLooksV2
-- adds "KitV2_<key>" inside it and every old look piece of that model is held at Transparency 1 (attribute KitV2HidT = the
-- old value when it was visible) and marked KitV2Hidden = true (all of them, also the ones already invisible, so
-- HerreraKitV2FX can keep them hidden on each client: HerreraPartsAnim sets some pieces' Transparency locally). The old pieces
-- stay as invisible anchors, so every effect and script that finds them by name / HPartRole keeps working:
--   HPart_quills -> quills (twin shoulder pods; the 8 "tip" pieces are moved onto the 5 tube mouths in turn, so the quills
--     and the launch puffs of HerreraMovesFX leave the new tubes)
--   HPart_glider -> glider (sword wings, rest pose open; HerreraKitV2FX folds them along the flanks while not gliding)
--   HPart_smoke -> smoke (twin hip canisters; the "nozzle" piece is moved onto the left vent, where the haze pours from)
--   HPart_strobe -> strobe (11 lamps round the frill rim; the 11 "led" pieces are moved onto the lamps)
--   HPart_plating -> plating (10 lamellar plates; the 7 back quills stay hidden by HerreraPartsServer, as now)
--   HPart_breaker -> breaker (twin tesla coils; the 2 "tip" pieces are moved onto the orbs, so the arcs and bolts jump
--     between the new orbs)
--   HPart_caltrops -> caltrops (tail hopper; the "chute" piece is moved onto the new chute, where the spikes leave)
--   HPart_goo -> goo (neck sacs + jaw nozzle; the "muzzle" piece is moved onto the jaw nozzle mouth: HerreraMovesServer
--     starts the blob there)
--   HPart_hadren -> hadren (side stim vial)
--   HPart_cmissile -> cmissile (back cradle + missile; the "missile" pieces are moved onto the new missile's nose, where
--     HerreraMissileFX starts the launch)
--   .Position only on the moved pieces (WeldConstraint-joined: only that piece re-offsets).
-- Lab cards (ReplicatedStorage.LabPreviews): quills / glider / smoke / strobe / plating / breaker / caltrops / goo / hadren /
--   cmissile are rebuilt with the kit looks (attribute KitV2Preview), from a Herrera mannequin and HerreraPartsServer's
--   BuildPreview_<id>.
-- Switches (script attributes, default true): HerreraKitV2Enabled (all), HerreraKitV2<Flag>Enabled per part (Quills, Glider,
--   Smoke, Strobe, Plating, Breaker, Caltrops, Goo, Hadren, Cmissile), HerreraKitV2LabEnabled, HerreraKitV2MoveEnabled (the
--   role piece moves above; false = the effects start at the old spots). Read when a model appears (turning one off later
--   keeps the dressed models until the next build).
-- Diagnostics: script HerreraKitV2ServerVersion, HerreraKitV2Dressed (count), HerreraKitV2LabCards, HerreraKitV2Moved
--   (role pieces moved); character KitV2_<key> ("on" / "off" / "noModule" / reason).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.1"
script:SetAttribute("HerreraKitV2ServerVersion", VERSION)
if script:GetAttribute("HerreraKitV2Enabled") == nil then script:SetAttribute("HerreraKitV2Enabled", true) end

local KEYS = {
	HPart_quills = {key = "quills", flag = "Quills"}, HPart_glider = {key = "glider", flag = "Glider"},
	HPart_smoke = {key = "smoke", flag = "Smoke"}, HPart_strobe = {key = "strobe", flag = "Strobe"},
	HPart_plating = {key = "plating", flag = "Plating"}, HPart_breaker = {key = "breaker", flag = "Breaker"},
	HPart_caltrops = {key = "caltrops", flag = "Caltrops"}, HPart_goo = {key = "goo", flag = "Goo"},
	HPart_hadren = {key = "hadren", flag = "Hadren"}, HPart_cmissile = {key = "cmissile", flag = "Cmissile"},
}
for _, f in ipairs({"Quills", "Glider", "Smoke", "Strobe", "Plating", "Breaker", "Caltrops", "Goo", "Hadren", "Cmissile", "Lab", "Move"}) do
	if script:GetAttribute("HerreraKitV2" .. f .. "Enabled") == nil then script:SetAttribute("HerreraKitV2" .. f .. "Enabled", true) end
end
if script:GetAttribute("HerreraKitV2HipMountEnabled") == nil then script:SetAttribute("HerreraKitV2HipMountEnabled", true) end -- 1.1

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("HerreraKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r else warn("HerreraKitV2Server: " .. tostring(r)) end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("HerreraKitV2Enabled") ~= false and script:GetAttribute("HerreraKitV2" .. flag .. "Enabled") ~= false
end
local function bump(a)
	script:SetAttribute(a, (script:GetAttribute(a) or 0) + 1)
end

-- hide every old piece of the model (outside the kit box); keep a hidden piece hidden if its script sets Transparency again
local function hideOld(model, box)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsDescendantOf(box) then
			d:SetAttribute("KitV2Hidden", true)
			if d.Transparency < 1 then
				d:SetAttribute("KitV2HidT", d.Transparency)
				d.Transparency = 1
			end
			if not d:GetAttribute("KitV2Guarded") then
				d:SetAttribute("KitV2Guarded", true)
				d:GetPropertyChangedSignal("Transparency"):Connect(function()
					if d.Transparency ~= 1 and d:GetAttribute("KitV2Hidden") == true then d.Transparency = 1 end
				end)
			end
		end
	end
end

-- the old role pieces (direct children of the model, as the move scripts read them)
local function rolePieces(model, role)
	local out = {}
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("BasePart") and d:GetAttribute("HPartRole") == role then out[#out + 1] = d end
	end
	table.sort(out, function(a, b) return a.Name < b.Name end)
	return out
end
local function moveTo(p, w)
	if not (p and w) then return end
	p.Position = w
	bump("HerreraKitV2Moved")
end
local function kitPos(box, name) local p = box:FindFirstChild(name) return p and p:IsA("BasePart") and p.Position or nil end
-- a point at the open end of a tube piece: from its centre, along its long axis (X for cylinders), on the side away from `away`
local function endOf(box, name, away)
	local p = box:FindFirstChild(name)
	if not (p and p:IsA("BasePart")) then return nil end
	local ax = p.CFrame.RightVector
	if away and ax:Dot(p.Position - away) < 0 then ax = -ax end
	return p.Position + ax * (p.Size.X / 2)
end

local AFTER = {}
AFTER.quills = function(model, box)
	local mouths = {}
	for _, n in ipairs({"QL_MouthL0", "QL_MouthR0", "QL_MouthL1", "QL_MouthR1", "QL_MouthL2"}) do -- left / right in turn
		local w = kitPos(box, n)
		if w then mouths[#mouths + 1] = w end
	end
	if #mouths == 0 then return end
	for i, p in ipairs(rolePieces(model, "tip")) do moveTo(p, mouths[(i - 1) % #mouths + 1]) end
end
AFTER.smoke = function(model, box)
	for _, p in ipairs(rolePieces(model, "nozzle")) do moveTo(p, kitPos(box, "SP_VentL")) end
end
AFTER.strobe = function(model, box)
	local lamps = {}
	for i = 0, 10 do local w = kitPos(box, "SF_Lamp" .. i) if w then lamps[#lamps + 1] = w end end
	if #lamps == 0 then return end
	for i, p in ipairs(rolePieces(model, "led")) do moveTo(p, lamps[(i - 1) % #lamps + 1]) end
end
AFTER.breaker = function(model, box)
	local orbs = {kitPos(box, "SB_OrbL"), kitPos(box, "SB_OrbR")}
	for i, p in ipairs(rolePieces(model, "tip")) do moveTo(p, orbs[(i - 1) % 2 + 1]) end
end
AFTER.caltrops = function(model, box)
	for _, p in ipairs(rolePieces(model, "chute")) do moveTo(p, kitPos(box, "RC_Chute")) end
end
AFTER.goo = function(model, box)
	local w = kitPos(box, "GB_Mouth")
	for _, p in ipairs(rolePieces(model, "muzzle")) do moveTo(p, w) end
end
AFTER.cmissile = function(model, box)
	local w = endOf(box, "CM_Nose", kitPos(box, "CM_Body"))
	for _, p in ipairs(rolePieces(model, "missile")) do moveTo(p, w) end
end

-- 1.1 hip mount: shift the smoke canisters (sign 1 = onto the hips, -1 = back to the 1.0 spot). Offsets are in the kit
-- space (the Herrera's model space, +X = the "...L" side), turned into the Torso Root's space by R0 (HerreraKitLooksV2).
local HIP_OUT, HIP_DOWN = 0.6, 0.35
local R0CF = CFrame.new(0, 0, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0)
local function isGroup(p) return p and p.Name:sub(1, 9) == "KitGroup_" end
local function hipShift(char, model, box, sign)
	local seg = char:FindFirstChild("Torso")
	local root = seg and seg:FindFirstChild("Root")
	if not (root and root:IsA("BasePart")) then return false end
	local k = box:GetAttribute("KitV2Scale") or 1
	local function sideOf(p)
		local x = R0CF:VectorToWorldSpace(root.CFrame:PointToObjectSpace(p.Position)).X / k
		if x > 0.15 then return 1 elseif x < -0.15 then return -1 end
		return 0
	end
	local function localDelta(side)
		return R0CF:VectorToObjectSpace(Vector3.new(HIP_OUT * side, -HIP_DOWN, 0) * k * sign)
	end
	-- decide every side first (positions change as we go)
	local plan = {}
	for _, d in ipairs(box:GetChildren()) do
		if d:IsA("BasePart") then
			local side = sideOf(d)
			if side ~= 0 then plan[#plan + 1] = {d, side} end
		end
	end
	for _, d in ipairs(rolePieces(model, "nozzle")) do
		local side = sideOf(d)
		if side ~= 0 then plan[#plan + 1] = {d, side} end
	end
	for _, e in ipairs(plan) do
		local d, side = e[1], e[2]
		local ld = localDelta(side)
		if isGroup(d) then
			local w = d:FindFirstChild("KitJoint_" .. d.Name:sub(10))
			if w and w:IsA("Weld") and not isGroup(w.Part0) then
				local p0 = w.Part0
				local dl = p0 == root and ld or p0.CFrame:VectorToObjectSpace(root.CFrame:VectorToWorldSpace(ld))
				w.C0 = w.C0 + dl
				local rest = w:GetAttribute("KitRestC0")
				if typeof(rest) == "CFrame" then w:SetAttribute("KitRestC0", rest + dl) end
			end
		else
			local wc = d:FindFirstChildOfClass("WeldConstraint")
			if not (wc and isGroup(wc.Part0)) then -- a piece on a hinge group follows its group
				d.Position = d.Position + root.CFrame:VectorToWorldSpace(ld)
			end
		end
	end
	return true
end
local function hipCheck(char)
	local sm = char:FindFirstChild("HPart_smoke")
	local box = sm and sm:FindFirstChild("KitV2_smoke")
	if not box then return end
	local pl = char:FindFirstChild("HPart_plating")
	local want = enabled("HipMount") and pl ~= nil and pl:FindFirstChild("KitV2_plating") ~= nil
	local cur = box:GetAttribute("KitV2HipMount") == true
	if want == cur then return end
	local ok, r = pcall(hipShift, char, sm, box, want and 1 or -1)
	if not ok then warn("HerreraKitV2Server hip mount: " .. tostring(r)) return end
	if r then
		box:SetAttribute("KitV2HipMount", want)
		char:SetAttribute("KitV2HipMount", want)
		bump("HerreraKitV2HipMounts")
	end
end

local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isHerrera(char) then return end
	local box, why = K.dress(char, spec.key, model, {})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	hideOld(model, box)
	if AFTER[spec.key] and script:GetAttribute("HerreraKitV2MoveEnabled") ~= false then
		local ok, err = pcall(AFTER[spec.key], model, box)
		if not ok then warn("HerreraKitV2Server " .. spec.key .. ": " .. tostring(err)) end
	end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump("HerreraKitV2Dressed")
	if spec.key == "smoke" or spec.key == "plating" then hipCheck(char) end -- 1.1
end

local watched = setmetatable({}, {__mode = "k"})
local function watchChar(char)
	if watched[char] then return end
	if not char:FindFirstChildOfClass("Humanoid") then return end
	watched[char] = true
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Model") and KEYS[c.Name] then task.defer(dressModel, char, c) end
	end
	char.ChildAdded:Connect(function(c)
		if c:IsA("Model") and KEYS[c.Name] then task.defer(dressModel, char, c) end
	end)
	char.ChildRemoved:Connect(function(c) -- 1.1: the plating went, the canisters go back
		if c.Name == "HPart_plating" then task.defer(hipCheck, char) end
	end)
end
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Humanoid") then
		task.defer(function()
			local ch = d.Parent
			if ch and ch:IsA("Model") then watchChar(ch) end
		end)
	end
end)
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then watchChar(d.Parent) end
end

-- Lab cards
local CARD_IDS = {quills = "HPart_quills", glider = "HPart_glider", smoke = "HPart_smoke", strobe = "HPart_strobe",
	plating = "HPart_plating", breaker = "HPart_breaker", caltrops = "HPart_caltrops", goo = "HPart_goo",
	hadren = "HPart_hadren", cmissile = "HPart_cmissile"}
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("HerreraModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinHerrera"})
	m:PivotTo(CFrame.new())
	return m
end
local function findFn(name)
	for _, d in ipairs(ServerScriptService:GetDescendants()) do
		if d:IsA("BindableFunction") and d.Name == name then return d end
	end
	return nil
end
local function cardModel(id)
	local K = kit()
	local spec = KEYS[CARD_IDS[id] or ""]
	if not (K and spec and enabled(spec.flag)) then return nil end
	local box, m
	local ok, err = pcall(function()
		m = mannequin()
		if not m then return end
		local fn = findFn("BuildPreview_" .. id)
		local r = fn and fn:Invoke(m)
		if typeof(r) ~= "Instance" or not r:IsA("Model") then return end
		r.Parent = m
		box = K.dress(m, spec.key, r, {})
	end)
	if not ok then warn("HerreraKitV2Server card " .. id .. ": " .. tostring(err)) end
	if not box then if m then m:Destroy() end return nil end
	box.Parent = nil
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
	end
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	if m then m:Destroy() end
	local cf, size = box:GetBoundingBox()
	box.WorldPivot = CFrame.new(cf.Position)
	box:PivotTo(CFrame.new())
	box.Name = id
	box:SetAttribute("PathId", id)
	box:SetAttribute("LabPreviewSize", size)
	box:SetAttribute("KitV2Preview", true)
	return box
end
local function redoCard(folder, child)
	if not CARD_IDS[child.Name] or child:GetAttribute("KitV2Preview") == true then return end
	if script:GetAttribute("HerreraKitV2LabEnabled") == false or script:GetAttribute("HerreraKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("HerreraKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
