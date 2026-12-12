-- HubLockRules v1.0 (Mecha Dino Arena) — which actions the island spawn lock stops (ModuleScript, StarterPlayerScripts). Plan
-- docs/plans/SPAWN_LOCK_v1.0.md Task 1; Kepu 2026-11-26 "having attack buttons locked on spawn and up until the timer goes down",
-- picks "Island PROTECTED timer", "Attacks only".
-- The lock is on while the character attribute HubSafe is true (HubServer: on the islet, or HubRules.GUARD 3 s after leaving it;
-- a HubSafe dino already can't hurt or be hurt) and the calling script's switch is on.
-- ATTACK_PARTS = the mecha parts whose type is ATTACK or CONTROL (Tutorial SC_INFO, 2026-11-26): they stay locked. MOVE / DEFENSE /
--   HEAL / STEALTH / SCOUT / SUPPORT / PASSIVE parts keep working. ATTACK_MOVES = the main-attack moves (AbilityBar MOVES names)
--   and ATTACK_BUTTONS = the phone's main-attack buttons (ArenaTouch names); LEAP / HOP / RUN are not in them.
-- isAttackPart(id) -> bool; isAttackMove(name) -> bool; isAttackButton(name) -> bool; locked(char, switchOn) -> bool.
local M = {}
M.Version = "1.1"
M.ATTACK_PARTS = {}
for _, id in ipairs({
	-- ATTACK
	"traps", "bloodrush", "quills", "cmissile", "tmortar", "zhook", "zfeather", "dgatling", "dmortar", "dspine", "dover", "dscope", "osentry",
	-- CONTROL
	"screech", "hookarm", "ink", "tether", "strobe", "caltrops", "goo", "tgrab", "tstomp", "tchallenge", "zharvest", "zsnare", "dhiss",
	"olantern", "osleep",
}) do M.ATTACK_PARTS[id] = true end
M.ATTACK_MOVES = {Bite = true, Pounce = true, Ram = true, Headbutt = true, Slash = true, TenoAttack = true, TheriAttack = true,
	DiloAttack = true, TrooAttack = true}
M.ATTACK_BUTTONS = {Bite = true, PounceMain = true, Ram = true, HeadbuttMain = true, SlashMain = true, TenoMain = true, TheriMain = true,
	DiloMain = true, TrooMain = true}

-- v1.1 (Raptor Kit v1.0 pass 3): + "mmissile" Micro Missiles (ATTACK). Switch: none (the calling scripts' own switches apply).
M.ATTACK_PARTS.mmissile = true
-- v1.2 (Teno Parts v2.0, MDA-636): + "tfault" Fault Line and "tsaw" Saw Claw (ATTACK, Tutorial 1.15 SC_INFO). Switch: none.
M.ATTACK_PARTS.tfault, M.ATTACK_PARTS.tsaw = true, true
M.Version = "1.2"
-- v1.3 (Troodon new parts v1.0 Task 7, MDA-670, plan docs/plans/TROODON_NEW_PARTS_v1.0.md): + "oorbit" Orbit Pods (ATTACK, Tutorial
--   1.18 SC_INFO). Swap Pod (oswap, a MOVE part) is not added (the plan's list). Switch: none.
M.ATTACK_PARTS.oorbit = true
M.Version = "1.3"
-- v1.4 (Kepu 2026-12-11 21:14 "Yes it should" = padlock Swap Pod on the islet, MDA-670): + "oswap" Swap Pod. On the islet HubSafe
--   makes every pair "same", and Swap Pod swaps squadmates, so it could trade places with any player there. Switch: none.
M.ATTACK_PARTS.oswap = true
M.Version = "1.4"

function M.isAttackPart(id) return type(id) == "string" and M.ATTACK_PARTS[id] == true end
function M.isAttackMove(name) return type(name) == "string" and M.ATTACK_MOVES[name] == true end
function M.isAttackButton(name) return type(name) == "string" and M.ATTACK_BUTTONS[name] == true end
function M.locked(char, switchOn)
	return switchOn ~= false and char ~= nil and char:GetAttribute("HubSafe") == true
end

return M
