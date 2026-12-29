extends "range34.gd"

# Lower profiles draw prefixes. Count only those instances, using the
# actual MultiMesh prefix size in each streamed cell, and keep junctions, rocks,
# water and steep slopes as explicit exclusions just as in range34.
var absent:=[0,0,0,0]
var open_pairs:=[0,0,0,0]
var unique:=[0,0,0,0]
var far:=[0,0,0,0]
var moved:=0
var promoted:=0
var counts:={}
var cumulative:=[0,0,0,0]
var recent_windows:={}
var narrow:=[0,0,0,0]

func _measure(k:Vector2i,d:int,data:Dictionary,groups:Array,shown:Array):
	var axis:=Vector2(DIR[d])
	var side:=Vector2.DOWN if d<2 else Vector2.RIGHT
	var edge:float=w.scenery.roads.edges(k)[d]
	var hub:bool=k in w.data.CELLS
	var spine:=[]
	var seen:=PackedByteArray()
	seen.resize(48)
	for i in 6:
		var u:=13.+2.*i
		spine.append(axis*u+side*Road.bend(u,edge,hub))
	for j in groups.size():
		var points:Array=groups[j]
		for r in points.size():
			var at:=Vector2(points[r].origin.x,points[r].origin.z)
			var along:=at.dot(axis)
			if along<12.:continue
			var i:=floori((along-12.)*.5)
			var across:=at.dot(side)-side.dot(spine[i])
			var dist:=absf(across)
			if dist>=17.:continue
			var band:=0 if dist<3.6 else 1 if dist<7.5 else 2 if dist<12. else 3
			var n:=(8*i)+band+(4 if across<0 else 0)
			for q in range(1,4):
				if r<shown[j][q]:seen[n]|=1<<q
	recent_windows[[k,d]]=seen
	for n in 48:
		windows+=1
		if seen[n]==14:continue
		var band:=n%4
		var p:Vector2=spine[n>>3]+side*ACROSS[band]*(-1. if n%8>=4 else 1.)
		if cause(p,data)!="open":
			seen[n]=14
			continue
		var area:int=data.key[3]
		if not counts.has(area):counts[area]=[0,0,0,0]
		for q in range(1,4):
			if seen[n]&(1<<q):continue
			absent[q]+=1
			counts[area][q]+=1
			if band>1:far[q]+=1
			if band==0:narrow[q]+=1
			if n>=8 and not seen[n-8]&(1<<q):open_pairs[q]+=1
			print("SHORELINE34 gap ",p+data.key[2]," band ",band," area ",area," tier ",q)

# Headless rendering does not retain uploaded transforms. Check the
# ordered CPU arrays used for submission against the original placements.
func _primary(base:Array,draw:Array):
	var all:={}
	var prefix:={}
	var limit:=ceili(.34*base.size())
	for i in base.size():
		all[base[i]]=true
		if i<limit:prefix[base[i]]=true
	var same:=draw.size()==base.size()
	for i in draw.size():
		if not all.erase(draw[i]):same=false
		if i<limit and not prefix.has(draw[i]):promoted+=1
	verify(same and all.is_empty(),"unchanged main positions and species")

func _patches(data:Dictionary):
	# The original sample list exists only until the next cell is sown.
	# Reconstruct that list before the planner moved redundant patches.
	var beds=w.scenery.pasture.patches
	var original:={}
	for key in beds.field:
		if beds.space[key]==1:continue
		original[beds.beds[key][1]]=true
		if original.size()==Beds.CAP[data.key[3]]:break
	verify(original.size()==data.fill.size(),"unchanged patch count")
	for item:Transform3D in data.fill:
		if not original.has(Vector2(item.origin.x,item.origin.z)):moved+=1

func _profile(k:Vector2i):
	var groups:=[]
	var shown:=[]
	var entry:Dictionary={}
	if not w.scenery.pasture.recent.is_empty():
		entry=w.scenery.pasture.recent.values()[0]
		var batches:Array=w.chunks[k].root.find_children("Road34_*","MultiMeshInstance3D",true,false)
		batches.append_array(w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false))
		_patches(entry)
		verify(entry.draw.size()==entry.layout.size(),"same species")
		verify(batches.size()==entry.layout.size()+int(not entry.fill.is_empty()),"no extra draws")
		for node in batches:
			var key:=String(node.name).trim_prefix("Road34_")
			if key!="Outwash34":_primary(entry.layout[key],entry.draw[key])
			groups.append(entry.fill if key=="Outwash34" else entry.draw[key])
			shown.append([0,0,0,0])
		for q in [0,1,2,3]:
			w.scenery.quality=q
			w.scenery.update_detail({k:w.chunks[k]})
			for j in batches.size():
				var batch:MultiMeshInstance3D=batches[j]
				if q==0:
					verify(not batch.is_visible_in_tree(),"retro hides both layers")
					continue
				var amount:int=batch.multimesh.visible_instance_count
				var fractions:=[0.,.5,.82,1.] if batch.name=="Outwash34" else [0.,.34,.73,1.]
				verify(amount==ceili(groups[j].size()*fractions[q]),"unchanged density")
				verify(not batch.cast_shadow,"independent shadow budget")
				verify(batch.is_visible_in_tree() and amount>0 and amount<=groups[j].size(),"visible growth")
				shown[j][q]=amount
				cumulative[q]+=amount
				if batch.name=="Outwash34":
					unique[q]+=amount
					var cost:int=amount*batch.multimesh.mesh.surface_get_array_index_len(0)/3
					maxima[q]=maxi(maxima[q],cost)
					verify(cost<=7500,"supplementary budget")
	for d in 4:
		if int(w.scenery.roads.cells[k])&(1<<d):_measure(k,d,entry,groups,shown)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://shoreline34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	g.command("world_open")
	for old in w.chunks.values():
		for id in old.ids:w.objs.erase(id)
		old.root.free()
	w.chunks.clear()
	var cells:Dictionary=w.scenery.roads.cells
	for k in cells:
		w.scenery.pasture.recent.clear()
		w.build_chunk(k)
		_profile(k)
		for id in w.chunks[k].ids:w.objs.erase(id)
		w.chunks[k].root.free()
		w.chunks.erase(k)
	for key in recent_windows:
		var k:Vector2i=key[0]
		var d:int=key[1]
		if d%2==1:continue
		var neighbour:=[k+DIR[d],d+1]
		verify(recent_windows.has(neighbour),"same seam")
		for n in range(40,48):
			for q in range(1,4):
				if not (recent_windows[key][n]|recent_windows[neighbour][n])&(1<<q):open_pairs[q]+=1
	verify(windows==187*2*48,"coverage")
	verify(absent==[0,0,0,0] and open_pairs==[0,0,0,0],"no bare open windows")
	verify(moved>0 and promoted>0,"both sparse-field corrections exercised")
	print("SHORELINE34 moved ",moved," promoted ",promoted," gaps by area ",counts)
	print("SHORELINE34 windows ",windows," gaps ",absent," pairs ",open_pairs," far ",far," near ",narrow," points ",cumulative," fill ",unique," peaks ",maxima)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SHORELINE34 ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
