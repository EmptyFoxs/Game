extends RefCounted

# Landmarks and Hollows must agree when replacing a plinth, especially
# while returning to Retro or entering a 13th (vault) layout.
const Terraces=preload("res://delves/terraces34.gd")
const Sanctums=preload("res://delves/sanctums34.gd")
const Tides=preload("res://delves/tides34.gd")
const Spires=preload("res://delves/spires34.gd")

static func school(region:int):
	if region in Terraces.W3:return Terraces
	if region in Sanctums.W4:return Sanctums
	if region in Tides.W5:return Tides
	if region in Spires.W6:return Spires
	return null
