extends Node3D

# One batch per space. Keep the same cutaway, wind and dusk as the house.
var inside:=false
var finish_material:ShaderMaterial
var model:MeshInstance3D

func install(parent:Node3D,surface:ShaderMaterial,interior:=false):
	name="Pigments34"
	inside=interior
	finish_material=surface
	parent.add_child(self)

func _ready():
	add_to_group(&"sculpt24")
	refit_sculpt24()

func refit_sculpt24():
	visible=int(get_tree().get_meta(&"sculpt24",1))>=2
	if visible and model==null:
		model=MeshInstance3D.new()
		model.name="Indigo"
		model.material_override=finish_material
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.mesh=Workshop.new().make(get_parent(),inside)
		add_child(model)

class Workshop extends "res://wild/places/atelier.gd":
	const INDIGO=Color("20589b")
	const INK=Color("15345a")
	const SKY=Color("46b6c5")
	const LINEN=Color("ebd6a8")
	const COPPER=Color("b66a3b")

	func make(parent:Node3D,indoors:bool)->ArrayMesh:
		rng.seed=343912
		if indoors:
			_taproom()
		else:
			frame=parent.get_node("Front_inn").transform
			_shutters(2.05)
			_lantern(.77,2.46,2.11)
			_rack(0.,4.66,2.656,3.35,1.18)
			frame=parent.get_node("Front_house").transform
			_shutters(1.77)
			frame=parent.get_node("Front_dungeon").transform
			_windlass()
			frame=parent.get_node("Landmark").transform
			_brushes(-.707,.947,.475,.974)
			frame=Transform3D.IDENTITY
			_trail(parent)
		return finish()

	# Blue-glazed foot, ochre slip, bound handles and split sable tips.
	func _brushes(x:float,y:float,z:float,s:float):
		var old:=start(Vector3(x,y,z),.14,s)
		var profile:=[Vector2(.123,0.),Vector2(.128,.031),Vector2(.176,.087),
			Vector2(.186,.208),Vector2(.147,.283),Vector2(.134,.316),Vector2(.156,.335),
			Vector2(.153,.358),Vector2(.124,.358),Vector2(.121,.302)]
		for i in profile.size()-1:
			var p:Vector2=profile[i]
			var q:Vector2=profile[i+1]
			ring(0.,0.,p.y,p.x,q.y,q.x,[INK,INDIGO,INDIGO,SKY,INK,BRASS,LINEN,BRASS,INK][i],METAL,14)
		band(0.,0.,.293,.122,.011,DARK,METAL)
		for i in 8:
			var a:=i*TAU/8.
			var base:=polar(0.,.303,0.,.068,a)
			var tip:=polar(0.,rng.randf_range(.595,.81),0.,rng.randf_range(.114,.236),a)
			var axis:=(tip-base).normalized()
			rod(base,tip,.016,vary(OAK),WOOD,5,.022)
			rod(tip,tip+axis*.068,.024,BRASS,METAL,6,.035)
			rod(tip+axis*.068,tip+axis*.135,.035,LINEN,WOOD,6,.042)
			rod(tip+axis*.135,tip+axis*.211,.042,[INDIGO,ROSE,SKY,OAK][i%4],WOOD,6,.006)
		frame=old

	func _shutters(wall:float):
		for side in S:
			for wing in S:
				var x:float=side*1.256+wing*.458
				var old:=start(Vector3(x,1.04,wall+.164),-wing*.158)
				for i in 3:
					var u:=(i-1.)*.092
					box(u,.565,0.,.087,1.13,.048,vary(INDIGO),WOOD)
					rod(Vector3(u,1.127,0.),Vector3(u,1.19-absf(u)*.44,0.),.052,INDIGO,WOOD,4,.012)
				for level in [.16,.982]:
					box(0.,level,.029,.272,.061,.035,INK,WOOD)
					for signum in S:jewel(.096*signum,level,.048,.023,BRASS)
				for i in 3:
					var h:=.556+(i-1)*.195
					var c:=LINEN if i==1 else SKY
					face([Vector3(-.097,h,.03),Vector3(0,h-.085,.03),Vector3(.097,h,.03),Vector3(0,h+.135,.03)],c,METAL)
				frame=old

	# Fold, selvage and pigment all share the same parametrisation. The painted
	# splash is set into the weave so it cannot detach as the cloth moves.
	func _fold(u:float,v:float,w:float,h:float)->Vector3:
		var pleat:=sin(u*TAU*3.+v*.67)+.41*sin(u*TAU*5.-v*1.18)
		return Vector3((u-.5)*w*(1.+v*.068),-h*v-.066*sin(PI*u)+.024*pleat*v,
			.074*pleat*(.37+.63*v)+.091*sin(PI*v))

	func _linen(x:float,y:float,z:float,w:float,h:float,c:Color):
		var old:=start(Vector3(x,y,z))
		var rows:=[0.,.049,.091,.14,.234,.341,.412,.56,.669,.749,.84,.872,.919,.942,1.]
		var width:=[0.,0.,0.,0.,0.,.086,.141,.25,.171,0.,0.,0.,0.,0.,0.]
		for j in rows.size()-1:
			var v:float=rows[j]
			var t:float=rows[j+1]
			var col:=BRASS if j in [1,10,12] else c
			for k in 2:
				var side:float=S[k]
				var r:float=width[j]
				var s:float=width[j+1]
				for i in 6:
					var a:=r+(.5-r)*i/6.
					var b:=r+(.5-r)*(i+1.)/6.
					var e:=s+(.5-s)*i/6.
					var f:=s+(.5-s)*(i+1.)/6.
					var pts:=[_fold(.5+side*a,v,w,h),_fold(.5+side*e,t,w,h),_fold(.5+side*f,t,w,h),_fold(.5+side*b,v,w,h)]
					if k==0:pts.reverse()
					face(pts,col if i<5 else col.darkened(.22),CLOTH)
				if r+s>0.:
					var pts:=[_fold(.5,v,w,h),_fold(.5,t,w,h),_fold(.5+side*s,t,w,h)]
					if s==0.:pts.pop_back()
					if r>0.:pts.append(_fold(.5+side*r,v,w,h))
					if k==0:pts.reverse()
					face(pts,LINEN if k else SKY,CLOTH)
		for i in 11:
			var knot:=_fold(i*.1,1.,w,h)
			rod(knot,knot+Vector3(.011,-rng.randf_range(.04,.089),.018),.012,LINEN,CLOTH,3,.005)
		frame=old

	func _rack(x:float,y:float,z:float,w:float,h:float):
		for side in S:
			var p:=Vector3(x+side*w*.5,y,z)
			rod(p+Vector3(0,0,-.63),p,.049,BEAM,WOOD,6)
			rod(p+Vector3(0,-.53,-.61),p,.034,OAK,WOOD,5)
			jewel(p.x,y,z,.089,BRASS)
		rod(Vector3(x-w*.5,y,z),Vector3(x+w*.5,y,z),.032,OAK,WOOD,7)
		for i in 3:
			var u:=x+(i-1)*w*.319
			_linen(u,y,z,w*.285,h*(1. if i==1 else .77),[INDIGO,INK,INDIGO][i])
			for s in S:
				var p:=Vector3(u+s*w*.105,y,z)
				rod(p+Vector3(-.013,.063,.027),p+Vector3(.015,-.093,.044),.018,LINEN,WOOD,4)

	func _lantern(x:float,y:float,z:float):
		var old:=start(Vector3(x,y,z))
		rod(Vector3.ZERO,Vector3(0,.164,.281),.038,IRON,METAL,6)
		rod(Vector3(0,.164,.281),Vector3(0,.128,.478),.033,IRON,METAL,6)
		rod(Vector3(0,.128,.478),Vector3(0,-.083,.478),.023,BRASS,METAL,6)
		ring(0,.478,-.24,.243,-.072,.052,COPPER,METAL,8)
		band(0,.478,-.272,.246,.036,BRASS,METAL,8)
		ring(0,.478,-.625,.132,-.271,.191,Color("b97633"),LIGHT,8)
		ring(0,.478,-.743,.045,-.622,.171,COPPER,METAL,8)
		for i in 4:
			var a:=i*PI*.5
			rod(polar(0,-.63,.478,.143,a),polar(0,-.268,.478,.201,a),.019,IRON,METAL,5)
		jewel(0,-.765,.478,.053,BRASS)
		frame=old

	func _windlass():
		for side in S:
			var x:float=side*1.927
			rod(Vector3(x,.083,1.93),Vector3(x,3.93,1.93),.129,BEAM,WOOD,7,.108)
			for y in [.25,2.93,3.71]:
				band(x,1.93,y,.144,.103,COPPER,METAL,8)
			rod(Vector3(x,2.86,1.93),Vector3(x*.655,3.68,1.93),.085,OAK,WOOD,6)
		rod(Vector3(-2.12,3.73,1.93),Vector3(2.12,3.73,1.93),.145,OAK,WOOD,8)
		rod(Vector3(0,3.73,1.93),Vector3(0,3.73,2.43),.162,BRASS,METAL,9)
		for i in 20:
			var a:=i*TAU/20.
			var b:=(i+1)*TAU/20.
			var p:=Vector3(sin(a),cos(a),0.)
			var q:=Vector3(sin(b),cos(b),0.)
			var o:=Vector3(0,3.73,2.27)
			rod(o+p*.797,o+q*.797,.09,vary(OAK),WOOD,6)
			rod(o+p*.789+Vector3.BACK*.079,o+q*.789+Vector3.BACK*.079,.027,BRASS,METAL,4)
			if i%2==0:
				rod(o+p*.129,o+p*.961,.061,BEAM,WOOD,5,.044)
				jewel(p.x*.797,3.73+p.y*.797,2.385,.046,BRASS)
		for i in 8:
			var x:=1.072+i*.043
			rod(Vector3(x,3.73,1.93),Vector3(x+.042,3.73,1.93),.179,LINEN,WOOD,9)
		rod(Vector3(1.28,3.73,2.099),Vector3(1.28,2.71,2.099),.025,LINEN,WOOD,5)
		ring(1.28,2.099,2.34,.164,2.673,.237,INDIGO,WOOD,12)
		for s in S:
			rod(Vector3(1.28,2.71,2.099),Vector3(1.28+.22*s,2.608,2.099),.019,BRASS,METAL,5)
		band(1.28,2.099,2.362,.184,.029,COPPER,METAL)
		ring(1.28,2.099,2.621,.236,2.674,.246,BRASS,METAL)
		ring(1.28,2.099,2.674,.246,2.674,.216,BRASS,METAL)
		ring(1.28,2.099,2.637,.224,2.637,0.,WATER_BLUE,WATER,12)
		_lantern(-1.93,2.83,1.93)

	# Glazed tiles connect the public house to the well. They sit flush with
	# the road, so no new obstacle or waypoint affects walking or patrols.
	func _trail(parent:Node3D):
		var inn:Transform3D=parent.get_node("Front_inn").transform
		var wells:Transform3D=parent.get_node("Front_dungeon").transform
		var a:=inn*Vector3(0,.012,3.4)
		var b:=wells*Vector3(0,.012,3.05)
		var drift:=a.direction_to(b)
		for i in 9:
			var t:=i/8.
			var point:=a.lerp(b,t)-Vector3.BACK*(.47*sin(PI*t))
			if i in [0,8]:
				_compass(point,.664)
			else:
				for side in S:
					var offset:Vector3=drift.cross(Vector3.UP)*(.184*side)
					var p:=point+offset
					var u:=drift*.201
					var v:=offset*.49
					face([p-u,p-v,p+u,p+v],SKY if i%2 else INDIGO,METAL)
					rod(p-v,p+u,.018,BRASS,METAL)
					rod(p+u,p+v,.018,BRASS,METAL)

	func _compass(center:Vector3,r:float):
		var old:=start(center)
		ring(0,0,0,r,0,r*.941,BRASS,METAL,24)
		ring(0,0,0,r*.941,0,r*.858,INK,METAL,24)
		ring(0,0,0,r*.395,0,r*.336,COPPER,METAL,16)
		ring(0,0,0,r*.336,0,0.,INDIGO,METAL,16)
		for i in 12:
			var a:=i*PI/6.
			var tip:=polar(0,.001,0,r*.837,a)
			var root:=polar(0,.001,0,r*.396,a)
			for side in S:
				var p:=polar(0,.001,0,r*.606,a+side*.228)
				face([root,p,tip],(SKY if i%2 else BRASS) if side>0 else INK,METAL)
		frame=old

	func _taproom():
		_rack(-2.2,3.271,-5.856,3.48,.675)
		_lantern(1.584,3.04,-6.286)
		_compass(Vector3(0,.016,3.627),.604)
		rod(Vector3(-.84,1.092,-2.081),Vector3(.84,1.092,-2.081),.04,BRASS,METAL,6)
		_linen(0.,1.086,-2.082,1.412,.813,INK)
		_brushes(1.769,1.171,-2.403,.871)
		_brushes(-5.773,.846,.366,.792)
		_brushes(3.647,.846,4.415,.794)
		# Palette on the west table, with a thumb hole cut out of the board.
		var old:=start(Vector3(-4.028,.854,.378),.198)
		for i in 18:
			var a:=i*TAU/18.
			var b:=(i+1)*TAU/18.
			var p:=polar(0,.01,0,.264,a)*Vector3(1.18,1,.73)
			var q:=polar(0,.01,0,.264,b)*Vector3(1.18,1,.73)
			face([polar(-.14,.01,0,.046,a),p,q,polar(-.14,.01,0,.046,b)],vary(OAK),WOOD)
			if i%3==0:
				band(p.x*.732,p.z*.736,.017,.044,.021,[SKY,ROSE,BRASS,INDIGO,LINEN,INK][i/3],METAL,7)
		frame=old
		for side in S:
			var old_frame:=start(Vector3(2.311*side,.649,6.272),PI)
			for s in S:
				var p:=Vector3(.731*s,0.,0.)
				rod(p,p+Vector3.FORWARD*.199,.035,BEAM,WOOD)
				jewel(p.x,0.,0.,.074,BRASS)
			rod(Vector3(-.731,0,0),Vector3(.731,0,0),.036,OAK,WOOD,6)
			_linen(0.,0.,0.,1.381,.481,INDIGO)
			frame=old_frame
