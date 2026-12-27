extends SceneTree

const PORT:=Vector2(-254.67,14.53)
const PIER:=Vector2(-234.30,9.45)
const DT:=1./60.
var coast=preload("res://wild/geo.gd").new()
var wake=preload("res://mounts/trail.gd").new()
var spray=preload("res://mounts/spray.gd").new()
var checks:=0
var failures:=0

func _initialize():
	call_deferred("_run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		if failures<4:push_error(label)
		failures+=1

func inspect():
	if wake.surface.get_surface_count()==0:return
	var data:Array=wake.surface.surface_get_arrays(0)
	var xyz:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var dry:=false
	var fold:=false
	for i in xyz.size():
		var v:=xyz[i]
		if coast.land(Vector2(v.x,v.z)):dry=true
		if i<2:continue
		var a:=xyz[i-2]
		var b:=xyz[i-1]
		var center:=(a+b+v)/3.
		if coast.land(Vector2(center.x,center.z)):dry=true
		var turn:=(b-a).cross(v-a).y
		if (turn if i%2==0 else -turn)<-.00001:fold=true
	check(not dry,"foam on land")
	check(not fold,"folded wake triangle")

func _run():
	var boat:=Node3D.new()
	root.add_child(boat)
	wake.setup(boat,.933,2.83,null)
	spray.setup(boat)
	var tint:=Vector3(.34,.48,.72)
	for quality in [0,3]:
		wake.set_water(coast,quality,tint)
		spray.set_water(coast,quality,tint)
		check(wake.retro==(quality==0) and spray.retro==wake.retro,"quality")
		check(wake.light==tint and spray.light==tint,"night lighting")
		var along:=PORT.direction_to(PIER)
		var margin:=0
		for i in 181:
			var pos:=PORT.lerp(PIER,i/180.)
			if coast.land(pos):continue
			wake.advance(DT,pos,along,1.,.7)
			if minf(wake.limits[0].x,wake.limits[0].y)<1.:margin+=1
			inspect()
		check(margin>0,"route reaches shore")
		wake.erase()
		var p:=Vector2(-420,16)
		for i in 96:
			var heading:=Vector2.RIGHT.rotated(minf(PI,i*.06))
			p+=heading*.106
			wake.advance(DT,p,heading,.94,.35,.88)
			inspect()
		check(wake.track.size()>=15 and wake.track.size()<=wake.MAX_ROWS,"bounded turn")
		if quality==0:check(wake.track.size()<=21,"reduced sampling")
		# A hard reversal must not connect the two sides across the hull.
		for i in 6:
			p+=Vector2.RIGHT*.106
			wake.advance(DT,p,Vector2.RIGHT,.9,.35,-.9)
			inspect()
		var old:Vector4=wake.track[0]
		for i in 20:
			wake.advance(DT,p,Vector2.RIGHT,0.,0.)
			inspect()
		check(wake.visible and wake.vertices>4 and old==wake.track[0],"braking keeps detached foam")
		for i in 70:wake.advance(DT,p,Vector2.RIGHT,0.,0.)
		check(not wake.visible and wake.limits.is_empty(),"dissipates at anchor")
		check(spray._shed(p,Vector2.RIGHT,.9,1.),"open water spray")
		check(not spray._shed(Vector2.ZERO,Vector2.RIGHT,.9,1.),"no inland ring")
		spray.reset()
	boat.free()
	print("WAKE28 ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
