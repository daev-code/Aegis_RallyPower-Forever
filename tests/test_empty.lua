units.player = { name = "Someone", class = "PALADIN", auras = {}, isPlayer = true }
addon("Aegis_RallyPower"); addon("PallyPowerNextForever"); PPNext_Settings = {}; PallyPower_Assignments = {}; PallyPower_AuraAssignments = {}; PP_PerUser.showrfbutton = false
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
assert(PPNext_Settings.below and PPNext_Settings.barPos); PPNextButton:Click("LeftButton"); assert(#casts == 0)
startCombat(); PPNextButton:Click("LeftButton"); wheel(PPNextButton, 1); endCombat(); print("fresh settings ok", errorsShown[1], errorsShown[2])
