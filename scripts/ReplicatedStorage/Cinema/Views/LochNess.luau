-- The Loch Ness Monster's own view. It has no hands: the camera rides on its head, behind the eyes, so that the snout is in the
-- picture and the neck throws you forward when it strikes. Cinema/Hands (ride) explains how.
return {
	Ride = {
		At = { 0, 1.6, 1.1 }, -- studs from the joint of the head: right, up, back
		Tilt = -6, -- degrees
		Calm = 13, -- how fast the eye follows the head in a blow
		Float = 0.8, -- studs above the water, when all the rest of it is under
		Fov = 72,
		Dark = 3.1, -- seconds into the kill when the picture is black
	},
}
