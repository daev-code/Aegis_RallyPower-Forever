-- There's no line-of-sight check on this client: an old "on" setting must not make players look out of sight.
units.player = { name = "Dorn", class = "PALADIN", auras = {}, isPlayer = true }
UnitXP = function() return nil end
addon("Aegis_RallyPower")
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
PP_PerUser.useunitxp_sp3 = true
assert(PallyPower_CheckTargetLoS("player") == true, "counted as out of sight")
assert(UseUnitXPSP3OptionChk == nil, "the checkbox is still there")
PallyPower_OptionsFrame:Show()
assert(UseHDIconsOptionChk and ColorBuffBarOptionChk, "the other options are gone")
print("no line of sight check: ok")
