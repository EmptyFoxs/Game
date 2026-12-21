extends RefCounted

const People=preload("res://residents/people.gd")
const Person=preload("res://residents/artisan.gd")
const Wards=preload("res://districts/wards.gd")
const Tales=preload("res://districts/chronicle.gd")
const INK=Color("0a111c")
const JADE=Color("94e2c2")
const MUTED=Color("c2d0d5")
var bench=preload("res://workshop/bench.gd").new()
var view:SubViewport
var u:=Vector2.ZERO

func close():
	if is_instance_valid(view):view.queue_free()
	view=null

# Reuse the exact costume. One transparent render on opening, no secondary
# camera or animated duplicate on subsequent frames or during exploration.
func visit(l):
	if not setup_view(l.g,People.tint(l.current)):return
	var actor:=Person.new()
	view.add_child(actor)
	actor.standing=l.g.repute17.mood(l.region(l.current))
	actor.prepare(l.current,l.costume,true)
	actor.rotation.y=.27

func setup_view(game,tint:Color)->bool:
	close()
	if DisplayServer.get_name()=="headless":return false
	view=SubViewport.new()
	view.size=Vector2i(394,452)
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	game.add_child(view)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e1e9fa")
	env.ambient_light_energy=.68
	view.world_3d.environment=env
	for lamp in [[Vector3(-.72,.6,0),1.25,Color("fff3db")],[Vector3(-.36,PI+.9,0),1.83,tint],[Vector3(-.22,-.87,0),.81,Color("d6ecff")]]:
		var light:=DirectionalLight3D.new()
		view.add_child(light)
		light.rotation=lamp[0]
		light.light_energy=lamp[1]
		light.light_color=lamp[2]
	var camera:=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=1.79
	camera.position=Vector3(0,1.66,5.)
	camera.look_at(Vector3(0,1.375,0))
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	return true

func _info(l)->Array:
	var id:int=l.current
	var owner:int=l.region(id)
	var row:Array=l.lines(id)
	var job:=People.job(id)
	var resident:=People.who(id)
	var city:Array=Wards.LIST[owner]
	if l.subject==1:
		var stops:=[]
		for key in People.ROUTES[job]:stops.append(People.STOP[key])
		var memory:String=preload("res://residents/voices.gd").MEMORIES[owner][id%4]
		return ["Чем занимаешься?",row[0]+" "+memory,["Где встретить меня","     ·     ".join(stops)]]
	if l.subject==2:
		return [city[0],l.g.politics.rumor(owner),["У ворот   ·   "+l.g.politics.clan(l.g.politics.owner(owner)),"Местная история   ·   "+Tales.PLACES[owner][0]]]
	if l.subject==3:return l.g.repute17.conversation(l)
	if l.ask:return ["Отложить просьбу?","Прогресс по текущей просьбе пропадёт. Мы сможем начать заново, когда ты вернёшься.",[l.task_name(id),l.location(id)]]
	if l.trust[id]==2:
		return ["Давние друзья",l.g.repute17.voice(id),["Обе просьбы выполнены","Репутация в городе   ·   %d"%l.g.life.reputation[owner]]]
	if l.active>=0 and id!=l.active:
		return [l.task_name(id),row[2 if not l.trust[id] else 6],["Сначала закончи другую просьбу",People.label(l.active)+"    ·    "+l.location(l.active)]]
	if id==l.active and l.ready():
		if l.remote:return [l.task_name(id),"Всё готово. Найди меня в нашем квартале и расскажи, как справился.",[resident+"    ·    "+l.location(id),l.reward(id)]]
		if not l.trust[id]:return ["Добрая весть","Спасибо, ты мне очень помог. Похоже, я могу доверить тебе дело посерьёзнее.",[l.task_name(id),l.reward(id)]]
		var payment:="Материалы остаются у тебя." if l.progress>=l.goal(id) else "Из сумки уйдёт %s × %d."%[l.g.gear.label(row[7]).to_lower(),row[8]]
		return ["Дело сделано",payment+" Выбирай подарок или передай его городу для ремонта стен и усиления гарнизона.",
			["Подарок   ·   "+l.g.life.Lore.GOODS[row[11]],"16 серебра    ·    +2 к репутации"]]
	var details:=[l.objective(id),l.reward(id)]
	if l.trust[id]==1:
		var owned:int=l.g.gear.stock(row[7])
		details=[l.objective(id),"Или принеси материалы   ·   %s   %d/%d"%[l.g.gear.label(row[7]),owned,row[8]]]
	return [l.task_name(id),row[2 if l.trust[id]==0 else 6],details]

func _portrait(h,l,tint:Color):
	var rect:=Rect2(u+Vector2(4,86),Vector2(383,510))
	bench._panel(h,rect,h.BRASS)
	var p:=rect.position+Vector2(191,191)
	h.grad(rect.grow(-10),Color(tint,.16),Color(tint,.01),true)
	for r in [153.,162.]:h.draw_circle(p,r,Color(tint,.32),false,1.,true)
	for n in 32:
		var d:=Vector2.from_angle(n*TAU/32.)
		h.draw_line(p+d*154.,p+d*(176. if n%4==0 else 162.),Color(tint,.44),1.5,true)
	if is_instance_valid(view):
		h.draw_texture_rect(view.get_texture(),Rect2(rect.position+Vector2(14,9),Vector2(355,407)),false)
	h.grad(Rect2(rect.position+Vector2(10,318),Vector2(363,98)),Color(INK,0.),INK,true)
	h.draw_rect(Rect2(rect.position+Vector2(10,416),Vector2(363,83)),INK)
	var id:int=l.current
	bench._fitted(h,People.who(id),p+Vector2(0,215),43,h.HIGHLIGHT,h.TITLE,317.)
	h.words(People.ROLES[People.job(id)],p+Vector2(0,257),23,h.IVORY)
	for sign_x in [-1,1]:
		var j:=int(sign_x>0)
		h.gem(p+Vector2(sign_x*114,288),8,h.BRASS)
		h.gem(p+Vector2(sign_x*114,288),6,tint if l.trust[id]>j else INK)
	var relation:String=["Незнакомка","Знакомая","Подруга"][l.trust[id]] if People.job(id) in [3,8,11] else l.LEVELS[l.trust[id]]
	h.words(relation,p+Vector2(0,288),20,tint)

func _paragraph(h,text:String,p:Vector2):
	var line:=""
	var lines:=[]
	for word in text.split(" ",false):
		var next:=line+" "+word if line!="" else word
		if h.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x>701:
			lines.append(line)
			line=word
		else:line=next
	lines.append(line)
	for i in lines.size():h.words(lines[i],p+Vector2(0,(i-(lines.size()-1)*.5)*31.),23,h.IVORY)

func paint(h,l):
	u=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050910dd"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	var id:int=l.current
	var tint:=People.tint(id)
	h.words("Личная просьба" if l.remote else "Разговор",u+Vector2(5,40),44,h.IVORY,h.TITLE,0)
	bench._fitted(h,l.location(id),u+Vector2(644,38),33,h.HIGHLIGHT,h.TITLE,507)
	bench._fitted(h,"Репутация   %d"%l.g.life.reputation[l.region(id)],u+Vector2(1205,39),23,h.GOLD,h.BODY,269.,1.)
	_portrait(h,l,tint)
	bench._panel(h,Rect2(u+Vector2(405,86),Vector2(807,510)),h.BRASS)
	var center:=u+Vector2(808,0)
	for i in 4:
		var ready:bool=i==3 and not l.remote and l.g.repute17.pending(l.region(id))
		bench._chip(h,"people_"+["task","chat","news","trust"][i],center+Vector2((i-1.5)*192,141),Vector2(181,62),["Просьба","О себе","О городе","Доверие"][i],tint,i==l.subject,ready)
	var data:=_info(l)
	bench._fitted(h,data[0],center+Vector2(0,218),42,h.HIGHLIGHT,h.TITLE,740)
	h.linework(center+Vector2(0,252),159)
	_paragraph(h,data[1],center+Vector2(0,322))
	var inset:=Rect2(center+Vector2(-359,394),Vector2(718,91))
	h.draw_colored_polygon(h.bevel(inset,9),Color(tint,.069))
	h.rim(inset,9,Color(tint,.38),Color(tint,.2))
	for i in 2:bench._fitted(h,data[2][i],center+Vector2(0,423+33*i),22,tint if i==0 else h.IVORY,h.BODY,688)
	var options:Array=l.choices()
	for i in options.size():
		var pair:bool=options.size()==2
		h.button("people_"+options[i][0],options[i][1],center+Vector2((-184 if i==0 else 184) if pair else 0,540),350. if pair else 491.,i==0,66.)
	if options.is_empty():h.linework(center+Vector2(0,539),148)
	var tip:String="За каждый ранг отвечает только один мастер по твоему выбору." if l.subject==3 and l.message!="" else l.message
	if tip.is_empty():
		tip="Личная просьба доступна в путеводителе." if l.active>=0 else "За помощь жителям растёт репутация в их городе."
		if l.subject==0 and l.trust[id]==1 and not (id==l.active and l.ready()):tip=l.reward(id)
		if not l.remote and not l.ask:
			if l.subject==3:tip="Один дар на весь город при 3, 8 и 16 очках славы."
			elif l.g.repute17.pending(l.region(id)):tip="Тебя ждёт дар квартала. Открой «Доверие»."
			elif l.g.repute17.mood(l.region(id))<0 or l.g.repute17.memory[l.region(id)]!=0:tip=l.g.repute17.voice(id)
	bench._fitted(h,tip,u+Vector2(7,638),21,MUTED if l.message=="" else JADE,h.BODY,955,0.)
	h.button("people_back","Назад",u+Vector2(1106,637),216,false,62)
