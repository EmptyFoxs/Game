extends "landfall34.gd"

# One save across successive surface arches, never a start at a regional
# fixture. The gate number identifies the first *unvisited* dungeon pair.
# The archive is always copied verbatim after normal title / game saves.
const Door=preload("res://delves/egress34.gd")
const Plan=preload("res://delves/strata.gd")
const Vault=preload("res://delves/vaults.gd")
const LOOP=[0,28,1,2,27,6,16,4,21,14,7,3,8,5,9,13,29,22,23,15,10,11,30,18,31,24,32,33,17,25,12,19,34,26,35,20]
var climb:=0.
var ordinary:=0
var halls:=0
var exits:=0
var sight:=0
var fighting_shot:=false
var first:=0
var last:=3 # Extend via CAVES34_TO up to LOOP.size(), optionally resuming an earned save.
var archive:=""
var route_index:=0
var origin:=Vector2.ZERO
var at_key:=""
var photos:=false
var rules:=[]

func photo(label:String):
	if not photos or not failed.is_empty():return
	sight+=1
	await take("cave-%02d-"%LOOP[route_index]+label)

func inside():
	var here:Vector2=l._pos()
	var before=l.root
	g.step(1./60.)
	local_steps+=1
	if before==l.root:
		var meters:float=l._pos().distance_to(here)
		climb+=meters
		ok(meters<.53 and g.hp>0. and g.page=="","continuous "+at_key+" "+str(l.level)+" "+str(here)+" hp "+str(g.hp))
	if local_steps%18==0:g.update_camera(1.)

func battle():
	if not l.active or not l.danger() or not failed.is_empty():return
	var stalled:=0
	var hp:=-1.
	var move:=false
	for i in 4600:
		if not l.danger() or not failed.is_empty():break
		var nearest:=INF
		var delta:=Vector2.ZERO
		var target
		var total:=0.
		for f in g.foes:
			if f.dead or not f.active:continue
			total+=f.hp
			var p:Vector2=g.xz(f.node.position)
			if not l.clear_path(l._pos(),p,.05):continue
			var d:Vector2=p-l._pos()
			if d.length()<nearest:
				nearest=d.length()
				delta=d
				target=f
		stalled=stalled+1 if hp==total else 0
		hp=total
		if target!=null:
			if i%9==0:
				var approach:bool=nearest>8. or stalled>102
				if approach!=move:
					finger(approach)
					move=approach
				if approach:
					var way:PackedVector2Array=l.nav.plan(l._pos(),l._pos()+delta)
					steer(l._pos()+delta if way.is_empty() else way[0],false)
			if target.wind>0. and target.style=="smash" and nearest<4.47 and target.wind<target.duration*.44 and target.wind>target.duration*.35 and g.cooldown[2]<=0:_attack(2,-delta)
			elif target.wind>0. and target.style=="cleave" and target.wind<target.duration*.57 and target.wind>target.duration*.41 and g.cooldown[1]<=0:_attack(1,delta)
			elif nearest<9. and i%24==0 and (stalled<102 or nearest<2.):
				_attack(0,delta)
				fights+=1
			if nearest<4.8 and g.powder_cd<=0:_attack(5,delta)
			if g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%22==0:_attack(3,delta)
		recover()
		inside()
		if fighting_shot and i==6:
			fighting_shot=false
			await photo("fight")
	if move:finger(false)
	ok(g.hp>0. and not l.danger(),"battle "+at_key+" "+str(l.level)+" hp "+str(g.hp)+" remaining "+str(hp))

func option(key:String):
	if not failed.is_empty():return
	await press("guide_open")
	for n in 5:
		if g.hud.zones.has("guide_walk:"+key) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_walk:"+key)

func seek(key:String):
	if not failed.is_empty():return
	if not ok(l.active and l.sites.has(key),"available "+key):return
	var previous=l.root
	for n in 18:
		await battle()
		if not failed.is_empty() or previous!=l.root or l.done(key):break
		await option(key)
		for j in 2000:
			if previous!=l.root or g.page!="" or l.danger() or (l.trail.is_empty() and l.target=="") or not failed.is_empty():break
			inside()
		if previous!=l.root or not failed.is_empty() or l.done(key):break
	if not failed.is_empty():return
	ok(previous!=l.root or l.done(key),"arrival "+at_key+" "+key+" "+str(l._pos())+" "+g.notice)
	g.update_camera(1.)
	await process_frame

func reload_room():
	if not failed.is_empty():return
	await battle()
	if not failed.is_empty():return
	var at:Vector2=l._pos()
	var card:Dictionary=l.marks.duplicate()
	var coins:int=g.town.data.silver
	var level:int=l.level
	var vault:bool=l.vault
	var ready:bool=l.done("secret")
	var paid:bool=l.done("relic")
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	ok(l.active and l.kind=="dungeon" and l.region==LOOP[route_index] and l.level==level and l.vault==vault and l._pos().distance_to(at)<.12,"same floor "+at_key)
	ok(l.origin=="world" and not l.under_city and w.loc.distance_to(origin)<.051,"outside anchor on load")
	ok(card==l.marks and coins==g.town.data.silver and l.done("relic")==paid and l.hollows._released==ready and l.nav.walls.has(l.data.gate)!=ready,"persist lever and loot")
	restored+=1

func _portrait(id:int):
	if not failed.is_empty():return
	await press("guide_open")
	await process_frame
	if not ok(g.page=="district" and l.guide=="sites","real map "+str(id)):return
	var map_keys:=[]
	for key in g.hud.zones:
		if key.begins_with("guide_walk:") and key.ends_with("@"):map_keys.append(key)
	ok(map_keys.size()>=5,"review floor plan")
	await photo("map")
	await press("guide_back")

func arch(id:int,vault:bool):
	var dest:=Door.mouth(l,id,vault)
	at_key=("vault" if vault else "depth")+str(id)
	print("CAVES34 approach ",route_index," ",w.pos()," to ",dest," ",at_key," hp ",g.hp," potions ",g.potions)
	# Approach the vault from the south landing. A straight bearing
	# between the twin doors can route back around the entire settlement.
	if vault and id==27:
		await _leg(dest+Vector2(0,2.5),.76)
	await _leg(dest,.88)
	if not failed.is_empty():return
	origin=w.pos()
	if not ok(w.focus==at_key and Door.safe_approach(l,id,vault,origin) and w.objs.has(at_key),"focus "+at_key+" actual "+w.focus):return
	var door:MeshInstance3D=w.objs[at_key].threshold34
	var outline:=hash(door.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	if not vault:await photo("approach")
	await press("world_use")
	if not ok(l.active and not w.active and l.region==id and l.kind=="dungeon" and not l.under_city and l.origin=="world" and l.vault==vault,"surface entry "+at_key):return
	ok(l.level==0 and not l.annex and w.loc.distance_to(origin)<.05 and l.sites.exit.title=="К выходу в мир","entry tile and return label")
	ok(l.hollows.threshold.is_visible_in_tree() and hash(l.hollows.threshold.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])==outline,"same stair emblem")
	if vault:await photo("cabinet")
	else:await _portrait(id)

func leave(id:int,vault:bool):
	if not failed.is_empty():return
	inside()
	if not ok(l.done("relic") and Door.conquered(l,id,vault),"completed "+at_key):return
	var hue:=hash(Door.new().emblem(id,vault,true).surface_get_arrays(0)[Mesh.ARRAY_COLOR])
	if not ok(hue==hash(l.hollows.threshold.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]),"finished landing"):return
	await seek("exit")
	if not failed.is_empty():return
	ok(w.active and not l.active and w.valid(w.pos(),.345) and w.region(w.pos())==id and w.pos().distance_to(origin)<.055,"return from "+at_key)
	ok(w.focus==at_key and w.objs.has(at_key) and hue==hash(w.objs[at_key].threshold34.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]),"correct door after exit "+at_key+" "+w.focus)
	if vault:await photo("return")
	exits+=1

func claim():
	await seek("secret")
	if not failed.is_empty():return
	if not ok(l.done("secret") and l.hollows._released and not l.nav.walls.has(l.data.gate),"open bars"):return
	if l.vault or not l.sites.has("down"):
		await reload_room()
		if not failed.is_empty():return
	if l.vault and Vault.rule(l.region)==Vault.WARDEN:
		if not ok(l.sealed("relic") and l.objective()=="boss","guardian prevents theft"):return
		await seek("boss")
	if not failed.is_empty():return
	var pearls:int=g.gear.pearls
	await seek("relic")
	if not failed.is_empty():return
	ok(l.done("relic") and not l.usable("relic") and not l.hollows._relic.visible,"single reward")
	if l.vault:ok(g.gear.pearls==pearls+1 and l.vault_done(l.region),"vault pearl once")

func descend(id:int):
	await arch(id,false)
	if not failed.is_empty():return
	var count_levels:int=Plan.BOOK[id][1].split("|").size()
	for level in count_levels:
		if not failed.is_empty():return
		if not ok(l.level==level and not l.vault and not l.done("secret") and l.data.layout==0,"fresh descent"):return
		if not ok(l.nav.plan(l._pos(),l.sites.relic.pos).is_empty(),"sealed side hall"):return
		await seek("chest2")
		await seek("chest")
		await claim()
		if not failed.is_empty():return
		if level+1==count_levels:
			await seek("boss")
			if not failed.is_empty():return
			await photo("bottom")
		else:await seek("down")
		ordinary+=1
		print("CAVES34 floor ",id,"/",level," hp ",g.hp," potions ",g.potions," level ",g.town.level()," time ",Time.get_ticks_msec()/1000)
	for level in range(count_levels-1,0,-1):
		if not failed.is_empty():return
		await seek("exit")
		if not failed.is_empty():return
		ok(l.level==level-1 and l.near("down") and l.done("relic") and l.done("chest2") and l.done("chest") and l.done("secret"),"same return stair and persistent loot")
	await leave(id,false)

func strongroom(id:int):
	await arch(id,true)
	if not failed.is_empty():return
	var rule:int=Vault.rule(id)
	if rule==Vault.ORDER:
		await option("chest2")
		if not ok(l.target=="chest" and not l.done("chest2"),"refusal II"):return
	if rule!=Vault.WARDEN:
		if not ok(l.sealed("secret"),"unmet condition"):return
		await option("secret")
		if not ok(l.nav.walls.has(l.data.gate) and not l.done("secret"),"sealed lever refusal"):return
		for j in 2100:
			if l.danger() or l.trail.is_empty() or not failed.is_empty():break
			inside()
		await battle()
	if not failed.is_empty():return
	if rule==Vault.DUEL:await seek("boss")
	await seek("chest")
	if rule in [Vault.PAIR,Vault.ORDER] and failed.is_empty():
		ok(l.sealed("secret") and l.done("chest") and not l.done("chest2"),"two marks required")
	await seek("chest2")
	if rule==Vault.RAID:
		for j in 16:
			if not failed.is_empty() or l.objective()!="patrol":break
			await press("vault_step")
			for n in 2100:
				if l.danger() or l.trail.is_empty() or not failed.is_empty():break
				inside()
			await battle()
	if not failed.is_empty():return
	if not ok(l.objective()=="secret" and not l.sealed("secret"),"vault ready"):return
	await claim()
	if not failed.is_empty():return
	await reload_room()
	if not failed.is_empty():return
	if not ok(l.done("relic") and not l.usable("relic") and not l.hollows._relic.visible,"taken altar"):return
	await photo("relic")
	await leave(id,true)
	rules.append(rule)
	halls+=1

func file_at(i:int)->String:return archive.path_join("caves-%02d.cfg"%i)

# Rest at the real inn. Charge the same fee that a player's caravan panel
# displays. An empty belt is not an excuse to replace a save with a fixture.
func rest_at_inn(id:int):
	if not failed.is_empty() or (g.potions>=2 and g.hp>g.max_hp*.72):return
	var key:="v%d_2"%id
	if not ok(w.active and w.objs.has(key),"missing inn "+str(id)):return
	await _leg(w.objs[key].pos,.74)
	if not failed.is_empty() or not ok(w.focus==key,"inn focus "+w.focus+" "+key):return
	await press("world_use")
	if not ok(g.page=="caravan" and w.trade.kind=="inn" and w.trade.hub==id,"innkeeper"):return
	var coins:int=g.town.data.silver
	var price:int=w.trade._cost()
	await press("cv_rest")
	if not ok(g.hp==g.max_hp and g.potions>=3 and coins-price==g.town.data.silver,"rest and exact charge"):return
	await press("cv_back")
	print("CAVES34 rest ",id," silver ",price," hp ",g.hp," pots ",g.potions)

func expedition():
	if first==0:
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(k)
		if not ok(w.active and w.pos().distance_to(w.START)<.5,"new adventure"):return
	else:
		await press("continue")
		if not failed.is_empty():return
		for prior in range(first):
			if not ok(w.visited(LOOP[prior]) and l.vault_done(LOOP[prior]) and Door.conquered(l,LOOP[prior],false),"earlier pair "+str(prior)):return
		if not ok(w.active and w.focus=="vault"+str(LOOP[first-1]),"resume outside previous vault"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	for i in range(first,last):
		route_index=i
		var id:int=LOOP[i]
		var before:=fights
		photos=i%6==0
		fighting_shot=photos
		if i>0:
			await rest_at_inn(LOOP[i-1])
			if not failed.is_empty():return
		await descend(id)
		if not failed.is_empty():return
		await rest_at_inn(id)
		if not failed.is_empty():return
		await strongroom(id)
		if not failed.is_empty():return
		if not ok(fights>before and not fighting_shot and g.hp>0 and w.active,"fought for both stairs"):return
		if not archive.is_empty():
			await press("pause")
			await press("title")
			if not ok(DirAccess.copy_absolute(ProjectSettings.globalize_path(save),file_at(i+1))==OK,"archive earned save"):return
			await press("continue")
			if not ok(w.focus==at_key and w.pos().distance_to(origin)<.06,"return after title"):return
		print("CAVES34 pair ",i," ",id," exits ",exits," portals ",ordinary," halls ",halls," lv ",g.town.level()," hp ",g.hp," pots ",g.potions," sec ",Time.get_ticks_msec()/1000)
	complete=failed.is_empty()

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	archive=OS.get_environment("CAVES34_SAVES")
	first=int(OS.get_environment("CAVES34_FROM"))
	if OS.has_environment("CAVES34_TO"):last=int(OS.get_environment("CAVES34_TO"))
	save="user://caves34_%d.cfg"%Time.get_ticks_usec()
	if first<0 or first>=last or last>LOOP.size() or (first>0 and (archive.is_empty() or DirAccess.copy_absolute(file_at(first),ProjectSettings.globalize_path(save))!=OK)):
		quit(1)
		return
	scene=load("res://world.tscn")
	await launch()
	await expedition()
	var levels:=0
	var photos_expected:=0
	for i in range(first,last):
		levels+=Plan.BOOK[LOOP[i]][1].split("|").size()
		if i%6==0:photos_expected+=7
	if failed.is_empty():
		ok(ordinary==levels and halls==last-first and exits==halls*2 and restored==halls*3,"all floors and doors")
		ok(sight==photos_expected and (capture_dir.is_empty() or DisplayServer.get_name()=="headless" or snapshots==sight),"photos")
	print("CAVES34 ",first,"..",last," ",count," checks ",climb,"m inside ",length_m,"m outside ",taps," taps ",fights," attacks ",restored," loads ",ordinary," floors ",halls," halls ",exits," exits ",rules," ",sight," views ",snapshots," shots ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty() or not complete))
