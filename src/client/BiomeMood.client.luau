-- BiomeMood v1.0 (Mecha Dino Arena) — each Island 4.x biome gets its own air and colour on this client (Kepu 2026-12-15 17:11
-- "what else could be improved", pick "Point landmarks + biome mood"). Level-design practice: distinct areas read as different
-- places (Epic "Level design best practices": distinct POIs; gamedeveloper.com PUBG map design: microenvironments).
-- Which biome: the camera's flat position. Inside DinoIsland's IslandHalfSize (940, else 940) and while ReplicatedStorage
-- attribute IslandMapVersion has a major number of 4 or more:
--   * within PEAK_R (170) of (0, 0) -> "Titan Peak"
--   * else the wedge of atan2(z, x) in degrees (island_v4_generator 1.1 WEDGES, 0 = east, 90 = south):
--     Frost Horns -126..-54, Redwood Giants -54..18, Red Mesa 18..90, Fern Jungle 90..162, Mangrove Swamp 162..234
--   * outside the island, camera above MENU_Y (300: the menu view), map < 4 or the switch off -> "none": the base values below.
-- What changes (client only, nothing replicates): Lighting.Atmosphere Density / Haze / Color (when an Atmosphere exists) and one
-- ColorCorrectionEffect "BiomeMoodTint" in Lighting that this script owns (Brightness / Contrast / Saturation / TintColor).
-- The base values are read from the Atmosphere when this script starts (Studio 2026-12-15: Density 0.3, Haze 0, Color C7C7C7)
-- and the tint starts neutral, so "none" gives back exactly the place's own look. A change tweens over FADE (2.5) s.
-- Other scripts: HerreraMissileCam / VictoryTitlesAnim make their own ColorCorrectionEffects on the camera; this one never
-- touches them. Checked every CHECK (0.5) s.
-- Switch: script attribute BiomeMoodEnabled (default true, read each check; false -> "none").
-- Diagnostics: script attributes BiomeMoodVersion, BiomeMoodNow (biome name / "none").
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local VERSION = "1.0"
local CHECK, FADE = 0.5, 2.5
local PEAK_R = 170
local MENU_Y = 300
script:SetAttribute("BiomeMoodVersion", VERSION)
if script:GetAttribute("BiomeMoodEnabled") == nil then script:SetAttribute("BiomeMoodEnabled", true) end

local H = function(n) return Color3.fromHex(n) end
local WEDGES = {{"Frost Horns", -126, -54}, {"Redwood Giants", -54, 18}, {"Red Mesa", 18, 90}, {"Fern Jungle", 90, 162},
	{"Mangrove Swamp", 162, 234}}
-- per biome: atmosphere {dDensity, haze, colour}, tint {brightness, contrast, saturation, tint colour}
local MOODS = {
	["Frost Horns"] = {atm = {0.04, 1.2, H("D8E8F6")}, cc = {0.04, 0.04, -0.12, H("EEF6FF")}},
	["Redwood Giants"] = {atm = {0.05, 0.8, H("C9C2A6")}, cc = {0, 0.05, 0.05, H("FFF6E6")}},
	["Red Mesa"] = {atm = {0.02, 2.4, H("E8C29A")}, cc = {0.02, 0.06, 0.04, H("FFF0DE")}},
	["Fern Jungle"] = {atm = {0.08, 1.0, H("B9D6A8")}, cc = {0, 0.03, 0.10, H("F2FFEE")}},
	["Mangrove Swamp"] = {atm = {0.16, 2.0, H("9DAA8C")}, cc = {-0.04, 0.02, -0.10, H("EAF2DE")}},
	["Titan Peak"] = {atm = {-0.06, 0.2, H("D2DAE2")}, cc = {0.03, 0.05, 0, H("FAFCFF")}},
}

local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
local base = atmos and {density = atmos.Density, haze = atmos.Haze, color = atmos.Color}
local cc = Lighting:FindFirstChild("BiomeMoodTint")
if not (cc and cc:IsA("ColorCorrectionEffect")) then
	cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "BiomeMoodTint"
	cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0, 0, 0, Color3.new(1, 1, 1)
	cc.Parent = Lighting
end

local function mapMajor()
	return tonumber(string.match(tostring(ReplicatedStorage:GetAttribute("IslandMapVersion") or ""), "^(%d+)")) or 0
end

local function biomeAt(pos)
	local isl = workspace:FindFirstChild("DinoIsland")
	local half = isl and tonumber(isl:GetAttribute("IslandHalfSize")) or 940
	if not isl or math.abs(pos.X) > half or math.abs(pos.Z) > half then return "none" end
	if pos.Y > MENU_Y then return "none" end -- the menu camera over the lobby pad (ModeServer PAD_HEIGHT 600)
	if Vector2.new(pos.X, pos.Z).Magnitude <= PEAK_R then return "Titan Peak" end
	local a = math.deg(math.atan2(pos.Z, pos.X))
	a = (a + 126) % 360 - 126 -- -126 .. 234
	for _, w in ipairs(WEDGES) do
		if a >= w[2] and a < w[3] then return w[1] end
	end
	return WEDGES[#WEDGES][1]
end

local tweens = {}
local function apply(name)
	for _, t in ipairs(tweens) do t:Cancel() end
	tweens = {}
	local m = MOODS[name]
	local info = TweenInfo.new(FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	if atmos and base then
		local goal = m and {Density = math.max(0, base.density + m.atm[1]), Haze = m.atm[2], Color = m.atm[3]}
			or {Density = base.density, Haze = base.haze, Color = base.color}
		table.insert(tweens, TweenService:Create(atmos, info, goal))
	end
	local g = m and {Brightness = m.cc[1], Contrast = m.cc[2], Saturation = m.cc[3], TintColor = m.cc[4]}
		or {Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1)}
	table.insert(tweens, TweenService:Create(cc, info, g))
	for _, t in ipairs(tweens) do t:Play() end
	script:SetAttribute("BiomeMoodNow", name)
end

local current = nil
while true do
	local cam = workspace.CurrentCamera
	local want = "none"
	if script:GetAttribute("BiomeMoodEnabled") ~= false and mapMajor() >= 4 and cam then
		want = biomeAt(cam.CFrame.Position)
	end
	if want ~= current then
		current = want
		apply(want)
	end
	task.wait(CHECK)
end
