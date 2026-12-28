--[[ The crew's pump car on the Wendigo's map, Props.Cart: the car, and on it its lever as a model of its own (`Lever`), so that it can rock.
       require(ServerStorage.CinemaBuilders.Handcar:Clone())(map)     again and again if you like, the old car goes first. In Edit (WendigoTasks calls it as well)
     Models: art/source/siding9/train.py, HandCar and HandCarLever (upload 134138588491801, sorted into ForgeKit.SidingTrain).
     Who rocks it: Client/Work, kind "rock" (Shared/Jobs.HandCar), and the closing film (Client/Closings/Wendigo). At rest it tips by TILT, its east end up. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local CART, TILT = 232, 9

return function(map)
	local b = K.on(map, 1914)
	local f = Forge.on(b, { "SidingTrain" }, { require(script.Parent.SidingTrain) })
	f.units = nil
	local old = b.props:FindFirstChild("Cart")
	if old then
		old:Destroy()
	end
	local before = b.into
	b.into = b.props
	b:group("Cart", function()
		f:raise("HandCar", b:cf(CART, 2.05, 0))
		f:raise("HandCarLever", b:cf(CART, 6.55, 0))
	end)
	b.into = before
	local cart = b.props.Cart
	local lever = Instance.new("Model")
	lever.Name = "Lever"
	for _, d in cart:GetDescendants() do
		if d.Name == "HandCarLever" and d:IsA("BasePart") then
			d.Parent = lever
		end
	end
	for _, d in cart:GetChildren() do
		if d.Name == "HandCarLever" and #d:GetChildren() == 0 and not d:IsA("BasePart") then
			d:Destroy()
		end
	end
	lever.WorldPivot = b:cf(CART, 6.55, 0)
	lever.Parent = cart
	lever:PivotTo(b:cf(CART, 6.55, 0) * CFrame.Angles(0, 0, math.rad(TILT)))
	return #lever:GetChildren() .. " parts in the lever, " .. #cart:GetDescendants() .. " in all"
end
