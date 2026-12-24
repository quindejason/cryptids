--[[ Calls: short lines players say with a button, so nobody needs voice chat. Two men's voices and two women's.
     For quindejason to plug in. The buttons, who hears it and what the Wendigo may copy are his; this only knows the sounds.
       Voices.Lines                          { { id, text } .. } in the order they would stand on a wheel
       Voices.of(player or character)        "ManA", "ManB", "WomanA" or "WomanB": the attribute Voice if there is one
       Voices.sound(voice, line)             the name of the recording, for Sounds.at(name, where, loudness, range)
       Voices.guess(player)                  on the server, once when somebody joins. It waits for the catalogue:
                                             task.spawn(function() player:SetAttribute("Voice", Voices.guess(player)) end)
     Roblox doesn't tell anybody's gender, and it can't be seen for sure. The guess reads the names of what the avatar
     wears, so everybody needs a way to pick another voice.
     The recordings: art/source/wendigo/calls.py. Nobody's own voice is ever recorded. ]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Voices = {
	Lines = {
		{ "Here", "Over here!" }, { "Where", "Where are you?" }, { "Help", "Help me!" }, { "Run", "Run!" },
		{ "Wait", "Wait for me!" }, { "Found", "I found something!" }, { "Behind", "Behind you!" }, { "Way", "This way!" },
	},
	Names = { "ManA", "ManB", "WomanA", "WomanB" },
}

function Voices.sound(voice, line)
	return "Call" .. voice .. line
end

function Voices.of(who)
	local player = who:IsA("Player") and who or Players:GetPlayerFromCharacter(who)
	local told = who:GetAttribute("Voice") or player and player:GetAttribute("Voice")
	if table.find(Voices.Names, told) then
		return told
	end
	return Voices.Names[(player and player.UserId or who:GetAttribute("UserId") or 0) % #Voices.Names + 1]
end

local Words = {}
for word in string.gmatch("woman women womans girl girls lady ladies female feminine her princess queen skirt dress gown ponytail pigtail pigtails braids lashes eyelashes bra heels goddess mermaid witch", "%a+") do
	Words[word] = 1
end
for word in string.gmatch("man men mans boy boys male masculine guy dude his prince king beard mustache moustache goatee stubble gentleman tuxedo wizard", "%a+") do
	Words[word] = -1
end

function Voices.guess(player)
	local score = 0
	local ok, d = pcall(function()
		return Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
	end)
	if ok and d then
		local ids = { d.Torso, d.LeftArm, d.LeftLeg, d.Head, d.Face, d.Shirt, d.Pants }
		for _, list in { d.HairAccessory, d.FaceAccessory, d.HatAccessory } do
			for id in string.gmatch(list, "%d+") do
				table.insert(ids, tonumber(id))
			end
		end
		local left = 0
		for _, id in ids do
			if id > 0 and left < 12 then
				left += 1
				local found, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, Enum.InfoType.Asset)
				if found and info and info.Name then
					for word in string.gmatch(string.lower(info.Name), "%a+") do
						score += Words[word] or 0
					end
				end
			end
		end
	end
	local second = player.UserId // 2 % 2 == 1
	if score == 0 then
		return Voices.Names[player.UserId % #Voices.Names + 1]
	end
	return (score > 0 and "Woman" or "Man") .. (second and "B" or "A")
end

return Voices
