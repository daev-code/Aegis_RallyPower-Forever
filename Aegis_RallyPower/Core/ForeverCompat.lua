--=============================================================================
-- ForeverCompat.lua  -  OctoWoW Forever (1.60.1 / Interface 16001 / 12.x engine)
-- Compatibility layer for Aegis: RallyPower (1.12 -> Forever 16001)
--=============================================================================

BOOKTYPE_SPELL = BOOKTYPE_SPELL or "spell"

local function IsSecret(v)
    if issecretvalue then
        return issecretvalue(v)
    end
    return false
end
AegisRP_IsSecret = IsSecret

-- Complete spell-name -> 1.12 icon path lookup so PallyPower and Aegis_Core
-- UnitBuff / UnitDebuff / GetSpellTexture icon comparisons match 100% on 12.x
-- (where C_UnitAuras and C_SpellBook return numeric FileDataIDs).
local SPELL_NAME_TO_ICON = {
    -- Paladin Blessings (Normal)
    ["Blessing of Wisdom"] = "Interface\\Icons\\Spell_Holy_SealOfWisdom",
    ["Blessing of Might"] = "Interface\\Icons\\Spell_Holy_FistOfJustice",
    ["Blessing of Salvation"] = "Interface\\Icons\\Spell_Holy_SealOfSalvation",
    ["Blessing of Light"] = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02",
    ["Blessing of Kings"] = "Interface\\Icons\\Spell_Magic_MageArmor",
    ["Blessing of Sanctuary"] = "Interface\\Icons\\Spell_Nature_LightningShield",
    -- Paladin Greater Blessings
    ["Greater Blessing of Wisdom"] = "Interface\\Icons\\Spell_Holy_GreaterBlessingofWisdom",
    ["Greater Blessing of Might"] = "Interface\\Icons\\Spell_Holy_GreaterBlessingofKings",
    ["Greater Blessing of Salvation"] = "Interface\\Icons\\Spell_Holy_GreaterBlessingofSalvation",
    ["Greater Blessing of Light"] = "Interface\\Icons\\Spell_Holy_GreaterBlessingofLight",
    ["Greater Blessing of Kings"] = "Interface\\Icons\\Spell_Magic_GreaterBlessingofKings",
    ["Greater Blessing of Sanctuary"] = "Interface\\Icons\\Spell_Holy_GreaterBlessingofSanctuary",
    -- Paladin Righteous Fury, Auras, Seals
    ["Righteous Fury"] = "Interface\\Icons\\Spell_Holy_SealOfFury",
    ["Devotion Aura"] = "Interface\\Icons\\Spell_Holy_DevotionAura",
    ["Retribution Aura"] = "Interface\\Icons\\Spell_Holy_AuraOfLight",
    ["Concentration Aura"] = "Interface\\Icons\\Spell_Holy_MindSooth",
    ["Shadow Resistance Aura"] = "Interface\\Icons\\Spell_Shadow_SealOfKings",
    ["Frost Resistance Aura"] = "Interface\\Icons\\Spell_Frost_WizardMark",
    ["Fire Resistance Aura"] = "Interface\\Icons\\Spell_Fire_SealOfFire",
    ["Sanctity Aura"] = "Interface\\Icons\\Spell_Holy_MindVision",
    ["Seal of Righteousness"] = "Interface\\Icons\\Spell_Holy_RighteousnessAura",
    ["Seal of the Crusader"] = "Interface\\Icons\\Spell_Holy_HolySmite",
    ["Seal of Light"] = "Interface\\Icons\\Spell_Holy_HealingAura",
    ["Seal of Wisdom"] = "Interface\\Icons\\Spell_Holy_SealOfWrath",
    ["Seal of Command"] = "Interface\\Icons\\Ability_Warrior_InnerRage",
    ["Seal of Justice"] = "Interface\\Icons\\Ability_ThunderBolt",
    -- Priest
    ["Power Word: Fortitude"] = "Interface\\Icons\\Spell_Holy_WordFortitude",
    ["Prayer of Fortitude"] = "Interface\\Icons\\Spell_Holy_WordFortitude",
    ["Divine Spirit"] = "Interface\\Icons\\Spell_Holy_DivineSpirit",
    ["Prayer of Spirit"] = "Interface\\Icons\\Spell_Holy_PrayerofSpirit",
    ["Shadow Protection"] = "Interface\\Icons\\Spell_Shadow_AntiShadow",
    ["Prayer of Shadow Protection"] = "Interface\\Icons\\Spell_Shadow_AntiShadow",
    ["Fear Ward"] = "Interface\\Icons\\Spell_Holy_Excorcism",
    -- Mage
    ["Arcane Intellect"] = "Interface\\Icons\\Spell_Holy_MagicalSentry",
    ["Arcane Brilliance"] = "Interface\\Icons\\Spell_Holy_ArcaneIntellect",
    ["Fire Vulnerability"] = "Interface\\Icons\\Spell_Fire_SoulBurn",
    ["Scorch"] = "Interface\\Icons\\Spell_Fire_SoulBurn",
    -- Druid
    ["Mark of the Wild"] = "Interface\\Icons\\Spell_Nature_Regeneration",
    ["Gift of the Wild"] = "Interface\\Icons\\Spell_Nature_Regeneration",
    ["Thorns"] = "Interface\\Icons\\Spell_Nature_Thorns",
    ["Faerie Fire"] = "Interface\\Icons\\Spell_Nature_FaerieFire",
    ["Faerie Fire (Feral)"] = "Interface\\Icons\\Spell_Nature_FaerieFire",
    ["Demoralizing Roar"] = "Interface\\Icons\\Ability_Druid_DemoralizingRoar",
    -- Warrior
    ["Battle Shout"] = "Interface\\Icons\\Ability_Warrior_BattleShout",
    ["Sunder Armor"] = "Interface\\Icons\\Ability_Warrior_Sunder",
    -- Warlock
    ["Demon Armor"] = "Interface\\Icons\\Spell_Shadow_RagingScream",
    ["Demon Skin"] = "Interface\\Icons\\Spell_Shadow_RagingScream",
    ["Curse of the Elements"] = "Interface\\Icons\\Spell_Shadow_ChillTouch",
    ["Curse of Shadow"] = "Interface\\Icons\\Spell_Shadow_CurseOfAchimonde",
    ["Curse of Weakness"] = "Interface\\Icons\\Spell_Shadow_CurseOfMannoroth",
    ["Curse of Recklessness"] = "Interface\\Icons\\Spell_Shadow_UnholyStrength",
    ["Curse of Tongues"] = "Interface\\Icons\\Spell_Shadow_CurseOfTounges",
    ["Curse of Agony"] = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras",
    ["Curse of Doom"] = "Interface\\Icons\\Spell_Shadow_AuraOfDarkness",
    -- Hunter
    ["Serpent Sting"] = "Interface\\Icons\\Ability_Hunter_Quickshot",
    ["Scorpid Sting"] = "Interface\\Icons\\Ability_Hunter_CriticalShot",
    ["Viper Sting"] = "Interface\\Icons\\Ability_Hunter_AimedShot",
    -- Rogue
    ["Expose Armor"] = "Interface\\Icons\\Ability_Warrior_Riposte",
}
AegisRP_SpellNameToIcon = SPELL_NAME_TO_ICON

-- 1. Metadata
if not _G.GetAddOnMetadata and C_AddOns and C_AddOns.GetAddOnMetadata then
    function GetAddOnMetadata(addon, field)
        return C_AddOns.GetAddOnMetadata(addon, field)
    end
end

-- 2. Group roster shims (1.12 -> 12.x)
if not _G.GetNumRaidMembers then
    function GetNumRaidMembers()
        if IsInRaid and IsInRaid() then
            return GetNumGroupMembers and GetNumGroupMembers() or 0
        end
        return 0
    end
end

if not _G.GetNumPartyMembers then
    function GetNumPartyMembers()
        if IsInRaid and IsInRaid() then return 0 end
        if IsInGroup and IsInGroup() then
            local n = GetNumGroupMembers and GetNumGroupMembers() or 0
            return (n > 0) and (n - 1) or 0
        end
        return 0
    end
end

-- 3. Addon messaging shims (auto-register prefix on 12.x)
local registeredPrefixes = {}
local function EnsurePrefix(prefix)
    if not prefix or registeredPrefixes[prefix] then return end
    registeredPrefixes[prefix] = true
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
    end
end
EnsurePrefix("PLPWR")
EnsurePrefix("TACTICA")
EnsurePrefix("AEGISRP")
EnsurePrefix("ARP")
EnsurePrefix("RPCX")

if not _G.SendAddonMessage and C_ChatInfo and C_ChatInfo.SendAddonMessage then
    function SendAddonMessage(prefix, msg, chatType, target)
        EnsurePrefix(prefix)
        return pcall(C_ChatInfo.SendAddonMessage, prefix, msg, chatType, target)
    end
end

-- 4. Container shims (1.12 -> C_Container)
if not _G.GetContainerNumSlots and C_Container and C_Container.GetContainerNumSlots then
    function GetContainerNumSlots(bag)
        return C_Container.GetContainerNumSlots(bag)
    end
end

if not _G.GetContainerItemLink and C_Container and C_Container.GetContainerItemLink then
    function GetContainerItemLink(bag, slot)
        return C_Container.GetContainerItemLink(bag, slot)
    end
end

if not _G.GetContainerItemInfo and C_Container and C_Container.GetContainerItemInfo then
    function GetContainerItemInfo(bag, slot)
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if not info then return nil end
        return info.iconFileID, info.stackCount, info.isLocked, info.quality, info.isReadable, info.hasLoot, info.hyperlink
    end
end

-- 5. Spellbook shims (1.12 -> C_SpellBook / C_Spell)
local SPELL_BANK_PLAYER = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0

if not _G.GetSpellName and C_SpellBook and C_SpellBook.GetSpellBookItemName then
    function GetSpellName(idx, bookType)
        if not idx then return nil end
        local ok, name, subName = pcall(C_SpellBook.GetSpellBookItemName, idx, SPELL_BANK_PLAYER)
        if not ok or IsSecret(name) then return nil end
        if IsSecret(subName) then subName = "" end
        return name, subName or ""
    end
end

if not _G.GetSpellTexture and C_SpellBook and C_SpellBook.GetSpellBookItemTexture then
    function GetSpellTexture(idx, bookType)
        if not idx then return nil end
        local nm = GetSpellName and GetSpellName(idx, bookType)
        if nm and SPELL_NAME_TO_ICON[nm] then
            return SPELL_NAME_TO_ICON[nm]
        end
        local ok, tex = pcall(C_SpellBook.GetSpellBookItemTexture, idx, SPELL_BANK_PLAYER)
        if not ok or IsSecret(tex) then return nil end
        return tex
    end
end

function AegisRP_GetSpellCooldown(idx, bookType)
    if not idx then return 0, 0, 1 end
    if C_SpellBook and C_SpellBook.GetSpellBookItemCooldown then
        local ok, info = pcall(C_SpellBook.GetSpellBookItemCooldown, idx, SPELL_BANK_PLAYER)
        if ok and type(info) == "table" then
            if IsSecret(info.startTime) or IsSecret(info.duration) then
                return 0, 0, 1
            end
            local st = info.startTime or 0
            local dur = info.duration or 0
            local en = (not IsSecret(info.isEnabled)) and (info.isEnabled and 1 or 0) or 1
            return st, dur, en
        end
    end
    if _G.GetSpellCooldown then
        local ok, st, dur, en = pcall(_G.GetSpellCooldown, idx, bookType)
        if ok then
            if IsSecret(st) or IsSecret(dur) then return 0, 0, 1 end
            return st or 0, dur or 0, (not IsSecret(en) and en) or 1
        end
    end
    return 0, 0, 1
end

if not _G.GetSpellCooldown and C_SpellBook and C_SpellBook.GetSpellBookItemCooldown then
    function GetSpellCooldown(idx, bookType)
        return AegisRP_GetSpellCooldown(idx, bookType)
    end
end

function AegisRP_GetContainerItemCooldown(bag, slot)
    if not bag or not slot then return 0, 0, 1 end
    local fn = (C_Container and C_Container.GetContainerItemCooldown) or _G.GetContainerItemCooldown
    if fn then
        local ok, st, dur, en = pcall(fn, bag, slot)
        if ok then
            if IsSecret(st) or IsSecret(dur) then return 0, 0, 1 end
            return st or 0, dur or 0, (not IsSecret(en) and en) or 1
        end
    end
    return 0, 0, 1
end

function AegisRP_GetTalentInfo(tab, idx)
    if _G.GetTalentInfo then
        local ok, a, b, c, d, e, f = pcall(_G.GetTalentInfo, tab, idx)
        if ok then
            return a, b, c, d, (e or 0), (f or 0)
        end
    end
    return nil, nil, 0, 0, 0, 0
end

-- 6. UnitBuff / UnitDebuff shims (1.12 + SuperWoW signature -> C_UnitAuras)
-- 1.12/SuperWoW:
--   UnitBuff(unit, index)   -> iconPath, stacks, spellId
--   UnitDebuff(unit, index) -> iconPath, stacks, dispelType, spellId
if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
    local function ResolveAuraTexture(aura)
        local nm = (not IsSecret(aura.name)) and aura.name or nil
        if nm and SPELL_NAME_TO_ICON[nm] then
            return SPELL_NAME_TO_ICON[nm]
        end
        local ic = (not IsSecret(aura.icon)) and aura.icon or nil
        if type(ic) == "string" then return ic end
        if ic ~= nil then return tostring(ic) end
        return nm or ""
    end

    function UnitBuff(unit, index)
        if not unit or not index then return nil end
        local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, index, "HELPFUL")
        if not ok or not aura or IsSecret(aura) then return nil end
        local tex = ResolveAuraTexture(aura)
        local stacks = (not IsSecret(aura.applications)) and (aura.applications or 0) or 0
        local spellId = (not IsSecret(aura.spellId)) and aura.spellId or nil
        return tex, stacks, spellId
    end

    function UnitDebuff(unit, index)
        if not unit or not index then return nil end
        local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, index, "HARMFUL")
        if not ok or not aura or IsSecret(aura) then return nil end
        local tex = ResolveAuraTexture(aura)
        local stacks = (not IsSecret(aura.applications)) and (aura.applications or 0) or 0
        local dtype = (not IsSecret(aura.dispelName)) and aura.dispelName or nil
        local spellId = (not IsSecret(aura.spellId)) and aura.spellId or nil
        return tex, stacks, dtype, spellId
    end
end

-- 7. Safe event registration (maps removed 1.12 events to Forever 16001)
local EVENT_MAP = {
    ["PARTY_MEMBERS_CHANGED"] = "GROUP_ROSTER_UPDATE",
    ["RAID_ROSTER_UPDATE"] = "GROUP_ROSTER_UPDATE",
}
local SKIP_EVENTS = {
    ["PLAYER_AURAS_CHANGED"] = true,
    ["CHAT_MSG_COMBAT_FRIENDLY_DEATH"] = true,
    ["UNIT_CASTEVENT"] = true,
}

function AegisRP_SafeRegisterEvent(frame, evt)
    if not frame or not evt then return end
    if SKIP_EVENTS[evt] then return end
    local mapped = EVENT_MAP[evt] or evt
    pcall(frame.RegisterEvent, frame, mapped)
end

-- 8. Safe UI helpers
function AegisRP_GetChecked(cb)
    if not cb or not cb.GetChecked then return false end
    local v = cb:GetChecked()
    return (v == true or v == 1)
end

function AegisRP_SetColorTexture(tex, r, g, b, a)
    if not tex then return end
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a or 1)
    else
        tex:SetTexture(r, g, b, a or 1)
    end
end

function AegisRP_SetDropdownWidth(dd, w)
    if not dd or not UIDropDownMenu_SetWidth then return end
    pcall(UIDropDownMenu_SetWidth, dd, w)
end

function AegisRP_EnsureBackdrop(frame)
    if frame and not frame.SetBackdrop and BackdropTemplateMixin then
        Mixin(frame, BackdropTemplateMixin)
    end
    return frame
end

-- 9. Macro Capture Engine for SecureActionButtonTemplate PreClick
-- Captures CastSpellByName / CastSpell / UseContainerItem calls inside PreClick
-- and converts them to secure /cast or /use macrotext so 12.x never throws
-- ADDON_ACTION_BLOCKED.
local captureActive = false
local capturedLines = {}

function AegisRP_BeginMacroCapture()
    captureActive = true
    for i = #capturedLines, 1, -1 do capturedLines[i] = nil end
end

function AegisRP_EndMacroCapture()
    captureActive = false
    if #capturedLines == 0 then return nil end
    return table.concat(capturedLines, "\n")
end

function AegisRP_IsCapturingMacro()
    return captureActive
end

function AegisRP_RecordMacroLine(line)
    if captureActive and line and line ~= "" then
        capturedLines[#capturedLines + 1] = line
        return true
    end
    return false
end

function AegisRP_SafeCastSpellByName(spell, unit)
    if not spell or spell == "" then return false end
    if captureActive then
        if unit and unit ~= "" then
            if unit == "target" then
                capturedLines[#capturedLines + 1] = "/cast [@target,exists,nodead] " .. spell
            elseif unit == "player" then
                capturedLines[#capturedLines + 1] = "/cast [@player] " .. spell
            else
                capturedLines[#capturedLines + 1] = "/cast [@" .. unit .. ",help,nodead] " .. spell
            end
        else
            capturedLines[#capturedLines + 1] = "/cast " .. spell
        end
        return true
    end
    return false
end

function AegisRP_SafeCastSpell(spellIdx, bookType, unit)
    if not spellIdx then return false end
    local nm, rank = GetSpellName(spellIdx, bookType or BOOKTYPE_SPELL)
    if not nm or nm == "" then return false end
    local full = nm
    if rank and rank ~= "" then
        full = nm .. "(" .. rank .. ")"
    end
    return AegisRP_SafeCastSpellByName(full, unit)
end

function AegisRP_SafeUseContainerItem(bag, slot, targetSlot)
    if not bag or not slot then return false end
    if captureActive then
        capturedLines[#capturedLines + 1] = "/use " .. tostring(bag) .. " " .. tostring(slot)
        if targetSlot then
            capturedLines[#capturedLines + 1] = "/use " .. tostring(targetSlot)
        end
        return true
    end
    return false
end

-- 10. Native Options -> AddOns launcher panel
local function RegisterBlizzardOptionsPanel()
    local panel = CreateFrame("Frame", "AegisRP_BlizzOptionsPanel")
    panel.name = "Aegis: RallyPower"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Aegis: RallyPower (OctoWoW Forever)")

    local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetWidth(520)
    desc:SetJustifyH("LEFT")
    desc:SetText("All-class buff & raid assignment tracker migrated for OctoWoW Forever (1.60.1 / Turtle WoW 1.18.1).\nUse /rp, /rp options, /rp assign, or the buttons below.")

    local btnOpts = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnOpts:SetSize(180, 26)
    btnOpts:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
    btnOpts:SetText("Open RallyPower Options")
    btnOpts:SetScript("OnClick", function()
        if AegisRP and AegisRP.ToggleOptions then
            AegisRP.ToggleOptions()
        elseif SlashCmdList and SlashCmdList["AEGISRP"] then
            SlashCmdList["AEGISRP"]("options")
        end
    end)

    local btnAssign = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnAssign:SetSize(180, 26)
    btnAssign:SetPoint("LEFT", btnOpts, "RIGHT", 10, 0)
    btnAssign:SetText("Open Assignments Panel")
    btnAssign:SetScript("OnClick", function()
        if AegisRP and AegisRP.ToggleAssignPanel then
            AegisRP.ToggleAssignPanel()
        elseif SlashCmdList and SlashCmdList["AEGISRP"] then
            SlashCmdList["AEGISRP"]("assign")
        end
    end)

    local btnBar = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    btnBar:SetSize(180, 26)
    btnBar:SetPoint("TOPLEFT", btnOpts, "BOTTOMLEFT", 0, -10)
    btnBar:SetText("Toggle Buff Bar / Strip")
    btnBar:SetScript("OnClick", function()
        if SlashCmdList and SlashCmdList["AEGISRP"] then
            SlashCmdList["AEGISRP"]("")
        elseif PallyPower_BarToggle then
            PallyPower_BarToggle()
        end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, panel, panel.name)
        if ok and category then
            pcall(Settings.RegisterAddOnCategory, category)
            AegisRP_SettingsCategory = category
        end
    elseif InterfaceOptions_AddCategory then
        pcall(InterfaceOptions_AddCategory, panel)
    end
end

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    RegisterBlizzardOptionsPanel()
end)

function AegisRP_GetN(t)
    return (type(t) == "table") and #t or 0
end

function AegisRP_GetGlobal(k)
    return _G[k]
end

-- Combat-safe spell range helper for OctoWoW Forever (12.x engine).
-- Out of combat: uses C_Spell.IsSpellInRange (or legacy IsSpellInRange) for exact
-- spell yardage (e.g. 30yd blessings / buffs).
-- In combat: never calls C_Spell.IsSpellInRange (which triggers ADDON_ACTION_BLOCKED
-- on Forever 12.x); falls back to secret-guarded UnitInRange and UnitIsVisible.
function AegisRP_IsSpellInRange(spell, unit)
    if not unit or not UnitExists(unit) then return false end
    if UnitIsUnit(unit, "player") then return true end
    if not UnitIsVisible(unit) then return false end

    if InCombatLockdown and InCombatLockdown() then
        if UnitInRange then
            local ok, inRange, checked = pcall(UnitInRange, unit)
            if ok and not IsSecret(inRange) and not IsSecret(checked) then
                if checked == false then return true end
                return inRange and true or false
            end
        end
        return true
    end

    if spell and spell ~= "" then
        if C_Spell and C_Spell.IsSpellInRange then
            local ok, r = pcall(C_Spell.IsSpellInRange, spell, unit)
            if ok and not IsSecret(r) then
                if r == true or r == 1 then return true end
                if r == false or r == 0 then return false end
            end
        elseif IsSpellInRange then
            local ok, r = pcall(IsSpellInRange, spell, unit)
            if ok and not IsSecret(r) then
                if r == 1 or r == true then return true end
                if r == 0 or r == false then return false end
            end
        end
    end
    return true
end

-- Three-state range helper for popout indicators:
-- "nothere" = not visible, "far" = visible but outside spell range, "inrange" = castable.
function AegisRP_GetRangeState(spell, unit)
    if not unit or not UnitExists(unit) or not UnitIsVisible(unit) then
        return "nothere"
    end
    if UnitIsUnit(unit, "player") then return "inrange" end
    if not AegisRP_IsSpellInRange(spell, unit) then
        return "far"
    end
    return "inrange"
end
