extends "last239.gd"

func go():
	# Simulate a transferred edition-52 pack separately from either player's
	# real route. Keep the wave at the supports and the surviving patrol slots.
	var wilds=preload("res://wild/outlands.gd").new()
	var old:Vector2=wilds.center(34)+Vector2.from_angle(deg_to_rad(190.))*28.
	var key:String=wilds.packs._quest_key(Last239.den(wilds))
	var wave:=Evac238.den(wilds)
	var wave_key:String=wilds.packs._quest_key(wave)
	var wave_data:={"pos":wave,"roles":["shade",""]}
	for slots in [["","shaman"],["ember","","stalker"],["","","stalker"]]:
		var groups:Dictionary=wilds.packs._ambushes
		groups.clear()
		groups[wave_key]=wave_data.duplicate(true)
		groups[wilds.packs._quest_key(old)]={"pos":old,"roles":slots}
		var prior:={"g":{"wild":wilds},"witness":{"progress":{956:slots.count("")}}}
		Last239.restore(prior)
		Last239.restore(prior)
		ok(groups.size()==2 and groups.get(wave_key)==wave_data,"keep the unrelated wave unchanged")
		ok(groups.get(key,{}).get("roles")==slots+Last239.PATROL.slice(slots.size()),"keep dead slots without a duplicate patrol")
	if not failed.is_empty():
		quit(1)
		return
	await start_eight(239,last239)
