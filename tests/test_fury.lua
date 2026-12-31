-- Righteous Fury is found in the spellbook, also when the client answers icon lookups with its own numbers.
units.player = { name = "Dorn", class = "PALADIN", auras = {}, isPlayer = true }
GetSpellTexture = function() return 135962 end
addon("Aegis_RallyPower")
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
assert(hasRighteousFury == true and nameRighteousFury == "Righteous Fury", "not found by name")
assert(PallyPowerBuffBarRF:IsShown(), "its button is hidden")
-- not in the spellbook: only when the game says it's known
for i = #book, 1, -1 do if book[i][1] == "Righteous Fury" then table.remove(book, i) end end
hasRighteousFury = false; PallyPower_ScanSpells(); assert(hasRighteousFury == false, "found without knowing it")
C_SpellBook.IsSpellKnown = function(id) return id == 25780 end
PallyPower_ScanSpells(); assert(hasRighteousFury == true, "known, but not found")
print("Righteous Fury found: ok")
