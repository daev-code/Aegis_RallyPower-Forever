-- Nothing tells the player to get SuperWoW, which this client can't use.
units.player = { name = "Someone", class = "PRIEST", auras = {}, isPlayer = true }
local said, add = {}, DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, ...) said[#said + 1] = tostring(text); return add(self, text, ...) end
addon("Aegis_RallyPower"); AegisRP_Settings._swowNagged = nil
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(3)
AegisRP_OptionsToggle(); tick(1)
assert(not table.concat(said, " "):find("SuperWoW"), "asks for SuperWoW at login")
print("nothing asks for SuperWoW: ok")
