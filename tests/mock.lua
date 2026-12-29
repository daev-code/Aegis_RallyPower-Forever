-- Simulated client. Protected frames refuse layout changes in combat, auras go secret in combat.
now, combat, shiftDown, chat, errorsShown, casts, events_ = 1000, false, false, {}, {}, {}, {}
local SECRET = setmetatable({}, { __eq = function() error("compared a secret") end, __concat = function() error("concat secret") end,
  __lt = function() error("compared a secret") end, __index = function() error("indexed a secret") end })
secretValue = SECRET
function issecretvalue(v) return rawequal(v, SECRET) end
frames, byName = {}, {}
local PROT = {} ; for w in ("Show Hide SetShown SetPoint ClearAllPoints SetAllPoints SetSize SetWidth SetHeight SetScale SetParent SetAttribute EnableMouse EnableMouseWheel SetFrameLevel SetFrameStrata StartMoving StopMovingOrSizing SetMovable RegisterForClicks"):gmatch("%S+") do PROT[w] = true end
local function isProt(f)
  if f.__secure then return true end
  for _, c in ipairs(f.__children) do if isProt(c) then return true end end
  for _, g in ipairs(f.__anchored) do if g.__isframe and isProt(g) then return true end end
  return false
end
local M = {}
local inRestricted = 0
local function guard(name, f)
  return function(self, ...)
    if type(self) ~= "table" or not self.__t then error(name .. " called without a frame", 2) end
    if PROT[name] and combat and self.__isframe and inRestricted == 0 and isProt(self) then
      error("BLOCKED in combat: " .. tostring(self.__name) .. ":" .. name, 2) end
    return f(self, ...)
  end
end
local D = {}
function D:Show() local was = self.__shown; self.__shown = true; if not was then run(self, "OnShow") end end
function D:Hide() local was = self.__shown; self.__shown = false; if was then run(self, "OnHide") end end
function D:SetShown(v) if v then self:Show() else self:Hide() end end
function D:IsShown() return self.__shown end
function D:IsVisible() local f = self; while f do if not f.__shown then return false end f = f.__parent end return true end
local function resolve(rel) if type(rel) == "string" then return assert(_G[rel], "anchor to unknown " .. rel) end return rel end
function D:SetPoint(p, a, b, c, d)
  local rel, rp, x, y
  if type(a) == "number" or a == nil then rel, rp, x, y = self.__parent, p, a or 0, b or 0
  else rel = resolve(a); if type(b) == "number" then rp, x, y = p, b, c or 0 else rp, x, y = b or p, c or 0, d or 0 end end
  assert(type(p) == "string" and type(x) == "number" and type(y) == "number", "bad SetPoint")
  for _, q in ipairs(self.__points) do if q[1] == p then q[2], q[3], q[4], q[5] = rel, rp, x, y; return end end
  table.insert(self.__points, { p, rel, rp, x, y })
  if rel and rel.__anchored then table.insert(rel.__anchored, self) end
end
function D:ClearAllPoints()
  for _, q in ipairs(self.__points) do if q[2] and q[2].__anchored then for i = #q[2].__anchored, 1, -1 do if q[2].__anchored[i] == self then table.remove(q[2].__anchored, i) end end end end
  self.__points = {}
end
function D:SetAllPoints(r) self:ClearAllPoints(); self:SetPoint("TOPLEFT", r or self.__parent, "TOPLEFT", 0, 0) end
function D:GetPoint(i) local q = self.__points[i or 1]; if q then return unpack(q) end end
local function edge(p, w, h) return (p:find("RIGHT") and w) or (p:find("LEFT") and 0) or w / 2, (p:find("TOP") and h) or (p:find("BOTTOM") and 0) or h / 2 end
local function rect(f)
  if f == UIParent then return 0, 0, f.__w, f.__h end
  local q = f.__points[#f.__points]; if not q then return nil end
  local l, b, w, h = rect(q[2] or UIParent); if not l then return nil end
  local ax, ay = edge(q[3], w, h); local ox, oy = edge(q[1], f.__w, f.__h)
  return l + ax + q[4] - ox, b + ay + q[5] - oy, f.__w, f.__h
end
function D:GetLeft() return (rect(self)) end
function D:GetBottom() return (select(2, rect(self))) end
function D:GetTop() local _, b, _, h = rect(self); return b and b + h end
function D:GetRight() local l, _, w = rect(self); return l and l + w end
function D:SetSize(w, h) assert(type(w) == "number" and type(h) == "number"); self.__w, self.__h = w, h end
function D:SetWidth(w) assert(type(w) == "number", "bad width"); self.__w = w end
function D:SetHeight(h) assert(type(h) == "number", "bad height"); self.__h = h end
function D:GetWidth() return self.__w end
function D:GetHeight() return self.__h end
function D:GetScale() return self.__scale end
function D:SetScale(s) self.__scale = s end
function D:GetEffectiveScale() return 1 end
function D:SetParent(p) if self.__parent then for i, c in ipairs(self.__parent.__children) do if c == self then table.remove(self.__parent.__children, i) break end end end self.__parent = p; table.insert(p.__children, self) end
function D:GetParent() return self.__parent end
function D:GetChildren() return unpack(self.__children) end
function D:GetName() return self.__name end
function D:SetAlpha(a) self.__alpha = a end
function D:GetAlpha() return self.__alpha end
function D:EnableMouse(v) self.__mouse = v and true or false end
function D:SetFrameLevel(l) assert(type(l) == "number"); self.__level = l end
function D:GetFrameLevel() return self.__level end
function D:SetFrameStrata(s) self.__strata = s end
function D:GetFrameStrata() return self.__strata or "MEDIUM" end
function D:SetScript(s, f) assert(f == nil or type(f) == "function"); self.__s[s] = f end
function D:GetScript(s) return self.__s[s] end
function D:HookScript(s, f) local o = self.__s[s]; self.__s[s] = function(...) if o then o(...) end f(...) end end
function D:HasScript() return true end
local BADEV = { PARTY_MEMBERS_CHANGED = 1, RAID_ROSTER_UPDATE = 1, PLAYER_AURAS_CHANGED = 1, UNIT_CASTEVENT = 1, CHAT_MSG_COMBAT_FRIENDLY_DEATH = 1 }
function D:RegisterEvent(e) if BADEV[e] then error("unknown event " .. e) end self.__e[e] = true end
function D:RegisterUnitEvent(e, u) self.__e[e] = u end
function D:UnregisterEvent(e) self.__e[e] = nil end
function D:UnregisterAllEvents() self.__e = {} end
function D:SetAttribute(k, v) self.__attr[k] = v end
function D:GetAttribute(k) return self.__attr[k] end
function D:IsProtected() return isProt(self), self.__secure or false end
function D:IsMouseOver() return self.__over or false end
function D:SetText(t) assert(not issecretvalue(t)); if self.__t == "FontString" or self.__t == "EditBox" then self.__text = t and tostring(t) or "" else self.__text = t end end
function D:GetText() return self.__text end
function D:GetStringWidth() return #((self.__text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) * 5 end
function D:GetStringHeight() return 12 end
function D:SetTextColor(r, g, b) assert(type(r) == "number" and g and b, "bad colour") end
function D:SetBackdrop(b) if not self.__backdrop then error("SetBackdrop without BackdropTemplate on " .. tostring(self.__name)) end end
function D:SetBackdropColor(r, g, b, a) if not self.__backdrop then error("no backdrop: " .. tostring(self.__name)) end self.__bg = { r, g, b, a } end
function D:SetBackdropBorderColor() assert(self.__backdrop) end
function D:SetChecked(v) self.__checked = v and true or false end
function D:GetChecked() return self.__checked or false end
function D:SetValue(v) self.__value = v; run(self, "OnValueChanged", v, false) end
function D:GetValue() return self.__value or 0 end
function D:GetNumber() return tonumber(self.__text) or 0 end
function D:GetID() return self.__id or 0 end
function D:SetID(i) self.__id = i end
function D:SetTexture(a, b) assert(b == nil or type(b) ~= "number", "SetTexture(r,g,b)"); self.__tex = a end
function D:GetTexture() return self.__tex end
function D:CreateTexture(n) return mk("Texture", n, self) end
function D:CreateFontString(n) return mk("FontString", n, self) end
function D:Click(b) click(self, b or "LeftButton") end
for w in ("SetTexCoord SetColorTexture SetVertexColor SetBlendMode SetJustifyH SetJustifyV SetWordWrap SetFont SetFontObject SetShadowColor SetShadowOffset SetMinMaxValues SetValueStep SetObeyStepOnDrag EnableMouseWheel RegisterForClicks RegisterForDrag SetMovable StartMoving StopMovingOrSizing SetClampedToScreen SetToplevel Raise Lower LockHighlight UnlockHighlight SetNormalTexture SetPushedTexture SetHighlightTexture SetDisabledTexture SetNumeric HighlightText SetFocus ClearFocus SetAutoFocus Enable Disable SetHitRectInsets SetDrawLayer SetResizable SetUserPlaced SetPropagateKeyboardInput SetMaxLetters SetDesaturated SetCooldown SetOrientation SetThumbTexture SetTextInsets SetNonSpaceWrap SetSpacing SetTextHeight SetIgnoreParentAlpha SetScrollChild SetVerticalScroll SetReverse SetDrawEdge SetHideCountdownNumbers SetDrawSwipe SetDrawBling SetMinResize SetMaxResize SetResizeBounds UpdateScrollChildRect SetButtonState SetEnabled SetClipsChildren SetRotation SetGradientAlpha SetMultiLine EnableKeyboard"):gmatch("%S+") do D[w] = function() end end
function D:GetNormalTexture() return mk("Texture", nil, self) end
D.GetPushedTexture, D.GetHighlightTexture, D.GetDisabledTexture, D.GetThumbTexture, D.GetFontString = D.GetNormalTexture, D.GetNormalTexture, D.GetNormalTexture, D.GetNormalTexture, D.GetNormalTexture
function D:GetFont() return "f", 12, "" end
function D:GetRegions() end
function D:GetNumPoints() return #self.__points end
function D:IsMovable() return true end
function D:IsEnabled() return true end
for k, f in pairs(D) do M[k] = guard(k, f) end
local mt = { __index = M }
function mk(t, name, parent)
  local f = setmetatable({ __t = t, __s = {}, __e = {}, __attr = {}, __points = {}, __children = {}, __anchored = {}, __shown = true, __alpha = 1, __scale = 1, __w = 10, __h = 10, __level = 1, __name = name, __mouse = true }, mt)
  f.__isframe = t ~= "Texture" and t ~= "FontString"
  f.__parent = parent
  if f.__isframe then table.insert(frames, f); if parent then f.__level = parent.__level + 1; table.insert(parent.__children, f) end end
  if name then _G[name] = f end
  return f
end
function run(f, s, ...) local h = f.__s[s]; if h then return h(f, ...) end end
UIParent = mk("Frame", "UIParent"); UIParent.__w, UIParent.__h = 1820, 1024
Minimap = mk("Frame", "Minimap", UIParent)
xmlTemplates = {}   -- name -> function(frame), from the addon's XML
local KNOWN = { SecureActionButtonTemplate = 1, BackdropTemplate = 1, UIPanelButtonTemplate = 1, UIPanelCloseButton = 1, UICheckButtonTemplate = 1, OptionsSliderTemplate = 1, UIDropDownMenuTemplate = 1, GameTooltipTemplate = 1, GameMenuButtonTemplate = 1, UIPanelScrollFrameTemplate = 1, CooldownFrameTemplate = 1 }
function applyTemplates(f, list)
  for t in (list or ""):gmatch("[^,%s]+") do
    if t:find("^Secure") then f.__secure = true end
    if t == "BackdropTemplate" then f.__backdrop = true end
    if t == "UICheckButtonTemplate" and f.__name then mk("FontString", f.__name .. "Text", f) end
    if t == "OptionsSliderTemplate" and f.__name then for _, n in ipairs({ "Text", "Low", "High" }) do mk("FontString", f.__name .. n, f) end end
    if t == "UIDropDownMenuTemplate" and f.__name then for _, n in ipairs({ "Text", "Button", "Left", "Middle", "Right" }) do mk(n == "Button" and "Button" or "FontString", f.__name .. n, f) end end
    if xmlTemplates[t] then xmlTemplates[t](f) elseif not KNOWN[t] then error("unknown template " .. t) end
  end
end
function CreateFrame(t, name, parent, templ) local f = mk(t, name, parent); applyTemplates(f, templ); run(f, "OnLoad"); return f end
function hooksecurefunc(a, b, c) if type(a) == "string" then local o = assert(_G[a], "hook of missing " .. a); _G[a] = function(...) o(...) b(...) end else local o = a[b]; a[b] = function(...) o(...) c(...) end end end
-- secure wrapping: only what restricted code can use
local R = { UnitExists = 1, UnitIsDead = 1, UnitIsGhost = 1, IsShiftKeyDown = 1, SecureCmdOptionParse = 1 }
function SecureHandlerWrapScript(f, script, header, pre)
  assert(not combat and header.__secure, "wrap needs a protected header"); assert(not pre:find("[{}]") and not pre:find("function"), "not permitted in restricted code")
  local args = script == "OnMouseWheel" and "self,offset" or "self,button,down"
  local fn = assert(loadstring("return function(" .. args .. ") " .. pre .. "\nend"))()
  local handle = {}
  function handle:GetAttribute(k) return f.__attr[k] end
  function handle:SetAttribute(k, v) assert(type(v) ~= "table"); f.__attr[k] = v end
  function handle:CallMethod(m, ...) local d = inRestricted; inRestricted = 0; f[m](f, ...); inRestricted = d end
  local env = setmetatable({ gsub = string.gsub, format = string.format }, { __index = function(_, k) if R[k] then return _G[k] end error("restricted code used " .. k) end })
  setfenv(fn, env)
  f.__wrap = f.__wrap or {}; f.__wrap[script] = function(...) inRestricted = inRestricted + 1; local r = fn(handle, ...); inRestricted = inRestricted - 1; return r end
end
-- world -----------------------------------------------------------------------------------
units, target, lastTarget = {}, nil, nil   -- token -> { name, class, auras = { {name, exp, mine} }, dead, visible, range }
local function U(u) if u == "target" then u = target end return u and units[u] end
function unitOf(u) return U(u) end
function UnitExists(u) return U(u) ~= nil end
function UnitName(u) local x = U(u); return x and x.name end
local LOC = { WARRIOR = "Warrior", ROGUE = "Rogue", PRIEST = "Priest", DRUID = "Druid", PALADIN = "Paladin", HUNTER = "Hunter", MAGE = "Mage", WARLOCK = "Warlock", SHAMAN = "Shaman" }
function UnitClass(u) local x = U(u); if x then return LOC[x.class], x.class end end
function UnitIsUnit(a, b) return U(a) ~= nil and U(a) == U(b) end
function UnitIsVisible(u) local x = U(u); return x and x.visible ~= false end
function UnitIsDeadOrGhost(u) local x = U(u); return x and x.dead or false end
UnitIsDead = UnitIsDeadOrGhost
function UnitIsGhost() return false end
function UnitIsConnected() return true end
function UnitIsFriend() return true end
function UnitInRange() return combat and SECRET or true, true end
function UnitAffectingCombat() return combat end
function UnitCreatureFamily() return "Cat" end
function UnitHealth() return SECRET end
UnitHealthMax = UnitHealth
function UnitGUID(u) return U(u) and "G" .. U(u).name end
function UnitIsGroupLeader(u) return u == "player" end
function UnitIsGroupAssistant() return false end
function UnitLevel() return 60 end
function UnitFactionGroup() return "Alliance" end
raid = 0
function IsInRaid() return raid > 0 end
function IsInGroup() return raid > 0 end
function GetNumGroupMembers() return raid end
function GetRaidRosterInfo(i) local x = units["raid" .. i]; return x.name, 2, 1, 60, LOC[x.class], x.class, "", true, false end
function InCombatLockdown() return combat end
function IsShiftKeyDown() return shiftDown end
function IsControlKeyDown() return false end
IsAltKeyDown = IsControlKeyDown
function GetTime() return now end
function GetServerTime() return 5000000 + now end
function GetRealmName() return "R" end
function GetLocale() return "enUS" end
function GetCVar() return "0" end
function SetCVar() end
function GetAddOnMetadata() return "1" end
function GetCursorPosition() return 0, 0 end
function PlaySoundFile() end
function PlaySound() end
function date() return "" end
SendChatMessage = function() end
function Ambiguate(n) return (n:gsub("%-.*$", "")) end
sent = {}
C_ChatInfo = { RegisterAddonMessagePrefix = function(p) assert(#p <= 16) return true end, SendAddonMessage = function(p, m, c) table.insert(sent, m) end }
C_Container = { GetContainerNumSlots = function() return 1 end, GetContainerItemLink = function(b) return b == 0 and "[Symbol of Kings]" or nil end, GetContainerItemInfo = function() return { stackCount = 40, iconFileID = 1 } end, GetContainerItemCooldown = function() return 0, 0, 1 end }
C_Item = { GetItemCount = function() return 0 end }
C_AddOns = { GetAddOnMetadata = function() return "1" end, IsAddOnLoaded = function() return true end }
Enum = { SpellBookSpellBank = { Player = 0, Pet = 1 }, SpellBookItemType = { None = 0, Spell = 1, FutureSpell = 2, PetAction = 3, Flyout = 4 } }
book = {}
C_SpellBook = {
  GetSpellBookItemName = function(i, bank) assert(bank == 0); local s = book[i]; if s then return s[1], s[2] end end,
  GetSpellBookItemTexture = function(i) return 100000 + i end,
  GetSpellBookItemInfo = function(i) local s = book[i]; if s then return { itemType = s.future and 2 or 1, name = s[1], subName = s[2], spellID = i } end end,
  GetSpellBookItemCooldown = function() return { startTime = 0, duration = 0, isEnabled = true } end,
}
spellIDs = {}
gcd = 0
C_Spell = {
  GetSpellName = function(id) return spellIDs[id] end,
  GetSpellCooldown = function() if combat then return { startTime = SECRET, duration = SECRET } end return { startTime = gcd > now and now or 0, duration = gcd > now and 1.5 or 0 } end,
  IsSpellInRange = function(sp, u) if combat then error("BLOCKED: IsSpellInRange in combat") end if sp:find("^Greater") then return nil end return U(u).range ~= false end,
}
C_Secrets = { ShouldAurasBeSecret = function() return combat end }
C_UnitAuras = {
  GetAuraDataByIndex = function(u, i, f)
    if combat then error("aura cannot be accessed when secret") end
    if f ~= "HELPFUL" then return nil end
    local x = U(u); local a = x and x.visible ~= false and x.auras[i]
    if a then return { name = a.name, icon = 1, applications = 0, expirationTime = noTimes and not x.isPlayer and 0 or a.exp, spellId = 1, auraInstanceID = i, sourceUnit = "player" } end
  end,
  CancelAuraByInstanceID = function(u, id) assert(not combat); table.remove(U(u).auras, id) end,
}
UIErrorsFrame = { AddMessage = function(_, t) table.insert(errorsShown, t) end, Clear = function() end }
DEFAULT_CHAT_FRAME = { AddMessage = function(_, t) table.insert(chat, t) end }
GameTooltip = { lines = {}, SetOwner = function(s, o) s.owner = o; s.lines = {} end, SetText = function(s, t) table.insert(s.lines, t) end, AddLine = function(s, t) assert(type(t) == "string"); table.insert(s.lines, t) end,
  AddDoubleLine = function(s, a, b) assert(type(a) == "string" and type(b) == "string"); table.insert(s.lines, a .. " || " .. b) end, Show = function() end, Hide = function(s) s.owner = nil end, IsOwned = function(s, f) return s.owner == f end, NumLines = function(s) return #s.lines end }
RAID_CLASS_COLORS = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1 } end })
SlashCmdList, UISpecialFrames, StaticPopupDialogs = {}, {}, {}
Settings = { RegisterCanvasLayoutCategory = function(p, n) return { p, n } end, RegisterAddOnCategory = function(c) settingsPages = (settingsPages or 0) + 1 end }
BackdropTemplateMixin = {}; function Mixin(f) f.__backdrop = true return f end
UIDropDownMenu_Initialize = function() end; UIDropDownMenu_SetWidth = function(f, w) assert(type(f) == "table") end; UIDropDownMenu_AddButton = function() end; ToggleDropDownMenu = function() end; UIDropDownMenu_SetText = function() end
ShowUIPanel = function(f) f:Show() end; HideUIPanel = function(f) f:Hide() end
floor, ceil, abs, format, strfind, strsub, gsub, strlower, tinsert, tremove = math.floor, math.ceil, math.abs, string.format, string.find, string.sub, string.gsub, string.lower, table.insert, table.remove
max, min, mod, sort = math.max, math.min, math.fmod, table.sort
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
UNKNOWNOBJECT = "Unknown"
C_Timer = { After = function() end }
for _, n in ipairs({ "CastSpell", "CastSpellByName", "TargetUnit", "ClearTarget", "TargetLastTarget", "SpellTargetUnit", "UseContainerItem", "UseInventoryItem" }) do _G[n] = function() error("BLOCKED protected call " .. n) end end
SpellIsTargeting = function() return false end
-- macro engine -----------------------------------------------------------------------------
local function cond(s, unit)
  for c in s:gmatch("[^,]+") do
    local x = U(unit)
    if c:find("^@") then -- handled
    elseif c == "help" then if not x then return false end
    elseif c == "nohelp" then if x then return false end
    elseif c == "exists" then if not x then return false end
    elseif c == "noexists" then if x then return false end
    elseif c == "dead" then if not (x and x.dead) then return false end
    elseif c == "nodead" then if x and x.dead then return false end
    else error("condition " .. c) end
  end
  return true
end
function SecureCmdOptionParse(msg)
  local any
  for block in msg:gmatch("%b[]") do any = true; local s = block:sub(2, -2); local u = s:match("@(%w+)") or "target"; if cond(s, u) then return (msg:gsub("%b[]", ""):gsub("^%s+", "")), u end end
  if not any then return msg end
end
local DUR = { }
function blessUnit(x, spell)
  local greater = spell:find("^Greater") and true
  for i = #x.auras, 1, -1 do if x.auras[i].name:find("Blessing of") and x.auras[i].mine then table.remove(x.auras, i) end end
  table.insert(x.auras, { name = spell, exp = now + (greater and 1800 or 600), mine = true })
end
function cast(spell, u)
  table.insert(casts, spell .. " -> " .. (u and U(u) and U(u).name or "self"))
  local ok; for _, b in ipairs(book) do if b[1] == spell then ok = true end end
  assert(ok, "cast of a spell not in the spellbook: " .. spell)
  if gcd > now or castFails then casts[#casts] = casts[#casts] .. " FAILED"; return end
  if spell:find("Blessing of") then
    local x
    if spell:find("^Greater") then
      x = u and units.player or U("target") or units.player   -- at a token it lands on the caster
      if x.dead or x.range == false or x.visible == false then casts[#casts] = casts[#casts] .. " FAILED" return end
      casts[#casts] = spell .. " => " .. x.class
      for _, y in pairs(units) do if (y.class == x.class or (y.pet and x.class == "WARRIOR")) and not y.dead and y.visible ~= false then blessUnit(y, spell) end end
    else
      x = U(u or "target") or units.player
      if x.dead or x.range == false or x.visible == false then casts[#casts] = casts[#casts] .. " FAILED" return end
      blessUnit(x, spell)
    end
  else
    table.insert(units.player.auras, { name = spell, exp = spell == "Righteous Fury" and now + 1800 or 0, mine = true })
  end
  gcd = now + 1.5
  spellIDs[777] = spell
  fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", combat and secretSpells and SECRET or 777)
  if not combat then for u in pairs(units) do fire("UNIT_AURA", u) end end
end
function RunMacroText(text)
  assert(#text <= 255, "macro too long: " .. #text)
  for line in text:gmatch("[^\n]+") do
    local cmd, rest = line:match("^/(%S+)%s*(.*)$")
    if cmd == "stopmacro" then if SecureCmdOptionParse(rest) then return end
    elseif cmd == "target" then lastTarget = target; for k, x in pairs(units) do if x == units[rest] and k ~= "player" or (k == rest) then target = k end end
    elseif cmd == "targetlasttarget" then target, lastTarget = lastTarget, target
    elseif cmd == "cleartarget" then lastTarget = target; target = nil
    elseif cmd == "cast" then local sp, u = SecureCmdOptionParse(rest); if sp then cast(sp, u) end
    else error("macro command " .. tostring(cmd)) end
  end
end
function click(f, b)
  run(f, "PreClick", b, false)
  if f.__wrap and f.__wrap.OnClick then f.__wrap.OnClick(b, false) end
  if f.__secure then
    local n = b == "RightButton" and "2" or "1"
    local kind = f.__attr["type" .. n] or f.__attr.type
    if kind == "macro" then RunMacroText(f.__attr["macrotext" .. n] or f.__attr.macrotext or "")
    elseif kind == "spell" then cast(f.__attr.spell) end
  end
  run(f, "OnClick", b, false)
  run(f, "PostClick", b, false)
end
function wheel(f, d) if f.__wrap and f.__wrap.OnMouseWheel and f.__wrap.OnMouseWheel(d) == false then return end run(f, "OnMouseWheel", d) end
function fire(e, ...) for _, f in ipairs(frames) do local r = f.__e[e]; if r and (r == true or r == (...)) then run(f, "OnEvent", e, ...) end end end
function tick(sec, step)
  step = step or 0.1
  for _ = 1, math.floor(sec / step + 0.5) do now = now + step; for i = 1, #frames do local f = frames[i]; if f.__s.OnUpdate and f:IsVisible() then f.__s.OnUpdate(f, step) end end end
end
function startCombat() fire("PLAYER_REGEN_DISABLED"); combat = true; tick(0.2) end
function endCombat() combat = false; fire("PLAYER_REGEN_ENABLED"); tick(2) end
