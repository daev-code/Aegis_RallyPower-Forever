units.player = { name = "Dorn", class = "PALADIN", auras = {}, isPlayer = true }
addon("Aegis_RallyPower"); addon("PallyPowerNextForever")
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
for _, m in ipairs(chat) do print("chat", m) end
print("spells", AllPallys.Dorn[1] and AllPallys.Dorn[1].id, AllPallys.Dorn[1] and AllPallys.Dorn[1].idsmall, AllPallys.Dorn[4])
print("pos", PPNextButton:GetLeft(), PPNextButton:GetTop(), PallyPowerBuffBar:GetLeft(), PallyPowerBuffBar:GetBottom())
