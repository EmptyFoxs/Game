extends RefCounted

const DARK=Color("0e1720")
const TEXT=Color("f7ead1")
const ASH=Color("bbcad6")
const JADE=Color("85e5cf")
const ORANGE=Color("ffb07d")
const LOYAL=[JADE,ORANGE]
const Bear=preload("res://retinue/bear.gd")
const Actor=preload("res://actors/actor.gd")
var view:SubViewport

func close():
	if is_instance_valid(view):view.queue_free()
	view=null

# Portraits share the same rig and battle equipment. Redraw only on a change
# of companion, never keep seven scenes or a running preview in memory.
func preview(b):
	close()
	if DisplayServer.get_name()=="headless":return
	var m=b.g.retinue
	var i:int=b.picked
	view=SubViewport.new()
	view.size=Vector2i(572,434)
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	b.g.add_child(view)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("eae8ff")
	env.ambient_light_energy=.79
	view.world_3d.environment=env
	for j in 2:
		var sun:=DirectionalLight3D.new()
		view.add_child(sun)
		sun.rotation=Vector3(-.57,2.34 if j==0 else -.76,0.)
		sun.light_color=Color("ffedcc") if j==0 else JADE
		sun.light_energy=1.84
	var bear:bool=i==m.BEAR
	var actor:Variant=Bear.new() if bear else Actor.new()
	view.add_child(actor)
	if bear:actor.outfit(m.armor,b.g.shadow_mesh)
	else:
		actor.setup("archer" if i in [m.ARCHER,m.SHAMAN] else "knight")
		b.g.trail.ai.crests.dress(actor,m.ROLES[i],0,m.COLOR)
		actor.pose(.01,"idle",0.)
	b.dress(actor,i)
	var camera:=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.19 if bear else 2.92
	var pivot:=Vector3.UP*(.83 if bear else 1.16)
	camera.position=pivot+Vector3(3.2 if bear else 1.9,1.42,-4.)
	camera.look_at(pivot)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func _box(h,r:Rect2,c:Color):
	h.draw_colored_polygon(h.bevel(r,14),DARK.lerp(c,.036))
	h.rim(r,14,c.darkened(.36),c.darkened(.75))
	h.rim(r.grow(-5.),9,Color(c,.13),Color(c,.08))

func _fit(h,s:String,p:Vector2,w:int,px:int,c:Color,title:=false,align:=.5):
	h.game.retinue.ui.fit(h,s,p,w,px,c,title,align)

func _para(h,s:String,p:Vector2,w:float,c:Color,px:=21):
	var row:=""
	for word in s.split(" "):
		var next:=word if row.is_empty() else row+" "+word
		if h.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:
			h.words(row,p,px,c,h.BODY,0.)
			row=word
			p.y+=px+6
		else:row=next
	h.words(row,p,px,c,h.BODY,0.)

func _left(b,h,o:Vector2,c:Color):
	var m=b.g.retinue
	var i:int=b.picked
	_box(h,Rect2(o,Vector2(385,495)),c)
	var p:=o+Vector2(193,170)
	_fit(h,m.label(i),o+Vector2(193,35),345,40,TEXT,true)
	for j in range(10,0,-1):h.draw_circle(p,11.*j,Color(c,.021))
	h.draw_circle(p,109,Color(c,.34),false,1.35,true)
	h.draw_arc(p,114,.22,PI-.22,52,Color(c,.61),1.6,true)
	h.draw_arc(p,114,PI+.22,TAU-.22,52,Color(c,.61),1.6,true)
	if is_instance_valid(view):h.draw_texture_rect(view.get_texture(),Rect2(p-Vector2(143,108),Vector2(286,217)),false)
	else:m.ui._emblem(h,p,c,i==m.BEAR)
	h.button("bonds20:prev","‹",p-Vector2(151,0),62,false,68)
	h.button("bonds20:next","›",p+Vector2(151,0),62,false,68)
	var title:String="Красный медведь" if i==m.BEAR else m.TITLES[i]
	_fit(h,title+"   ·   "+str(i+1)+" / 7",o+Vector2(193,308),350,22,c)
	var status:String="В отряде" if m.active==i else ("В лагере" if m.owned(i) else ("У Эрика" if i==6 else "Есть след" if m.essence(i) else "Нет следа"))
	if b.away[i]>0:status="Ушёл"
	_fit(h,status,o+Vector2(28,349),157,21,TEXT,false,0.)
	_fit(h,"Уровень %d"%m.rank(i),o+Vector2(355,349),160,21,TEXT,false,1.)
	for j in 8:
		var q:=o+Vector2(84+31*j,385)
		h.gem(q,8,c.darkened(.45))
		h.gem(q,5,c if m.owned(i) and j<m.rank(i) else DARK)
	var label:="Призыв и приказы" if not m.owned(i) else "К спутнику"
	h.button("bonds20:retinue",label,o+Vector2(193,443),319,not m.owned(i),62)

func _orders(b,h,p:Vector2):
	var m=b.g.retinue
	var i:int=b.picked
	if not m.owned(i) or b.away[i]>0:
		_para(h,"Чтобы отдавать приказы, сначала верни спутника в отряд.",p+Vector2(0,43),715,ASH)
		return
	h.words("Боевой приказ",p+Vector2(0,25),35,TEXT,h.TITLE,0.)
	for j in 3:
		h.button("bonds20:order%d:%d"%[j,i],m.ORDERS[j],p+Vector2(114+245*j,101),222,m.active==i and m.order==j,65)
	_fit(h,m.order_help() if m.active==i else "Приказ сразу вызовет спутника в отряд.",p+Vector2(0,174),715,21,ASH,false,0.)
	h.draw_line(p+Vector2(0,217),p+Vector2(716,217),Color(JADE,.34),1.)
	h.words("Кого атаковать первым",p+Vector2(0,269),34,TEXT,h.TITLE,0.)
	for j in 3:
		h.button("bonds20:focus%d:%d"%[j,i],b.FOCUS[j],p+Vector2(114+245*j,341),222,b.focus[i]==j,65)
	_fit(h,b.DETAILS[b.focus[i]],p+Vector2(0,420),716,21,JADE,false,0.)

func _story(b,h,p:Vector2):
	var m=b.g.retinue
	var i:int=b.picked
	var data:Dictionary=b.tale(i)
	_fit(h,data.title,p+Vector2(0,20),718,38,TEXT,true,0.)
	if b.away[i]>0:
		_para(h,data.parting,p+Vector2(0,81),718,ORANGE)
		_para(h,"Собери ресурс в открытом мире или одолей главаря. Затем вернись сюда и протяни руку. Снаряжение и уровень останутся с другом.",p+Vector2(0,207),703,ASH)
		if b.away[i]==2:h.button("bonds20:mend:"+str(i),"Протянуть руку",p+Vector2(357,390),466,true,68)
		else:_fit(h,"Ждёт поступка",p+Vector2(358,389),700,34,TEXT,true)
		return
	if b.page=="break":
		_para(h,"Нарушишь слово, и спутник уйдёт. Он сохранит уровень, имя и снаряжение, но личное задание и эволюция сбросятся.",p+Vector2(0,91),705,ORANGE)
		_para(h,"Чтобы помириться, собери ресурс или победи главаря. После примирения можно выбрать другой путь.",p+Vector2(0,218),705,ASH)
		h.button("bonds20:stay","Сдержать слово",p+Vector2(179,392),345,true,64)
		h.button("bonds20:leave:"+str(i),"Нарушить слово",p+Vector2(545,392),337,false,64)
		return
	if b.route[i]<0:
		_para(h,data.story,p+Vector2(0,75),716,ASH)
		for j in 2:
			var a:Array=data.paths[j]
			var v:=p+Vector2(j*367,192)
			_box(h,Rect2(v,Vector2(351,251)),LOYAL[j])
			_fit(h,a[3],v+Vector2(176,31),325,30,LOYAL[j],true)
			_para(h,b.Tales.GOALS[a[1]]+" ×"+str(a[2]),v+Vector2(18,73),316,TEXT,18)
			_para(h,a[4],v+Vector2(18,130),316,ASH,18)
			if m.owned(i):h.button("bonds20:choose%d:%d"%[j,i],a[0],v+Vector2(176,208),313,false,60)
			else:_fit(h,a[0],v+Vector2(176,213),315,21,LOYAL[j])
		return
	var a:Array=b.path(i)
	var c:Color=LOYAL[b.route[i]]
	_para(h,a[5] if b.evolved(i) else data.story,p+Vector2(0,75),716,ASH)
	var stage:String="Эволюция" if b.evolved(i) else "Обещание"
	_fit(h,stage+"   ·   "+a[3],p+Vector2(0,201),720,34,c,true,0.)
	var goal:String=b.Tales.GOALS[a[1]]+"   %d / %d"%[b.steps[i],a[2]]
	if b.done(i) and not b.evolved(i):goal="Достигни 2-го уровня спутника. До него ещё %d опыта."%maxi(0,4-m.xp[i])
	if b.evolved(i):goal="Заряд   %d / %d"%[b.charge[i],b.interval(i)]
	_fit(h,goal,p+Vector2(0,248),714,23,TEXT,false,0.)
	var ratio:float=float(b.charge[i])/b.interval(i) if b.evolved(i) else float(b.steps[i])/b.goal(i)
	h.draw_rect(Rect2(p+Vector2(0,275),Vector2(716,7)),Color("334351"))
	if ratio>0.:h.grad(Rect2(p+Vector2(0,275),Vector2(716*ratio,7)),c.darkened(.33),c)
	var rule:="Каждый второй щит. " if b.route[i]==0 else "Каждое третье попадание. "
	_para(h,rule+a[4],p+Vector2(0,316),714,c)
	h.button("bonds20:break:"+str(i),"Нарушить слово…",p+Vector2(150,417),295,false,60)
	_para(h,"Приём ускоряет умения зверя и наёмника на 0,8 с.",p+Vector2(328,405),373,ASH,18)

func draw(b,h):
	var o:Vector2=((h.size-Vector2(1192,662))*.5).round()
	var m=b.g.retinue
	var i:int=b.picked
	var c:Color=LOYAL[b.route[i]] if b.route[i]>=0 else JADE
	h.grad(Rect2(Vector2.ZERO,h.size),DARK.lerp(c,.17),Color("090d15"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Узы",o+Vector2(0,33),50,TEXT,h.TITLE,0.)
	_fit(h,b.tale(i).temper,o+Vector2(138,35),323,21,c,false,0.)
	h.button("bonds20:story","История",o+Vector2(595,34),216,b.page!="orders",60)
	h.button("bonds20:orders","Приказы",o+Vector2(845,34),214,b.page=="orders",60)
	h.button("legacy20","Назад",o+Vector2(1089,34),198,false,60)
	_left(b,h,o+Vector2(0,94),c)
	_box(h,Rect2(o+Vector2(410,94),Vector2(782,495)),c.darkened(.34))
	var p:=o+Vector2(442,119)
	if b.page=="orders":_orders(b,h,p)
	else:_story(b,h,p)
	var hint:="Выбери одно обещание. Нарушишь слово, и спутник уйдёт. Для эволюции выполни задание и достигни 2-го уровня спутника."
	if b.page=="orders":hint="Приоритет хранится отдельно для каждого спутника. «Отбой» запрещает атаковать."
	elif b.route[i]==0:hint="Защитник покинет отряд после налёта на караван. Для щита прикажи «Охраняй»."
	elif b.route[i]==1:hint="Приказ «Фас» усилит атаки спутника, но во время боя он перестанет тебя прикрывать."
	if not m.owned(i):
		hint="Возьми оправу у Эрика в меню призыва за 8 серебра. После торгов у Олдеров она бесплатна." if i==6 else "Победи гнола этого вида. В меню призыва подними слугу за 20 маны за пределами города."
	elif b.away[i]>0:hint="Спутник ждёт примирения."
	if b.note!="":hint=b.note
	_fit(h,hint,o+Vector2(596,633),1175,21,TEXT if b.note!="" else ASH)
