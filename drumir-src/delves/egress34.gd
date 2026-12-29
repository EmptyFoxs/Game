extends "res://craft24/geometry.gd"

# Use explore/at, the real outdoor position already understood by save
# import/export. An old save or a different exit cannot jump across town.
static func mouth(l,id:int,vault:bool)->Vector2:
	return l.w.center(id)+l.DEPTH+(Vector2(0.,4.3) if vault else Vector2.ZERO)

static func remember(l,id:int,vault:bool):
	if not l.w.active:return
	var p:Vector2=l.w.pos()
	if p.distance_to(mouth(l,id,vault))<=l.w.DIST and l.w.inside(p):
		l.w.loc=p

static func safe_approach(l,id:int,vault:bool,p:Vector2)->bool:
	var target:=mouth(l,id,vault)
	# The two use zones overlap. Old profiles can record a point that
	# technically reaches the requested arch but highlights its neighbour.
	return p.is_finite() and l.w.inside(p) and p.distance_to(target)<=l.w.DIST and p.distance_squared_to(target)<p.distance_squared_to(mouth(l,id,not vault)) and l.w.data.land(p)

static func return_to(l)->Vector2:
	var target:=mouth(l,l.region,l.vault)
	var saved:Vector2=l.w.loc
	if safe_approach(l,l.region,l.vault,saved):return saved
	# Narrow the fallback to the right gate and let world streaming do
	# its normal clearance check after all local blockers have loaded.
	return target if l.vault else target+Vector2(1.29,0.)

static func label(l):
	if l.level>0:
		l.sites.exit.title="Наверх · "+str(l.level)
	elif l.under_city:
		l.sites.exit.title="В квартал"
	else:
		l.sites.exit.title="К выходу в мир"
	if l.sites.has("down"):
		l.sites.down.title="Вниз · "+str(l.level+2)+"/"+str(l.hollows.floors(l.region))

# Paired trail marks on the threshold above and the landing below. A
# stepped arrow for a descent, an open bow with keystone for a vault.
const OCHRE=Color("e3a453")
const LAKE=Color("66cfce")
const FERN=Color("78bd78")
const MARROW=Color("e8cf9c")
const CLAY=Color("994e33")

func _mark(id:int):
	match id:
		0:
			for d in [-.097,.082]:
				for i in 5:
					var x:float=(i-2.5)*.112
					rod(Vector3(x,.065,d+.048*sin(i*1.6)),Vector3(x+.112,.065,d+.048*sin((i+1)*1.6)),.029,LAKE,GLASS)
		1:
			for s in S:
				stem([Vector3(.19*s,.055,-.18),Vector3(.17*s,.055,.028),Vector3(.04*s,.055,.205)],[.078,.056,.012],MARROW,STONE,6)
				rod(Vector3(.1*s,.055,-.134),Vector3(.258*s,.055,-.134),.022,CLAY,CLOTH)
		4:
			rod(Z*.23+U*.069,Z*-.263+U*.069,.022,BRASS,METAL)
			for s in S:
				for i in 3:
					var p:=Z*(.162-.13*i)+U*.058
					rod(p,p+Vector3(s*(.24-i*.042),.008,-.15),.058,FERN,GLASS,5,.003)
		_:
			var count:=3+id%4
			for i in count:
				var p:=X.rotated(U,TAU*i/count)
				rod(p*.055+U*.061,p*.237+U*.061,.046,LAKE if id%2 else OCHRE,GLASS,4,.008)

func emblem(id:int,vault:bool,cleared:bool)->ArrayMesh:
	rng.seed=6557+id
	var hue:Color=LAKE if vault else OCHRE
	band(0,0,.01,.36,.026,IRON,METAL,12)
	band(0,0,.036,.326,.014,SOOT,STONE,12)
	_mark(id)
	if vault:
		for i in 12:
			var a:=PI*(i/12.-.5)
			var b:=PI*((i+1)/12.-.5)
			var p:=Vector3(sin(a)*.486,.054,-cos(a)*.486)
			var q:=Vector3(sin(b)*.486,.054,-cos(b)*.486)
			rod(p,q,.046,hue,GLASS,5)
		for s in S:box(.489*s,.051,.148,.083,.063,.296,BRONZE,METAL)
	else:
		for s in S:
			for i in 2:
				var z:float=.445+.135*i
				rod(Vector3(0,.063,-z),Vector3(.441*s,.062,-z+.166),.042,hue,METAL,5)
	for i in 3:
		jewel(.168*(i-1),.066,.437,.06,hue if cleared else BRONZE,LIGHT if cleared else METAL)
	return finish()

static func conquered(l,id:int,vault:bool)->bool:
	if vault:return l.vault_done(id)
	var floors:int=preload("res://delves/strata.gd").BOOK[id][1].split("|").size()
	return l.marks.has("%d/%d/boss"%[id,floors-1])

static func fix(parent:Node3D,mesh:ArrayMesh,material:ShaderMaterial,tier:int,yaw:float)->MeshInstance3D:
	var signpost:=MeshInstance3D.new()
	signpost.name="Threshold34"
	signpost.mesh=mesh
	signpost.material_override=material
	signpost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	signpost.visible=tier>0
	signpost.rotation.y=yaw
	signpost.visibility_range_end=27.
	parent.add_child(signpost)
	return signpost
