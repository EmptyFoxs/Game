extends "wander28.gd"

# Exercise actual town footprints, including quest anchors, boats and bridges.
# Timing excludes all unrelated scenery. The headless renderer discards instance
# transforms, so compare the original ordered CPU transforms before submission.
const Geo=preload("res://wild/geo.gd")
const Pasture=preload("res://bank34/pasture.gd")
# Recorded by replaying every live town on DEV5. Fingerprint only
# centimetre positions in batch order, excluding rotation and ground tilt.
const COUNTS=[1758,1323,1018,1052,2114,1819,1850,829,2037,1492,583,768,
	1237,1056,1898,1739,1021,2080,1955,977,1056,1434,1179,1012,
	1837,806,774,959,817,2047,724,1906,1890,1898,1693,1068]
const POSITIONS=[2293045851,2346639745,1618081151,3572015220,998390649,1087132625,
	3327501297,3267734260,3193224904,854047366,888229907,385478223,
	2410049976,346772862,2923783069,79576101,2773716696,1433982663,
	2968546263,1179740954,3370490962,4022708385,818900224,575751985,
	2222117484,2156516445,3082775832,399297056,1976723996,2872041475,
	975575914,2665945421,708837223,646052232,2927957482,3533235444]
# Only these road plots acquired deliberate hard exclusions after DEV5.
# Keep the original fingerprints separate for all other regions.
const ROADWORK={7:[829,1073789284],10:[578,2310074667],12:[1268,2587314008],13:[1054,3064957461],17:[2079,1740601418],18:[1954,2342846729],33:[1936,4265986590]}
# Arha also reserves both veins and hives before placing rocks and plants,
# even when the player has yet to start those leads. Without those four
# sites the DEV38 scene reproduces the old pair [1056,1932747560].
const ROAD_PROPS:={
	7:["well84"],10:["rain85_mat"],12:["stamp90"],
	13:["mirror75_ash","vein128","bear129_hive"],17:["span99"],18:["string137","slope139","loom140"],33:["tackle146","sprout147"]}
var samples:={}
var totals:=[]
var signatures:=[]
var cold:=Pasture.new()
var ultra:=Pasture.new()

func plant(name:String,model,parent:Node3D,key:Array):
	var begin:=Time.get_ticks_usec()
	model.sow(w.scenery,parent,key[0],key[9],key[10],key[11])
	var elapsed:=Time.get_ticks_usec()-begin
	if not samples.has(name):samples[name]=[]
	samples[name].append(elapsed)

func fingerprint(layout:Dictionary)->int:
	var marks:=PackedInt32Array()
	for kind in layout:
		marks.append(String(kind).hash())
		for frame:Transform3D in layout[kind]:
			marks.append(roundi(frame.origin.x*100.))
			marks.append(roundi(frame.origin.z*100.))
	return hash(marks)

func inspect(q:int,parent:Node3D,expected:Dictionary):
	var count:=0
	for child in parent.get_children():
		if not String(child.name).begins_with("Road34_"):continue
		count+=1
		var kind:=String(child.name).trim_prefix("Road34_")
		var buffer:MultiMesh=child.multimesh
		verify(child.visible==(q>0),"visibility q="+str(q))
		verify(expected.has(kind) and buffer.instance_count==expected[kind].size(),"count "+kind)
		if q>0:
			verify(buffer.mesh!=null and buffer.visible_instance_count==ceili(buffer.instance_count*[0.,.34,.73,1.][q]),"visible "+kind)
	verify(count==expected.size() and count>0,"groups q="+str(q))

# Quest footprints affect rock placement as well as plants. Replay the
# entire chunk, first with neither set of devices, then siege props only.
# All other anchors still come from the live witness.
class NoSites:
	static func anchors(_world,_cell,_center,_spots,_things):pass
class PreGarden:
	var witness
	const Sprout=NoSites
	func _get(prop):return witness.get(prop)
class PreSiege extends PreGarden:
	const Tackle=NoSites

func rebuild(k:Vector2i):
	# Rebuild only the selected cells, using real stream inputs.
	for old in w.chunks.values():
		for id in old.ids:w.objs.erase(id)
		old.root.free()
	w.chunks.clear()
	var s=w.scenery
	s.quality=0
	s.pasture.recent.clear()
	w.build_chunk(k)
	verify_entry(s,k)

func measure(k:Vector2i):
	var s=w.scenery
	if k==Geo.CELLS[33]:
		for prior in [PreSiege.new(),PreGarden.new()]:
			prior.witness=g.saga.witness
			g.saga.witness=prior
			rebuild(k)
			g.saga.witness=prior.witness
			if s.pasture.recent.size()!=1:return
			var old:Dictionary=s.pasture.recent.values()[0].layout
			var count:=0
			for points in old.values():count+=points.size()
			if prior is PreSiege:
				verify(count==COUNTS[33] and fingerprint(old)==POSITIONS[33],"pre-siege layout in 33")
			else:
				verify(count==1936 and fingerprint(old)==807184401,"pre-garden layout in 33")
	rebuild(k)
	if s.pasture.recent.size()!=1:return
	var entry=s.pasture.recent.values()[0]
	var key:Array=entry.key
	var layout:Dictionary=entry.layout
	var tally:=0
	for points in layout.values():tally+=points.size()
	var original:=layout
	if k==Geo.CELLS[28]:
		var extra:int=tally-COUNTS[28]
		verify(extra>=80 and extra<=480,"bounded mint garden %d"%extra)
		print("GARDEN34 ",extra," mint clusters")
		original=layout.duplicate()
		original.dry=layout.dry.slice(0,layout.dry.size()-extra)
		tally-=extra
	totals.append(tally)
	signatures.append(fingerprint(original))
	if k==Geo.CELLS[33]:
		# Isolate just the incremental planting cost on the same rock layout.
		var plain:Array=key[9].duplicate()
		for site in w.objs.values():
			if site.kind in ROAD_PROPS[33]:plain.erase(site.pos-s._world)
		var bare:=Pasture.new()
		var holder:=Node3D.new()
		bare.sow(s,holder,key[0],plain,key[10],key[11])
		holder.free()
		var count:=0
		for points in bare.recent[key[0]].layout.values():count+=points.size()
		verify(abs(tally-count)<=10,"planting delta on fixed siege ground")
		verify(abs(tally-1936)<=10,"garden delta from the siege")
	if ROADWORK.has(s._area):
		var props:={}
		var batches:Array=layout.values()
		batches.append_array(entry.draw.values())
		batches.append(entry.fill)
		for site in w.objs.values():
			if site.kind not in ROAD_PROPS[s._area]:continue
			var offset:Vector2=site.pos-s._world
			verify(key[9].any(func(point):return offset.is_equal_approx(point)),"hard exclusion for "+site.key)
			for batch in batches:
				for frame:Transform3D in batch:
					var at:=Vector2(frame.origin.x,frame.origin.z)
					if at.distance_squared_to(offset)<1.21:
						verify(false,"vegetation occupies "+site.key)
			props[site.kind]=props.get(site.kind,0)+1
		if s._area==7:
			var well=g.saga.witness.Well84
			for id in [well.PUMP,well.RACK,well.SHADE]:
				verify(w.objs.has(id) and w.objs[id].kind=="well84","reserved water station "+id)
		for kind in ROAD_PROPS[s._area]:
			verify(props.get(kind,0)==(3 if kind in ["well84","slope139","loom140","tackle146","sprout147"] else 2),"prop footprints "+kind)
	inspect(0,w.chunks[k].root,layout)
	var low:=Node3D.new()
	var high:=Node3D.new()
	plant("retro",cold,low,key)
	verify(cold.recent[key[0]].layout==layout,"retro replay")
	inspect(0,low,layout)
	var chunks:={k:{"root":low}}
	for q in [3,0,1,2,3,0]:
		s.quality=q
		s.update_detail(chunks)
		inspect(q,low,layout)
	low.free()
	s.quality=3
	plant("ultra",ultra,high,key)
	verify(ultra.recent[key[0]].layout==layout,"same positions in Ultra")
	inspect(3,high,layout)
	high.free()
	var cached:Dictionary=cold.recent[key[0]].layout
	var repeated:=Node3D.new()
	s.quality=0
	plant("retro reload",cold,repeated,key)
	verify(is_same(cached,cold.recent[key[0]].layout),"reused positions")
	inspect(0,repeated,layout)
	repeated.free()
	if k==Vector2i.ZERO:
		# A newly placed object must suppress the previous point even with
		# an unchanged seed. Later mutation of the caller array must also
		# leave the stored key intact.
		var changed:=Node3D.new()
		var first:Vector3=layout.values()[0][0].origin
		var spec:Array=key[9].duplicate()
		spec.append(Vector2(first.x,first.z))
		cold.sow(s,changed,key[0],spec,key[10],key[11])
		spec.clear()
		verify(cold.recent[key[0]].key[9].size()==key[9].size()+1,"key snapshot")
		verify(cold.recent[key[0]].layout!=layout,"changed footprints")
		for group in cold.recent[key[0]].layout.values():
			for p:Transform3D in group:
				if Vector2(first.x-p.origin.x,first.z-p.origin.z).length_squared()<1.21:
					verify(false,"plant through new footprint")
					break
		changed.free()
	verify(cold.recent.size()<=Pasture.CACHE_SIZE,"bounded cache")

func verify_entry(s,k:Vector2i)->bool:
	verify(s.pasture.recent.size()==1,"layout "+str(k))
	return s.pasture.recent.size()==1

func run():
	root.disable_3d=true
	path="user://plant34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=0
	g.tune_rendering()
	g.command("world_open")
	for k in Geo.CELLS:measure(k)
	for name in samples:
		var times:Array=samples[name]
		times.sort()
		var middle:=times.size()>>1
		var median:float=.5*(times[middle]+times[(times.size()-1)>>1])
		print("PLANTCOST34 ",name," n=",times.size()," median_us=",median,
			" p95_us=",times[ceili(.95*times.size())-1]," total_us=",times.reduce(func(x,y):return x+y))
	verify(totals.size()==36 and signatures.size()==36,"all 36 regions")
	for i in totals.size():
		var expected:Array=ROADWORK.get(i,[COUNTS[i],POSITIONS[i]])
		verify(totals[i]==expected[0] and signatures[i]==expected[1],"stable count and positions %d: %d, %d"%[i,totals[i],signatures[i]])
		if ROADWORK.has(i):
			verify(abs(totals[i]-COUNTS[i])<=(38 if i==33 else (32 if i==12 else 10)),"limited change in vegetation density "+str(i))
	print("PLANTCOST34 original=",totals.reduce(func(x,y):return x+y,0)," cells=",totals.size())
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PLANTCOST34 ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
