extends Node3D
## A second cast on the open floor of the current realm. It takes neither
## positions nor inventory slots from the encounter, even on a replay.
const Costume=preload("res://cinema23/costume.gd")
const Pieces=preload("res://cinema23/pieces.gd")
const Speaker=preload("res://voices23/speaker.gd")
const Hero=preload("res://actors/actor.gd")
const Miner=preload("res://stage23/miner.gd")
const DRUMMER="Барабанщик"
const MASTER="Мастер"
const CAPTAIN="Капитан"
const PRIEST="Жрица"
const MEL="Мел"
const FATHER="Отец"
const ARCH=Vector3(0,0,-1.23)
const CAST=[[MASTER],[MASTER],[MASTER,CAPTAIN],[PRIEST,CAPTAIN],[PRIEST],[MASTER],[MASTER,PRIEST],[MASTER,CAPTAIN],[PRIEST,CAPTAIN],[PRIEST,CAPTAIN],[MASTER],[PRIEST,CAPTAIN],[MASTER,CAPTAIN],[PRIEST,CAPTAIN],[PRIEST,CAPTAIN]]
var hero:Hero
var act:=0
var pipes:=false
var diverted:=false
var focus:=Vector3.ZERO
var beats:=[0.,0.]
var props:={}
var actors:={}
var origins:={}
var mesh_bank:={}
var surface:ShaderMaterial
var contact:Mesh
var muzzle:Node3D
var light:OmniLight3D
var sound:AudioStreamPlayer
var _last_word:=""
var _approach:=0.
var _shake:=0.

func stage(t,ending:bool):
	var g=t.g
	act=12+t.living.ending(t) if ending else t.index
	pipes=t.choice(0)==1
	diverted=t.living.drainage==1
	_prepare_cast(t)
	for id in CAST[act]:
		var left:bool=id==CAST[act][0]
		var role:="mason" if id==MASTER else "guard" if id==CAPTAIN else "priest"
		var spot:=Vector3(-1.59 if left else 1.59,0,.08)
		if act==0:spot=Vector3(-1.08,0,-.35)
		if act==7:spot.z=-.45
		if act in [11,12,13,14]:spot.x*=.84
		_person(id,role,spot,.55 if left else -.58)
	if act in [0,5]:
		var body:=Node3D.new()
		var shape:=Miner.new()
		add_child(body)
		actors[MEL]=body
		body.position=Vector3(1.12,0,.16) if act==0 else Vector3(1.42,0,.23)
		body.rotation.y=PI-.56
		shape.part(body,"ChalkMiner",shape.body)
		muzzle=shape.part(body,"ChalkFace",shape.head)
		muzzle.position=Vector3(0,1.27,-.19)
		_shadow(body)
	if act==3:
		_person("w1","citizen",Vector3(-.54,0,-3.42),.09)
		_person("w2","courier",Vector3(.44,0,-3.27),-.17)
	if act in [9,11,12,13,14]:_person(FATHER,"herald",Vector3(0,0,-2.81),.37)
	if act==10:_person(DRUMMER,"courier",Vector3(0,0,-2.27),0.)
	if act in [8,10,11]:
		for j in 4:
			_person("watch"+str(j),"guard",Vector3((j-1.5)*1.07,0,-4.52),.045*(1.5-j))
	_prop("back")
	_layout()
	_lights()

func _prepare_cast(t):
	var g=t.g
	contact=g.shadow_mesh
	# Copy the cutaway material. The theatre continues to track the real hero.
	if t.theatre23._surface:surface=t.theatre23._surface.duplicate()
	else:
		surface=ShaderMaterial.new()
		surface.shader=preload("res://stage23/stage.gdshader")
		surface.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
		surface.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
		surface.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	surface.set_shader_parameter("visitor",Vector3.ONE*100.)
	hero=Hero.new()
	add_child(hero)
	hero.setup("hero")
	hero.outfit(g.build.race,g.build.job,g.build.dye)
	g.gear._models.dress(hero,g.gear.worn)
	g.life.dress(hero)
	g.relics.dress(hero)
	g.display16.lighting.gear.apply(self,g.detail_quality()>0)
	_shadow(hero)

func _lights():
	light=OmniLight3D.new()
	add_child(light)
	light.light_color=Color("83dcd6")
	light.omni_range=3.45
	light.omni_attenuation=1.44
	light.light_energy=.37
	light.shadow_enabled=false
	sound=AudioStreamPlayer.new()
	sound.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(sound)

func _shadow(parent:Node3D):
	var disk:=MeshInstance3D.new()
	disk.name="Contact"
	disk.mesh=contact
	disk.position.y=.052
	disk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(disk)

func _person(id:String,role:String,at:Vector3,yaw:float):
	var body:=Speaker.new()
	actors[id]=body
	origins[id]=at
	add_child(body)
	body.position=at
	body.prepare(role,act)
	body.set_process(false)
	body.rotation.y=.02 if act==0 and id==MASTER else yaw
	if id==CAPTAIN and act>=11:Costume.free_hands(body,true)
	if id==FATHER and act>=11:Costume.free_hands(body,false)
	body.walking(true)
	_shadow(body)

func _prop(kind:String,at:=Vector3.ZERO,id:="")->MeshInstance3D:
	if not mesh_bank.has(kind):
		var craft:=Pieces.new()
		craft.rng.seed=kind.hash()
		craft.make(kind)
		mesh_bank[kind]=craft.finish()
	var item:=MeshInstance3D.new()
	item.mesh=mesh_bank[kind]
	item.material_override=surface
	item.position=at
	if kind in ["echo","fleck","fleck_amber"]:item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.name=id if id!="" else kind
	props[item.name]=item
	add_child(item)
	return item

func _series(kind:String,n:int):
	for j in n:_prop(kind,Vector3.ZERO,kind+str(j))

func _layout():
	if act<11 and act not in [1,3,8]:
		_prop("set"+str(act),ARCH)
	match act:
		0:
			_prop("beam23",Vector3(0,2.,.015))
			_prop("tether")
			var rail:=_prop("rails23",Vector3(0,0,2.6))
			rail.rotation.y=PI*.5
			_series("shale",9)
			_prop("thread",Vector3(.31,1.49,-.19))
		1:
			_prop("thread",Vector3(0,1.95,-.15))
			if pipes:
				_prop("drain",ARCH)
				_prop("hammer",ARCH+Vector3(.71,.85,.45))
			else:
				_prop("wagon",ARCH)
				_prop("beam",ARCH+Vector3(0,2.02,.65))
				_prop("goods")
				_prop("weights")
		2:
			_prop("press",ARCH+Vector3(.5,0,.04))
			_prop("seal_press",ARCH+Vector3(.5,1.4,.04))
			_prop("wax",ARCH+Vector3(.5,.989,.04))
			_series("coin",4)
		3:
			_prop("booth",ARCH)
			_prop("block",ARCH+Vector3(0,1.15,.15))
			_series("coin",6)
		4:
			_series("trace",7)
			_prop("lantern",Vector3(.94,.92,-.74))
		5:
			for j in 2:
				var shard:=_prop("fleck",Vector3(1.14*j-.57,1.1,-.54),"crystal"+str(j))
				shard.scale=Vector3(2.1,6.4,2.1)
		6:
			_prop("flood",Vector3(0,-.03,-.97))
			_prop("counterweight",Vector3(.56,1.72,-.15))
			_prop("cable",Vector3(.56,1.74,-.15))
			_prop("cable",Vector3(-.57,1.16,-.12),"snap")
			_prop("beam23",Vector3(0,2.63,-.14))
		7:
			_prop("rails23",Vector3(0,0,.62))
			_prop("cask")
			_prop("wagon",Vector3(-3.3,0,-2.39))
		8,9:
			if act==8:
				_prop("set8",Vector3(0,0,-2.12))
				_prop("set9",ARCH+Vector3(0,0,.93))
			var spine:Vector3=props.set9.position+Vector3(0,1.038,.014)
			_prop("folio",spine)
			_prop("quill",spine)
			if act==9:
				_prop("bucket",Vector3(.13,1.12,-.97))
				_prop("dais",Vector3(.48,0,-.11),"plinth").scale=Vector3(.38,1.49,.47)
		10:
			for j in 2:_prop("wand",ARCH+Vector3(.45*j-.225,1.27,.91),"stick"+str(j))
		11:
			_prop("bucket")
			_prop("set11",Vector3(-3.21,0,-3.2))
		12,13,14:
			_prop("dais",Vector3(0,0,.16))
			_prop("letter")
			if act==14:
				var message:=Label3D.new()
				message.font=preload("res://cormorant-garamond.ttf")
				message.font_size=64
				message.pixel_size=.00152
				message.modulate=Color("462e23")
				message.outline_size=0
				message.text="Сын, я дома."
				props.letter.add_child(message)
				message.position=Vector3(0,-.021,0)
				message.rotation.x=PI*.5
			_prop("bucket" if act==12 else "blade" if act==13 else "key")
			if act==12:_series("shale",9)
			if act==14:_series("lantern",7)
	_prop("echo")
	_series("fleck_amber" if act>=12 else "fleck",11)

func reset():
	_last_word=""
	_approach=0.
	_shake=0.
	sound.stop()
	for id in actors:
		if id==MEL:continue
		var body:Speaker=actors[id]
		body._first=true
		body._time=act*.51
		body.reaction=""
		body.age=0.
		body._phase=.25

func _cast(dt:float,sec:float,s:float,who:String):
	var pace:=smoothstep(-1.,.09,s)
	var halt:=smoothstep(.03,.18,s)
	var stop:=Vector3(-1.86,0,1.99) if act!=7 else Vector3(2.02,0,1.91)
	var start:=stop+Vector3(.21,0,2.21) if act==0 else stop+Vector3(.21,0,1.19)
	hero.position=start.lerp(stop,pace)
	hero.rotation.y=lerpf(.08,-.69+.14*sin(s*2.57),halt)
	if act==7:hero.rotation.y=.29+.51*smoothstep(.7,1.43,s)
	var moving:=pace>_approach and pace<.992
	_approach=pace
	var brace:=act in [0,6] and s>.04 and s<.54
	hero.pose(dt,"run" if moving else "block" if brace else "idle",0.)
	for id in actors:
		if id==MEL:
			muzzle.rotation=Vector3(.055*sin(4.4*sec)-.19*smoothstep(1.,2.8,s),.19*sin(sec*1.77),.17*sin(sec*1.25))
			actors[id].scale.y=1.+.008*sin(sec*3.)-.145*_shake
			continue
		var body:Speaker=actors[id]
		body.position=origins[id]
		var speaking:bool=id==who
		var side:float=signf(body.position.x)
		if id=="w1" or id=="w2":
			body.position.z+=2.69*smoothstep(2.12,3.11,s-.13*side)
		if id.begins_with("watch"):
			var j:int=id.right(1).to_int()
			var beat:=1.12 if act==11 else 1.48 if act==10 else 2.09
			var rise:=smoothstep(beat-.33,beat+.07,s-j*.059)
			body.visible=rise>0.
			body.position.y=-1.85*(1.-rise)
			body.position.z+=1.89*smoothstep(beat,beat+.69,s-.047*j)
			if act==8:body.position.x+=side*.87
		if id==FATHER:
			var approach:=smoothstep(.32,1.01,s) if act==11 else smoothstep(-.88,.33,s)
			body.position.z+=approach*(1.86 if act==11 else 1.31 if act>=12 else .74)
			if act>=12:
				var departure:=smoothstep(.57,1.62,s)
				body.rotation.y=.55+2.59*smoothstep(.66,.93,s)
				body.position.z-=departure*4.1
				body.visible=departure<1.
		if id==CAPTAIN and act in [9,11,12,13,14]:
			var draw_near:=smoothstep(.06,.77,s) if act==11 else smoothstep(1.08,1.96,s)
			body.position.x-=draw_near*.38
			body.rotation.y=-.57-.74*draw_near
		if id==MASTER and act==7:body.position.x-=.88*smoothstep(2.,2.7,s)
		if not body.visible:continue
		if speaking and who!=_last_word:body.respond("wrong" if act in [3,6,9] and s<1. else "right")
		body.attend(-side*(.22 if speaking else .36),speaking,not speaking,"")
		body._process(dt)
		if speaking:
			body._add(2,.05*sin(8.*sec),.06*cos(3.81*sec))
			body._add(1,.035*cos(4.7*sec),.058*sin(1.42*sec))
		if id==DRUMMER:
			for j in 2:
				var tap:float=beats[j]
				var arm:=3+2*j
				body._rot(arm,-1.37+.39*tap)
				body._rot(arm+1,-.78+.26*tap)
				var wrist:=Costume.socket(body,arm+1,Vector3(-.014 if j==0 else .014,-.24,.12))
				var stick:Node3D=props["stick"+str(j)]
				stick.global_position=body.to_global(wrist)
				# A fixed-length implement. Contact is on the skin, so a
				# different breathing pose changes the angle, not the hit.
				var dy:=lerpf(1.83,1.037,tap)-stick.position.y
				var dx:float=.119 if j==0 else -.119
				var dz:=sqrt(maxf(.01,.65*.65-dy*dy-dx*dx))
				stick.look_at(stick.global_position+Vector3(dx,dy,dz))
				stick.scale=Vector3.ONE*(.65/.837)
			body._add(2,.14+.12*(beats[0]+beats[1]))
		if act==0 and id==MASTER:
			# The timber lands in both palms; it cannot drift from the grip
			# if the response pose or the speaker's breathing changes.
			for arm in [3,5]:
				body._rot(arm,-2.23+.21*smoothstep(-.09,.13,s),0.,-.14 if arm==3 else .14)
				body._rot(arm+1,-.81+_shake*.23)
			body._add(1,.11+_shake*.19)
			var grip:=Costume.grip(body)
			props.beam23.position.y=grip.y+.146+1.08*sin(props.beam23.rotation.z)+.19*(1.-smoothstep(.01,.12,s))
			props.beam23.position.z=grip.z
		if act==4 and id==PRIEST:
			body._add(3,-1.04+1.43*smoothstep(1.12,1.73,s))
		if id==FATHER and act>=12:
			var salute:=smoothstep(-.71,.11,s)-smoothstep(.43,.78,s)
			body._add(3,-1.25*salute,.12*salute,-.36*salute)
			body._add(4,-1.39*salute)
			var release:=smoothstep(.31,.71,s)
			body._rot(5,-1.19*(1.-release))
			body._rot(6,-.58*(1.-release))
			if release<1.:
				var gift:Node3D=props.bucket if act==12 else props.blade if act==13 else props.key
				var hand:=body.to_global(Costume.socket(body,6,Vector3(.01,-.25,.15)))
				if act==12:hand+=Vector3(-.09,.061,.04)
				if act==13:hand-=gift.basis.y*.17
				gift.position=hand.lerp(gift.position,release)
				focus=gift.position
		if id==CAPTAIN and act==11:
			var reach:=smoothstep(-.82,.06,s)
			var lower:=smoothstep(.23,.68,s)
			for arm in [3,5]:
				body._rot(arm,(-2.19+1.42*lower)*reach)
				body._rot(arm+1,(-.99-.05*lower)*reach)
			var crown:=body.to_global(Costume.socket(body,2,Vector3(0,.083,0)))
			var grip:=Costume.grip(body)-Vector3.UP*.11
			props.bucket.position=crown.lerp(grip,smoothstep(.04,.19,s))
			props.bucket.rotation=Vector3(.14*lower,body.rotation.y,0)
			props.bucket.scale=Vector3.ONE*.91
			focus=props.bucket.position+Vector3.UP*.13
	_last_word=who
