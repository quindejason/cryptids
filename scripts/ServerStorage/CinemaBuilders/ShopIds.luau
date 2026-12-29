--!nocheck
--[[ The Roblox ids of everything the shop needs: models (glb) and the pictures of what glows on them. Written by tools/shop_ids.py from
     plan/SHOP-UPLOADS.md, so change them there. 0 = not uploaded yet. Used by Body, Crow, Ash, CaseFile, LivingLamps and ShopThings.
       Ids.pic("EmberFur")     "rbxassetid://..." or "" ]]
local Ids = {
--BEGIN
	ArchiveSigns = 105626073459237, -- ArchiveSigns.glb
	HandLamps = 99486886307189, -- HandLamps.glb
	Jar = 134650611985571, -- Jar.glb
	GraveLantern = 79454528111487, -- GraveLantern.glb
	Specimen = 75975702034143, -- Specimen.glb
	Crow = 81055429306248, -- Crow.glb
	Ash = 115073882557760, -- Ash.glb
	CaseFile = 92220994230586, -- CaseFile.glb
	WendigoEmber = 140702817410662, -- WendigoEmber.glb
	BigfootWhite = 111361622181444, -- BigfootWhite.glb
	KrampusCoal = 131103303987871, -- KrampusCoal.glb
	YetiIce = 81148428867521, -- YetiIce.glb
	DoubleDrowned = 101635400225905, -- DoubleDrowned2.glb
	DrownedKelp = 124988237826156, -- DrownedKelp.glb
	ElSilbonStraw = 102672139549996, -- ElSilbonStraw.glb
	StrawSack = 113328807591807, -- StrawSack.glb
	EmberFur = 105339698414426, -- ember_Fur_glow.png
	EmberBone = 125245806973152, -- ember_Bone_glow.png
	EmberSkin = 95190282263354, -- ember_Skin_glow.png
	EmberCore = 138738739549272, -- ember_Core_glow.png
	WhiteFace = 120612692867754, -- white_Face_glow.png
	WhiteHide = 81850296039624, -- white_Hide_glow.png
	CoalFace = 109887970587822, -- coal_Face_glow.png
	CoalFur = 73180265865685, -- coal_Fur_glow.png
	CoalGear = 92414661232548, -- coal_Gear_glow.png
	CoalHide = 110052643703498, -- coal_Hide_glow.png
	IceFace = 85426643193809, -- ice_Face_glow.png
	IceHide = 71538825462307, -- ice_Hide_glow.png
	StrawStraw = 124064959527595, -- straw_Straw_glow.png
	DrownedFace = 83786534877826, -- drowned2_Face_glow.png
	DrownedEel = 123734948895207, -- drowned2_Eel_glow.png
	DrownedSkin = 106782490732588, -- drowned2_Skin_glow.png
	CrowEyes = 97220952766576, -- crow_glow.png
	AshFire = 99131650801404, -- ash_glow.png
	CaseHot = 125922195199073, -- case_glow.png
	JarGlow = 103417704511527, -- jar_glow.png
	LanternGlow = 109945345750876, -- grave_glow.png
	SpecimenGlow = 92218198144720, -- specimen_glow.png
	AshColor = 73472790575873, -- AshColor.png
	CaseColor = 84505684423759, -- CaseColor.png
	CoalFaceColor = 135028315680204, -- CoalFaceColor.png
	CoalFurColor = 81796311071324, -- CoalFurColor.png
	CoalGearColor = 106075051086393, -- CoalGearColor.png
	CoalHideColor = 80530265466096, -- CoalHideColor.png
	CrowColor = 77751693277665, -- CrowColor.png
	DrownedEelColor = 83262907685982, -- DrownedEelColor.png
	DrownedFaceColor = 75394381702417, -- DrownedFaceColor.png
	DrownedSkinColor = 95614908216939, -- DrownedSkinColor.png
	EmberBoneColor = 89791080246601, -- EmberBoneColor.png
	EmberCoreColor = 140429967311665, -- EmberCoreColor.png
	EmberFurColor = 132620140431252, -- EmberFurColor.png
	EmberSkinColor = 108443813431935, -- EmberSkinColor.png
	IceFaceColor = 88765457490684, -- IceFaceColor.png
	IceHideColor = 111214897488889, -- IceHideColor.png
	JarColor = 105120892282929, -- JarColor.png
	LanternColor = 104263886424459, -- LanternColor.png
	SpecimenColor = 115006490780231, -- SpecimenColor.png
	StrawStrawColor = 120733078899652, -- StrawStrawColor.png
	WhiteFaceColor = 79718572593016, -- WhiteFaceColor.png
	WhiteHideColor = 78027502682317, -- WhiteHideColor.png
--END
}
return setmetatable({}, { __index = function(_, k)
	if k == "pic" then
		return function(name)
			local id = assert(Ids[name], "ShopIds: no picture called " .. name)
			return id > 0 and "rbxassetid://" .. id or ""
		end
	end
	return Ids[k]
end })
