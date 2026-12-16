-- WaterFX v1.1 (Mecha Dino Arena) — moving water look on the island (Kepu 2026-12-15 "Moving water look (Recommended)":
-- "Animated ripples and shine on the same water parts; nothing about swimming changes").
-- Client only, looks only: on this client, every Workspace.DinoIsland.Ground part named "Water" or "WadeWater" gets two
-- Texture objects "WaterFX_A" / "WaterFX_B" on its Top face with the caustic image WATER_TEX (assets/fx/water_caustic.png,
-- white lines on alpha, uploaded to Kepu's account 2026-12-15), tiled LAYER_A / LAYER_B studs, drifting in two directions
-- (A: SPEED_A studs/s, B: SPEED_B), so the light net on the water moves. Nothing else on the part changes (size, colour,
-- transparency, collide / query / touch), and no part is added: rays, swimming (WaterSwim) and "Water" name checks see the
-- same parts as before. Offsets are written UPDATE_HZ (20) times a second. Each part's offset starts from its own corner in
-- world X / Z (BASE_SIGN), so the pattern runs on across neighbouring water parts without a seam. With streaming, parts
-- arrive and leave: the Ground folder is scanned again every RESCAN (2) s for undressed water parts, and layers whose part
-- has gone are dropped.
-- Switch: script attribute WaterFXEnabled (default true, read each update: false = textures removed, nothing runs).
-- 1.1 (Kepu 2026-12-16 "None on phones", iPhone 17e performance): on a phone / tablet (UserInputService.TouchEnabled and
--   not MouseEnabled, read each update) the water is left plain: no textures, nothing updated. Switch WaterFXPhone (default
--   false; true = phones get the same two layers as PC). PC / mouse devices unchanged.
-- Diagnostics: WaterFXVersion, WaterFXParts (parts dressed), WaterFXDevice ("phone" / "pc").
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local VERSION = "1.1"
local WATER_TEX = "rbxassetid://107147752600900"
local NAMES = {Water = true, WadeWater = true}
local LAYER_A, LAYER_B = 26, 41
local SPEED_A, SPEED_B = Vector2.new(1.6, 0.9), Vector2.new(-1.1, 1.3)
local ALPHA_A, ALPHA_B = 0.35, 0.6
local UPDATE_HZ = 20
local BASE_SIGN = Vector2.new(1, 1)
local RESCAN = 2

script:SetAttribute("WaterFXVersion", VERSION)
if script:GetAttribute("WaterFXEnabled") == nil then script:SetAttribute("WaterFXEnabled", true) end
if script:GetAttribute("WaterFXPhone") == nil then script:SetAttribute("WaterFXPhone", false) end

local layers = {} -- {texA, texB, base offset}
local dressed = false

local function texture(part, name, tile, alpha)
	local t = Instance.new("Texture")
	t.Name = name
	t.Texture = WATER_TEX
	t.Face = Enum.NormalId.Top
	t.StudsPerTileU, t.StudsPerTileV = tile, tile
	t.Transparency = alpha
	t.Color3 = Color3.new(1, 1, 1)
	t.Parent = part
	return t
end

local function dress()
	local island = workspace:FindFirstChild("DinoIsland")
	local ground = island and island:FindFirstChild("Ground")
	if not ground then return false end
	for _, p in ipairs(ground:GetChildren()) do
		if p:IsA("BasePart") and NAMES[p.Name] and not p:FindFirstChild("WaterFX_A") then
			local corner = p.Position - p.Size / 2
			local base = Vector2.new(corner.X * BASE_SIGN.X, corner.Z * BASE_SIGN.Y)
			table.insert(layers, {texture(p, "WaterFX_A", LAYER_A, ALPHA_A), texture(p, "WaterFX_B", LAYER_B, ALPHA_B), base})
		end
	end
	script:SetAttribute("WaterFXParts", #layers)
	return true
end

local function undress()
	for _, l in ipairs(layers) do
		l[1]:Destroy()
		l[2]:Destroy()
	end
	table.clear(layers)
	script:SetAttribute("WaterFXParts", 0)
end

local acc, t, scanAt = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	acc += dt
	if acc < 1 / UPDATE_HZ then return end
	acc = 0
	local phone = UIS.TouchEnabled and not UIS.MouseEnabled
	script:SetAttribute("WaterFXDevice", phone and "phone" or "pc")
	local on = script:GetAttribute("WaterFXEnabled") ~= false and (not phone or script:GetAttribute("WaterFXPhone") == true)
	if not on then
		if dressed then
			undress()
			dressed = false
		end
		return
	end
	if not dressed or t >= scanAt then
		scanAt = t + RESCAN
		dressed = dress()
		if not dressed then return end
	end
	local a, b = SPEED_A * t, SPEED_B * t
	for i = #layers, 1, -1 do
		local l = layers[i]
		if not (l[1].Parent and l[2].Parent) then
			table.remove(layers, i)
			continue
		end
		local base = l[3]
		l[1].OffsetStudsU, l[1].OffsetStudsV = (a.X + base.X) % LAYER_A, (a.Y + base.Y) % LAYER_A
		l[2].OffsetStudsU, l[2].OffsetStudsV = (b.X + base.X) % LAYER_B, (b.Y + base.Y) % LAYER_B
	end
end)
