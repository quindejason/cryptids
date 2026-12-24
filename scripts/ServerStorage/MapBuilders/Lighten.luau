-- Makes a finished map cheaper to draw without changing its layout. BuildKit runs it at the end.
-- Large see-through particles cost most of all: the fog comes from Lighting's Atmosphere, never from
-- clouds of smoke. Then shadows: only big solid things cast them, and only your own flashlight makes them.
return function(root)
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			local s = d.Size
			local skin = d:FindFirstChildOfClass("SurfaceAppearance")
			local leaves = skin and skin.AlphaMode ~= Enum.AlphaMode.Overlay
			if d.Transparency > 0.2 or leaves or s.Magnitude < 7 or math.min(s.X, s.Y, s.Z) < 0.25 and s.Magnitude < 14 then
				d.CastShadow = false
			end
			if d:IsA("MeshPart") then
				d.RenderFidelity = Enum.RenderFidelity.Performance
			end
		elseif d:IsA("Light") then
			d.Shadows = false
		elseif d:IsA("ParticleEmitter") and d.Parent.Name == "Mist" then
			d.Parent:Destroy()
		end
	end
end
