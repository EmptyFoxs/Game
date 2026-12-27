extends "res://mounts/prints.gd"
## Reuse the 20-slot pool and its three quads per step. The first quad lies
## on the ground, the second is airborne powder, the last is a ripple.
const TREAD=preload("res://wander28/tracks.gdshader")
enum Ground { HARD, MUD, SAND, SNOW, WATER }
var _contact:=0
var _civil:=0.

func begin(w):
	setup(w.root,1)
	surface.shader=TREAD
	surface.set_shader_parameter("grain",w.scenery.grain())
	_civil=w.g.watch.elapsed

func walk(w,dt:float):
	var g=w.g
	# Camp advances civil time without any intervening simulation frames.
	if g.watch.elapsed!=_civil:
		reset()
		_civil=g.watch.elapsed
	advance(dt)
	var h=g.hero
	if dt<=0. or h._state!="run" or not h._taking_step or h._seated or w.sail() or g.stable.last_mode!=0 or h._legs.size()<2:
		_contact=0
		return
	for side in 2:
		var flag:=1<<side
		if not h._planted[side]:
			_contact&=~flag
			continue
		if (_contact&flag)!=0:continue
		var rig:Skeleton3D=h._rig
		var ankle:Vector3=rig.global_transform*rig.get_bone_global_pose(h._legs[side][2]).origin
		var p:Vector2=g.xz(ankle)
		var scale_y:=rig.global_basis.y.length()
		# A stance request is not sufficient. During take-off, blends and
		# steep descents the solved ankle can still be above the support.
		if absf(ankle.y-w.scenery.elevation(p)-.119*scale_y)>.045*scale_y:continue
		_contact|=flag
		var yaw:float=h._heading[side]
		var forward:=Vector2(sin(yaw),cos(yaw))
		p+=forward*(.053*rig.global_basis.z.length())
		if not _dry_land(w,p):continue
		var ground:=_ground(w,p)
		var force:=clampf(h._speed*.17,.32,1.)*(.65 if h.sneaking else 1.)
		var life:float
		match ground:
			Ground.SNOW:life=5.1-1.6*w.climate._snow
			Ground.MUD:life=4.7-2.*w.climate._rain
			Ground.SAND:life=4.2
			_:life=.47
		var pose:=_sole(w.scenery,p,forward,rig.global_basis)
		if clock==0.:surface.set_shader_parameter("clock",0.)
		multimesh.set_instance_transform(cursor,pose)
		multimesh.set_instance_custom_data(cursor,Color(fposmod(clock,16.),force if side==0 else -force,ground,life))
		until[cursor]=clock+life
		stamps+=1
		cursor=(cursor+1)%COUNT
		multimesh.visible_instance_count=mini(stamps,COUNT)

func _dry_land(w,p:Vector2)->bool:
	# Waterline triangles are recessed independently of elevation() in
	# scenery._ground_mesh. Keep the whole boot off their transition band.
	if not w.data.land(p):return false
	var tile=w.scenery.relief.tile(w.cell(p))
	if not tile.coast:return true
	var local:Vector2=(p-tile.origin)*.5
	var i:=clampi(floori(local.y)+13,1,24)*27+clampi(floori(local.x)+13,1,24)
	for z in range(-1,3):
		for x in range(-1,3):
			if not tile.land[i+x+z*27]:return false
	return true

func _ground(w,p:Vector2)->int:
	for pool in w.g.elements.pools:
		if pool.kind in ["water","ice"] and w.g.elements._inside(pool.p,p,pool.r):
			return Ground.WATER if pool.kind=="water" else Ground.HARD
	# Soil is assigned by the streamed cell centre, not the nearest town
	# to the boot. In particular only the Frontier has actual sand dunes.
	var center:Vector2=Vector2(w.cell(p))*w.CELL
	var area:int=w.region(center)
	var zone:int=w.biome(area)
	var local:=p-center
	if center==w.center(area) and (local.length_squared()<15.*15. or minf(absf(local.x),absf(local.y))<1.6):
		return Ground.HARD
	if area==7:return Ground.SAND
	if area==10:
		var gorge:Vector2=p-w.center(area)
		if absf(gorge.y-w.scenery.relief.channel(gorge.x))<.8 and w.scenery.elevation(p)<.33:return Ground.SAND
		return Ground.HARD
	if zone in [1,2,3,10] or area in [29,33]:return Ground.HARD
	var river:=9.2+sin(p.x*.074)*8.6+sin(p.x*.271)*1.2+sin(p.x*.015)*17.
	var gap:=absf(fposmod(p.y-river+42.,84.)-42.)
	if gap<3.22+.58*sin(.185*p.x)+(2.16 if zone==9 else 0.):
		return Ground.HARD if zone==11 else Ground.WATER
	if zone==11:return Ground.SNOW
	return Ground.MUD if zone==9 or w.climate._wet>.41 else Ground.HARD

func _sole(scenery,p:Vector2,forward:Vector2,rig:Basis)->Transform3D:
	# Solve the tangent on the scale of the boot. Wider character slopes
	# average across 2 m triangle seams and can leave toes in the air.
	var side:=Vector2(forward.y,-forward.x)
	var dx:=side*.09
	var dz:=forward*.17
	var roll:float=(scenery.elevation(p+dx)-scenery.elevation(p-dx))/.18
	var rise:float=(scenery.elevation(p+dz)-scenery.elevation(p-dz))/.34
	var x:=Vector3(side.x,roll,side.y)
	var z:=Vector3(forward.x,rise,forward.y).normalized()
	var y:=z.cross(x).normalized()
	var axes:=Basis(y.cross(z)*rig.x.length(),y,z*rig.z.length())
	# Soil vertices sit at -18 mm relative to the gameplay floor.
	return Transform3D(axes,Vector3(p.x,scenery.elevation(p)-.010,p.y))
