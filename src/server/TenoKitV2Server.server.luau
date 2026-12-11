-- TenoKitV2Server v1.0 (Mecha Dino Arena) — Teno Kit v1.0 pass 1: the new part looks on the Teno. Kepu 2026-12-07 19:12 "Next"
-- -> mockup docs/mockups/teno_kit_v1.0 (artifact FKo7FxS8teST5hdLwx2WsS) -> 21:05 "Build". Additive: no part script
-- changed; TenoPartsServer still builds every "TPart_<id>" model and every move script runs as before. Same approach as
-- HerreraKitV2Server 1.0 / PachyKitV2Server 1.1 / RaptorKitV2Server 1.0.
-- When one of these models appears on a Teno (a character with Species "Teno"), ServerStorage.DinoArcade.TenoKitLooksV2 adds
-- "KitV2_<key>" inside it and every old look piece of that model is held at Transparency 1 (attribute KitV2HidT = the old
-- value when it was visible) and marked KitV2Hidden = true (all of them, also the ones already invisible, so TenoKitV2FX can
-- keep them hidden on each client: TenoPartsAnim sets some pieces' look locally). The old pieces stay as invisible anchors, so
-- every effect and script that finds them by name / TPartRole keeps working:
--   TPart_tgrab -> tgrab (Pincer Tail: tail-tip grapple head, two jaws)
--   TPart_tmortar -> tmortar (Back Cannon: dorsal mortar turret + 2-boulder hip rack; the "muzzle" piece is moved onto the new
--     muzzle bore: TenoMovesServer starts the boulders there, TenoMovesFX puts the flash and smoke there)
--   TPart_tstomp -> tstomp (Quake Hooves: iron boots on both front feet)
--   TPart_tbellow -> tbellow (Shriek Sacs: throat collar with two horn speakers)
--   TPart_tchallenge -> tchallenge (Alarm Beacon: crown beacon; the "lens" piece is moved onto the beacon core, where
--     TenoMovesFX's red beams start)
--   TPart_tleap -> tleap (Chicken-Leg Rams: thigh-to-shin rams on both back legs)
--   TPart_tmud -> tmud (Shield Mane: shoulder fins + two nodes; the "disc" piece is moved onto the spine plate, where the
--     shield pulse starts)
--   .Position only on the moved pieces (WeldConstraint-joined: only that piece re-offsets).
-- Lab cards (ReplicatedStorage.LabPreviews): tgrab / tmortar / tstomp / tbellow / tchallenge / tleap / tmud are rebuilt with
--   the kit looks (attribute KitV2Preview), from a Teno mannequin and TenoPartsServer's BuildPreview_<id>.
-- Switches (script attributes, default true): TenoKitV2Enabled (all), TenoKitV2<Flag>Enabled per part (Tgrab, Tmortar, Tstomp,
--   Tbellow, Tchallenge, Tleap, Tmud), TenoKitV2LabEnabled, TenoKitV2MoveEnabled (the role piece moves above; false = the
--   effects start at the old spots). Read when a model appears (turning one off later keeps the dressed models until the
--   next build).
-- Diagnostics: script TenoKitV2ServerVersion, TenoKitV2Dressed (count), TenoKitV2LabCards, TenoKitV2Moved (role pieces moved);
--   character KitV2_<key> ("on" / "off" / "noModule" / reason).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.0"
script:SetAttribute("TenoKitV2ServerVersion", VERSION)
if script:GetAttribute("TenoKitV2Enabled") == nil then script:SetAttribute("TenoKitV2Enabled", true) end

local KEYS = {
	TPart_tgrab = {key = "tgrab", flag = "Tgrab"}, TPart_tmortar = {key = "tmortar", flag = "Tmortar"},
	TPart_tstomp = {key = "tstomp", flag = "Tstomp"}, TPart_tbellow = {key = "tbellow", flag = "Tbellow"},
	TPart_tchallenge = {key = "tchallenge", flag = "Tchallenge"}, TPart_tleap = {key = "tleap", flag = "Tleap"},
	TPart_tmud = {key = "tmud", flag = "Tmud"},
}
-- v1.1 Teno Parts v2.0 (MDA-635; Kepu 2026-12-10 17:01 "Yes run the pass over them"): TPart_tfault -> "tfault" (Fault Breakers) and
--   TPart_tsaw -> "tsaw" (Saw Gauntlet) from TenoKitLooksV2 1.1, dressed and hidden like the others (switches TenoKitV2TfaultEnabled /
--   TenoKitV2TsawEnabled, default on); Lab cards for both. Switch: script attribute TenoKitV2PartsV2Enabled (default true, read at
--   start; false = 1.0).
script:SetAttribute("TenoKitV2ServerVersion", "1.1")
if script:GetAttribute("TenoKitV2PartsV2Enabled") == nil then script:SetAttribute("TenoKitV2PartsV2Enabled", true) end
local KIT_V2_PARTS = script:GetAttribute("TenoKitV2PartsV2Enabled") ~= false
if KIT_V2_PARTS then
	KEYS.TPart_tfault = {key = "tfault", flag = "Tfault"}
	KEYS.TPart_tsaw = {key = "tsaw", flag = "Tsaw"}
end
-- v1.2 Teno Parts v2.0 build 2 (MDA-634 / MDA-635; SkillTree 2.2 Drill Burrow live): TPart_tdrill -> "tdrill" (the three stowed drill
--   thirds, TenoKitLooksV2 1.2) dressed and hidden like the others (switch TenoKitV2TdrillEnabled, default on), plus, in the same model,
--   KitV2_tdrillLock (the assembled bit, TenoKitLooksV2 1.3, spin rig KitJoint_TL_Spin): every lock piece is held at Transparency 1
--   with attribute KitV2LockT = the look's own value (0), so it is never seen until a client shows it locally for the lock
--   (TenoMovesFX 1.11). Lab card for tdrill (the stowed look). Switch: script attribute TenoKitV2DrillEnabled (default true, read
--   at start; false = 1.1). Diagnostic: character KitV2_tdrillLock ("on" / reason).
script:SetAttribute("TenoKitV2ServerVersion", "1.2")
if script:GetAttribute("TenoKitV2DrillEnabled") == nil then script:SetAttribute("TenoKitV2DrillEnabled", true) end
local KIT_V2_DRILL = KIT_V2_PARTS and script:GetAttribute("TenoKitV2DrillEnabled") ~= false
if KIT_V2_DRILL then KEYS.TPart_tdrill = {key = "tdrill", flag = "Tdrill"} end
if script:GetAttribute("TenoKitV2TdrillEnabled") == nil then script:SetAttribute("TenoKitV2TdrillEnabled", true) end
for _, f in ipairs({"Tgrab", "Tmortar", "Tstomp", "Tbellow", "Tchallenge", "Tleap", "Tmud", "Lab", "Move"}) do
	if script:GetAttribute("TenoKitV2" .. f .. "Enabled") == nil then script:SetAttribute("TenoKitV2" .. f .. "Enabled", true) end
end

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("TenoKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r else warn("TenoKitV2Server: " .. tostring(r)) end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("TenoKitV2Enabled") ~= false and script:GetAttribute("TenoKitV2" .. flag .. "Enabled") ~= false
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

-- the old role pieces (TPartRole, anywhere in the model, as TenoMovesServer / TenoMovesFX read them)
local function rolePieces(model, role)
	local out = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("TPartRole") == role then out[#out + 1] = d end
	end
	table.sort(out, function(a, b) return a.Name < b.Name end)
	return out
end
local function moveTo(p, w)
	if not (p and w) then return end
	p.Position = w
	bump("TenoKitV2Moved")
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
AFTER.tmortar = function(model, box)
	local w = kitPos(box, "TM_Bore") -- the bore disc in the muzzle ring (TM_Muzzle is a ring of TM_Muzzle_<i> segments)
	for _, p in ipairs(rolePieces(model, "muzzle")) do moveTo(p, w) end
end
AFTER.tchallenge = function(model, box)
	local w = kitPos(box, "TC_Core")
	for _, p in ipairs(rolePieces(model, "lens")) do moveTo(p, w) end
end
AFTER.tmud = function(model, box)
	local w = kitPos(box, "TA_Spine")
	for _, p in ipairs(rolePieces(model, "disc")) do moveTo(p, w) end
end

if KIT_V2_DRILL then -- v1.2: the assembled bit, hidden until a client shows it
	AFTER.tdrill = function(model, box)
		local K = kit()
		local char = model.Parent
		if not (K and char) or model:FindFirstChild("KitV2_tdrillLock") then return end
		local lock, why = K.dress(char, "tdrillLock", model, {})
		if not lock then char:SetAttribute("KitV2_tdrillLock", why or "fail") return end
		for _, d in ipairs(lock:GetDescendants()) do
			if d:IsA("BasePart") and not d.Name:find("^KitGroup_") then
				d:SetAttribute("KitV2LockT", d.Transparency)
				d.Transparency = 1
			end
		end
		char:SetAttribute("KitV2_tdrillLock", "on")
	end
end
-- v1.3 drill look B "Three drills" (MDA-634; Kepu 2026-12-10 18:30 "Drill look: B Three drills"): TPart_tdrill is dressed with
--   TenoKitLooksV2 1.4's "tdrill3" (three sheathed drills: snout + both forearms) instead of 1.2's "tdrill" + "tdrillLock" (no lock box,
--   nothing moves between body parts). The bit pieces (on the TB_ rigs: *_Core*, *_Band*, *_Tip, *_Fin*) are held at Transparency 1
--   with KitV2LockT = their own value, so only the sheaths show until a client slides the bits out (TenoMovesFX 1.12). The Lab card
--   shows the sheaths with the bits out. Switch: script attribute TenoKitV2Drill3Enabled (default true, read at start; false = 1.2).
script:SetAttribute("TenoKitV2ServerVersion", "1.3")
if script:GetAttribute("TenoKitV2Drill3Enabled") == nil then script:SetAttribute("TenoKitV2Drill3Enabled", true) end
if KIT_V2_DRILL and script:GetAttribute("TenoKitV2Drill3Enabled") ~= false then
	KEYS.TPart_tdrill = {key = "tdrill3", flag = "Tdrill"}
	AFTER.tdrill3 = function(model, box)
		for _, d in ipairs(box:GetDescendants()) do
			if d:IsA("BasePart") and (d.Name:find("_Core%d") or d.Name:find("_Band%d") or d.Name:find("_Tip") or d.Name:find("_Fin%d")) then
				d:SetAttribute("KitV2LockT", d.Transparency)
				d.Transparency = 1
			end
		end
	end
end
local function dressModel(char, model)
	local spec = KEYS[model.Name]
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isTeno(char) then return end
	local box, why = K.dress(char, spec.key, model, {})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	hideOld(model, box)
	if AFTER[spec.key] and script:GetAttribute("TenoKitV2MoveEnabled") ~= false then
		local ok, err = pcall(AFTER[spec.key], model, box)
		if not ok then warn("TenoKitV2Server " .. spec.key .. ": " .. tostring(err)) end
	end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump("TenoKitV2Dressed")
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
local CARD_IDS = {tgrab = "TPart_tgrab", tmortar = "TPart_tmortar", tstomp = "TPart_tstomp", tbellow = "TPart_tbellow",
	tchallenge = "TPart_tchallenge", tleap = "TPart_tleap", tmud = "TPart_tmud"}
if KIT_V2_PARTS then CARD_IDS.tfault, CARD_IDS.tsaw = "TPart_tfault", "TPart_tsaw" end -- v1.1
if KIT_V2_DRILL then CARD_IDS.tdrill = "TPart_tdrill" end -- v1.2
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("TenoModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinTeno"})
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
	if not ok then warn("TenoKitV2Server card " .. id .. ": " .. tostring(err)) end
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
	if script:GetAttribute("TenoKitV2LabEnabled") == false or script:GetAttribute("TenoKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("TenoKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
