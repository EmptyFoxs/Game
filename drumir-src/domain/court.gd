extends RefCounted

# A peaceful visit shares the defensive geometry and the player's colours
# with the siege. Sites remain accessible regardless of the rank of a wing.
const Fort=preload("res://sieges/fortress.gd")
const Citizen=preload("res://folk/npc.gd")
var yard=Fort.new()
var clock:=0.
var works:MeshInstance3D
const Compound=preload("res://heirs/estate_yard.gd")
var yard_mount

func build(root:Node3D,d)->Dictionary:
	var i:int=d.home
	var info:=yard.build(root,i,true,d.tint(),d.tint(),1+d.ranks[0])
	info.title="Замок · "+d.g.build.hero_name
	info.bounds=Rect2(-14.,-15.,28.,14.)
	info.sites.clear()
	var side:float=signf(yard.engine.x)
	info.start=Vector2(0,-6.6)
	for item in [
		["exit","К городским воротам",Vector2(0,-2.45),"guard"],
		["keep_gate","Капитан стражи",yard.engine+Vector2(0,1.7),"guard"],
		["keep_market","Казначей",Vector2(-5.5*side,-6.5),"merchant"],
		["keep_forge","Оружейник",Vector2(5.9*side,-10.),"smith"],
		["keep_flag","Управляющий",yard.flag+Vector2(0,1.6),"herald"]]:
		var at:Vector2=item[2]
		info.sites.append({"key":item[0],"title":item[1],"pos":at})
		var npc=Citizen.new()
		root.add_child(npc)
		npc.setup(item[3])
		npc.position=Vector3(at.x+(1.3 if item[0]=="exit" else 0.),0,at.y-.99)
		npc.rotation.y=PI+.1*at.x if item[0]=="exit" else -.12*at.x
		npc.walking(false)
	info.walls.append(Rect2(-5.5*side-1.54,-9.48,3.08,1.57))
	info.walls.append(Rect2(5.9*side-1.42,-13.32,2.84,1.93))
	if d.g.realm.ranks[5]>0:info.sites.append(_cellar())
	if d.g.estate17.linked():Compound.plots(info,d.g.estate17)
	refresh(d)
	return info

func _cellar()->Dictionary:
	return {"key":"keep_cellar","title":"Подземный ход","pos":Vector2(0,-13.26)}

func refresh(d):
	# The first tier can also be commissioned while already in the yard.
	var l=d.g.locals
	if d.g.realm.ranks[5]>0 and l.active and l.kind=="estate" and l.data.has("sites") and not l.sites.has("keep_cellar"):
		var entry:=_cellar()
		l.data.sites.append(entry)
		l.sites.keep_cellar=entry
	if is_instance_valid(works):
		works.hide()
		works.queue_free()
	var a:=Wings.new()
	a.rng.seed=99+d.home
	a.raise_wings(signf(yard.engine.x),d.ranks,d.tint(),yard.width)
	preload("res://realm/works.gd").build(a,d.g.realm.ranks,signf(yard.engine.x),d.tint(),yard.width)
	if yard_mount and is_instance_valid(yard_mount.mount):
		yard_mount.mount.hide()
		yard_mount.mount.queue_free()
		yard_mount=null
	if d.g.estate17.linked():yard_mount=Compound.build(a,d.g.estate17,yard.root)
	works=yard._piece(a.finish(),Vector2.ZERO,"Владения")
	yard.veil.visible=d.ranks[0]>0
	yard.core.visible=d.ranks[2]>0

func tick(dt:float,p:Vector2):
	clock+=dt
	yard.tick(dt,p,0.,clock)
	if yard_mount:yard_mount.motion(dt,0.)

class Wings extends "res://wild/places/atelier.gd":
	func raise_wings(side:float,t:Array,col:Color,gate_width:float):
		var old:=start(Vector3(-side*5.5,0,-8.72))
		box(0,.47,0,2.61,.94,1.23,BEAM,WOOD)
		for i in 10:box(i*.261-1.16,.49,.622,.24,.89,.062,vary(OAK),WOOD)
		box(0,1.,0,2.84,.17,1.36,BRONZE,METAL)
		for n in 1+t[1]:
			var x:float=n*.52-.84
			box(x,1.24,-.04,.48,.34,.47,BEAM,WOOD)
			for s in S:box(x+s*.13,1.25,-.04,.063,.382,.51,BRASS,METAL)
			jewel(x,1.26,.231,.071,BRASS)
		for s in S:
			rod(Vector3(s*1.34,0,0),Vector3(s*1.34,2.52,0),.071,BRONZE)
			lantern(s*1.29,.05,1.17,.73)
		if t[1]>0:
			for n in 12:
				var x:float=(n-6)*.27
				var dye:=col if n%2==0 else IVORY
				for s in S:
					face([Vector3(x,2.95,0),Vector3(x+.27,2.95,0),Vector3(x+.27,2.32,s),Vector3(x,2.32,s)],dye,CLOTH)
				box(x+.135,2.19,1.,.27,.31,.04,dye,CLOTH)
		frame=old
		old=start(Vector3(side*5.9,0,-12.31))
		box(0,.44,0,2.6,.88,1.58,STONE_GREY)
		for s in S:box(s*1.12,.91,0,.32,.54,1.76,IRON,METAL)
		box(0,.89,0,1.82,.05,1.37,SOOT)
		for n in t[2]:
			for k in 5:
				jewel(-.68+.33*k,.98+n*.12,.36-.32*n,.2,FIRE if (n+k)%2 else BRASS,LIGHT)
			box(-.85+n*.85,1.78,-.56,.83,1.85,.92,STONE_GREY)
			box(-.85+n*.85,2.74,-.56,.88,.26,.99,IRON,METAL)
			band(-.85+n*.85,-.56,2.85,.37,.51,BRONZE,METAL,8)
		frame=old
		for s in S:
			for n in t[0]:
				var x:float=s*(gate_width+3.72+n*1.53)
				rod(Vector3(x,0,-1.45),Vector3(x,3.35,-1.45),.09,BEAM)
				flag(x,3.22,-1.45,.94,1.74,col)
				jewel(x,3.39,-1.45,.16,BRASS)
