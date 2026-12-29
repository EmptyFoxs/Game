extends RefCounted

# The ordinary encounter (seal, lid, manifest, delivery) stays intact.
# Only the two journeys to the closed crates live in the witness ledger.
const DEPOT=212
const FAIR=213
const KEYS=[DEPOT,FAIR]
const TITLE={DEPOT:"Груз из разрыва",FAIR:"Ящик без номера"}
const AFTER={
	DEPOT:["Ночная разгрузка","Место для аптекаря"],
	FAIR:["Возчик без конвоя","Засада у лотка"]}
const LORE={
	DEPOT:["На рельсы встала вторая тележка. Двое грузчиков получили работу до зимы, а аптекарю пришлось отдать свой стол.","Грузчики ушли на рынок за подённой работой. В сухой нише подвала аптекарь уже толчёт кору от жара."],
	FAIR:["У возчика красная полоса на запястье. Он везёт мешок с корой и сам держит вожжи.","Кривой гвоздь на днище вывел дозор к боковому спуску. У прилавка остался стражник в ожидании второй подводы."]}
const SPOKEN="У стола мне слышно каждое слово. «Пустите аптекаря», «Нам нечего есть». Кого мне оставить?"
const CART=32
const RUN=48
const LOAD=128
const CELLAR=Vector2(-1.38,3.36)
const COFFERS=[Vector2(-1.49,.05),Vector2(1.42,.05)]
const BOOTH=Vector2(-2.59,1.78)
const FOLK=preload("res://folk/npc.gd")
const Job=preload("res://saga/night34.gd")
const NUM=["I","II","III"]

static func kept(s)->int:return s.field.choice.get(48,-1)
static func rail(s)->float:return 1.27 if kept(s)==0 else -1.38
static func first(s)->int:return int(kept(s)==1)
static func package(s)->int:return posmod(kept(s)+1,3)
static func scratch(s)->int:return 1 if s.traces.get(48)==1 else 2
static func sample(s,i:int)->int:
	var d:=posmod(i-package(s),3)
	return 3 if d==0 else scratch(s) if d==1 else 3-scratch(s)

static func echo(s)->String:
	var msg:="Ночью стучали колёса. Лена спустилась по рельсам." if s.witness.history[DEPOT][2]==0 else "Лена взяла в подвале тёплый настой для птенцов."
	if s.traces.get(53)==0:msg+=" Возчик её подвёз."
	if s.traces.get(53)==1:msg+=" Дозор перекрыл спуск."
	return msg

static func phase(w)->int:
	var n:int=w.progress.get(DEPOT,0)
	return n if (n>=CART and n<=CART+RUN) or (n>=LOAD and n<=LOAD+4) else 0

static func at(w,s)->Vector2:
	var n:=phase(w)
	if n==0:return CELLAR
	if n>=LOAD:
		if n%2==0:return CELLAR
		return COFFERS[first(s)^int(n==LOAD+3)]
	return Vector2(rail(s),CELLAR.y-float(n-CART)*.065)

static func hint(w,s)->String:
	if s.tracing:return "На рынке найди ящик без номера. Сравни запах и след на днище."
	var n:=phase(w)
	if n==0:return "Подойди к ящикам Бэрримора в подвале. Попроси дать тележку или чехлы."
	if n>=LOAD:
		if n==LOAD+4:return "Вернись за ведомостью к Бэрримору."
		if n%2==0:return "У тележки возьми второй ящик."
		return "Неси чехол к "+("левой" if at(w,s).x<0. else "правой")+" нише. Подойди и нажми на неё."
	return "Зафиксируй тормоз у передней оси." if n==CART+RUN else "Стань со стороны выхода. Иди в сторону дальней стены, упираясь в тележку."

static func info(s)->String:
	match kept(s):
		0:return "Пол греет гнездо. Свободна правая колея. Левую нишу надо закрыть первой."
		1:return "Обмотки под током. Свободна левая колея. Правую нишу надо закрыть первой."
	return "Метки стёрты. Левая колея цела. Начни с левой ниши."

static func site(w,s,id:int,done:int)->Vector2:
	if id==FAIR:return BOOTH
	if done>=0:return Vector2(rail(s),.24) if done==0 else CELLAR
	return at(w,s)

static func decorate(w,l,node:Node3D,id:int,done:int):
	var s=l.g.saga
	if id==FAIR:
		var role:="guard" if done==1 else "merchant"
		var person=FOLK.new()
		person.name="Watch" if done==1 else "Driver"
		node.add_child(person)
		person.setup(role)
		person.position=Vector3(-.34,0,-1.13)
		person.rotation.y=.8
		return
	var spirit=l.g.castbook.spawn(node,"Бэрримор",Vector2(-2.26,1.29))
	spirit.name="Keeper"
	spirit.scale=Vector3.ONE*.74
	var works:=MeshInstance3D.new()
	works.name="Platform"
	works.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	works.material_override=l.streets._material._material
	works.mesh=Art.new().platform(s,phase(w),done)
	node.add_child(works)
	if done!=-1:
		for i in (2 if done==0 else 1):
			var hand=FOLK.new()
			hand.name="Porter"+str(i) if done==0 else "Herbalist"
			node.add_child(hand)
			hand.setup("smith" if done==0 else "priest")
			hand.position=Vector3(1.5-i*3.,0.,2.09)
			hand.rotation.y=-.66+i*1.3
	secure(l,node,phase(w) if done<0 else 0)
	node.set_meta("last53",l._pos())

static func secure(l,node:MeshInstance3D,n:int):
	node.get_node("Platform").position=-node.position
	node.get_node("Keeper").position=Vector3(-2.26,0,1.29)-node.position
	var parcel:=node.get_node_or_null("Wrap") as MeshInstance3D
	if n not in [LOAD+1,LOAD+3]:
		if parcel:parcel.free()
		return
	if not parcel:
		parcel=MeshInstance3D.new()
		parcel.name="Wrap"
		parcel.mesh=Art.new().cover(n)
		parcel.material_override=node.material_override
		parcel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(parcel)
	parcel.position=l.g.floor_pos(l._pos(),1.27)-node.position

static func update(w,s,n:int):
	var l=s.g.locals
	w.progress[DEPOT]=n
	var d:Dictionary=l.sites[w.SITE]
	var p:=at(w,s)
	var node:MeshInstance3D=d.node
	if l.target==w.SITE:l.stop()
	d.pos=p
	node.position=s.g.floor_pos(p)
	node.mesh=Art.new().exhibit(DEPOT,n,-1)
	node.get_node("Platform").mesh=Art.new().platform(s,n,-1)
	secure(l,node,n)
	node.set_meta("last53",l._pos())
	d.title=label(w,DEPOT)
	s.g.panel("")
	s.g.note(hint(w,s),5.)
	s.g.save_game()

static func label(w,id:int)->String:
	var n:=phase(w)
	if n==0 or id==FAIR:return TITLE[id]
	if n>=LOAD:
		if n==LOAD+4:return "Ведомость Дурина"
		return "Приёмный лоток" if n%2 else "Второй чехол"
	return "Тормоз тележки" if n==CART+RUN else "Тележка на рельсах"

# Advance by actual measured travel, never wall-clock time. The guiding
# stick may be released at any point. Save every notch passed on the rail.
static func tick(l,p:Vector2):
	var s=l.g.saga
	var w=s.witness
	if not l.sites.has(w.SITE) or l.sites[w.SITE].case_id!=DEPOT:return
	var d:Dictionary=l.sites[w.SITE]
	if d.result!=-1:return
	var n:=phase(w)
	var node:MeshInstance3D=d.node
	if n in [LOAD+1,LOAD+3]:
		var wrap:=node.get_node_or_null("Wrap") as MeshInstance3D
		if wrap:wrap.position=l.g.floor_pos(p,1.27)-node.position
		return
	var last:Vector2=node.get_meta("last53",p)
	node.set_meta("last53",p)
	if n<CART or n>=CART+RUN or not s.active or s.tracing or s.receipt or s.main_count or l.g.hp<=0.:return
	if not l.target.is_empty() or l.g.state=="dodge":return
	var gap:Vector2=p-d.pos
	var moved:=last.y-p.y
	if gap.y<-.05 or gap.y>1.04 or absf(gap.x)>.63 or moved<=0. or moved>.28:return
	var phase_m:float=node.get_meta("push53",0.)+moved
	var steps:=floori(phase_m/.065)
	node.set_meta("push53",phase_m-steps*.065)
	if steps==0:return
	var next:=mini(CART+RUN,n+steps)
	w.progress[DEPOT]=next
	var point:=at(w,s)
	d.pos=point
	node.position=l.g.floor_pos(point)
	node.get_node("Platform").position=-node.position
	node.get_node("Keeper").position=Vector3(-2.26,0,1.29)-node.position
	if next==CART+RUN:
		d.title=label(w,DEPOT)
		l.g.note("Упор  ·  нажми на тормоз тележки",4.)
	if next==CART+RUN or (n-CART)/12!=(next-CART)/12:l.g.save_game()

static func act(w,s,cmd:String):
	if not w.here(s) or s.g.hp<=0.:return
	w.notice=""
	if s.tracing:
		var k:int=w.progress.get(FAIR,0)&63
		if cmd in ["scent","print"]:
			k|=7 if cmd=="scent" else 56
			w.progress[FAIR]=k
			s.g.save_game()
		elif cmd in ["0","1","2"]:
			if k!=63:w.notice="Одного признака мало. Проверь и стружку, и дно."
			elif int(cmd)!=package(s):w.notice="Улики расходятся. Нужны смола и след квадратного гвоздя."
			else:Job.close(w,s,0)
		return
	var n:=phase(w)
	if n==0:
		if cmd=="rail":update(w,s,CART)
		elif cmd=="wrap":update(w,s,LOAD+1)
	elif cmd=="back":update(w,s,0)
	elif cmd=="brake" and n<=CART+RUN:
		if n==CART+RUN:Job.close(w,s,0)
		else:w.notice="Колёса ещё не у стены. Встань за тележкой."
	elif cmd=="stow" and n in [LOAD+1,LOAD+3]:
		if s.g.locals.near(w.SITE,1.55):update(w,s,n+1)
		else:w.notice="Подойди к лотку ближе."
	elif cmd=="lift" and n==LOAD+2:update(w,s,n+1)
	elif cmd=="sign" and n==LOAD+4:Job.close(w,s,1)

static func market(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var k:int=w.progress.get(FAIR,0)&63
	var r=s.reader
	r._fit(h,"Ящик без номера",m.x,m.y+38,592,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Возчик  ·  Меня уже записали в воры. Там смола да след от гвоздя с квадратной шляпкой. У двух других только одна примета.",p+Vector2(35,68),588,103)
	for i in 3:
		var x:=(i-1)*196
		var signs:=sample(s,i)
		var scent:="Смола" if signs&1 else "Мята"
		var print53:="Квадрат" if signs&2 else "Круг"
		h.words(scent if k&7 else "?",m+Vector2(x,188),22,r.JADE)
		h.words(print53 if k&56 else "?",m+Vector2(x,222),22,h.IVORY)
		w.button(h,m,str(i),"Ящик "+NUM[i],x,284,179)
	w.button(h,m,"scent","Потереть щепку",-147,369,278)
	w.button(h,m,"print","Снять оттиск",147,369,278)
	r._fit(h,w.notice if not w.notice.is_empty() else "Сравни оба следа и укажи один ящик.",m.x,m.y+434,592,h.GOLD,h.BODY,20)

static func draw(w,h,s,p:Vector2):
	if s.tracing:
		market(w,h,s,p)
		return
	var m:=p+Vector2(329,0)
	var n:=phase(w)
	var r=s.reader
	r._fit(h,label(w,DEPOT),m.x,m.y+38,590,h.GOLD,h.TITLE,32)
	if n==0:
		r._paragraph(h,SPOKEN,p+Vector2(32,67),594,94)
		r._paragraph(h,"Рельсы оставят работу грузчикам. Ручная разгрузка освободит место для аптекаря.",p+Vector2(32,171),594,78)
		w.button(h,m,"rail","Катить по рельсам",-147,296,282)
		w.button(h,m,"wrap","Взять в чехле",147,296,274)
		r._paragraph(h,info(s),p+Vector2(32,354),594,85)
	else:
		r._paragraph(h,hint(w,s),p+Vector2(37,69),584,98)
		r._paragraph(h,info(s),p+Vector2(37,166),584,82)
		var cmd:="brake"
		var action:="Зажать тормоз"
		var fill:=float(n-CART)/float(RUN)
		if n>=LOAD:
			cmd="sign" if n==LOAD+4 else "stow" if n%2 else "lift"
			action="Забрать лист" if cmd=="sign" else "Уложить" if cmd=="stow" else "Взять второй"
			fill=float(n-LOAD)*.25
		h.draw_rect(Rect2(m+Vector2(-251,268),Vector2(502,14)),Color("4d4641"))
		h.draw_rect(Rect2(m+Vector2(-251,268),Vector2(502*fill,14)),r.JADE)
		w.button(h,m,"back","Сменить способ",-147,350,272)
		w.button(h,m,cmd,action,147,350,275,true)
		r._fit(h,w.notice if not w.notice.is_empty() else "Закрой книгу, чтобы вернуться к грузу.",m.x,m.y+426,598,h.GOLD,h.BODY,20)


class Art extends "res://wild/places/atelier.gd":
	func crate(x:float,z:float,y:float,style:int,side:=1.):
		var t:=start(Vector3(x,y,z),0.,side)
		var wood:=BEAM if style==0 else OAK
		var trim53:=BRONZE if style!=2 else IRON
		for row in 4:
			box(0.,.095+row*.152,0.,1.03,.138,.739,vary(wood),WOOD)
			box((row-1.5)*.249,.647,0.,.232,.054,.733,vary(wood),WOOD)
		for i in S:
			box(.392*i,.687,0,.081,.04,.798,trim53,METAL)
			for j in S:
				box(.392*i,.356,.389*j,.081,.703,.048,trim53,METAL)
				for height in [.105,.586]:
					var p:=Vector3(.392*i,height,.411*j)
					rod(p,p+Vector3(0,0,.018*j),.024,BRASS,METAL,6)
		box(.0,.37,.382,.329,.26,.024,IVORY,CLOTH)
		for k in style+1:box(.061*(k-style*.5),.38,.4,.03,.131,.018,SOOT,WOOD)
		band(0,.18,.671,.121,.033,ROSE,CLOTH,10)
		frame=t

	func cover(n:int):
		box(0,.0,.0,.549,.407,.328,PINE if n==129 else ROSE,CLOTH)
		for i in S:
			box(.173*i,.0,.0,.047,.433,.346,BRONZE,METAL)
			box(.173*i,.053,.178,.084,.095,.037,BRASS,METAL)
		return finish()

	func exhibit(id:int,n:int,done:int):
		rng.seed=5331
		if id==213:
			if done==0:
				barrel(0,0,0,.78)
				crate(-.24,.26,.0,1,.56)
			else:
				for i in 3:crate((i-1)*.68,0,.011,i,.603)
				if done==1:
					for i in S:rod(Vector3(.674*i,0,.315),Vector3(.674*i,1.22,.315),.042,BRONZE,METAL)
					rod(Vector3(-.674,1.15,.315),Vector3(.674,1.15,.315),.051,ROSE,CLOTH)
		elif done==1:
			for i in S:
				for j in S:box(.512*i,.395,.261*j,.077,.79,.081,BEAM,WOOD)
			box(0,.835,0,1.311,.115,.788,OAK,WOOD)
			for i in 4:
				var x:=(i-1.5)*.281
				ring(x,0,.894,.123,1.107,.115,PINE if i%2 else ROSE,GLASS,12)
				ring(x,0,1.107,.115,1.19,.046,WATER_BLUE,GLASS,12)
				band(x,0,1.19,.047,.04,BRONZE,METAL,8)
		elif n>=128:
			if n%2:
				for i in S:
					rod(Vector3(.421*i,.09,0),Vector3(.421*i,.648,0),.035,BRASS,METAL,8)
					rod(Vector3(.421*i,.648,0),Vector3(.26*i,.516,0),.031,IVORY,CLOTH)
			elif n==130:crate(0.,0.,0.,2,.73)
			else:
				box(0,.052,0,.71,.091,.579,BEAM,WOOD)
				box(0,.109,0,.483,.03,.498,IVORY,CLOTH)
				for j in 6:box(0,.126,(j-2.5)*.059,.33,.008,.015,SOOT,WOOD)
		else:
			for x in S:
				for z in S:
					var center:=Vector3(.443*x,.2,.298*z)
					rod(center-Vector3.RIGHT*.074,center+Vector3.RIGHT*.074,.15,IRON,METAL,11)
					rod(center,center+Vector3.RIGHT*.115*x,.074,BRASS,METAL,9)
				rod(Vector3(.425*x,.315,.303),Vector3(.425*x,.73,.643),.043,IRON,METAL)
			rod(Vector3(-.474,.73,.643),Vector3(.474,.73,.643),.058,BRASS,METAL,8)
			box(0,.335,0,1.167,.114,1.,OAK,WOOD)
			crate(0.,0.,.402,2,.926)
			if done==0:crate(-.089,.094,1.053,1,.58)
		return finish()

	func platform(s,n:int,done:int):
		rng.seed=215
		if done==0 or (done==-1 and n<=80):
			var x:=1.27 if s.field.choice.get(48)==0 else -1.38
			for i in 10:box(x,.012,.12+.382*i,1.22,.024,.139,vary(BEAM),WOOD)
			for side in S:
				box(x+side*.438,.051,1.936,.078,.064,3.98,IRON,METAL)
				box(x+side*.438,.129,-.04,.187,.219,.169,BRONZE,METAL)
			if done==0:
				crate(x,3.20,0.,0,.94)
				crate(x,2.16,0.,2,.71)
		else:
			for j in 2:
				var left:=j==0
				var color:=PINE if left==(s.field.choice.get(48)!=1) else ROSE
				var x:=-1.49 if left else 1.42
				box(x,.038,.05,1.068,.074,.85,BEAM,WOOD)
				box(x,.084,.05,.91,.022,.69,color,CLOTH)
				if done==1 or n==132 or (n>=130 and color==PINE):crate(x,.05,.097,j,.746)
			if n==129:crate(-1.38,3.36,.0,2,.706)
		return finish()
