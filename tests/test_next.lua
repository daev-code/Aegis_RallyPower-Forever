local pass = 0
local function ok(c, what) if not c then error("FAILED: " .. what .. " | casts: " .. table.concat(casts, "; ") .. " | msgs: " .. table.concat(errorsShown, "; "), 2) end pass = pass + 1 end
local function m(name, class, extra) local u = { name = name, class = class, auras = {} }; for k, v in pairs(extra or {}) do u[k] = v end return u end
units.player = m("Dorn", "PALADIN", { isPlayer = true })
addon("Aegis_RallyPower"); addon("PallyPowerNextForever")
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
local B = PPNextButton
local function last() return casts[#casts] end
local function press(b) casts = {}; B:Click(b); tick(1.6) return last() end
-- imported settings
ok(PPNext_Settings.oocAlpha == 0.7 and math.abs(PPNext_Settings.barPos[1] - 400) < 0.01, "settings kept")
ok(math.abs(PallyPowerBuffBar:GetBottom() - 300) < 0.01 and PallyPowerBuffBarTitle:GetTop() == PallyPowerBuffBar:GetBottom(), "bar placed, title under it")
ok(B:IsVisible() and PallyPowerBuffBarAura:GetAlpha() == 0 and not PallyPowerBuffBarAura.__mouse, "collapsed")
ok(math.abs(PallyPowerBuffBar:GetAlpha() - 0.7) < 0.01, "faded out of combat")
-- a raid
units.raid1 = units.player
units.raid2 = m("Kael", "WARRIOR"); units.raid3 = m("Brom", "WARRIOR"); units.raid4 = m("Vel", "PRIEST")
units.raidpet5 = m("Fang", "WARRIOR", { pet = true }); units.raid5 = m("Hunt", "HUNTER"); raid = 5
units.boss = m("Boss", "MAGE"); target = "boss"
fire("GROUP_ROSTER_UPDATE"); tick(4)
-- personal first
ok(press() == "Retribution Aura -> self", "aura first"); ok(press() == "Righteous Fury -> self", "then Righteous Fury")
-- greater: really targets a warrior, then restores the target
ok(press() == "Greater Blessing of Sanctuary => WARRIOR", "greater on the class, not on yourself"); ok(target == "boss", "target restored")
ok(units.raidpet5.auras[1] and #units.raid4.auras == 0, "pets with warriors, priest not yet")
-- failed cast is not counted
castFails = true; press(); castFails = false; tick(2)
ok(press() == "Greater Blessing of Sanctuary => PRIEST", "a failed cast stays the next step")
ok(press() == "Greater Blessing of Sanctuary => PALADIN", "then paladins"); press()
ok(press() == nil, "all up: nothing is cast"); ok(errorsShown[#errorsShown]:find("is up"), "says so: " .. errorsShown[#errorsShown])
-- out of range blocks, Shift overrides
units.raid2.auras = {}; units.raid3.range = false; fire("UNIT_AURA", "raid2"); tick(6)
ok(press() == nil and errorsShown[#errorsShown]:find("1 out of range"), "out of range blocks")
ok(press("RightButton") == "Blessing of Sanctuary -> Kael", "R-click: normal blessing")
tick(2); units.raid2.auras = {}; fire("UNIT_AURA", "raid2"); tick(6); shiftDown = true; tick(0.2)
ok(press() == "Greater Blessing of Sanctuary => WARRIOR", "Shift casts anyway"); shiftDown = false; units.raid3.range = nil; tick(6)
-- overrides
SetNormalBlessings("Dorn", 0, "Brom", 1); tick(2)
ok(press() == "Blessing of Might -> Brom", "override")
-- Salvation never on a tank
PallyPower_Tanks.Kael = true; SetNormalBlessings("Dorn", 0, "Kael", 2); tick(6); ok(press() == nil, "no Salvation on a tank"); SetNormalBlessings("Dorn", 0, "Kael", -1); PallyPower_Tanks.Kael = nil
-- wheel
tick(6); wheel(B, -1); tick(1); local before = errorsShown[#errorsShown]; run(B, "OnLeave"); tick(1)
-- tooltip after a delay
B.__over = true; run(B, "OnEnter"); tick(0.3); ok(GameTooltip.owner == nil, "tooltip waits"); tick(0.4); ok(GameTooltip.owner == B and #GameTooltip.lines > 8, "tooltip"); B.__over = false; run(B, "OnLeave")
-- combat: three things owed
units.raid4.auras = {}; units.raid2.auras = {}; fire("UNIT_AURA", "raid4"); fire("UNIT_AURA", "raid2"); tick(6)
startCombat(); tick(3)
ok(PPNextPanel.__bg[1] == 1, "still red in combat"); ok(PallyPowerBuffBar:GetAlpha() == 1, "opaque in combat")
ok(CurrentBuffs[4].raid1 and CurrentBuffs[4].raid1[5] == true, "Aegis keeps what it knew in combat")
target = "boss"; local a, b = press(), press()
ok(a == "Greater Blessing of Sanctuary => WARRIOR" and b == "Greater Blessing of Sanctuary => PRIEST", "queue steps: " .. a .. " / " .. b); ok(target == "boss", "target restored in combat")
ok(press() == "Blessing of Might -> Brom", "the override the Greater Blessing replaced comes after it"); wheel(B, 1); tick(2); ok(PPNextPanel.__bg[1] ~= 1, "own casts count in combat")
wheel(B, 1); ok(press() == "Greater Blessing of Sanctuary => PRIEST", "wheel goes back a step")
units.raid2.dead = true; press(); ok(press() == "Greater Blessing of Sanctuary => PRIEST", "the dead are skipped"); units.raid2.dead = nil
shiftDown = true; tick(0.2); ok(press("RightButton"):find("^Blessing of"), "Shift R-click in combat"); shiftDown = false
secretSpells = true; press(); secretSpells = false
units.raid6 = m("New", "MAGE"); raid = 6; fire("GROUP_ROSTER_UPDATE"); tick(3); SlashCmdList.PPNEXT("hide"); ok(B:IsShown(), "no hiding in combat")
title_over = PallyPowerBuffBarTitle; run(title_over, "OnEnter"); PallyPower_BarToggle(); PallyPower_ScalingFrame:Hide()
AegisRP_OptionsToggle(); AegisRP_OptionsToggle(); tick(3)
endCombat(); tick(6)
ok(press() == "Greater Blessing of Sanctuary => MAGE" , "back to live planning after combat: " .. tostring(last()))
-- unknown times: the client gives none; known ones survive a reload
noTimes = true; tick(3); fire("PLAYER_LOGOUT"); ok(PPNext_Settings.timers.Vel[5].greater and PPNext_Settings.timers.Vel[5].ends > GetServerTime(), "times saved"); noTimes = false
-- settings section
SlashCmdList.PPNEXT("options"); tick(1)
local sec; for _, k in ipairs({ AegisRP_OptionsFrame:GetChildren() }) do if k.ppNextSection then sec = k end end
ok(sec and AegisRP_OptionsFrame:GetHeight() >= 56 + sec.contentH, "section in Aegis's Buttons tab, window fits it")
SlashCmdList.PPNEXT("help"); ok(PPNextHelpFrame:IsShown(), "help")
SlashCmdList.PPNEXT("hide"); ok(not B:IsShown(), "hide"); units.raid4.auras = {}; fire("UNIT_AURA", "raid4"); tick(6); ok(press() == "Greater Blessing of Sanctuary => PRIEST", "key works while hidden")
SlashCmdList.PPNEXT("show")
-- Aegis itself
ok(settingsPages == 1, "one options page"); ok(AllPallys.Dorn[4] == nil, "unlearned Kings is not offered")
ok(AllPallys.Dorn[5].id ~= AllPallys.Dorn[5].idsmall and book[AllPallys.Dorn[5].id][1] == "Greater Blessing of Sanctuary" and AllPallys.Dorn[5].rank == "4", "scan with Greater listed first")
ok(AllPallys.Dorn.LayOnHands and AllPallys.Dorn.DivineIntervention, "Lay on Hands / Divine Intervention found")
units.raid2.auras = {}; fire("UNIT_AURA", "raid2"); tick(3); casts = {}
AegisRP_AutoBlessBtn:Click("LeftButton"); ok(last() == "Greater Blessing of Sanctuary => WARRIOR", "Aegis key: " .. tostring(last())); tick(3)
casts = {}; PallyPowerBuffBarBuff2:Click("LeftButton"); ok(last():find("=> "), "Aegis bar button " .. last()); tick(3)
casts = {}; PallyPowerBuffBarSeal:Click("LeftButton"); ok(last() == "Seal of Righteousness -> self", "Aegis seal: " .. tostring(last())); tick(3)
fire("CHAT_MSG_ADDON", "PLPWR", "SELF 50601030nn40@5555555555", "RAID", "Dorn-Realm"); ok(AllPallys.Dorn[5].idsmall, "own echo ignored")
fire("CHAT_MSG_ADDON", "PLPWR", "SELF 50601030nn40@1111111111", "RAID", "Other-Realm"); ok(AllPallys.Other and PallyPower_Assignments.Other[1] == 1, "other paladin's name without realm")
ok(PallyPower_CanControl("Other"), "leader check")
units.player.auras = {}; blessUnit(units.player, "Greater Blessing of Salvation"); table.insert(units.player.auras, { name = "Righteous Fury", exp = now + 100 }); fire("UNIT_AURA", "player")
ok(#units.player.auras == 1, "Salvation dropped with Righteous Fury"); tick(3)
AegisRP_AssignPanelToggle(); tick(2); PallyPower_SlashCommandHandler(""); tick(2); PallyPower_Report()
print(pass .. " checks passed")
