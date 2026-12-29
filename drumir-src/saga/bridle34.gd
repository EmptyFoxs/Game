extends RefCounted
# 064. Each animal guards a different end of the same harness.
# Lures can be placed in either order. The other path needs movement
# on two sides of the bag. It has no timer and never moves the hero.
const Figure=preload("res://portraits/figure.gd")
const Menu=preload("res://saga/watch16.gd")
const STOPS=[Vector2(-5,13),Vector2(-16,8),Vector2(10,15)]
const LABELS=["Грым и вьюк","Упавшая сосна","Камень с выемкой"]
const TITLES=["Две миски у коряги","Старая упряжь"]
const LORE=[
	"Два следа идут рядом к Каменному лесу. Багира уступила гончей целую миску. На дне второй остался сухой лист из лекарской книги.",
	"На земле разрезанный ремень, в пряжке клочок шерсти. Пока Грым сушил записи, гончая принесла ему обратно ножны. Пума ждала на другом берегу."]
const SIDES=["Слева","Справа"]
# First bowl is for the hound unless the satchel is wrapped in cloth.
var way:=-1
var pins:=0
var side:=-1
var progress:=0

func reset():
	way=-1
	pins=0
	side=-1
	progress=0

func write(cfg):cfg.set_value("saga","bridle64",[way,pins,side,progress])

func read_save(s,cfg):
	reset()
	if s.current()!=64 or not s.field.step or s.receipt or not s.field.bits&1:return
	var a=cfg.get_value("saga","bridle64",[])
	if not a is Array or a.size()!=4:return
	for x in a:
		if not x is int:return
	if a[0]==0:
		if a[1] not in range(4) or (a[1] & (s.field.bits>>1))!=a[1] or a[2]!=-1 or a[3]!=0:return
	elif a[0]==1:
		if a[1]!=0 or a[2] not in [-1,0,1] or a[3] not in range(3) or (a[2]==-1 and a[3]):return
	else:return
	way=a[0]
	pins=a[1]
	side=a[2]
	progress=a[3]

func first(s)->int:return int(s.field.choice.get(63)==1)
func goal()->int:return 1+int(pins==1) if way==0 and pins!=3 else 0
func hint(s)->String:
	if way==1 and side>=0 and progress<2:return SIDES[side^progress]+" от вьюка  ·  натяни ремень пешком"
	if way==0 and pins!=3:return LABELS[goal()]+"  ·  оставь приманку"
	return "Вьюк Грыма  ·  Зелёный лес"

func echo(s)->String:
	var word:="Грым оставил зверям сушёное мясо." if s.field.choice[64]==0 else "Грым снял пряжку для Оксаны."
	if s.traces.get(64)==0:word+=" Уцелела страница с мазью."
	elif s.traces.get(64)==1:word+=" Тёмная вязь осталась под обложкой."
	return word

func begin(s):
	if s.g.wild.active:s.g.wild.refresh()
	s.g.note(hint(s),4.)

func anchor(s,j:int)->Vector2:
	var w=s.g.wild
	return w.objs.get(s.field.id(64,j),{}).get("pos",w.center(4)+STOPS[j])

func target(s)->Vector2:
	var p:=anchor(s,goal())
	if way==1 and side>=0 and progress<2:
		# Local +X is right on this fixed world view. Try the closest
		# clear pulling position on that flank when a rock blocks it.
		var w=s.g.wild
		for r:float in [2.35,1.86,1.44]:
			for dz:float in [.0,.55,-.55,1.1,-1.1]:
				var q:=p+Vector2(r*(1 if side^progress else -1),dz)
				if w.valid(q,.48) and w.data.land(q):return q
	return p

func tick(s,dt:float):
	var g=s.g
	var w=g.wild
	if dt<=0. or not w.active or g.page!="" or w.sail() or g.hp<=0.:return
	var prop:Dictionary=w.objs.get(s.field.id(64,0),{})
	if prop.is_empty() or not prop.node.visible or w.pos().distance_squared_to(prop.pos)>225.:return
	for child in prop.node.get_children():
		if child.has_method("animate"):child.animate(dt)
	var tug=prop.node.get_node_or_null("Tug")
	if tug==null:return
	tug.visible=way==1 and side>=0 and progress<2
	if not tug.visible:return
	var q:=target(s)
	tug.global_position=g.floor_pos(q)
	if g.stable.is_mounted() or g.move_dir.length_squared()<.02 or w.pos().distance_squared_to(q)>.54 or w.danger():return
	progress+=1
	tug.visible=false
	g.sound.play("step")
	g.ring(q,.86,Color("73c9b3"),.42)
	g.note("Пряжка вышла наполовину. Теперь зайди с другой стороны." if progress==1 else "Пряжка свободна. Подними вьюк.",4.)
	g.save_game()

func leave(s):
	s.g.panel("")
	s.g.wild.refresh()
	s.g.save_game()
	s.g.note(hint(s),4.)

func act(s,a:String):
	var f=s.field
	if a=="map":
		f.briar.preview(s)
		return
	if a=="battle" and way<0:
		f.reset()
		if s.g.wild.active:s.g.wild.refresh()
		s.g.save_game()
		return
	var j:int=f.nearby(s)
	if j<0 or not f.bits&(1<<j) or s.g.wild.danger():return
	f.note=""
	if j==0 and a=="again" and way>=0:
		reset()
		leave(s)
		return
	if j==0 and way<0 and a in ["feed","pull"]:
		way=int(a=="pull")
		if way==0:leave(s)
		else:s.g.save_game()
		return
	if j==0 and way==1 and side<0 and a in ["left","right"]:
		if int(a=="right")!=first(s):
			f.note="Ремень режет обложку. Начни у свободной лапы."
			return
		side=first(s)
		leave(s)
		return
	if way==0 and j>0 and a in ["meat","fish"]:
		if int(a=="fish")!=((j-1)^first(s)):
			f.note="Зверь пятится. Проверь след на коре."
			return
		pins|=1<<(j-1)
		leave(s)
		return
	if j==0 and a=="take" and (pins==3 or progress==2):
		f.choice[64]=way
		f.reset()
		s.count=s.needed()
		s._complete()
		s.g.wild.refresh()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var j:int=s.field.nearby(s)
	var words:="Грым ждёт у лесной тропы. Пума и гончая держат в зубах один вьюк. Ищи их на опушке возле Зелёного леса."
	if j>=0 and not s.g.wild.danger() and s.field.bits&(1<<j):
		if j==0 and way<0:
			words="Грым шепчет. «Слышишь, скулит? Я думал, Багира сцепилась с гончей. А у них обеих лапы в одной петле». Отвлеки зверей у разных кормушек или ослабь ремень сам."
			Menu.button(h,m,"feed","Развести по следу",-148,284)
			Menu.button(h,m,"pull","Снять петлю",148,284)
		elif j==0 and (progress==2 or pins==3):
			words="Гончая прижала лапой промокшую страницу. Грым уже зачерпывает воду шапкой. «Если там хоть одно имя цело, я дойду до этого леса»."
			if s.decision>=0:words+=" Мята успокоила Багиру."
			Menu.button(h,m,"take","Поднять записи",0,350)
		elif j==0 and way==1 and side<0:
			words=("Плащ затянут слева. Свободна правая лапа." if first(s) else "Железная скоба справа. Свободна левая лапа.")+" Выбери свободную сторону. Пройди пешком по обеим отметкам у вьюка."
			Menu.button(h,m,"left","Слева",-147,278)
			Menu.button(h,m,"right","Справа",147,278)
		elif way==0 and j>0:
			if pins&(1<<(j-1)):words="Миска пуста. У другой кормушки пока тихо."
			else:
				words=("На коре четыре круглые подушечки без когтей. Грым прячет рыбу от Багиры." if ((j-1)^first(s)) else "Отпечатки когтей, на ветке клок собачьей шерсти. Гончая учуяла мясо.")
				Menu.button(h,m,"meat","Мясо",-147,278)
				Menu.button(h,m,"fish","Рыба",147,278)
		else:words="Вернись к герою. "+hint(s)+"."
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,26)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,185)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+351,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-203,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if way<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif j==0:Menu.button(h,m,"again","Сменить способ",191,226,416,false)

func visible(s,item:Dictionary,done:int)->bool:
	var j:int=item.mark
	if j>0 and (done>=0 or way!=0):return false
	var rev:=hash([done,way,pins,first(s),progress])
	if item.get("revision")==rev:return true
	item.revision=rev
	var root:Node3D=item.node
	for child in root.get_children():child.free()
	item.title=TITLES[done] if done>=0 else LABELS[j]
	var part:=MeshInstance3D.new()
	root.add_child(part)
	part.name="Harness"
	part.material_override=s.g.wild.places._material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.mesh=Art.new().stand(j,done,progress)
	if done>=0:return true
	if j==0:
		var marker:=MeshInstance3D.new()
		marker.name="Tug"
		marker.material_override=part.material_override
		marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marker.mesh=Art.new().notch()
		marker.visible=false
		root.add_child(marker)
		var grym:=Figure.new()
		root.add_child(grym)
		grym.make("Грым")
		grym.position=Vector3(0.,0.,-1.11)
	for i in 2:
		var moved:bool=bool(pins&(1<<(i^first(s))))
		if (not moved and j==0) or (moved and j==1+(i^first(s))):
			var pet:=Figure.new()
			root.add_child(pet)
			pet.make("Багира" if i else "Белка")
			pet.position=Vector3(-1.15 if i else 1.15,0.,.17)
			pet.rotation.y=1.54 if i else -1.54
			pet.scale*=.72
	return true

class Art extends "res://craft24/geometry.gd":
	func notch()->Mesh:
		for i in 12:
			var a:=Vector3(.51,0.,0.).rotated(U,TAU*i/12.)
			var b:=a.rotated(U,TAU/12.)
			rod(a+U*.124,b+U*.124,.059,Color("e5bd67"),LIGHT,6)
		return finish()
	func stand(j:int,done:int,pulled:int)->Mesh:
		rng.seed=6404
		if done==0 or j>0:
			for n in (2 if done==0 else 1):
				var p:=Vector3(n*.56-.2,.14,.08)
				stone(p,Vector3(.29,.14,.28),BRONZE,METAL,10)
				stone(p+U*.09,Vector3(.245,.069,.233),IRON,METAL,10)
			if j>0:
				rod(Vector3(.37,0.,-.26),Vector3(.47,.76,-.33),.086,OAK,WOOD,8)
				ashlar(Vector3(.44,.64,-.31),Vector3(.22,.13,.042),.026,BRASS,METAL)
		else:
			if done<0:
				ashlar(Vector3(0.,.26,.1),Vector3(.39,.234,.311),.085,Color("8f532e"),CLOTH)
				ashlar(Vector3(0.,.49,.1),Vector3(.34,.036,.261),.024,IVORY,CLOTH)
			for i:float in S:
				var y:=.15 if done>=0 else .454-.12*pulled
				var p:=Vector3(.17*i,y,.158)
				stem([p,p+Vector3(.2*i,.21,.03),p+X*i*.56-U*.03],[.045,.035,.039],Color("ed8f43"),CLOTH,7)
				jewel(p.x,y+.08,p.z,.059,BRASS,METAL)
		return finish()
