-- El Silbón's rule, for the ears: a loud whistle means he is far away, a faint one means he is right behind you.
-- It has no direction on purpose, so all you know is how far. d = studs between him and whoever listens.
return function(Sounds, d)
	local far = math.clamp((d - 30) / 130, 0, 1)
	if far < 0.35 then
		return Sounds.play("SilbonSoft", 0.1 + 0.45 * far)
	end
	return Sounds.play("SilbonLoud", 0.2 + 0.7 * far)
end
