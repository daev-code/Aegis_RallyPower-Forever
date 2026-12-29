units.player = { name = "Someone", class = "WARRIOR", auras = {}, isPlayer = true }
addon("Aegis_RallyPower"); addon("PallyPowerNextForever"); PPNext_Settings = {}
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
assert(not PPNextButton:IsVisible(), "hidden for other classes")
startCombat(); tick(2); PPNextButton:Click("LeftButton"); endCombat(); AegisRP_OptionsToggle(); tick(1)
print("other class ok")
