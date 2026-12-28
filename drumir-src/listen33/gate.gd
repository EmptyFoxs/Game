extends RefCounted
## The conversation borrows the street camera. Neither actor is moved.
const LINES={
	"nuts":["Сын дома. Говорит, ты узнал его по ореху.","А я думал, зря тогда оставил вмятину."],
	"second":["Сын дома. Просит у меня второй фонарь.","Хочет отнести его гнолу, который стучал снизу."],
	"guard":["Семеро остались под завалом. Я пересчитал их фонари.","Ты мне скажи, кто тогда стучит восьмым?"],
	"lamp":["Видишь вмятину? Сын прятал здесь орехи.","Я сам ему починил дужку. Сегодня вынесли только фонарь."],
	"pipe":["Видишь, как дрожит на трубе кольцо? Ухо к трубе приложи.","По рельсам восьмой удар не идёт."],
	"lesson":["Отбей удар в последний миг. Над врагом вспыхнет метка.","Жми атаку, пока он не опомнился."],
	"back":["Сын дома. Велел передать, что фонарь теперь твой.","А я тебе в нём орехов оставил."],
	"mole":["Сын дома. Говорит, гнол стучал, пока не онемели пальцы.","Вот тебе и зверь."],
}
const Mouth=preload("res://listen33/mouth.gd")
var _levels:=""
const Pieces=preload("res://cinema23/pieces.gd")
const RING_TIMES=[.12,.42,.72,1.02,1.32,1.62,1.92,2.77]
var active:=false
var topic:=""
var age:=0.
var _old:={}
var _foreground:Array[Node3D]=[]
var _post:Node3D
var _loop:Node3D
var _speaker:Node3D
var _tap:AudioStreamPlayer
var _last:=-1
var _span:=0.
var _axis:=Vector3.ZERO
var _side:=Vector3.ZERO

func open(g,key:String)->bool:
	close(g)
	if key!="guard" or not g.in_city or not g.town.npcs.has("guard"):return false
	var t=g.trail
	var first:bool=t.road.guard() and t.road.near()
	var returned:bool=t.choice(0)>=0 and t.progress(0)>0 and t.name27.charter<0 and g.town.data.gate33&1 and not (g.town.data.gate33&4)
	if not first and not returned:return false
	_speaker=g.town.npcs.guard
	_axis=(_speaker.position-g.hero.position)*Vector3(1.,0.,1.)
	if _axis.length()<.45:return false
	_axis=_axis.normalized()
	_side=_axis.cross(Vector3.UP)
	# Keep the lens on the town side of the rampart.
	if _side.x>0.:_side=-_side
	_old={"cam":g.camera.transform,"near":g.camera.near,"fov":g.camera.fov,"hero":g.hero.visible,
		"mood":_speaker.mood28,"voice":_speaker.voice28,"timed":_speaker.timed_voice,"glance":_speaker.glance,"greeting":_speaker.greeting,
		"exchange":_speaker.exchange,"station":_speaker.station,"far":_speaker.distant}
	active=true
	g.camera.near=.04
	_speaker.distant=false
	# A paused passerby between the lens and the speaker can hide the entire exchange.
	for passer in g.town.walkers:
		var actor:Node3D=passer.node
		if actor.visible and actor.position.distance_squared_to(_speaker.position)<16.:
			_foreground.append(actor)
			actor.hide()
	_make_post(g)
	var greeting:="guard"
	if returned:
		if t.voyage.doors.result==t.voyage.doors.FOUND:greeting="second" if t.choice(0)==1 else "nuts"
		else:greeting="mole" if t.choice(0)==1 else "back"
	_speak(g,greeting)
	return true

func _make_post(g):
	_post=Node3D.new()
	g.town.root.add_child(_post)
	_post.position=_speaker.position-_axis*.55+_side*.61
	_post.rotation.y=atan2(-_axis.x,-_axis.z)
	var p:=Pieces.new()
	p.rng.seed=33
	p.box(0,.47,0,.32,.94,.33,p.OAK,p.WOOD)
	p.box(0,.94,0,.55,.09,.48,p.BEAM,p.WOOD)
	for h in [.16,.79]:p.box(0,h,0,.34,.058,.35,p.IRON,p.METAL)
	p._light(-.08,.985,0)
	# A bent handle, the blue cord and an actual signal pipe on the post.
	var last:=Vector3(-.18,1.246,0)
	for n in range(1,11):
		var angle:=PI*(1.-n*.1)
		var point:=Vector3(-.08+.1*cos(angle),1.246+sin(angle)*(.19 if n<6 else .157),0)
		p.rod(last,point,.011,p.BRASS,p.METAL,7)
		last=point
	p.rod(Vector3(.206,.03,.099),Vector3(.206,1.238,.099),.067,p.COPPER,p.METAL,14)
	p.band(.206,.099,1.19,.084,.052,p.BRASS,p.METAL,14)
	p.band(.206,.099,1.242,.054,.003,p.EBONY,p.STONE,14)
	p.rod(Vector3(.184,1.12,.155),Vector3(.184,1.12,.237),.014,p.BRASS,p.METAL,7)
	p.box(-.16,.862,.176,.057,.27,.01,p.BLUE,p.CLOTH)
	var m:=MeshInstance3D.new()
	m.mesh=p.finish()
	var surface:=ShaderMaterial.new()
	surface.shader=preload("res://stage23/stage.gdshader")
	surface.set_shader_parameter("planks",preload("res://abbey/wild/weathered_planks_diff.webp"))
	surface.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	surface.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	m.material_override=surface
	_post.add_child(m)
	_loop=Node3D.new()
	_post.add_child(_loop)
	_loop.position=Vector3(.184,1.12,.215)
	var ring:=MeshInstance3D.new()
	var torus:=TorusMesh.new()
	torus.inner_radius=.045
	torus.outer_radius=.063
	torus.rings=18
	torus.ring_segments=7
	ring.mesh=torus
	ring.position.y=-.052
	ring.rotation.x=PI*.5
	var brass:=StandardMaterial3D.new()
	brass.albedo_color=Color("dfaf64")
	brass.metallic=.46
	brass.roughness=.45
	ring.material_override=brass
	_loop.add_child(ring)
	_tap=AudioStreamPlayer.new()
	_tap.process_mode=Node.PROCESS_MODE_ALWAYS
	_post.add_child(_tap)

func ask(g,cmd:String):
	if not active or g.page!="talk" or not g.in_city or g.town.speaker!="guard":return
	if not g.trail.road.near() or not g.trail.road.guard():return
	var next:=cmd.trim_prefix("hear33_")
	if next not in ["pipe","lamp","lesson"]:return
	var flag:=2 if next=="pipe" else 1 if next=="lamp" else 0
	if flag and (g.town.data.gate33&flag)==0:
		g.town.data.gate33|=flag
		g.save_game()
	_speak(g,next)

func _speak(g,next:String):
	topic=next
	_levels=Mouth.LEVELS.get(topic,"")
	_speaker.timed_voice=true
	age=0.
	_last=-1
	_tap.stop()
	var text:=" ".join(LINES[topic])
	var reader=g.trail.speech
	var path:String=reader.recording(text,"guard")
	_span=load(path).get_length() if path!="" and ResourceLoader.exists(path) else 6.
	reader.say(g.trail,text,"guard")
	tick(g,0.)
	g.hud.queue_redraw()

func focus(g,enabled:bool):
	if not active:return
	if not enabled:
		_tap.stop()
	elif g.in_city and g.page=="talk" and age<_span:_speak(g,topic)

func tick(g,delta:float):
	if not active:return
	if not is_instance_valid(_speaker) or not g.in_city or g.page!="talk":
		close(g)
		return
	if not g.trail.speech._in_focus:return
	age+=delta
	if age>=_span:_acknowledge(g)
	var cam:Camera3D=g.camera
	var focus:Vector3=_speaker.position
	var detail:=topic in ["lamp","pipe"] and age<3.12
	var pull:=smoothstep(0.,3.1,age)
	var target:Vector3
	var boom:Vector3
	if detail:
		target=_post.position+Vector3.UP*1.17
		boom=-_axis*(1.17-.16*pull)+_side*.44+Vector3.UP*.33
		cam.fov=35.
	elif topic=="guard" and age<3.45:
		target=focus-_axis*.59+Vector3.UP*1.43
		# See the guard past the spear, over the traveller's shoulder.
		boom=_side*(2.14-.27*pull)-_axis*2.32+Vector3.UP*.33
		cam.fov=38.
	else:
		target=focus+Vector3.UP*1.58
		boom=-_axis*1.77-_side*(.83-.24*smoothstep(3.,6.,age))+Vector3.UP*.19
		cam.fov=35.
	g.hero.visible=_old.hero and topic=="guard" and age<3.45
	cam.position=target+boom
	cam.look_at(target)
	# The lower area belongs to subtitles and controls. Keep the eyes clear.
	var headroom:=.128 if detail else .105 if g.hero.visible else .079
	cam.translate_object_local(Vector3(0,-boom.length()*headroom,0))
	var beat:=-1
	for i in RING_TIMES.size():
		if topic=="pipe" and age>=RING_TIMES[i]:beat=i
	var shake:=0.
	if beat>=0:
		var dt:float=age-RING_TIMES[beat]
		shake=sin(dt*41.)*exp(-dt*9.)*(1.34 if beat==7 else .56)
		if beat!=_last:
			_last=beat
			if not g.muted and g.sound._enabled:
				_tap.stream=g.sound.EFFECTS["hit" if beat!=7 else "echo"]
				_tap.pitch_scale=1.38 if beat<7 else .81
				_tap.volume_db=-20. if beat<7 else -16.
				_tap.play()
			g.hud.queue_redraw()
	_loop.rotation.z=shake
	_speaker.mood28=-.72 if topic=="lamp" else .45 if topic in ["back","mole","nuts","second"] else -.2
	# The same precomputed jaw motion works with subtitles alone. No audio decoding here.
	_speaker.voice28=Mouth.sample(_levels,age) if age<_span else 0.
	_speaker.attend(.37 if detail else -.12,true,age<_span,"")
	_speaker._process(minf(.067,delta))
	_speaker._add(2,.24 if detail else .035*sin(age*4.),.14 if detail else 0.)
	if g.hero.visible:g.hero.pose(minf(.067,delta),"idle",0.)

func _acknowledge(g):
	# A cold start before the player finishes or leaves must replay the greeting.
	if topic not in ["back","mole","nuts","second"] or g.town.data.gate33&4:return
	g.town.data.gate33|=4
	g.save_game()

func close(g):
	if not active:return
	if g.page=="talk" and g.in_city:_acknowledge(g)
	active=false
	g.trail.speech.stop()
	if is_instance_valid(_post):
		_tap.stop()
		_post.hide()
		_post.queue_free()
	if is_instance_valid(_speaker):
		_speaker.voice28=_old.voice
		_speaker.timed_voice=_old.timed
		_speaker.mood28=_old.mood
		_speaker.attend(_old.glance,_old.greeting,_old.exchange,_old.station)
		_speaker.distant=_old.far
		_speaker._pose()
	for actor in _foreground:
		if is_instance_valid(actor):actor.show()
	_foreground.clear()
	if is_instance_valid(g.hero):g.hero.visible=_old.hero
	g.camera.transform=_old.cam
	g.camera.fov=_old.fov
	g.camera.near=_old.near
	_old.clear()
	_speaker=null
	_post=null
	_loop=null
	_tap=null
	topic=""

func draw(g,h):
	var s:Vector2=h.size
	var c:=Vector2(s.x*.5,s.y-99.)
	var first:bool=g.trail.road.guard()
	h.grad(Rect2(0,0,s.x,139),Color("061016de"),Color("06101600"),true)
	h.words("ЯСНЫЙ ГОРОД    /    ВОСТОЧНЫЕ ВОРОТА",Vector2(34,40),17,h.GOLD,h.BODY,0.)
	var news:String=g.watch.voice("guard")
	if news!="":g.trail.journal.fit(h,news,Vector2(318,78),17,574.,h.IVORY,h.BODY)
	h.grad(Rect2(0,s.y-398,s.x,177),Color("06101600"),Color("061016f9"),true)
	h.draw_rect(Rect2(0,s.y-221,s.x,221),Color("061016f9"))
	h.words("Страж",c+Vector2(0,-224),37,h.HIGHLIGHT,h.TITLE)
	if topic=="pipe":
		for j in 8:
			var p:=c+Vector2(149.+j*18.+(14. if j==7 else 0.),-222)
			h.gem(p,5. if j<7 else 7.,(Color("85eddf") if j==7 else h.GOLD) if j<=_last else Color("516675"))
		if _last==7:h.words("Восьмой удар идёт снизу",c+Vector2(-304,-222),18,Color("98e7df"))
	for j in 2:g.trail.journal.fit(h,LINES[topic][j],c+Vector2(0,-178+j*36),25,s.x-104.,h.IVORY,h.BODY)
	if first:
		for j in 3:
			var key:String=["lamp","pipe","lesson"][j]
			var label:String=["Чей это фонарь?","Откуда стук?","Как дать отпор?"][j]
			h.button("hear33_"+key,label,c+Vector2((j-1)*309,-67),292,false,57)
		# Leave the lamp, ring and faces clear while the camera changes shot.
		h.button("trail_offer","За завалом",Vector2(s.x-173.,58.),274,true,66)
	var actions:Array=g.town.choices().actions
	var step:=minf(338.,920./(actions.size()+1))
	for i in actions.size()+1:
		var at:=c+Vector2((i-actions.size()*.5)*step,0)
		if i==actions.size():h.button("resume","Закрыть",at,step-16,false,70)
		else:
			var label:String="Старая тропа" if actions[i][0]=="accept" else actions[i][1]
			h.button("buy_"+actions[i][0],label,at,step-16,i==0,70)
