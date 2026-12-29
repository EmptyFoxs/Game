extends RefCounted
const Pieces=preload("res://cinema23/pieces.gd")
const Resident=preload("res://folk/npc.gd")
var material:ShaderMaterial

func part(node:Node3D,p:Pieces,key:String,at:=Vector3.ZERO)->MeshInstance3D:
	if material==null:
		material=ShaderMaterial.new()
		material.shader=preload("res://stage23/stage.gdshader")
		material.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
		material.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
		material.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	var m:=MeshInstance3D.new()
	m.name=key
	m.mesh=p.finish()
	m.material_override=material
	m.position=at
	node.add_child(m)
	return m

func actor(node:Node3D,role:String,key:String,x:float,z:float):
	var person:=Resident.new()
	node.add_child(person)
	var previous:=Resident._resident
	if role=="citizen":Resident._resident=1
	person.setup(role)
	Resident._resident=previous
	person.name=key
	person.position=Vector3(x,0,z)
	person.rotation.y=2.83 if x<=0. else -2.56
	person.walking(false)

func adjust(item,weight:int):
	var n=item.prop34
	var angle:float=(3.-weight)*.082
	n.get_node("beam").rotation.z=angle
	n.get_node("weights").position=Vector3(.91*cos(angle),2.02+.91*sin(angle),.65)
	n.get_node("goods").position=Vector3(-.91*cos(angle),2.02-.91*sin(angle),.65)

func dials(item,mask:int):
	for i in 2:item.prop34.get_node("Tap"+str(i)).rotation.z=-1.3 if mask&(1<<i) else .0

func illuminate(item,angle:int):
	var lantern=item.prop34.get_node("Lantern")
	var turn:=angle*PI*.5
	lantern.position=Vector3(.95*cos(turn),1.15,.53+.43*sin(turn))
	lantern.rotation.y=-turn
	item.prop34.get_node("SecondShadow").visible=angle==2

func _trace(p:Pieces,branch:int):
	match branch:
		0:
			for i in 2:
				p.start(Vector3(-.34+.41*i,.06,.62),i*.55,1.37)
				p.make("wax")
				p.frame=Transform3D.IDENTITY
			p.jewel(.5,.13,.62,.134,p.BLUE,p.GLASS)
		1:
			p._hoop(Vector3(-.55,.21,.48),.20,.036,.064,p.IRON)
			p._chain(Vector3(-.51,.19,.48),Vector3(.78,.19,.6),.116)
		2,5:
			p.rod(Vector3(-.81,0,.74),Vector3(-.81,1.29,.74),.063,p.OAK)
			p.rod(Vector3(-.81,1.29,.74),Vector3(-.44,1.27,.74),.042,p.OAK)
			p.start(Vector3(-.52,1.27,.74),.0,1.22)
			p.make("thread")
			p.frame=Transform3D.IDENTITY
		3:
			for side in [-1.,1.]:
				var shade:=Color("18101e")
				p.rod(Vector3(.02,.062,.3),Vector3(.76*side,.069,1.43),.14,shade,p.CLOTH,12,.207)
				for a in [-1.,1.]:
					p.rod(Vector3(.58*side,.074,1.21),Vector3(.58*side+a*.38,.071,1.56),.057,shade,p.CLOTH,7)
				p.band(.86*side,1.62,.07,.136,.02,shade,p.CLOTH,16)
		4:
			for s in [-1.,1.]:p.box(0,.053,.55+s*.37,2.55,.034,.106,p.BEAM,p.WOOD)
			for i in 9:p.band(.57-.124*i,.51+.13*sin(1.3*i),.087,.078,.036,p.BRASS,p.METAL)

func decorate(item,t,epilogue:=false):
	var w=t.weigh
	var n:=Node3D.new()
	n.name="Scale34"
	item.node.add_child(n)
	item.prop34=n
	var p:=Pieces.new()
	var branch:int=t.living.trail_id(t)
	p.rng.seed=348+branch
	if epilogue:
		_trace(p,branch)
		part(n,p,"Aftermath"+str(branch))
		actor(n,"smith","Master",0.,-.27)
		if branch==1:actor(n,"guard","Guard",1.1,-.36)
		elif branch==2:actor(n,"citizen","Mira",-1.11,-.29)
		return
	match w.stage:
		w.AXLE,w.FORK:
			p.build("wagon")
			part(n,p,"Wagon")
			for key in ["beam","weights","goods"]:
				var piece:=Pieces.new()
				piece.build(key)
				part(n,piece,key,Vector3(0,2.02,.65))
			adjust(item,w.weight)
			if w.stage==w.FORK:
				if t.lead23==1:actor(n,"smith","Master",-1.86,.22)
				elif t.lead23==2:actor(n,"citizen","Mira",-1.86,.22)
				else:actor(n,"guard","Guard",-1.86,.22)
		w.PIPE:
			p.build("drain")
			part(n,p,"Conduit")
			for i in 2:
				var tap:=Pieces.new()
				tap._wheel(0,0,0,.195,true)
				tap.box(0,.161,.081,.078,.206,.082,tap.ROSE,tap.WOOD)
				part(n,tap,"Tap"+str(i),Vector3(1.372-.666*i,1.01+.62*i,.46))
			dials(item,w.valves)
		w.TALK:
			actor(n,"merchant","Witness",-.31,-.07)
			p.start(Vector3(.82,0,.11),-.6,.73)
			p.build("set2")
			part(n,p,"Ledger")
		w.SITE_ACTION,w.REPORT:
			match branch:
				0:
					p.box(0,.387,-.22,1.39,.74,.93,p.OAK,p.WOOD)
					for i in [-1.,1.]:p.box(i*.47,.39,-.212,.083,.79,.99,p.IRON,p.METAL)
					p.start(Vector3(0,.819,-.22),.0,1.14)
					p.make("wax")
					p.frame=Transform3D.IDENTITY
				1:actor(n,"guard","Guard",-1.04,-.43)
				2,3:
					actor(n,"citizen","Mira",-.06,-.41)
					for i in [-3,-2,-1,1,2,3]:
						var x:float=i*.31
						if w.stage==w.REPORT and absf(x)<.65:continue
						p.rod(Vector3(x,.0,.05),Vector3(x,2.1,.05),.034,p.IRON,p.METAL,8)
					p.box(.0,2.1,.05,2.2,.13,.12,p.BEAM,p.WOOD)
				4:
					p._wheel(.2,.54,-.17,.54)
					p.rod(Vector3(.5,.5,-.09),Vector3(.64,.55,-.082),.043,p.BLUE,p.CLOTH)
				5:
					for i in 7:p.box((i-3)*.19,.11,-.21,.177,.146,1.41,p.OAK,p.WOOD)
					for s in [-1.,1.]:p.box(0,.198,-.21+.42*s,1.373,.041,.105,p.IRON,p.METAL)
					p._hoop(Vector3(.34,.3,-.12),.134,.039,.034,p.BRASS)
			if branch==3:
				var lantern:=Pieces.new()
				lantern._light(0,0,0)
				lantern.box(.0,.19,-.149,.294,.41,.076,lantern.IRON,lantern.METAL)
				part(n,lantern,"Lantern")
				var shadow:=Pieces.new()
				_trace(shadow,3)
				part(n,shadow,"SecondShadow")
				illuminate(item,2 if w.stage==w.REPORT else w.light)
			elif w.stage==w.REPORT or branch in [1,4,5]:_trace(p,branch)
			part(n,p,"Evidence"+str(branch))

func sync(item,t,epilogue:bool):
	var w=t.weigh
	var branch:int=t.living.trail_id(t)
	var tag:=100+branch if epilogue else int(w.stage)*10+branch
	if item.get("weigh34",-1)==tag:return
	restore(item)
	item.weigh34=tag
	item.original34=item.title
	for child in item.node.get_children():child.hide()
	decorate(item,t,epilogue)
	if not epilogue:item.title=w.title(t)

func restore(item):
	if not item.has("weigh34"):return
	item.title=item.original34
	item.erase("weigh34")
	item.erase("original34")
	item.node.remove_child(item.prop34)
	item.prop34.queue_free()
	item.erase("prop34")
	for child in item.node.get_children():child.show()
