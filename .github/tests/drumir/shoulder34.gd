extends "wander28.gd"
# Sample both shoulders at real access roads, including streamed neighbours.
# The two bands per side measure plant positions, not perceived density.
const Geo=preload("res://wild/geo.gd")
const Road=preload("res://bank34/roads.gd")
const Species=preload("res://bank34/sprigs.gd")
const Access={0:Road.S,1:Road.N,2:Road.N,3:Road.N,4:Road.S,5:Road.S,
	6:Road.W,7:Road.N,8:Road.N,9:Road.S,10:Road.S,15:Road.S}
var cells:=0
var windows:=0
var empty:=0
var survey:=[]

func stream(k:Vector2i):
	for old in w.chunks.values():
		for id in old.ids:w.objs.erase(id)
		old.root.free()
	w.chunks.clear()
	w.scenery.pasture.recent.clear()
	w.build_chunk(k)
	return w.scenery.pasture.recent.values()[0]

func strip(area:int,k:Vector2i,dir:int,hub:bool):
	var entry=stream(k)
	var info:Array=entry.key
	var s=w.scenery
	var toward:=1. if dir==Road.S else -1.
	var axis:=Vector2.DOWN if dir==Road.S else Vector2.UP if dir==Road.N else Vector2.LEFT
	var side:=Vector2.RIGHT if dir!=Road.W else Vector2.DOWN
	var edge:float=info[8].z if dir==Road.S else info[8].w if dir==Road.N else info[8].y
	var road_ok:bool=info[7]&dir!=0 if hub else info[7]&(Road.N if dir==Road.S else Road.S if dir==Road.N else Road.E)!=0
	verify(road_ok,"live road "+str(k))
	if hub:
		verify(info[3]==area and info[5],"district "+str(area))
		var soil=w.chunks[k].root.get_node("Soil")
		verify(soil.material_override.get_shader_parameter("province34")==area,"matching material "+str(area))
		var found:=false
		for group in w.chunks[k].root.get_children():
			if not String(group.name).begins_with("Road34_"):continue
			var kind:=String(group.name).trim_prefix("Road34_")
			var label:=Species.motif(group.get_meta("area34"),kind)
			if label==kind:continue
			found=true
			verify(group.multimesh.mesh==s.pasture.meshes[label+"3"],label+" live mesh")
		verify(found,"local detail "+str(area))
	else:
		edge=info[8].w if dir==Road.S else info[8].z if dir==Road.N else info[8].x
	var row:=[]
	var origin:Vector2=info[2]
	for i in 6:
		var u:=13.+2.*i if hub else -23.+2.*i
		var at:=axis*u+side*Road.bend(u*toward,edge,hub)
		var tally:=[0,0,0,0]
		for batch in entry.layout.values():
			for frame:Transform3D in batch:
				var delta:=Vector2(frame.origin.x,frame.origin.z)-at
				if absf(delta.dot(axis))>=1.:continue
				var across:=delta.dot(side)
				if absf(across)>=7.5:continue
				var slot:=(0 if across<0. else 2)+(0 if absf(across)<3.6 else 1)
				tally[slot]+=1
		windows+=4
		for j in 4:
			if tally[j]!=0:continue
			empty+=1
			var test:=at+side*(-1. if j<2 else 1.)*(2.48 if j%2==0 else 5.55)
			var cause:="sparse"
			if absf(test.y-s._river(test.x))<(3.85 if info[4]==9 else 1.88) and info[4] in [0,4,5,6,8,9] and (not hub or test.length()>17.):cause="river"
			for pt:Vector2 in info[9]:
				if pt.distance_to(test)<1.1:cause="site"
			for rock:Vector3 in info[10]:
				if Vector2(rock.x,rock.y).distance_to(test)<rock.z+.23:cause="rock"
			if s._coast and not s.is_land.call(origin+test):cause="sea"
			survey.append([area,origin+test,j,cause])
		row.append(tally)
	cells+=1
	return row

func run():
	root.disable_3d=true
	path="user://shoulder34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	g.command("world_open")
	w.scenery.quality=3
	var pairs:=0
	for id in Access:
		var dir:int=Access[id]
		var next:=Vector2i.DOWN if dir==Road.S else Vector2i.UP if dir==Road.N else Vector2i.LEFT
		var k:Vector2i=Geo.CELLS[id]
		var inside=strip(id,k,dir,true)
		var outside=strip(id,k+next,dir,false)
		var row:Array=inside+outside
		for i in range(1,row.size()):
			for j in 4:
				if row[i][j]==0 and row[i-1][j]==0:
					pairs+=1
					print("SHOULDER34 PAIR ",id," segment ",i," band ",j)
		verify(inside==strip(id,k,dir,true),"same counts on return "+str(id))
	verify(pairs==0,"two successive gaps on one side")
	verify(windows==864 and cells==36,"two bands, two sides, twelve districts and returns")
	print("SHOULDER34 gaps ",survey)
	print("SHOULDER34 ",cells," cells ",windows," windows including revisits ",empty," empty ",pairs," pairs ",checks," checks ",failures.size()," failures")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
