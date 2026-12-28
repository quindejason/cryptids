--[[ One leap in a flat arc, for a monster that throws itself at somebody (Game/Pounce, Client/Pounce). A player's body belongs to their own screen, a bot's to the server: both
     move it with this. It hugs the ground: whoever stands behind a fence or a wall is safe.
       Spring.go(root, way, o, ends)   way = where to, o = { Air = seconds, Far = studs, High = studs }, ends() is asked every frame: true stops it
       Spring.stop(root) ]]
local RunService = game:GetService("RunService")
local FLAT = Vector3.new(1, 0, 1)
local Spring = {}
local going = {} -- root -> what to take away

function Spring.stop(root)
	local g = going[root]
	if g then
		going[root] = nil
		g.run:Disconnect()
		g.force:Destroy()
		g.at:Destroy()
		if root.Parent then -- no sliding on
			root.AssemblyLinearVelocity *= Vector3.new(0.25, 1, 0.25)
		end
	end
end

function Spring.go(root, way, o, ends)
	Spring.stop(root)
	way *= FLAT
	way = way.Magnitude > 0.05 and way.Unit or (root.CFrame.LookVector * FLAT).Unit
	local at = Instance.new("Attachment")
	at.Parent = root
	local force = Instance.new("LinearVelocity")
	force.Attachment0, force.RelativeTo, force.VelocityConstraintMode = at, Enum.ActuatorRelativeTo.World, Enum.VelocityConstraintMode.Vector
	force.MaxForce, force.Parent = root.AssemblyMass * 6000, root
	local from, v, up = os.clock(), way * o.Far / o.Air, 4 * o.High / o.Air
	local run
	run = RunService.PreSimulation:Connect(function()
		local t = os.clock() - from
		if t >= o.Air or not root.Parent or root.Anchored or ends and ends() then
			Spring.stop(root)
			return
		end
		force.VectorVelocity = v + Vector3.yAxis * up * (1 - 2 * t / o.Air)
	end)
	going[root] = { run = run, force = force, at = at }
end

return Spring
