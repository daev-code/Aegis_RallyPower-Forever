-- the addon by itself
local pass = 0
local function ok(c, what) if not c then error("FAILED: " .. what .. " | casts: " .. table.concat(casts, "; ") .. " | msgs: " .. table.concat(errorsShown, "; "), 2) end pass = pass + 1 end
local function m(name, class, extra) local u = { name = name, class = class, auras = {} }; for k, v in pairs(extra or {}) do u[k] = v end return u end
local function last() return casts[#casts] end
units.player = m("Dorn", "PALADIN", { isPlayer = true })
addon("Aegis_RallyPower")
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
units.raid1 = units.player; units.raid2 = m("Kael", "WARRIOR"); units.raid3 = m("Vel", "PRIEST"); raid = 3
fire("GROUP_ROSTER_UPDATE"); tick(4)
ok(settingsPages == 1, "one options page"); ok(AllPallys.Dorn[4] == nil, "unlearned Kings is not offered")
ok(book[AllPallys.Dorn[5].id][1] == "Greater Blessing of Sanctuary" and AllPallys.Dorn[5].rank == "4", "scan with Greater listed first")
ok(AllPallys.Dorn.LayOnHands and AllPallys.Dorn.DivineIntervention, "Lay on Hands / Divine Intervention found")
casts = {}; AegisRP_AutoBlessBtn:Click("LeftButton"); ok(last() and last():find("^Greater Blessing of Sanctuary"), "key blesses: " .. tostring(last())); tick(3)
casts = {}; PallyPowerBuffBarSeal:Click("LeftButton"); ok(last() == "Seal of Righteousness -> self", "seal: " .. tostring(last())); tick(3)
fire("CHAT_MSG_ADDON", "PLPWR", "SELF 50601030nn40@1111111111", "RAID", "Other-Realm"); ok(AllPallys.Other and PallyPower_Assignments.Other[1] == 1, "other paladin's name without realm")
startCombat(); tick(2); AegisRP_AutoBlessBtn:Click("LeftButton"); endCombat(); tick(2)
AegisRP_OptionsToggle(); AegisRP_AssignPanelToggle(); tick(2); PallyPower_SlashCommandHandler(""); tick(2); PallyPower_Report()
print(pass .. " checks passed")
