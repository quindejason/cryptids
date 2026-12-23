-- Northern California, 1958: mend the radio, then clear the landslide.
-- The loader is loud, and Bigfoot hunts by sound.
return function(kit)
	local props, points = kit.props, kit.points

	local need = math.clamp(math.ceil(kit.n / 2) + 1, 2, 6)
	kit:objective(1, "Find fuel cans and fill the loader", need)
	kit:scatter("Fuel can", need + 1, points.Items)
	kit:deliver(props.LoaderTank, "Fuel can", need, "Pour in fuel")

	kit:objective(2, "Fix the cable boxes for the radio mast", 100)
	kit:jobs(props.CableBoxes:GetChildren(), { action = "Splice", object = "Cable box", seconds = 9, sound = "WorkSpark" })
	kit:objective(2, "Call for help on the camp radio", 100)
	kit:jobs({ props.RadioSet }, { action = "Call", object = "Camp radio", seconds = 12, sound = "RadioVoices" })
	kit:announce("Help is waiting past the landslide. Clear the road.")

	-- The engine only runs for a while, so somebody has to stay close to it.
	kit:objective(3, "Keep the loader running until the road is clear", 100)
	local logs = props.Landslide:GetChildren()
	kit.rng:Shuffle(logs)
	local total, elapsed, runUntil, live = 60, 0, 0, true
	local cleared = 0
	local engine = props.LoaderTank
	kit:noise(engine, false)
	local clear = kit:marker(engine, "Loader")
	local starter = kit:task(engine, {
		action = "Start engine", object = "Loader", hold = 1.6, why = "It is already running",
		can = function()
			return os.clock() > runUntil - 3
		end,
		done = function()
			runUntil = os.clock() + 15
			kit:sound("Winch", engine, 1, 160)
		end,
	})
	kit:everyTick(function(dt)
		if not live then
			return
		end
		local on = os.clock() < runUntil
		if engine:GetAttribute("On") ~= on then
			engine:SetAttribute("On", on)
			kit.map:SetAttribute("MachineOn", on)
			if not on and elapsed < total then
				kit:announce("The loader has stalled.")
			end
		end
		if on then
			elapsed += dt
			kit:progress(100 * math.min(1, elapsed / total))
			while cleared < #logs and elapsed / total >= (cleared + 1) / #logs do
				cleared += 1
				logs[cleared]:Destroy()
			end
		end
	end)
	while elapsed < total do
		task.wait(0.1)
	end
	live = false
	engine:SetAttribute("On", false)
	kit.map:SetAttribute("MachineOn", false)
	starter.remove()
	clear()
end
