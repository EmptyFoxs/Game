extends RefCounted

const Works=preload("res://belfry29/saltworks.gd")
const Beasts=preload("res://wild/packs/bestiary.gd")
const MARK="bell29/"
const HINTS=["Сумка у стены · ищи канат","Под водой остался чей-то дом","Маховик управляет двумя залами","Причал · сядь, греби и высадись","Обойди пост или договорись","Сначала плита, потом камеры","Два удара разного веса","Реши судьбу водосброса"]
const LINKS=[
	{"rope":[2,"rope"],"hatch":[1,"roof"]},
	{"roof":[0,"hatch"],"ladder":[2,"stairs"]},
	{"rope":[0,"rope"],"stairs":[1,"ladder"],"river":[3,"upstream"]},
	{"upstream":[2,"river"]},
	{"upstream":[3,"bank"],"lift":[5,"lift"]},
	{"lift":[4,"lift"],"steps":[6,"steps"]},
	{"steps":[5,"steps"],"arch":[7,"arch"]},
	{"arch":[6,"arch"]}]
var works
var river=preload("res://belfry29/river.gd").new()
var halls=preload("res://belfry29/halls.gd").new()
var line:Dictionary={}
var _actions:Array=[]
var _origin:=""
var _stage:=-1
var _crowd:Node3D

func has(l,flag:String)->bool:return l.marks.has(MARK+flag)
func set_flag(l,flag:String,on:=true):
	if on:l.marks[MARK+flag]=true
	else:l.marks.erase(MARK+flag)
func finished(l)->bool:return has(l,"slain") or has(l,"saved") or has(l,"bypass")
func hint(l)->String:
	if has(l,"lost"+str(l.level)):return "Груз у входа на этот ярус"
	if l.level==0 and has(l,"log"):return "Канат ведёт к маховику на ярусе 3"
	if l.level==3 and river.aboard:return "Стиком к причалу · нажми высадку"
	if l.level==5 and has(l,"braced") and not has(l,"hoisted"):return "Верни мерку к плите и выставь противовес"
	if l.level==5 and has(l,"hoisted") and not has(l,"rescue"):return "Корзина вверху. Раскрой камеры."
	if l.level==5 and has(l,"rescue"):return "Люди вышли · ступени к святилищу"
	if l.level==6 and has(l,"tuned"):return "Море слышит звон · иди к арке"
	if l.level==7 and finished(l):return "Домой на лодке у дальней стены"
	return HINTS[l.level]

func arrive(l):
	line.clear()
	_actions.clear()
	_origin=""
	_stage=-1
	_crowd=null
	works=preload("res://belfry29/works34.gd").new()
	works.attach(l)
	if l.level==3:river.setup(l)
	if l.level==7 and (not finished(l) or has(l,"bypass")):
		# Show the sleeping animal before a fight is chosen. Its tongue and
		# the copper signal are unrelated to the watch's bell in chapter 20.
		if has(l,"fight"):_foe(l,"boss")
		else:
			_crowd=l.g.make_actor("boss",l.sites.boss.pos)
			_crowd.change_species("marsh",true)
			_crowd.rotation.y=2.72
	if l.level==5 and has(l,"fight6") and not has(l,"ward6"):_foe(l,"gaoler")
	if l.level==1 and has(l,"fight2") and not has(l,"ward2"):_foe(l,"treasury")
	var key:="lost"+str(l.level)
	if has(l,key):
		set_flag(l,key,false)
		set_flag(l,"cargo",true)
		set_flag(l,"recovered",true)
	if l.level==7 and has(l,"rescue"):set_flag(l,"witness",true)
	if l.level==7 and l.g.trail.progress(1)>=4:set_flag(l,"old_story")

func tick(l,dt:float):
	l.data.focus_material.set_shader_parameter("focus",l._pos())
	works.tick(l,dt)
	if l.level==3:river.tick(l,dt)
	if is_instance_valid(_crowd):_crowd.pose(dt,"idle",0.)
	if l.level==5 and not has(l,"safe") and not has(l,"sprung") and l._pos().distance_squared_to(l.sites.trap.pos)<1.05:
		set_flag(l,"sprung",true)
		if l.g.state!="dodge":
			l.g.take_hit(14.,null,true)
			l.g.note("Под плитой шипы! Крепёж можно было снять сбоку.")
		else:l.g.note("Ты перекатился через шипы")
		l.g.save_game()

func leave(l):
	works=null
	if l.level==3:river.leave(l)
	if is_instance_valid(_crowd):_crowd.queue_free()
	_crowd=null
	_actions.clear()
	line.clear()

func _foe(l,key:String):
	if is_instance_valid(_crowd):
		_crowd.hide()
		_crowd.queue_free()
		_crowd=null
	var p:Vector2=l.sites[key].pos
	var enemy:Dictionary=l.g.spawn_enemy("boss",p.x,p.y)
	enemy.role="warden"
	enemy.veteran=false
	enemy.local_key=key
	enemy.level=clampi(l.g.town.level()+1,2,42)
	Beasts.outfit(l.g,l.w.packs.art,enemy,"warden",9,9,false,false)
	enemy.title={"gaoler":"Смотритель в соляной броне","treasury":"Сборщик пуда","boss":"Соляной Колокол"}[key]
	if key!="boss":
		enemy.node.change_species("ember" if key=="gaoler" else "frost",true)
		enemy.maximum=roundi(enemy.maximum*.59)
		enemy.hp=enemy.maximum
	enemy.active=true
	enemy.cool=1.4

func fallen(l):
	if has(l,"cargo") and not has(l,"paid"):
		set_flag(l,"cargo",false)
		set_flag(l,"lost"+str(l.level))
	# A retry always restores the choice. Quest evidence stays in marks.
	for key in ["fight","fight2","fight6"]:set_flag(l,key,false)
	l.g.save_game()

func kill(l,enemy:Dictionary):
	if enemy.local_key not in ["boss","treasury","gaoler"]:return
	var flag:String={"boss":"slain","treasury":"ward2","gaoler":"ward6"}[enemy.local_key]
	if has(l,flag):return
	set_flag(l,flag)
	for key in ["fight","fight2","fight6"]:set_flag(l,key,false)
	if flag=="slain":
		works.refresh(l)
		_reward(l)
	else:
		l.w.gain(24,16,[0,0,0,0,1,0])
		l.g.note("Печать разбита. Вернись к тайнику.",3.)
	l.g.save_game()

func _talk(l,speaker:String,words:String,buttons:Array):
	line={"name":speaker,"text":words,"options":[]}
	_stage=l.level
	_actions.clear()
	for b in buttons:
		line.options.append(b[0])
		_actions.append(b[1])
	l._menu("bell29")

func _tell(l,who:String,text:String):
	_talk(l,who,text,[["Запомнить","close"]])

func _to(l,id:int,key:String):
	l.enter(9,"belfry",id,key)

func _rebuild(l):
	# Re-bake the static mesh at the current foot position. Don't snap a
	# walking player onto the interaction anchor when a gate is turned.
	l.last=l._pos()
	l._capture()
	l.enter(9,"belfry",l.level,"",true)

func _shore(l):
	l._capture()
	l.saved=false
	l.w.last_hp=l.health
	l.w.last_mp=l.energy
	l.w.remaining=l.bottles
	l.w.enter(Works.ORIGIN+Vector2(0,-.65),true)
	l.g.save_game()
	if finished(l):l.g.note(history(l),5.)

func _reward(l):
	if has(l,"paid"):return
	set_flag(l,"mernik")
	set_flag(l,"paid")
	var coin:=32+int(has(l,"rescue"))*18+int(has(l,"cargo"))*12
	l.w.gain(84,coin,[0,1,0,0,int(has(l,"relic")),2])
	l.g.note(history(l),5.)

func history(l)->String:
	var fate:="на кромке кровь" if has(l,"slain") else ("на кромке след клешни" if has(l,"saved") else "соль на кромке цела")
	var hand:="Семь имён" if has(l,"rescue") else "Следы соли"
	return "Мерник · "+hand+" · "+fate

func use(l,key:String):
	_origin=key
	var floor_id:int=l.level
	if floor_id==3:
		if river.aboard:
			if key in ["boat","bank"]:river.board(l)
			else:l.g.note("Пристань к берегу и высадись")
			return
		if key=="boat":
			river.board(l)
			return
		if key=="bank":
			_talk(l,"Голоса под настилом","Под досками спорят. Кто-то отсчитывает вёдра, хотя вода уходит сама.",[["Под настил","bank"],["Сесть в лодку","row"]])
			return
	if LINKS[floor_id].has(key):
		if (floor_id==0 and key=="hatch" or floor_id==2 and key=="stairs") and not has(l,"drain"):
			l.g.note("Дом залит. Маховик внизу, у каната.",3.)
			return
		if floor_id==4 and key=="lift" and not (has(l,"pact") or has(l,"pass")):
			l.g.note("У клети караул. Поговори с подводником или найди лаз.")
			return
		var link:Array=LINKS[floor_id][key]
		_to(l,link[0],link[1])
		return
	match floor_id:
		0:
			if key=="exit":_shore(l)
			elif key=="log":
				set_flag(l,"log")
				_tell(l,"Чужим почерком","«Нас было семеро. Вверх везут пустые вёдра. Вниз спускают полные. Я считал людей. Теперь велят считать только вёдра».")
		1:
			if key=="wall":
				if has(l,"breach"):_tell(l,"Кладка","За кирпичами детские зарубки. Дата последней — вчера.")
				else:_talk(l,"Глухой стук","Из щели высыпается сухая соль. По ту сторону стены кто-то отсчитывает удары.",[["Выбить нижний кирпич","breach"],["Отойти","close"]])
			elif not has(l,"breach"):l.g.note("Сначала осмотри трещину")
			elif has(l,"chest2"):_tell(l,"Ларец","В пустом ларце осталась только соль.")
			else:_talk(l,"Две крышки","На лёгкой крышке детская ладонь. Из-под тяжёлой тянет морозом.",[["Снять детскую мерку","measure"],["Открыть тяжёлую","treasure"]])
		2:
			_talk(l,"Надпись на ободе","Отдашь реке воду из домов — обнажится брод. Вернёшь её в чаны — к дальнему берегу доберёшься на лодке.",[["Вернуть воду в чаны" if has(l,"drain") else "Осушить дома","gate"],["Оставить как есть","close"]])
		4:
			if key=="crawl":
				_talk(l,"Сухой лаз","Придётся ползти под клеткой. Тот, кто держит цепь, не услышит твоих шагов.",[["Проползти к подъёмнику","pass"],["Остаться","close"]])
			elif has(l,"pact"):_tell(l,"Яр","Я держу клеть. Верни тех, кого на списке посчитали вёдрами.")
			else:
				var choices:=[["Показать шрамы на верёвке","pact"],["Не давать обещаний","close"]]
				if has(l,"log") or has(l,"measure"):choices.push_front(["Назвать семерых по списку","pledge"])
				_talk(l,"Подводник Яр","Принесли семь вёдер, увели семерых детей. Как ты это понял? Мне нужен хоть один, кто скажет вслух.",choices)
		5:
			match key:
				"trap":
					set_flag(l,"safe")
					works.refresh(l)
					if has(l,"braced") and not has(l,"hoisted"):
						_talk(l,"Две петли","На мерке семь зарубок. Плита качается под ногой. Левую петлю тянет вниз, на правой одна лишняя риска.",[["Надеть левую петлю","slip"],["Зацепить правую за восьмую риску","hoist"]])
					else:_tell(l,"Плита","Под пружиной пробит номер камеры. На обратной стороне пальцем выведено «Не режь цепь».")
				"cells":
					if has(l,"rescue"):_tell(l,"Камеры","Тихо. На решётке оставили семь мокрых лент.")
					elif has(l,"hoisted"):_talk(l,"Девочка у решётки","Держит! Выше воды. Отпусти стопор, я выведу их по одному.",[["Вынуть стопор решётки","rescue"],["Проверить цепь","close"]])
					elif has(l,"braced"):_tell(l,"Девочка у решётки","До клетки семь звеньев. Нужен ещё один ход вверх. Набрось петлю на плиту, пока я держу цепь.")
					else:
						var options:=[["Поднять корзину вручную","rescue"],["Сперва осмотреть плиту","close"]]
						if has(l,"measure") and has(l,"safe"):
							options.append(["Приложить мерку к звеньям цепи","brace"])
						_talk(l,"Девочка у решётки","Я последняя. Если потянешь за цепь, корзина с младшими сорвётся. Подними сначала её.",options)
				"wall":
					set_flag(l,"warddoor")
					_tell(l,"Скрытый караул","Снятая плита обнажила медное кольцо Смотрителя. За ним лежат вещи пропавших.")
				"gaoler":
					if not has(l,"warddoor"):l.g.note("Глухая ниша. Ищи шов в кладке.")
					elif not has(l,"ward6"):_talk(l,"Медное кольцо","Под потолком заскрипела броня. Кто-то ждал, пока ты потянешь кольцо.",[["Вызвать Смотрителя","fight6"],["Не будить","close"]])
					elif not has(l,"cargo6"):
						set_flag(l,"cargo6")
						set_flag(l,"cargo")
						_tell(l,"Потерянные вещи","Среди выцветших рубах ты нашёл промасленный мешок с тремя свернутыми картами.")
					else:l.g.note("Ниша пуста")
		6:
			if key=="hymn":
				if has(l,"tuned"):_tell(l,"Два голоса","Из глубины на звон меди пришли два ответа.")
				else:_talk(l,"Малый колокол","«На звон меди ответит дважды». Внизу скребут по камню. Если звонить слишком сильно, язык лопнет.",[["Тихий удар","small"],["Полный удар","loud"]])
			elif key=="seal":
				var from:float=works.fraction()
				set_flag(l,"sea",not has(l,"sea"))
				_rebuild(l)
				works.wind(from)
				l.g.note("Поток направлен к морю" if has(l,"sea") else "Поток снова идёт к чашам",3.)
			elif has(l,"relic"):_tell(l,"Мерник",history(l) if finished(l) else "На внутренней стенке семь имён.")
			else:
				set_flag(l,"relic")
				_rebuild(l)
				_origin=key
				_tell(l,"Медный мерник","Внутри вырезаны имена. Последнее ты уже видел на плите в тюрьме. Мерник останется у тебя даже после поражения.")
		7:
			if key=="skiff":
				if finished(l):_shore(l)
				else:l.g.note("Сперва реши судьбу водосброса")
			elif finished(l):_tell(l,"У водосброса",history(l))
			elif key=="outlet":
				if has(l,"sea"):_talk(l,"Старая цепь","Поток подхватит лодку. Краб останется у решётки, с железом в панцире.",[["Открыть обход","bypass"],["Пока не трогать","close"]])
				else:l.g.note("Отведи поток в море в святилище")
			else:
				var options:=[["Разбить панцирь","fight"],["Отойти","close"]]
				if has(l,"tuned"):options.push_front(["Вынуть язык колокола","saved"])
				var words:="В щели ржавеет язык колокола. На лёгкий удар краб разжимает клешни. На громкий закрывает глаза."
				if has(l,"old_story"):words="Лодочник уже отвёз звонаря домой. Под сброшенным панцирем прятался второй краб. На лёгкий удар он разжимает клешни."
				elif has(l,"hoisted") and has(l,"rescue"):words="Девочка опускает петлю с восьмой риской. «Он тянул вместе с нами. Когда я стучала по цепи, разжимал клешни». В щели виден язык колокола."
				elif has(l,"rescue"):words="«Он держал решётку, пока мы поднимались». Девочка повторяет два удара. Между створками панциря застрял язык колокола."
				_talk(l,"Соляной Колокол",words,options)
	if l.active:l.g.save_game()

func command(l,token:String):
	if token=="back":
		l.g.panel("")
		return
	if not token.is_valid_int() or int(token)<0 or int(token)>=_actions.size() or l.level!=_stage or not l.near(_origin):return
	var action:String=_actions[int(token)]
	_actions.clear()
	l.g.panel("")
	match action:
		"row":river.board(l)
		"bank":_to(l,4,"upstream")
		"gate":
			var from:float=works.fraction()
			set_flag(l,"drain",not has(l,"drain"))
			_rebuild(l)
			works.wind(from)
			l.g.note("Крыши показались над водой" if has(l,"drain") else "Снова слышен плеск в домах",3.)
		"pact","pledge","pass":
			set_flag(l,"pact" if action=="pledge" else action)
			if action=="pledge":set_flag(l,"pledge")
			l.g.note("Путь к клети открыт")
		"brace":
			set_flag(l,"braced")
			l.g.note("До решётки семь звеньев, для подъёма нужно ещё одно. Вернись к плите.",4.)
		"slip":
			l.g.note("Петля соскальзывает. Нужен ещё один ход вверх.",3.)
		"hoist":
			set_flag(l,"hoisted")
			_rebuild(l)
			l.g.note("Седьмая зарубка над водой. Открой камеры.",3.)
		"rescue":
			set_flag(l,"rescue")
			_rebuild(l)
			l.g.note("Семеро детей поднялись в клети. Девочка ушла последней.",4.)
		"small":
			works.strike(.391)
			set_flag(l,"quiet")
			l.g.note("Из глубины донёсся один удар")
		"loud":
			works.strike(.793)
			if has(l,"quiet"):
				set_flag(l,"tuned")
				works.refresh(l)
				l.g.note("В ответ прозвучали две ноты")
			else:l.g.note("Тишина. Начни тише.")
		"fight","fight6","treasure":
			if action=="treasure" and has(l,"ward2"):
				set_flag(l,"chest2")
				set_flag(l,"cargo")
				l.g.note("Взят груз первой экспедиции")
			else:
				set_flag(l,"fight2" if action=="treasure" else action)
				_foe(l,_origin)
		"saved","bypass":
			set_flag(l,action)
			if action=="saved":_rebuild(l)
			_reward(l)
		"measure","breach":
			set_flag(l,action)
			if action=="breach":_rebuild(l)
			l.g.note("Кладка осыпалась" if action=="breach" else "Семь отметок. Одна совсем свежая.")
	l.g.save_game()
