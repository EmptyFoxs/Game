extends SceneTree

# Exercise the submitted geometry without pixels or a graphics driver.
# spellcraft.gd covers the same events from a real character's loadout.
const Arcana=preload("res://talents/arcana.gd")
const Visual=preload("res://legends/visual14.gd")
var pen:=Arcana.new()
var vis:=Visual.new(null)
var cam:=Camera3D.new()
var target:=Node3D.new()
var checks:=0
var failed:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	call_deferred("run")

func submit(e:Dictionary,low:bool,accents_only:=false)->Array:
	pen.begin(cam)
	if not accents_only:
		if e.type=="lightning":pen.lightning(e,low)
		else:pen.starlight(e,low)
	vis.paint(pen,e,low)
	pen.finish()
	check(not pen.drawing and pen.stroke_lane==0.,"Unclosed effect batch")
	if pen.mesh.get_surface_count()==0:return []
	check(pen.mesh.get_surface_count()==1,"All rays share a surface")
	var data:=pen.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var valid:=true
	for v in vertices:
		if not v.is_finite():valid=false
	check(valid,"Finite vertices")
	return data

func star(low:bool):
	var e:={"type":"starlight","target":target,"offset":Vector3.UP,
		"foot":Vector3.ZERO,"to":Vector3.UP,"max":.84,"life":.61,"charged":false}
	target.position=Vector3(1.8,.3,1.1)
	var regular:=submit(e,low)
	check(e.foot==target.position and e.to==target.position+Vector3.UP,"Beam follows a moving target")
	var plain:=submit(e,low,true)
	e.charged=true
	var surge:=submit(e,low,true)
	check(plain[Mesh.ARRAY_COLOR]!=surge[Mesh.ARRAY_COLOR],"Charged and plain star differ")
	var bounds:=Rect2()
	var first:=true
	# In world space the star could be wide and still project as a line.
	# Exclude ordinary falling sparks by checking the reduced pass.
	if low:
		for v in plain[Mesh.ARRAY_VERTEX]:
			var p:=cam.unproject_position(v)
			if first:bounds=Rect2(p,Vector2.ZERO)
			else:bounds=bounds.expand(p)
			first=false
		check(bounds.size.y>bounds.size.x*.60 and bounds.size.x>1.,"Star outline retains its height")
	check(regular[Mesh.ARRAY_VERTEX].size()<990,"Bounded star geometry")
	target.hide()
	target.position+=Vector3.RIGHT
	var frozen:Vector3=e.foot
	submit(e,low)
	check(e.foot==frozen,"Beam does not reveal a hidden Hunter")
	target.show()
	e.life=.29
	submit(e,low)
	check(e.foot==frozen,"Afterimage remains at the impact")
	e.life=0.
	check(submit(e,low).is_empty(),"Beam extinguishes")

func chain(low:bool):
	var e:={"type":"lightning","source":null,"target":target,"offset":Vector3.UP,
		"from":Vector3.UP,"to":Vector3.UP,"max":.58,"life":.58,"hop":2}
	target.position=Vector3(3.,0.,.6)
	var trace:=submit(e,low)
	check(Arcana.link_time(e)<0. and not trace.is_empty(),"Delayed link has an immediate trace")
	check(submit(e,low,true).is_empty(),"No advance flash on the last target")
	e.life=.397
	var front:=submit(e,low)
	var colors:PackedColorArray=front[Mesh.ARRAY_COLOR]
	check(colors[0].a>colors[colors.size()-1].a,"Wavefront travels from source to target")
	e.life=.315
	target.position+=Vector3.RIGHT
	var bolt:=submit(e,low)
	check(e.to==target.position+Vector3.UP,"Arc follows a moving target")
	check(bolt[Mesh.ARRAY_VERTEX].size()<510,"Bounded bolt geometry")
	check(not submit(e,low,true).is_empty(),"Flash reaches the last target")
	target.hide()
	var last:Vector3=e.to
	target.position+=Vector3.FORWARD
	var hidden:=submit(e,low)
	check(e.to==last and hidden[Mesh.ARRAY_VERTEX]==bolt[Mesh.ARRAY_VERTEX],"Hidden target leaves only its last visible trace")
	target.show()
	e.target=null
	e.source=null
	check(not submit(e,low).is_empty(),"Streamed-out target leaves a fading trace")
	e.life=0.
	check(submit(e,low).is_empty(),"Bolt extinguishes")

func run():
	root.add_child(cam)
	root.add_child(target)
	for eye in [Vector3(0,14,16),Vector3(14,14,6),Vector3(-9,5,11)]:
		cam.position=eye
		cam.look_at(Vector3.ZERO)
		for low in [true,false]:
			star(low)
			chain(low)
	target.free()
	cam.free()
	print("FX141 ",checks," checks, ",failed," failed")
	quit(1 if failed else 0)
