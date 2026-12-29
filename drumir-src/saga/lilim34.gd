extends RefCounted

# 025. A surviving guardian is the regular last-floor enemy. The inscription,
# the grate and the guardian never replace their original dungeon marks.
const CLOTH="lilim34_cloth"
const NICHE="lilim34_niche"
const LOW="lilim34_low"
const HIGH="lilim34_high"
const ALTAR="lilim34_altar"
const ASH="lilim34_ash"
const TITLES=["Чужие ладони","Два обугленных узла"]
const LORE=[
	"Каменщик обхватил осколок перевязанными ладонями. Там, где начинались волдыри, проступили имена Мастеров. «Пусть в храме знают, кто нёс этот камень».",
	"Оба хлыста затянули петлю на пустом месте. Грым снял с верёвки обугленные узлы. Когда он приложил их к осколку, на камне сомкнулись две тени."
]
var vow:=-1
var cuts:=0
var tension:=0
var beat:=0
var knot:=0
var first:=-1

func reset():
	vow=-1
	cuts=0
	tension=0
	beat=0
	knot=0
	first=-1

func write(cfg):
	cfg.set_value("saga","lilim34",[vow,cuts,tension,beat,knot,first])

func read_save(s,cfg):
	reset()
	if s.current()!=25 or not s.field.step or s.receipt or s.ready() or s.tracing:return
	var a=cfg.get_value("saga","lilim34",[])
	if not a is Array or a.size()!=6 or not a.all(func(v):return v is int):return
	if a[0] not in [0,1] or s.decision not in [-1,a[0]]:return
	if a[1] not in [0,1,2,3] or a[2] not in range(5) or a[3] not in [0,1,2] or a[4] not in range(6) or a[5] not in [-1,0,1]:return
	if a[0]==0:
		if a[1] not in [0,3] or a[5]!=-1 or (a[1]==3 and a[2]!=pressure(s)):return
	else:
		if a[2]!=0 or (a[1]==0)!=(a[5]<0) or (a[1]>0 and not (a[1]&(1<<a[5]))):return
	if a[1]!=3 and (a[3]!=0 or a[4]!=0):return
	vow=a[0]
	cuts=a[1]
	tension=a[2]
	knot=a[4]
	first=a[5]
	# Once both hooks bite the dial is locked on the second notch.
	if a[3]==2 and knot!=slot(s,1):
		reset()
		return
	beat=a[3]

# An explored den takes precedence. If the party instead chose the field
# camp, remember the smoke or the rescued cub without inventing a den visit.
func wolf(s)->int:return s.traces.get(24,s.field.choice.get(24,-1))

func pressure(s)->int:return 2 if wolf(s)==0 else 3

func slot(s,n:int)->int:
	var offset:=1 if s.field.choice.get(23)==0 else 2
	if vow==1:offset+=1+first
	return posmod(offset+(3 if vow==0 else 4)*n,6)

func echo(s)->String:
	if s.field.choice[25]==0:return "Акилум раздвигает круг. Каменщику тоже оставили место у огня."
	return "У кромки круга две метки Грыма. Между ними ещё тлеет нить Лилим."

func _below(l)->bool:
	return l.active and l.region==0 and l.kind=="dungeon" and not l.annex and not l.vault

func _last(l)->bool:
	return _below(l) and l.level==1 and l.sites.has("boss")

func _live(s)->bool:return s.current()==25 and s.field.playing(s)

func hint(s)->String:
	var l=s.g.locals
	if vow<0:return "Храм · обожжённая ткань"
	if cuts!=3:
		if vow==0:
			if _below(l) and l.level==0 and l.done("secret"):return "Тайник · руки каменщика"
			return "Первый ярус · рычаг у ниши"
		if cuts==0:return "Первый ярус · две борозды"
		return "Борозда у рычага" if cuts==1 else "Борозда у сундука"
	if not _last(l):return "Спустись в Палату ключника"
	if not l.done("boss"):return "Одолей стража глубин"
	return "Край Тёмного Алтаря"

func target(s)->Vector2:
	return s.g.wild.center(0)+(s.g.locals.DOOR if vow<0 else s.g.locals.DEPTH)

func route(l)->String:
	if l.g.in_city:return "quarter"
	if l.w.active:return "door" if vow<0 else "depth"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=0 or l.vault:return "exit"
	if l.kind=="city":return "temple" if vow<0 else "dungeon"
	if vow<0:return CLOTH if l.kind=="temple" else "exit"
	if not _below(l):return "exit"
	if cuts==3:
		if _last(l):return ALTAR if l.done("boss") else "boss"
		return "down"
	if l.level!=0:return "exit"
	if vow==0:return NICHE if l.done("secret") else "secret"
	if cuts==0 and wolf(l.g.saga)==1:return HIGH
	return HIGH if cuts==1 else LOW

func _remove(l,key:String):
	if l.sites.has(key):l.g.saga.field.cup._clear(l,key)

func _stand(l,key:String,title:String,at:Vector2,obj:Mesh):
	l.g.saga.field.cup._prop(l,key,title,at,Vector2.ZERO,obj)

func _actor(l,who:String,p:Vector2):
	if not l.root.has_node("Lilim34_actor"):
		var visitor=l.g.castbook.spawn(l.root,who,p)
		visitor.name="Lilim34_actor"
		visitor.rotation.y=-.5 if p.x>0 else .5

func install(l):
	if not l.active or l.region!=0 or (l.kind!="temple" and not _below(l)):return
	var s=l.g.saga
	var done:int=s.field.choice.get(25,-1)
	var active:=_live(s)
	if not active and done<0 and not (s.current()==25 or l.sites.has(CLOTH)):return
	var seen:=active and vow>=0 and cuts==3
	# Refresh only the few spots in this room. Markers are freshly measured
	# against the current stairs and traps, including repeat layouts.
	for key in [CLOTH,NICHE,LOW,HIGH,ALTAR,ASH]:_remove(l,key)
	if l.root.has_node("Lilim34_actor"):l.root.get_node("Lilim34_actor").free()
	if l.root.has_node("Lilim34_mason"):l.root.get_node("Lilim34_mason").free()
	if not active and done<0:return
	if l.kind=="temple":
		if done>=0:
			_stand(l,ASH,TITLES[done],Vector2(3.36,-1.39),Relief.new().altar(done,2))
		elif vow<0:
			_stand(l,CLOTH,"Обожжённая ткань",Vector2(3.36,-1.39),Relief.new().cloth(0))
			_actor(l,"Грым",Vector2(4.52,-1.52))
		return
	if _last(l):
		if not l.done("boss") or (not seen and done<0):return
		var p:Vector2=s.fittings.position_at(l,l.sites.boss.pos)
		_stand(l,ALTAR,"Край Алтаря" if done<0 else TITLES[done],p,Relief.new().altar(done,beat))
		if done<0:_actor(l,"Лилим",s.fittings.position_at(l,l.sites.boss.pos))
		return
	if l.level>0 or not active or seen or vow<0:return
	if vow==0:
		var p:Vector2=l.sites.relic.pos
		# Behind the same grate as the reliquary. Neither touching nor
		# opening the reliquary can sign a first aid task.
		p+=Vector2(0,1.82)
		_stand(l,NICHE,"Руки каменщика",p,Relief.new().cloth(1+tension))
		var mason:=Mason.new()
		l.root.add_child(mason)
		mason.arrange(l,p,tension)
	else:
		if not (cuts&1):_stand(l,LOW,"Низкая борозда",s.fittings.position_at(l,l.sites.chest.pos),Relief.new().groove(false))
		if not (cuts&2):_stand(l,HIGH,"Высокая борозда",s.fittings.position_at(l,l.sites.secret.pos),Relief.new().groove(true))

func here(l,key:String)->bool:
	if not _live(l.g.saga) or not l.active or l.region!=0 or not l.near(key) or l.danger():return false
	if key==CLOTH:return l.kind=="temple" and vow<0
	if not _below(l) or vow<0:return false
	if key==ALTAR:return _last(l) and cuts==3 and l.done("boss")
	if l.level!=0 or cuts==3:return false
	if key==NICHE:return vow==0 and l.done("secret")
	return vow==1 and ((key==LOW and not (cuts&1)) or (key==HIGH and not (cuts&2)))

func _site(l)->String:
	for key in [CLOTH,NICHE,LOW,HIGH,ALTAR]:
		if here(l,key):return key
	return ""

func use(l,key:String):
	if not l.near(key):return
	var s=l.g.saga
	if s.field.choice.has(25):
		l.g.note(LORE[s.field.choice[25]],6.)
		return
	if not here(l,key):
		l.g.note(hint(s),3.)
		return
	s.field.note=""
	s.open()

func _leave(s):
	var g=s.g
	install(g.locals)
	g.save_game()
	g.panel("")
	g.note(hint(s),3.)

func _finish(s):
	var l=s.g.locals
	s.field.choice[25]=vow
	s.trace_count=s.trace_needed()
	s.decision=vow
	s.field.reset()
	s._resolve()
	install(l)

func act(s,a:String):
	var l=s.g.locals
	if a=="map":
		s.field.briar.preview(s)
		return
	if a=="battle" and vow<0:
		s.field.reset()
		install(l)
		s.g.save_game()
		return
	var key:=_site(l)
	if key=="":return
	s.field.note=""
	match key:
		CLOTH:
			if a not in ["heal","trace"]:return
			var n:=int(a=="trace")
			if s.decision not in [-1,n]:return
			vow=n
			s.g.emit_event("talk",0,"Грым")
			_leave(s)
		NICHE:
			if a=="pull":tension=mini(4,tension+1)
			elif a=="ease":tension=maxi(0,tension-1)
			elif a=="bind":
				if tension!=pressure(s):
					s.field.note="Бинт сползает с запястья." if tension<pressure(s) else "Пальцы холодные. Ослабь повязку."
					return
				cuts=3
				_leave(s)
				return
			else:return
			install(l)
			s.g.save_game()
		LOW,HIGH:
			if a not in ["above","below"]:return
			if (a=="above")!=(key==HIGH):
				s.field.note="Гарь осталась на другой стороне. Переложи мерную нить."
				return
			var n:=int(key==HIGH)
			if cuts==0:first=n
			cuts|=1<<n
			_leave(s)
		ALTAR:
			if beat==2:
				if a=="lift":_finish(s)
				return
			if a=="left":knot=posmod(knot-1,6)
			elif a=="right":knot=posmod(knot+1,6)
			elif a=="hook":
				if knot!=slot(s,beat):
					s.field.note="Хлыст выбил крюк. Ищи просвет у золотой скобы."
					return
				beat+=1
				install(l)
			else:return
			s.g.save_game()

func button(h,m:Vector2,k:String,txt:String,x:int,w:int,y:=282):
	h.button("saga_field_"+k,txt,m+Vector2(x,y),w,true,66)

func _dial(h,s,m:Vector2):
	var c:=m+Vector2(0,163)
	var safe:=slot(s,beat)
	h.draw_circle(c,55.,Color("142730"))
	h.draw_circle(c,50.,Color("948369"),false,2.,true)
	for j in 6:
		var a:=Vector2.UP.rotated(TAU*j/6.)
		h.gem(c+a*51.,12. if j==safe else 7.,h.GOLD if j==safe else h.IVORY)
		if j==knot:
			h.draw_line(c,c+a*45.,Color("82dabc"),6.,true)
			h.gem(c+a*51.,5.,Color("19453a"))
	h.gem(c,8.,Color("8ef2ce"))
	s.reader._fit(h,"Крюк %d/2"%(beat+1),c.x-163,c.y,153,h.GOLD,h.BODY,21)
	s.reader._fit(h,"Выемка %d"%(safe+1),c.x+163,c.y,153,h.GOLD,h.BODY,21)
	button(h,m,"left","Влево",-190,170)
	button(h,m,"hook","Зацепить",0,188)
	button(h,m,"right","Вправо",190,170)

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var text:=""
	var title:=hint(s)
	var clue:=""
	var area:=145
	var key:=_site(l)
	match key:
		CLOTH:
			text="Грым  ·  Оба хлыста легли поперёк полотна. Там ещё жив каменщик. Последний лоскут можно разрезать на бинты. Или снять им обе мерки, чтобы провести всех между ударами."
			if s.decision!=1:button(h,m,"heal","Разрезать на бинты",-148,280)
			if s.decision!=0:button(h,m,"trace","Сохранить мерку",148,280)
		NICHE:
			text="Каменщик  ·  Когда пальцы перестанут дрожать, помогу тебе у плиты. Раз за разом подтяни бинт до белой кромки. Сможешь подвести под неё палец?"
			area=121
			for j in 4:
				var box:=Rect2(m+Vector2(-172+j*87,205),Vector2(78,14))
				h.draw_rect(box,Color("69cdae") if tension>j else Color("5a5654"))
				if j+1==pressure(s):h.draw_rect(box.grow(4),h.IVORY,false,3.)
			button(h,m,"ease","Ослабить",-190,172)
			button(h,m,"bind","Завязать",0,182)
			button(h,m,"pull","Подтянуть",190,172)
		LOW,HIGH:
			title="Хлыст над плитой" if key==HIGH else "Хлыст у пола"
			text="Крошка осталась на верхней кромке. Хлыст прошёл над петлёй. Приложи нить со стороны обугленного следа." if key==HIGH else "Верх прохладный. На изнанке камня полоска гари. Протяни нить по ходу удара."
			clue="Грым  ·  Меряй обе борозды в любом порядке." if not cuts else "Для второй мерки переверни полотно."
			button(h,m,"above","Поверх",-146,272)
			button(h,m,"below","Под кромкой",146,272)
		ALTAR:
			if beat==2:
				text="Каменщик зажал хлысты перевязанной ладонью. «Снимай плиту! Я держу». В просвете видна кромка осколка." if vow==0 else "Мерка натянулась. Хлысты сомкнулись на обманном узле. Из-под плиты тянется зелёный свет."
				button(h,m,"lift","Подхватить осколок",0,425)
			else:
				title="Лилим · второй хлыст" if beat else "Лилим · первый хлыст"
				area=38
				text="Подведи крюк к золотой скобе."
				_dial(h,s,m)
		_:
			if vow<0:
				text="Грым оставил записку у храмовых свечей в Ясном городе. Возьми обожжённый лоскут до спуска. Хранитель ждёт в глубине колодцев."
				button(h,m,"battle","Прямой путь",190,194,414)
			elif cuts!=3:
				text="В Дозорной цистерне найди рычаг и открой тайник. Каменщик жив. Отдай ему бинты, не трогая реликвию." if vow==0 else "В Дозорной цистерне найди две борозды, возле сундука и у рычага. Прикладывай к ним лоскут. За решётку идти не придётся."
				if s.traces.get(24)==0:clue="Таали отдала тугую тесьму от волчьей повязки."
				elif s.traces.get(24)==1:clue="У рычага тот же след, что и у выхода из норы."
				elif wolf(s)==0:clue="У костра Таали укрепила лоскут двойным швом."
				elif wolf(s)==1:clue="Зубцы у рычага похожи на ловушку волчонка."
			else:
				text="Спустись на второй ярус Ясного города. Убедись, что хранитель повержен. Лилим удерживает плиту на двух хлыстах. Осмотри её, когда закончится бой."
	s.reader._fit(h,title,m.x,p.y+37,600,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,text,p+Vector2(40,62),578,area)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+220,594,Color("8aebcd"),h.BODY,20)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+353,602,h.GOLD,h.BODY,20)
	h.button("saga_field_resume","К герою",m+Vector2(-188,414),191,false,66)
	if s.g.wild.active and not s.g.wild.danger():button(h,m,"map","К цели",0,162,414)

# Keep the district's actual mason outfit, rig and face without advancing
# the resident rotation. Both cuffs follow the forearms, even when breathing.
class Mason extends "res://folk/npc.gd":
	func arrange(l,p:Vector2,pressure:int):
		name="Lilim34_mason"
		position=Vector3(p.x,0,p.y-.67)
		role="citizen"
		var model:=preload("res://folk/mason.glb").instantiate()
		add_child(model)
		_rig=model.find_child("Skeleton3D",true,false)
		_attire24=model.find_child("Attire",true,false)
		_look24="mason"
		refit_sculpt24()
		for bone in BONES:_bones.append(_rig.find_bone(bone))
		var wrap:=Relief.new().cuff(pressure)
		for wrist in ["handR","handL"]:
			var strap:=BoneAttachment3D.new()
			_rig.add_child(strap)
			strap.bone_name=wrist
			var bandage:=MeshInstance3D.new()
			bandage.mesh=wrap
			bandage.material_override=l.hollows._material
			bandage.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			strap.add_child(bandage)
		_pose()

	func _pose():
		super._pose()
		var breath:=sin(2.3*_time)
		_rot(1,.136+breath*.013)
		_rot(2,.284+.094*breath,.147*sin(_time))
		_rot(3,-.41)
		_rot(4,-.86+.036*breath)
		_rot(5,-.4)
		_rot(6,-.88-.048*breath)

class Relief extends "res://wild/places/atelier.gd":
	func cuff(n:int)->Mesh:
		rod(Vector3(0,-.118,.052),Vector3(0,-.24,.101),.076,ROSE,CLOTH,10)
		for j in n:
			var p:=Vector3(0,-.12-.033*j,.049+.014*j)
			rod(p,p+Vector3(0,-.031,.013),.082,IVORY,CLOTH,10)
		return finish()

	func cloth(n:int)->Mesh:
		rng.seed=3425
		for x in [-.48,.48]:
			for z in [-.28,.28]:
				box(x,.36,z,.086,.71,.083,BEAM,WOOD)
				box(x,.174,z,.104,.092,.106,BRASS,METAL)
		for j in 4:box(0,.685,(j-1.5)*.196,1.216,.09,.187,vary(OAK),WOOD)
		box(0,.758,0,1.13,.045,.685,IVORY,CLOTH)
		if n:
			for j in 5-n:
				var x:=(j-1.5)*.185
				rod(Vector3(x,.862,.036),Vector3(x,.862,.279),.082,IVORY,CLOTH,10)
				rod(Vector3(x,.862,.277),Vector3(x,.862,.287),.038,BEAM,WOOD,10)
			band(.456,-.057,.831,.091,.086,BRASS,METAL,11)
			return finish()
		else:
			for side in [-1.,1.]:
				var z:float=side*.132
				for j in 8:
					var a:=Vector3(-.5+j*.12,.781,z+.067*sin(j*1.75))
					var b:=Vector3(a.x+.12,.781,z+.067*sin((j+1)*1.75))
					rod(a,b,.036,SOOT,CLOTH)
					rod(a+Vector3.UP*.023,b+Vector3.UP*.023,.013,ROSE,CLOTH)
			lantern(.53,-.275,.772,.59)
		return finish()

	func groove(high:bool)->Mesh:
		rng.seed=3426
		for j in 4:
			var h:=.762 if high else .288
			var x:=(j-1.5)*.272
			box(x,h*.5,0,.261,h,.564,vary(STONE_GREY))
			box(x,h+.024,0,.258,.054,.564,SOOT)
			var y:=h+.063 if high else .103
			rod(Vector3(x-.126,y,.282),Vector3(x+.126,y,.282),.053,FIRE,LIGHT,6)
			box(x,h+.09,-.19,.034,.064,.126,BRASS,METAL)
		return finish()

	func altar(done:int,n:int)->Mesh:
		rng.seed=3427
		for j in 3:band(0,0,.11+j*.155,.666-.038*j,.15,vary(STONE_GREY),STONE,9)
		band(0,0,.541,.542,.077,BRONZE,METAL,12)
		for j in 9:
			var a:=j*TAU/9.
			jewel(.519*cos(a),.64,.519*sin(a),.06,BRASS)
		if done<0:
			rod(Vector3(0,.569,0),Vector3(-.066,.968,0),.192,WATER_BLUE,GLASS,6,.073)
			rod(Vector3(-.066,.968,0),Vector3(-.036,1.07,.021),.073,IVORY,LIGHT,6,.015)
		for j in 2:
			var sign:=(j*2.-1.)
			var lifted:=n<=j and done<0
			for k in 12:
				var pts:=[]
				for step in [k,k+1]:
					var u:=float(step)/12.
					var arch:=sin(PI*u)*(.41 if lifted else .02)
					pts.append(Vector3((u-.5)*1.1,.659+arch,sign*(.206+.081*sin(u*TAU))))
				rod(pts[0],pts[1],.035,ROSE if lifted else BEAM,CLOTH,6)
			if done==0:box(.15,.698,sign*.206,.21,.11,.184,IVORY,CLOTH)
			elif done==1:band(.15,sign*.206,.724,.129,.084,SOOT,CLOTH)
		return finish()
