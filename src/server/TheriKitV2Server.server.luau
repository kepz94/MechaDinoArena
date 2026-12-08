-- TheriKitV2Server v1.0 (Mecha Dino Arena) — Therizino Kit v1.0 pass 1: the new part looks on the Therizino. Kepu 2026-12-07
-- 21:36 "Next" -> mockup docs/mockups/theri_kit_v1.0 (artifact 8jZAL3A5zpZPY5prUrajgB) -> 2026-12-08 14:58 "Okay looks good".
-- Additive: no part script changed; TheriPartsServer still builds every "ZPart_<id>" model and every move script runs as
-- before. Same approach as TenoKitV2Server 1.0 / HerreraKitV2Server 1.0.
-- When one of these models appears on a Therizino (a character with Species "Therizino"),
-- ServerStorage.DinoArcade.TheriKitLooksV2 adds "KitV2_<key>" inside it and every old look piece of that model is held at
-- Transparency 1 (attribute KitV2HidT = the old value when it was visible) and marked KitV2Hidden = true (all of them, also the
-- ones already invisible, so TheriKitV2FX can keep them hidden on each client: TheriPartsAnim sets some pieces' look locally).
-- The old pieces stay as invisible anchors, so every effect and script that finds them by name / ZPartRole keeps working:
--   ZPart_zhook -> zhook (Reaper Winch: chest launcher + grapple claw + chain drum; the "muzzle" and "jib" pieces are moved
--     onto the new bore: TheriMovesServer starts the reel there, TheriMovesFX / FX2 draw the chain from there)
--   ZPart_zfeather -> zfeather (Blade Wings: forearm racks, 6 feather blades each)
--   ZPart_zharvest -> zharvest (Reaper Sleeves: claw sheaths, knuckle plates, wrist cuffs)
--   ZPart_zgrapple -> zgrapple (Storm Core: belly capacitor + shoulder coils; "hornL" / "hornR" are moved onto the coil balls
--     and "core" / "nozzle" onto the capacitor core, where TheriMovesFX2's dash lightning runs)
--   ZPart_zdeflect -> zdeflect (Mane Rotor: elbow rotors + neck vanes; each "hub" is moved onto the rotor hub on its side)
--   ZPart_zclock -> zclock (Piston Legs: thigh rams, haunch canisters, knee gears, shin springs; each "ring_Leg?_haunch"
--     (TheriMovesFX2's steam puffs) is moved onto the canister vent on its side, the other "ring" pieces onto the knee gear)
--   ZPart_zsnare -> zsnare (Tail Spool Rig: spool, sling arm, bola cradle)
--   .Position only on the moved pieces (WeldConstraint-joined: only that piece re-offsets).
-- Lab cards (ReplicatedStorage.LabPreviews): the 7 ids are rebuilt with the kit looks (attribute KitV2Preview), from a
--   Therizino mannequin and TheriPartsServer's BuildPreview_<id>.
-- Switches (script attributes, default true): TheriKitV2Enabled (all), TheriKitV2<Flag>Enabled per part (Zhook, Zfeather,
--   Zharvest, Zgrapple, Zdeflect, Zclock, Zsnare), TheriKitV2LabEnabled, TheriKitV2MoveEnabled (the role piece moves above;
--   false = the effects start at the old spots). Read when a model appears.
-- Diagnostics: script TheriKitV2ServerVersion, TheriKitV2Dressed (count), TheriKitV2LabCards, TheriKitV2Moved (role pieces
--   moved); character KitV2_<key> ("on" / "off" / "noModule" / reason).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.0"
script:SetAttribute("TheriKitV2ServerVersion", VERSION)
if script:GetAttribute("TheriKitV2Enabled") == nil then script:SetAttribute("TheriKitV2Enabled", true) end

local KEYS = {
	ZPart_zhook = {key = "zhook", flag = "Zhook"}, ZPart_zfeather = {key = "zfeather", flag = "Zfeather"},
	ZPart_zharvest = {key = "zharvest", flag = "Zharvest"}, ZPart_zgrapple = {key = "zgrapple", flag = "Zgrapple"},
	ZPart_zdeflect = {key = "zdeflect", flag = "Zdeflect"}, ZPart_zclock = {key = "zclock", flag = "Zclock"},
	ZPart_zsnare = {key = "zsnare", flag = "Zsnare"},
}
for _, f in ipairs({"Zhook", "Zfeather", "Zharvest", "Zgrapple", "Zdeflect", "Zclock", "Zsnare", "Lab", "Move"}) do
	if script:GetAttribute("TheriKitV2" .. f .. "Enabled") == nil then script:SetAttribute("TheriKitV2" .. f .. "Enabled", true) end
end

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("TheriKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r else warn("TheriKitV2Server: " .. tostring(r)) end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("TheriKitV2Enabled") ~= false and script:GetAttribute("TheriKitV2" .. flag .. "Enabled") ~= false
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

-- the old role pieces (ZPartRole, anywhere in the model, as TheriMovesServer / TheriMovesFX / FX2 read them)
local function rolePieces(model, role)
	local out = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("ZPartRole") == role then out[#out + 1] = d end
	end
	table.sort(out, function(a, b) return a.Name < b.Name end)
	return out
end
local function moveTo(p, w)
	if not (p and w) then return end
	p.Position = w
	bump("TheriKitV2Moved")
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
-- which side of the character a piece is on (+1 = the "...L" side, +X in the HumanoidRootPart frame)
local function sideOf(char, pos)
	local r = char:FindFirstChild("HumanoidRootPart")
	if not r then return 0 end
	local x = r.CFrame:PointToObjectSpace(pos).X
	return math.abs(x) < 0.3 and 0 or (x > 0 and 1 or -1)
end
local function bySide(char, model, role, box, nameL, nameR, nameMid)
	for _, p in ipairs(rolePieces(model, role)) do
		local s = sideOf(char, p.Position)
		moveTo(p, kitPos(box, s > 0 and nameL or (s < 0 and nameR or (nameMid or nameL))))
	end
end
AFTER.zhook = function(model, box, char)
	local w = kitPos(box, "ZH_Bore") -- the bore disc in the muzzle ring (ZH_Muzzle is a ring of ZH_Muzzle_<i> segments)
	for _, p in ipairs(rolePieces(model, "muzzle")) do moveTo(p, w) end
	for _, p in ipairs(rolePieces(model, "jib")) do moveTo(p, w) end
end
AFTER.zgrapple = function(model, box, char)
	for _, p in ipairs(rolePieces(model, "hornL")) do moveTo(p, kitPos(box, "ZG_BallL")) end
	for _, p in ipairs(rolePieces(model, "hornR")) do moveTo(p, kitPos(box, "ZG_BallR")) end
	for _, p in ipairs(rolePieces(model, "core")) do moveTo(p, kitPos(box, "ZG_Core")) end
	for _, p in ipairs(rolePieces(model, "nozzle")) do moveTo(p, kitPos(box, "ZG_Core")) end
end
AFTER.zdeflect = function(model, box, char)
	bySide(char, model, "hub", box, "ZD_HubL", "ZD_HubR", "ZD_ManeBase2")
end
AFTER.zclock = function(model, box, char)
	-- "ring_Leg?_haunch" = the haunch canister (TheriMovesFX2's steam puffs) -> the canister vent; the knee / shin rings -> the gear
	for _, p in ipairs(rolePieces(model, "ring")) do
		local s = sideOf(char, p.Position)
		local L = s >= 0
		if p.Name:find("_haunch", 1, true) then
			moveTo(p, kitPos(box, L and "ZC_VentL" or "ZC_VentR"))
		else
			moveTo(p, kitPos(box, L and "ZC_GearDiscL" or "ZC_GearDiscR"))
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
	if not K.isTheri(char) then return end
	local box, why = K.dress(char, spec.key, model, {})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	hideOld(model, box)
	if AFTER[spec.key] and script:GetAttribute("TheriKitV2MoveEnabled") ~= false then
		local ok, err = pcall(AFTER[spec.key], model, box, char)
		if not ok then warn("TheriKitV2Server " .. spec.key .. ": " .. tostring(err)) end
	end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump("TheriKitV2Dressed")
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
local CARD_IDS = {zhook = "ZPart_zhook", zfeather = "ZPart_zfeather", zharvest = "ZPart_zharvest", zgrapple = "ZPart_zgrapple",
	zdeflect = "ZPart_zdeflect", zclock = "ZPart_zclock", zsnare = "ZPart_zsnare"}
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("TherizinoModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinTheri"})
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
	if not ok then warn("TheriKitV2Server card " .. id .. ": " .. tostring(err)) end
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
	if script:GetAttribute("TheriKitV2LabEnabled") == false or script:GetAttribute("TheriKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("TheriKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
