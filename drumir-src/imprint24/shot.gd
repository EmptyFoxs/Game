extends "res://cinema23/tableau.gd"
## Four palace cutaways. No live actors or gameplay transforms are moved.
const CourtProps=preload("res://imprint24/props.gd")
const CUES=[
	[[.12,"rune"],[.49,"step"],[1.18,"loot"],[2.39,"echo"]],
	[[.14,"loot"],[.58,"parry"],[1.66,"step"],[2.51,"heavy"]],
	[[.25,"chime"],[1.21,"swing"],[1.76,"thrust"],[2.4,"rune"]],
	[[.24,"swing"],[1.12,"step"],[1.98,"echo"],[2.69,"rune"]]
]
const CAST24=[
	["Писец","herald","Вдова","merchant"],
	["Свидетель","mason","Торговка","merchant"],
	["Незнакомец","herald","Жрица","priest"],
	["Эрд","guard","Служитель","courier"]
]
var left_actor:Speaker
var right_actor:Speaker
var watch:=-1
var custody:=0

func _furnish(kind:String,at:=Vector3.ZERO,id:="")->MeshInstance3D:
	if not mesh_bank.has(kind):
		var work:=CourtProps.new()
		work.rng.seed=kind.hash()
		work.build(kind)
		mesh_bank[kind]=work.finish()
	return _prop(kind,at,id)

func stage(t,ending:bool):
	act=t.index
	_prepare_cast(t)
	_lights()
	watch=t.living.ending(t)
	custody=t.imprint.lamp.custody
	var pair:Array=CAST24[act-12]
	_person(pair[0],pair[1],Vector3(-1.09,0,-.37),.85)
	_person(pair[2],pair[3],Vector3(1.29,0,-.1),-.78)
	left_actor=actors[pair[0]]
	right_actor=actors[pair[2]]
	if act!=13:Costume.free_hands(left_actor,false)
	if act in [12,14]:
		left_actor._look24="scribe_free" if act==12 else "masked_free"
		left_actor.refit_sculpt24()
	_furnish("court24")
	_furnish("bench24",Vector3(-.04,0,-1.92))
	if act==12 or act==14:
		_prop("quill")
		if act==12:
			_furnish("table24")
			_furnish("pages24",Vector3(.06,.92,0))
			_furnish("ticket24")
			_prop("lantern")
			if t.company.has(1):
				var helper:=Node3D.new()
				var sculpt:=Miner.new()
				add_child(helper)
				helper.position=Vector3(0,0,-.67)
				helper.rotation.y=PI-.21
				sculpt.part(helper,"ChalkMiner",sculpt.body)
				muzzle=sculpt.part(helper,"ChalkFace",sculpt.head)
				muzzle.position=Vector3(0,1.27,-.19)
				actors[MEL]=helper
				_shadow(helper)
			else:_person("Смотритель","gravekeeper",Vector3(0,0,-.64),.21)
		else:
			_furnish("table24")
			_furnish("crown24",Vector3(0,.929,0))
	elif act==13:
		_furnish("coins24")
		_prop("coin")
		if custody==1:_furnish("ticket24",Vector3(.62,.928,.19))
		elif custody==2:_person("Вдова","citizen",Vector3(.86,0,-1.13),.1)
		elif custody==3:_prop("letter",Vector3(-.49,.953,.24)).scale=Vector3.ONE*.66
	else:
		_furnish("warrant24")
		_person("Тень","courier",Vector3(.211,0,.04),-1.33)
		for node in actors["Тень"].find_children("*","MeshInstance3D",true,false):
			var ink:=StandardMaterial3D.new()
			ink.albedo_color=Color("172630")
			node.material_override=ink
		if watch==2:_person("Часовой","guard",Vector3(0,0,-2.76),-.12)
		if watch==1:
			_person("Раненый","mason",Vector3(-.74,0,-1.47),.44)
			_person("Лекарь","priest",Vector3(.11,0,-1.47),.31)
	light.light_color=Color("ffd8a0")
	light.light_energy=.27

func sound_at(s:float)->int:
	var j:=-1
	for item in CUES[act-12]:
		if s<item[0]:break
		j+=1
	return j

func foley(mix,id:int):
	if not mix._enabled:return
	var cue:String=CUES[act-12][id][1]
	sound.stream=mix.EFFECTS[cue]
	sound.volume_db=mix.GAIN_DB[cue]-6.
	sound.pitch_scale=[.92,1.,1.1][id%3]
	sound.play()

func _pose(s:float,sec:float):
	match act:
		12,14:
			var flip:=smoothstep(.21,.46,s) if act==12 else smoothstep(1.18,1.56,s)
			var scrape:=smoothstep(.42,.52,s)-smoothstep(.71,.96,s) if act==12 else smoothstep(1.53,1.71,s)-smoothstep(2.11,2.35,s)
			left_actor._rot(5,-1.23+.28*scrape,-.17,0.)
			left_actor._rot(6,-.69+.37*scrape)
			var hand:Vector3=left_actor.to_global(Costume.socket(left_actor,6,Vector3(.01,-.26,.12)))
			props.quill.rotation.z=-.62+PI*flip+.21*scrape*sin(sec*12.)
			props.quill.position=hand-props.quill.basis*Vector3(.135,.25,0.)
			if act==12:
				var swing:float=sin(sec*9.)*exp(-2.7*maxf(s+.19,0.))*.22
				props.lantern.position=Vector3(-.51,.925,.033)
				props.lantern.rotation.z=swing
				props.ticket24.position=Vector3(.72,.924,.13).lerp(Vector3(.34,.959,.16),smoothstep(.79,1.18,s))
				light.position=props.lantern.position+Vector3(-swing,.29,.1)
			else:
				props.crown24.rotation.y=.28*sec
				light.position=Vector3(.2,1.63,.35)
		13:
			var phase:=smoothstep(-.27,.63,s)
			props.coin.position=Vector3(-.31,.954,.19).lerp(Vector3(.22,.979,.1),phase)+Vector3.UP*(4.*phase*(1.-phase)*.49)
			props.coin.rotation.x=TAU*phase
			light.position=props.coin.position+Vector3(0,.42,.11)
		15:
			var receive:=smoothstep(.07,.7,s)
			var lift:=smoothstep(1.42,2.13,s)
			left_actor._rot(5,-1.08-.49*lift)
			left_actor._rot(6,-.78-.14*lift)
			var target:Vector3=left_actor.to_global(Costume.socket(left_actor,6,Vector3(.01,-.26,.12)))
			props.warrant24.position=Vector3(.06,1.21,.41).lerp(target+Vector3(.24,.11,.17),receive)
			props.warrant24.rotation=Vector3(.21-.26*lift,-1.38+.92*receive,.09*sin(sec))
			actors["Тень"].position.z+=smoothstep(.62,1.66,s)*1.41
			actors["Тень"].visible=s<1.58
			light.position=props.warrant24.position+Vector3(.3,.41,.39)

func action(cam:Camera3D,sec:float,s:float,dt:float,who:String):
	_cast(dt,sec,s,who)
	_pose(s,sec)
	var u:=smoothstep(-1.,3.,s)
	var side:float=1. if act%2==0 else -1.
	cut="hall"
	aim=Vector3(0,1.08,-.16)
	boom=Vector3(side*(.84-u*1.77),1.55-u*.94,5.45-u*.81)
	lens=37.
	if s>=.05 and s<.72 or s>=1.59 and s<2.14:
		cut="hands"
		aim=left_actor.position+Vector3(.24,1.33,.22)
		boom=Vector3(1.67,.48,2.01)
		if s>1.5 or act==13:
			match act:
				12:
					aim=Vector3(.12,.86,.47)
					boom=Vector3(.31-u*.4,.18,1.48)
				13:
					aim=props.coin.position
					boom=Vector3(.45-u*.58,1.23,.92)
				14:
					aim=Vector3(.02,1.05,.007)
					boom=Vector3(.49-u*.91,1.18,1.28)
				15:
					aim=props.warrant24.position
					boom=Vector3(-.41,.14,1.39)
	elif s>.84 and s<1.51 or s>=2.22 and s<2.88:
		cut="witness"
		var body:Node3D=actors.get(who,right_actor)
		var facing:=signf(body.position.x)
		aim=body.position+Vector3(.075,1.44 if body!=muzzle else 1.25,.06)
		boom=Vector3(-facing*1.14,.42+.08*u,2.38-.31*u)
	hero.visible=cut=="hall" and s<.03
	cam.fov=lens
	cam.global_position=to_global(aim+boom)
	cam.look_at(to_global(aim-Vector3.UP*(.018*boom.length())))
