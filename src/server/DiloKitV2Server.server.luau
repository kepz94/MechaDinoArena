-- DiloKitV2Server v1.0 (Mecha Dino Arena) — Dilo Kit v1.0 pass 1: the new part looks on the Dilo. Kepu 2026-12-08 15:21
-- "Publish then next" -> mockup docs/mockups/dilo_kit_v1.0 (artifact RW9rreCaxk8ecfDzW5pBdG) -> 16:07 "All good".
-- Additive: no part script changed; DiloPartsServer still builds every "DPart_<id>" model and every move script runs as
-- before. Same approach as TheriKitV2Server 1.0 / TenoKitV2Server 1.0.
-- When one of these models appears on a Dilo (a character with Species "Dilo"),
-- ServerStorage.DinoArcade.DiloKitLooksV2 adds "KitV2_<key>" inside it and every old look piece of that model is held at
-- Transparency 1 (attribute KitV2HidT = the old value when it was visible) and marked KitV2Hidden = true (all of them, also the
-- ones already invisible, so DiloKitV2FX can keep them hidden on each client: DiloMovesFX sets their look locally).
-- The hood rigs ride the hood plates (DiloPose pops the hood locally): DH_Spk<side><n> on Neck_frill<side><n>b and
-- DS_Barb<side><n> on Neck_frill<side>rim<n> (DiloKitLooksV2 opts.mounts); DiloKitV2FX shows them only while their plate shows.
-- The old pieces stay as invisible anchors, so every effect and script that finds them keeps working; the ones the effects
-- start from are moved onto the new kit (.Position on a WeldConstraint piece, WorldPosition on a muzzle Attachment):
--   DPart_dgatling -> dgatling (Twin Venom Repeaters; its two muzzle Attachments (DPartId "dgatling", Neck Root) -> the bore
--     centre of the barrels on their side: DiloMovesServer fires the darts from there)
--   DPart_dmortar -> dmortar (Shoulder Mortar; muzzle Attachment -> the tube's bore DM_Bore)
--   DPart_dhiss -> dhiss (Speaker Hood; the "cone" pieces -> the middle speaker cap on their side: DiloMovesFX flashes there)
--   DPart_dspine -> dspine (Barb Crown)
--   DPart_dpump -> dpump (Back Pump; the "fluid" / "tank" pieces -> the antivenom column DP_Fluid: the jolt flash)
--   DPart_djets -> djets (Tail Booster; muzzle Attachment -> between the two thruster mouths: the flame / sparks)
--   DPart_dover -> dover (Venom Reactor; the "core" piece -> the reactor core DO_Core: the flash and its light)
--   DPart_dscope -> dscope (Head Scope; muzzle Attachment -> the red lens DC_Lens: the shot's origin)
--   Pieces with a DPartJoint weld (moved every frame by DiloMovesFX) are never moved.
-- Lab cards (ReplicatedStorage.LabPreviews): the 8 ids are rebuilt with the kit looks (attribute KitV2Preview), from a Dilo
--   mannequin and DiloPartsServer's BuildPreview_<id>.
-- Switches (script attributes, default true): DiloKitV2Enabled (all), DiloKitV2<Flag>Enabled per part (Dgatling, Dmortar,
--   Dhiss, Dspine, Dpump, Djets, Dover, Dscope), DiloKitV2LabEnabled, DiloKitV2MoveEnabled (the moves above; false = the
--   effects start at the old spots), DiloKitV2HoodEnabled (the hood mounts; false = the hood rigs ride the Neck Root). Read
--   when a model appears.
-- Diagnostics: script DiloKitV2ServerVersion, DiloKitV2Dressed (count), DiloKitV2LabCards, DiloKitV2Moved (pieces /
--   attachments moved); character KitV2_<key> ("on" / "off" / "noModule" / reason).
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 Dilo Parts Rework looks (MDA-642)
script:SetAttribute("DiloKitV2ServerVersion", VERSION)
if script:GetAttribute("DiloKitV2Enabled") == nil then script:SetAttribute("DiloKitV2Enabled", true) end

local KEYS = {
	DPart_dgatling = {key = "dgatling", flag = "Dgatling"}, DPart_dmortar = {key = "dmortar", flag = "Dmortar"},
	DPart_dhiss = {key = "dhiss", flag = "Dhiss"}, DPart_dspine = {key = "dspine", flag = "Dspine"},
	DPart_dpump = {key = "dpump", flag = "Dpump"}, DPart_djets = {key = "djets", flag = "Djets"},
	DPart_dover = {key = "dover", flag = "Dover"}, DPart_dscope = {key = "dscope", flag = "Dscope"},
}
for _, f in ipairs({"Dgatling", "Dmortar", "Dhiss", "Dspine", "Dpump", "Djets", "Dover", "Dscope", "Lab", "Move", "Hood"}) do
	if script:GetAttribute("DiloKitV2" .. f .. "Enabled") == nil then script:SetAttribute("DiloKitV2" .. f .. "Enabled", true) end
end

-- v1.1 (Dilo Parts Rework v1.0, MDA-642, plan docs/plans/DILO_PARTS_REWORK_v1.0.md Task 3; Kepu 2026-12-10 22:44 "A A A. Build
--   it"): while script attribute DiloKitV2<Flag>Enabled is on (Nova / Blast / Wake, default true, read when a model appears) and the
--   part's own 1.0 flag is on, DPart_dspine is dressed with DiloKitLooksV2 1.1 key "dnova" (Nova Carousel), DPart_dpump with
--   "dblast" (Bloom Vent, on Tail1), DPart_djets with "dwake" (Venom Ramjets); the Lab cards follow. No hood mounts for them. The
--   djets muzzle Attachment moves to between the two ramjet throats. Off = the 1.0 looks. Character KitV2_<key> as 1.0.
local REWORK = {DPart_dspine = {key = "dnova", flag = "Nova"}, DPart_dpump = {key = "dblast", flag = "Blast"},
	DPart_djets = {key = "dwake", flag = "Wake"}}
for _, f in ipairs({"Nova", "Blast", "Wake"}) do
	if script:GetAttribute("DiloKitV2" .. f .. "Enabled") == nil then script:SetAttribute("DiloKitV2" .. f .. "Enabled", true) end
end
local function specOf(name)
	local spec = KEYS[name]
	local rw = REWORK[name]
	if spec and rw and script:GetAttribute("DiloKitV2" .. rw.flag .. "Enabled") ~= false then
		return {key = rw.key, flag = spec.flag}
	end
	return spec
end

local Kit
local function kit()
	if Kit then return Kit end
	local arc = ServerStorage:FindFirstChild("DinoArcade")
	local m = arc and arc:FindFirstChild("DiloKitLooksV2")
	if m then
		local ok, r = pcall(require, m)
		if ok then Kit = r else warn("DiloKitV2Server: " .. tostring(r)) end
	end
	return Kit
end
local function enabled(flag)
	return script:GetAttribute("DiloKitV2Enabled") ~= false and script:GetAttribute("DiloKitV2" .. flag .. "Enabled") ~= false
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

-- the old role pieces (DPartRole, anywhere in the model, as DiloMovesFX reads them)
local function rolePieces(model, role)
	local out = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("DPartRole") == role then out[#out + 1] = d end
	end
	table.sort(out, function(a, b) return a.Name < b.Name end)
	return out
end
local function animated(p) return p:FindFirstChild("DPartJoint") ~= nil end
local function moveTo(p, w)
	if not (p and w) or animated(p) then return end
	p.Position = w
	bump("DiloKitV2Moved")
end
-- the centre of every kit piece whose name starts with prefix (a ring is several segment parts)
local function kitPos(box, prefix)
	local sum, n = Vector3.zero, 0
	for _, d in ipairs(box:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:sub(1, #prefix) == prefix and d.Name:sub(1, 9) ~= "KitGroup_" then sum += d.Position n += 1 end
	end
	return n > 0 and sum / n or nil
end
-- the old muzzle Attachments of this part (DiloPartsServer: on segment Roots, attribute DPartId)
local function muzzles(char, id)
	local out = {}
	for _, s in ipairs(char:GetChildren()) do
		local r = s:IsA("Model") and s:FindFirstChild("Root")
		if r then
			for _, a in ipairs(r:GetChildren()) do
				if a:IsA("Attachment") and a:GetAttribute("DPartId") == id then out[#out + 1] = a end
			end
		end
	end
	return out
end
local function moveMuzzle(a, w)
	if not (a and w) then return end
	a.WorldPosition = w
	bump("DiloKitV2Moved")
end
-- which side of the character a point is on (+1 = the "...L" side, +X in the HumanoidRootPart frame)
local function sideOf(char, pos)
	local r = char:FindFirstChild("HumanoidRootPart")
	if not r then return 0 end
	local x = r.CFrame:PointToObjectSpace(pos).X
	return math.abs(x) < 0.3 and 0 or (x > 0 and 1 or -1)
end

local AFTER = {}
AFTER.dgatling = function(model, box, char)
	for _, a in ipairs(muzzles(char, "dgatling")) do
		moveMuzzle(a, kitPos(box, sideOf(char, a.WorldPosition) >= 0 and "DG_BoreL" or "DG_BoreR"))
	end
end
AFTER.dmortar = function(model, box, char)
	for _, a in ipairs(muzzles(char, "dmortar")) do moveMuzzle(a, kitPos(box, "DM_Bore")) end
end
AFTER.dhiss = function(model, box, char)
	for _, p in ipairs(rolePieces(model, "cone")) do moveTo(p, kitPos(box, sideOf(char, p.Position) >= 0 and "DH_CapL3" or "DH_CapR3")) end
end
AFTER.dpump = function(model, box, char)
	for _, role in ipairs({"fluid", "tank"}) do
		for _, p in ipairs(rolePieces(model, role)) do moveTo(p, kitPos(box, "DP_Fluid")) end
	end
end
AFTER.djets = function(model, box, char)
	local a1, a2 = kitPos(box, "DJ_HoleL"), kitPos(box, "DJ_HoleR")
	for _, a in ipairs(muzzles(char, "djets")) do moveMuzzle(a, (a1 and a2) and (a1 + a2) / 2 or nil) end
end
AFTER.dwake = function(model, box, char) -- v1.1
	local a1, a2 = kitPos(box, "WA_ThroatL"), kitPos(box, "WA_ThroatR")
	for _, a in ipairs(muzzles(char, "djets")) do moveMuzzle(a, (a1 and a2) and (a1 + a2) / 2 or nil) end
end
AFTER.dover = function(model, box, char)
	for _, p in ipairs(rolePieces(model, "core")) do moveTo(p, kitPos(box, "DO_Core")) end
end
AFTER.dscope = function(model, box, char)
	for _, a in ipairs(muzzles(char, "dscope")) do moveMuzzle(a, kitPos(box, "DC_Lens")) end
end
-- the hood rigs ride the hood plates
local function hoodMounts(char, key)
	if script:GetAttribute("DiloKitV2HoodEnabled") == false then return nil end
	local neck = char:FindFirstChild("Neck")
	if not neck then return nil end
	local mounts = {}
	for _, side in ipairs({"L", "R"}) do
		for n = 1, 6 do
			if key == "dhiss" and n % 2 == 1 then
				local p = neck:FindFirstChild("Neck_frill" .. side .. n .. "b")
				if p and p:IsA("BasePart") then mounts["DH_Spk" .. side .. n] = p end
			elseif key == "dspine" then
				local p = neck:FindFirstChild("Neck_frill" .. side .. "rim" .. n)
				if p and p:IsA("BasePart") then mounts["DS_Barb" .. side .. n] = p end
			end
		end
	end
	return mounts
end

local function dressModel(char, model)
	local spec = specOf(model.Name) -- v1.1
	if not spec then return end
	if model:FindFirstChild("KitV2_" .. spec.key) then return end
	if not enabled(spec.flag) then char:SetAttribute("KitV2_" .. spec.key, "off") return end
	local K = kit()
	if not K then char:SetAttribute("KitV2_" .. spec.key, "noModule") return end
	if not K.isDilo(char) then return end
	local box, why = K.dress(char, spec.key, model, {mounts = hoodMounts(char, spec.key)})
	if not box then char:SetAttribute("KitV2_" .. spec.key, why or "fail") return end
	hideOld(model, box)
	if AFTER[spec.key] and script:GetAttribute("DiloKitV2MoveEnabled") ~= false then
		local ok, err = pcall(AFTER[spec.key], model, box, char)
		if not ok then warn("DiloKitV2Server " .. spec.key .. ": " .. tostring(err)) end
	end
	char:SetAttribute("KitV2_" .. spec.key, "on")
	bump("DiloKitV2Dressed")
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
local CARD_IDS = {dgatling = "DPart_dgatling", dmortar = "DPart_dmortar", dhiss = "DPart_dhiss", dspine = "DPart_dspine",
	dpump = "DPart_dpump", djets = "DPart_djets", dover = "DPart_dover", dscope = "DPart_dscope"}
local cardsDone = {}
local function mannequin()
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local b = da and da:FindFirstChild("DinoModelBuilder")
	local d = da and da:FindFirstChild("Models") and da.Models:FindFirstChild("DiloModelData")
	if not (b and d) then return nil end
	local m = require(b).build(require(d), {name = "KitLabMannequinDilo"})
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
	local spec = specOf(CARD_IDS[id] or "") -- v1.1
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
	if not ok then warn("DiloKitV2Server card " .. id .. ": " .. tostring(err)) end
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
	if script:GetAttribute("DiloKitV2LabEnabled") == false or script:GetAttribute("DiloKitV2Enabled") == false then return end
	local id = child.Name
	local model = cardModel(id)
	if not model then return end
	if child.Parent == folder then child:Destroy() end
	model.Parent = folder
	cardsDone[id] = true
	local ids = {}
	for k in pairs(cardsDone) do ids[#ids + 1] = k end
	table.sort(ids)
	script:SetAttribute("DiloKitV2LabCards", table.concat(ids, ","))
end
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("LabPreviews", 120)
	if not folder then return end
	folder.ChildAdded:Connect(function(c) task.defer(redoCard, folder, c) end)
	for _, c in ipairs(folder:GetChildren()) do task.defer(redoCard, folder, c) end
end)
