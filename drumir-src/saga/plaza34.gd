extends RefCounted

# The plaque at the monument works in both orders. Only one matching
# clue is active. Previously signed stories still change the district.
const Border103=preload("res://saga/border103.gd")
const Gates102=preload("res://saga/gates102.gd")
const Portico87=preload("res://saga/portico87.gd")
const Clay86=preload("res://saga/clay86.gd")
const Formation81=preload("res://saga/formation81.gd")
const Arena71=preload("res://saga/arena71.gd")
const Portal70=preload("res://saga/portal70.gd")
const Landing=preload("res://saga/landing34.gd")
const HOURS=0
const BEAT=1
const PRINT=2
const ORDER=3
const TRACK=4
const MIRROR=5
const HAND=6
const COURT=7
const CASES={
	20:[HOURS,"Часы во дворе","Миска уже пуста. Тень колышка смотрит на XII. Тюремщик подпёр стрелку ужина медной проволокой."],
	27:[ORDER,"Сетка Ветеранов","Сначала отбор на песке. Победитель выходит против хозяина Седьмой башни. Потом открывается гостевой турнир."],
	29:[TRACK,"Синий узелок Миры","На гладкой стороне шнурка выступила соль. Подними нить с камня и найди натяжение в сторону кордона."],
	31:[BEAT,"Купол Котов","Пока щит пополняется, сквозь плиту отдаёт в ладонь. Зафиксируй паузу между двумя волнами."],
	37:[TRACK,"Пепел у оков","Проведи по краю звена в сторону, куда волочили цепь. На потёртой стали осела костяная пыль."],
	41:[TRACK,"Заслон Отцов","Щепки всегда отлетают от лезвия. Проверь, с какой стороны ждали Строптивых."],
	44:[PRINT,"Пасть над воротами","Оттиск помещается только между двумя обломанными клыками. Примерь его, не надавливая на целые."],
	46:[PRINT,"Вкладка Трора","Сверь посадочные места до установки. Лун намеренно оставил на одной из пластин вырез."],
	47:[BEAT,"Стук из Камня Душ","Гончая скребётся, как у решётки в Бастионе. Ответь в паузах, когда цепь свободна."],
	48:[PRINT,"Аура у Супер-Новы","На замке северной башни осталось место для крылатой печати. Отметины смотрят внутрь."],
	49:[HAND,"Свободное место","У кладки осталась одна чистая впадина. Коснись её так, как делали жрецы."],
	58:[TRACK,"Сорванная плита","Княжеский перстень зацепился за скол. Выводи его вдоль борозды, чтобы не погнуть оправу."],
	66:[TRACK,"Крошки под корой","Наёмник шёл налегке до первой ветки. Дальше сапог вдавился глубже. Здесь он забрал плату."],
	68:[COURT,"Карта Младкора","Ищи землю под одиночным знаком. Чем уже проход возле портала, тем меньше места для вылазки."],
	80:[HAND,"Знак паладина","Нагрелась только половина мраморной руки. Повтори хват, чтобы забрать обломок знака."],
	81:[MIRROR,"Строй в зеркале","В отражении дворцовая стража подняла копья с другой стороны. Отдели живого от отражения."],
	86:[PRINT,"Иероглиф Юй-ди","У молчаливых спутников Седого по пластине. Край герба укажет, кто у них старший."],
	87:[COURT,"Сломанный портик","Прах трёх армий лежит у широких ворот. Выбери узкий проход у Заброшенного Храма."],
	89:[TRACK,"Белый лоскут","Не распускай край ткани в каменной руке. Достань нить со старым знаком первой делегации."],
	93:[ORDER,"Подношения","У входа оставляют кошель. Горшок относят к воде. Лишь после этого можно высадить росток."],
	100:[MIRROR,"Лишняя дуга","На Радужном мосту видны чужие шаги. По отражению найди идущего последним."],
	102:[BEAT,"Источник Асмодея","Осмотри пыль у чаши и свежие следы вдоль стены."],
	103:[TRACK,"Карта Андрея","Между владениями белая полоса. Проверь, где улика пережила дождь."],
	114:[TRACK,"Зола после Пробоя","Под пеплом сохранилась полоса тепла. Проследи, откуда к площади пришёл огонь."],
	127:[MIRROR,"Тень Тавора","Тавор уже убрал ногу. Тень сделает тот же шаг через миг. Заметь, где она отстала."],
	132:[BEAT,"Уголёк Очага","Каждому всполоху отвечает медное сердце. Узнай, кто из големов ждёт хозяина."],
	136:[PRINT,"Герб у шахты","Кремень положил клинок на постамент. Найди ножны или скамью просителя на площади."],
	144:[PRINT,"Две даты","Вторую дату поставили поверх старого воска. Найди границу между оттисками стражи."],
	150:[HOURS,"Вчерашний след","Две цепочки следов ведут к памятнику. Направление пути меняет ход времени."],
	152:[COURT,"Макет Костяной крепости","Сними караул с одного из проходов и направь скорпион ко второму."],
	155:[PRINT,"Петля ловчих","Багира шипит, когда края герба сходятся. Совмести петлю со знаком на портике."],
	166:[BEAT,"Плита дроу","Ударь в барабан на севере или прислушайся у воронки на юге. Вернись к плите и покажи дозору, где искать людей."],
	170:[TRACK,"Соль на песке","Сверь бирку с журналом приюта или измерь высоту соли. Перенеси результат на знак."],
	174:[COURT,"Красная звезда","Обе лодки видели вспышку. Отметь на карте пролив, где две полосы сходятся ближе всего."],
	179:[TRACK,"Царапины на свае","Мира оставила жетон в глубокой царапине. Веди против течения, чтобы не обронить его."],
	183:[HAND,"Крытый воз","Эрик показывает, как поднять полог. Не берись за расписной край."],
	185:[MIRROR,"Шестое убежище","Отражение в камне изменилось. Сравни его с засечками тех, кто здесь прошёл."],
	192:[TRACK,"Тринадцатая статуя","Сапоги Стаса чисты. Проследи единственную царапину, которую оставил наконечник."],
	198:[ORDER,"Очередь на погрузку","Кравченко займёт середину палубы первым. Следом носилки, у сходней останется охрана."],
	203:[TRACK,"Маленький шаг","Шаг Черепа шире детского. Найди короткий след у камня, иначе младшие отстанут."],
	207:[BEAT,"Седьмое Небо","Повтори частоту вспышек. Серафим увидит сигнал над шпилем."],
	210:[MIRROR,"Сорок свечей","Оркус отступил в сторону. Найди точку, с которой тень не закроет свечу."],
	212:[MIRROR,"Чаша судеб","Один образ в чаше всё ещё не решил, кем станет. Он двигается не в такт остальным."],
	213:[BEAT,"Щепа первого очага","У колоды остались топор и две поленницы."],
	217:[BEAT,"Авось","Второе эхо вернулось голосом рудокопа. Отстучи ему слабую долю."],
	224:[ORDER,"Два приказа","Сначала зарегистрировали Лану. Потом господин скрепил приказ. Награду объявили уже после бегства."],
	225:[PRINT,"Прошение Джу","Сверь край пропуска с нажимом пера. Между отказами приняли ещё одно прошение."],
	231:[ORDER,"Сырная десятина","Первую корзину получают дети подземья. Потом кладовщик пересчитывает остаток. Королю достаётся последняя."],
	236:[PRINT,"Стёртые зубцы","Авось оставил на площади поддон с осколками пилы."],
	233:[HOURS,"Мерная арка","Пока дозор снаружи, Сиреневый держит дугу открытой. Сверь последнее безопасное деление с тенью."],
	244:[PRINT,"Резец мастера","Квазимодо показывает выемку без следов зубила. Найди пластину, которой реставраторы закрыли скол."],
	245:[MIRROR,"Буква Дурина","За косицей не видно буквы. Её отражение начинается там, где заканчивается строка."],
	253:[HOURS,"Маятник Хроноса","Тень арки ещё движется, хотя часы стоят. Отметь положение стрелки перед последним ударом."],
	256:[TRACK,"Жёлтый налёт","Грибок на карте Эрлоста поддаётся вдоль линии прохода. Очисти узкую полоску у развилки."],
	261:[HAND,"Мгновение Тани","Таня неторопливо повернула ладонь. У края стекла изменилась одна деталь."],
	262:[HAND,"Ответ за стеклом","Лаит просит повторить жест. Тот, кто видит тебя сейчас, отзовётся на движение."],
	269:[BEAT,"Первый жетон","Три удара. Пауза. Ещё два. Мира ждёт у окна. Ответь так, как в день первой встречи."]
}
const LISTS={27:["Отбор","Башня","Турнир"],93:["Кошель","Вода","Росток"],198:["Кравченко","Носилки","Стража"],224:["Запись","Приказ","Награда"],231:["Дети","Остаток","Король"]}
const Verse78=preload("res://saga/verse78.gd")
var verse:=Verse78.new()
var stages:={}
var problem:=""
var track_area:=Rect2()
var pointer:=-20
var start:=Vector2.ZERO
var arrow:=Vector2.ZERO
# A field tool and a rubbing can belong to the same chapter. Capture
# ownership on touch-down, never infer it from the chapter on release.
var rubbing:=false
var working:=-1

func cancel():
	pointer=-20
	working=-1
	rubbing=false
	arrow=Vector2.ZERO

func grab(s,id:int,pos:Vector2)->bool:
	if s.current()==62 and s.view=="chapter" and s.field.blade.grab(s,pos):
		if pointer==-20:
			working=62
			start=pos
			pointer=id
		return true
	if s.current()==57 and s.view=="chapter" and s.field.doc.grab(s,pos):
		if pointer==-20:
			working=57
			start=pos
			pointer=id
		return true
	if s.current()==66 and s.view=="chapter" and s.field.agate.grab(s,pos):
		if pointer==-20:
			working=66
			start=pos
			pointer=id
		return true
	if s.current()==63 and s.view=="chapter" and s.field.satchel.grab(s,pos):
		if pointer==-20:
			working=63
			start=pos
			pointer=id
		return true
	if s.current()==51 and s.view=="chapter" and s.field.playing(s) and s.field.assay.grab(s,pos):
		if pointer==-20:
			working=51
			start=pos
			pointer=id
		return true
	if s.current()==50 and s.view=="chapter" and s.field.playing(s) and s.field.makaria.pad.has_point(pos) and s.field.makaria.near(s):
		if pointer==-20:
			working=50
			start=pos
			pointer=id
		return true
	if s.view!="chapter" or not track_area.has_point(pos) or not here(s) or Border103.live(s) or verse.live(s) or CASES[s.current()][0]!=TRACK:return false
	if pointer==-20:
		rubbing=true
		working=s.current()
		start=pos
		pointer=id
	return true

func drag(id:int,pos:Vector2)->bool:
	if id!=pointer:return false
	arrow=pos-start
	return true

func drop(s,id:int,canceled:bool)->bool:
	if id!=pointer:return false
	var delta:=arrow
	var i:=working
	var trace:=rubbing
	cancel()
	if trace:
		if not canceled and s.view=="chapter" and i==s.current() and delta.length()>34. and here(s):
			var pick:=(1 if delta.x>0 else 3) if absf(delta.x)>absf(delta.y) else (2 if delta.y>0 else 0)
			step(s,str(pick))
		return true
	if i==62:
		if not canceled and s.current()==62 and s.view=="chapter":s.field.blade.release(s,start,delta)
		return true
	if i==57:
		if not canceled and s.current()==57 and s.view=="chapter":s.field.doc.release(s,start,delta)
		return true
	if i==66:
		if not canceled and s.current()==66 and s.view=="chapter":s.field.agate.release(s,start,delta)
		return true
	if i==63:
		if not canceled and s.current()==63 and s.view=="chapter":s.field.satchel.release(s,start,delta)
		return true
	if i==51:
		if not canceled and s.current()==51 and s.view=="chapter":s.field.assay.release(s,start,delta)
		return true
	if i==50:
		if not canceled:s.field.makaria.stroke(s,start,delta)
		return true

	return true


func reset():
	cancel()
	stages.clear()
	verse=Verse78.new()
	problem=""

func read_save(cfg):
	reset()
	var a=cfg.get_value("saga","rubbing34",{})
	if not a is Dictionary:return
	for k in a:
		# Neither rhythm taps nor swipes are evidence of work at a physical station.
		if k is int and k not in [166,170,174,179,183,185,192,198,203,207,210,212,213,217,224,225,231,233,236,244,245,253,256,261,262,269] and CASES.has(k) and a[k] is int and a[k]>=0 and a[k]<limit(k):stages[k]=a[k]

func limit(i:int)->int:
	match CASES[i][0]:
		HOURS:return 12
		BEAT:return beats(i).length()
		PRINT,MIRROR:return 8
		ORDER,HAND,TRACK:return 3
	return 4

func write(cfg):
	verse.write(cfg)
	cfg.set_value("saga","rubbing34",stages.duplicate())

func live(s)->bool:
	if s.current()==Verse78.ID:return verse.live(s)
	if s.current() in [183,185,192,198,203,207,210,212,213,217,224,225,231,233,236,244,245,253,256,261,262,269]:return false
	if s.current() in [27,31,37,44,46,47,66] and s.field.playing(s):return false
	return s.active and not s.finished() and not s.receipt and not s.ready() and CASES.has(s.current()) and s.goal()[0]=="landmark"

func here(s)->bool:
	if s.witness.Call179.live(s) or s.witness.Star174.live(s) or s.witness.Choir166.live(s) or s.witness.Strand170.live(s):return false
	# The model issues orders on the square, never through the old court quiz.
	if s.witness.Copper.live(s):return false
	if s.witness.Ring.live(s):return false
	if not live(s):return false
	var l=s.g.locals
	return l.active and l.kind=="city" and l.region==s.goal()[1] and l.near("landmark")

func chapter(s,l)->int:
	if live(s) and s.goal()[1]==l.region:return s.current()
	if l.region==Verse78.REGION and verse.ending>=0:return Verse78.ID
	if l.region==21 and s.current()==174 and s.witness.history.has(696):return 174
	if l.region==7 and s.current()==170 and s.witness.history.has(681):return 170
	if l.region==s.witness.Choir166.REGION and s.current()==166 and s.witness.history.has(s.witness.Choir166.KEY):return 166
	if l.region==3 and s.current()==155 and s.witness.history.has(s.witness.Copper.KEY):return 155
	for n in range(s.answers.size()-1,19,-1):
		if n in [183,185,224,225,231,233,236,244,245,253,256,261,262]:continue
		if not CASES.has(n) or s.BOOK.CHAPTERS[n][3][1]!=l.region:continue
		if n==155 and s.witness.history.has(s.witness.Copper.KEY):return n
		if n==150 and s.witness.history.has(s.witness.Yesterday.KEY):return n
		if n==269 or s.BOOK.CHAPTERS[n][3][0]=="landmark" or s.traces.has(n):return n
	return -1

func decorate(l):
	if not l.active or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	Landing.install(l)
	Portal70.install(l)
	Arena71.install(l)
	Formation81.install(l)
	s.witness.Palms80.install_trace(l)
	Clay86.install(l)
	Portico87.install(l)
	Gates102.install(l)
	Border103.install(l)
	s.witness.Breach114.place(l)
	s.witness.Edge.place(l)
	s.witness.Yesterday.place(l)
	s.witness.Shadow127.place(l)
	s.witness.Hearth132.place(l)
	s.witness.Heart89.install_cloth(l)
	s.witness.Arch100.install_views(l)
	s.witness.Garden93.install(l)
	s.witness.Choir166.install(l)
	s.witness.Strand170.install(l)
	s.witness.Star174.install(l)
	s.witness.Call179.install(l)
	var site:Dictionary=l.sites.landmark
	if not site.has("old34"):site.old34=[site.title,site.say]
	var i:=chapter(s,l)
	var pending:bool=live(s) and i==s.current()
	var side:int=-1 if pending else s.traces.get(i,s.answers[i] if i>=0 and i<s.answers.size() else -1)
	if i==Verse78.ID:side=verse.ending
	if i==174 and s.witness.history.has(696):side=s.witness.history[696][2]
	if i==170 and s.witness.history.has(681):side=s.witness.history[681][2]
	if i==166 and s.witness.history.has(s.witness.Choir166.KEY):side=s.witness.history[s.witness.Choir166.KEY][2]
	if i==27 and s.field.choice.has(27):side=s.field.choice[27]
	if i in [31,37,44,46,47,48,66] and s.field.choice.has(i):side=s.field.choice[i]
	var channel:int=s.answers[269] if i==269 and s.answers.size()==270 else -1
	var stamp:=Vector3i(i,int(pending),side+4*(channel+1))
	if site.has("stamp34") and stamp==site.stamp34:return
	site.stamp34=stamp
	var old=l.root.get_node_or_null("Plaza34")
	if old:old.free()
	site.title=site.old34[0]
	site.say=site.old34[1]
	if i<0:return
	if i==Verse78.ID:
		site.title=Verse78.TITLE if pending else Verse78.TITLES[side]
		site.say=Verse78.HINT if pending else Verse78.AFTER[side]
	elif pending:
		site.title=CASES[i][1]
		site.say=CASES[i][2]
	elif i==269 and channel>=0:
		site.title="Окно семьи" if channel==0 else "Карта переходов"
		site.say="Из глубины комнаты отвечают дважды. На стекле след маленькой ладони." if channel==0 else "Вчера горело всего три огонька. Сегодня дорога тянется до самой воды."
		if s.traces.has(269):site.say+=" Жетон вернулся в семью Миры." if side==0 else " Твой жетон висит у дороги."
	elif i==174 and s.witness.history.has(696):
		site.title=CASES[i][1]
		site.say=s.witness.Star174.AFTER[side]
	elif i==170 and s.witness.history.has(681):
		site.title=CASES[i][1]
		site.say=s.witness.Strand170.AFTER[side]
	elif i==166 and s.witness.history.has(s.witness.Choir166.KEY):
		site.title="Плита дроу"
		site.say=s.witness.Choir166.AFTER[side]
	elif i==155 and s.witness.history.has(s.witness.Copper.KEY):
		site.title="Медная петля"
		site.say=s.witness.Copper.AFTER[s.witness.history[s.witness.Copper.KEY][2]]
	elif i==152 and s.witness.history.has(s.witness.Ring.KEY):
		site.title="План обороны"
		site.say=s.witness.Ring.AFTER[s.witness.history[s.witness.Ring.KEY][2]]
	elif i==150 and s.witness.history.has(s.witness.Yesterday.KEY):
		site.title="Вчерашняя надпись"
		site.say=s.witness.Yesterday.AFTER[s.witness.history[s.witness.Yesterday.KEY][2]]
	elif i==136 and s.witness.history.has(s.witness.Edge.KEY):
		site.title="Слово Кремня"
		site.say=s.witness.Edge.AFTER[s.witness.history[s.witness.Edge.KEY][2]]
	elif i==27 and s.field.choice.has(27):
		site.title=s.field.Draw27.TITLES[side]
		site.say=s.field.Draw27.LORE[side]
	elif i==47 and s.field.choice.has(47):
		site.title=s.field.Promise47.TITLES[side]
		site.say=s.field.Promise47.LORE[side]
	elif i==80 and side>=0:site.say=s.witness.Palms80.MEMORY[side]
	elif i==58 and side>=0:
		site.title=s.witness.Throne.TRACE[side]
		site.say=s.witness.Throne.RETOLD[side]
	elif i==48 and s.field.choice.has(48):
		site.title=s.field.Keep.TITLES[side]
		site.say=s.field.Keep.LORE[side]
	elif i==44 and s.field.choice.has(44):
		site.title=s.field.Fang.TITLES[44][side]
		site.say=s.field.Fang.LORE[44][side]
	elif i==37 and s.field.choice.has(37):
		site.title=s.field.Nest.TITLES[side]
		site.say=s.field.Nest.LORE[side]
	elif i==66 and s.field.choice.has(66):
		site.title=s.field.Agate.TITLES[side]
		site.say=s.field.Agate.LORE[side]
	elif i==46 and s.field.choice.has(46):
		site.title=s.field.Lun.TITLES[side]
		site.say=s.field.Lun.LORE[side]
	elif i==31 and s.field.choice.has(31):
		site.title=s.field.dome.TITLES[side]
		site.say=s.field.dome.LORE[side]
	elif i==20 and side>=0:
		site.title="Час прогулки" if side==0 else "Запись в карауле"
		site.say="Во двор вернулись скамьи. Мальчик с десятой зарубки сидит рядом с матерью." if side==0 else "Часы теперь сверяют двое. В книге смен стоят подписи узника и часового."
	elif side>=0:site.say=s.lead(i)[3+side] if s.traces.has(i) else s.scene(i)[1+2*side]
	var piece:=MeshInstance3D.new()
	piece.name="Plaza34"
	if i==Verse78.ID:piece.mesh=Verse78.Art.new().spears(side)
	elif i==48:piece.mesh=s.field.keep.seal(s,pending)
	elif i==66 and s.field.choice.has(66):piece.mesh=s.field.Agate.Art.new().trophy(side,s.traces.get(66,-1))
	elif i==58:piece.mesh=s.witness.Throne.Art.new().stone(pending,side)
	elif channel>=0:piece.mesh=Carver.new().window(channel,side if s.traces.has(269) else -1)
	else:piece.mesh=Carver.new().front(CASES[i][0],pending,side,i)
	piece.material_override=l.streets._material._material
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.position=Vector3(.58,.0,1.27)
	l.root.add_child(piece)

func frame(l)->bool:
	var site:Dictionary=l.sites.get("landmark",{})
	if not site.has("stamp34") or site.stamp34.x<0 or not l.root.has_node("Plaza34"):return false
	var g=l.g
	var pos:Vector3=l.root.get_node("Plaza34").global_position
	var axis:=Vector3(.17,0.,1.)
	var aspect:float=g.get_viewport().get_visible_rect().size.aspect()
	if g.hero.position.x>pos.x:axis.x=-.65
	var focus:=pos+Vector3.UP*.97
	var scale:=maxf(1.,1.5/aspect)
	g.camera_target=focus+Vector3.DOWN*.77*scale+axis*.46
	g.camera.position=g.camera_target+axis*5.56*scale+Vector3.UP*2.22*scale
	g.camera.look_at(g.camera_target)
	return true

func beats(i:int)->String:
	if i==269:return "000100"
	return ["00101","01001","01100","10010","11001"][i%5]

func direction(i:int,n:int)->int:return (i+floori(i/4.)+n*(1+2*(i%2))+int(n==2 and i%3==1))%4

func step(s,cmd:String):
	if cmd.begins_with("clay_"):
		Clay86.trace_act(self,s,cmd.trim_prefix("clay_"))
		return
	if cmd.begins_with("arena_"):
		Arena71.alarm(s,cmd.trim_prefix("arena_"))
		return
	if cmd.begins_with("portal_"):
		Portal70.act(s,cmd.trim_prefix("portal_"))
		return
	if cmd.begins_with("landing_"):
		Landing.act(s,cmd.trim_prefix("landing_"))
		return
	if not here(s):return
	if verse.live(s):
		verse.act(self,s,cmd)
		return
	if s.witness.Palms80.tracing(s):
		s.witness.Palms80.trace_act(self,s,cmd)
		return
	var i:int=s.current()
	if s.witness.Hearth132.trace(s):
		s.witness.Hearth132.choose(self,s,cmd)
		return
	if s.witness.Shadow127.live(s):
		s.witness.Shadow127.act(self,s,cmd)
		return
	if s.witness.Yesterday.live(s):
		s.witness.Yesterday.act(self,s,cmd)
		return
	if s.witness.Edge.live(s):
		s.witness.Edge.act(self,s,cmd)
		return
	if s.witness.Breach114.tracing(s):
		s.witness.Breach114.decide(self,s,cmd)
		return
	if s.witness.Garden93.live(s):
		s.witness.Garden93.survey(self,s,cmd)
		return
	if s.witness.Arch100.tracing(s):
		s.witness.Arch100.compare(self,s,cmd)
		return
	if s.witness.Heart89.tracing(s):
		s.witness.Heart89.compare_cloth(self,s,cmd)
		return
	if Border103.live(s):
		Border103.act(self,s,cmd)
		return
	if Gates102.live(s):
		Gates102.act(self,s,cmd)
		return
	if Portico87.live(s):
		Portico87.act(self,s,cmd)
		return
	if Clay86.live(s):
		Clay86.act(self,s,cmd)
		return
	if Formation81.live(s):
		Formation81.act(self,s,cmd)
		return
	var n:int=stages.get(i,0)
	if i==48 and s.field.playing(s) and not s.field.keep.finished():return
	var finish:=false
	problem=""
	var mode:int=CASES[i][0]
	match mode:
		HOURS:
			if cmd=="sun":n=(n+3)%12
			elif cmd=="hand":n=posmod(n-1,12)
			elif cmd=="mark":
				finish=n==hour(i)
				if not finish:problem="Тень ещё не попала в выемку."
		BEAT,HAND,ORDER,TRACK:
			var length:=limit(i)
			var pick:=direction(i,n)
			if mode==ORDER:pick=(n+i%2+1)%3
			if mode==BEAT:pick=int(beats(i)[n])
			if mode==HAND:pick=(i+n+1)%3
			if str(pick)==cmd:
				n+=1
				finish=n==length
			elif cmd=="reset" or cmd in ["0","1","2","3"]:
				n=0
				problem="Начни сначала. След можно рассмотреть ещё раз."
		PRINT,MIRROR:
			if cmd=="turn":n=(n+1)%8
			elif cmd=="reflect":n=7-n
			elif cmd=="set":
				finish=n==offset(i)
				if not finish:problem="Края не совпали. Поверни ещё раз."
		COURT:
			if cmd=="rank":n=1
			elif cmd in ["0","1","2"]:
				finish=n>0 and int(cmd)==i%3
				if not finish:problem="Нужен замер самого узкого прохода."
	if finish:
		stages.erase(i)
		if i==48 and s.field.playing(s):s.field.keep.commit(s)
		s.signal_event("landmark",s.goal()[1],"")
		decorate(s.g.locals)
	else:
		stages[i]=n
		s.g.save_game()
	s.g.hud.queue_redraw()

func offset(i:int)->int:return 1+(3*i+floori(i/4.))%7
func hour(i:int)->int:return 6 if i==20 else 1+i%10

func button(h,m:Vector2,k:String,label:String,x:float,y:float,w:=183.,on:=false):
	h.button("saga_plaza_"+k,label,m+Vector2(x,y),w,on,67)

func draw(h,s,p:Vector2):
	if verse.live(s):
		verse.draw(self,h,s,p)
		return
	if s.witness.Palms80.tracing(s):
		s.witness.Palms80.trace_draw(self,h,s,p)
		return
	if s.witness.Hearth132.trace(s):
		s.witness.Hearth132.draw_coal(self,h,s,p)
		return
	if s.witness.Shadow127.live(s):
		s.witness.Shadow127.draw(self,h,s,p)
		return
	if s.witness.Yesterday.live(s):
		s.witness.Yesterday.draw(self,h,s,p)
		return
	if s.witness.Edge.live(s):
		s.witness.Edge.draw(self,h,s,p)
		return
	if s.witness.Breach114.tracing(s):
		s.witness.Breach114.draw_ash(self,h,s,p)
		return
	if s.witness.Garden93.live(s):
		s.witness.Garden93.survey_hud(self,h,s,p)
		return
	if s.witness.Arch100.tracing(s):
		s.witness.Arch100.compare_draw(self,h,s,p)
		return
	if s.witness.Heart89.tracing(s):
		s.witness.Heart89.draw_cloth(self,h,s,p)
		return
	if Border103.live(s):
		Border103.draw(self,h,s,p)
		return
	if Gates102.live(s):
		Gates102.draw(self,h,s,p)
		return
	if Portico87.live(s):
		Portico87.draw(self,h,s,p)
		return
	if Clay86.live(s):
		Clay86.draw(self,h,s,p)
		return
	if Formation81.live(s):
		Formation81.draw(self,h,s,p)
		return
	var i:int=s.current()
	var row:Array=CASES[i]
	var n:int=stages.get(i,0)
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,row[1],m.x,m.y+40,590,h.GOLD,h.TITLE,33)
	r._paragraph(h,row[2],p+Vector2(41,75),576,90)
	match row[0]:
		HOURS:
			for a in 12:
				var point:=m+Vector2((a-5.5)*45.,194)
				h.gem(point,12 if n==a else 5,Color("f5d27c") if a==n else h.IVORY)
				if a==hour(i):h.draw_circle(point,17.,Color("70d4df"),false,3.,true)
			button(h,m,"sun","Четверть круга",-146,274,278.)
			button(h,m,"hand","На час назад",146,274,278.)
			button(h,m,"mark","Сверить с выемкой",0,355,426.,true)
		BEAT,HAND,ORDER,TRACK:
			var options:=["Вверх","Вправо","Вниз","Влево"]
			if row[0]==TRACK:
				track_area=Rect2(m+Vector2(-295,151),Vector2(590,86))
				h.draw_rect(track_area,Color("244539"))
				if pointer!=-20:h.draw_line(start,start+arrow.limit_length(92.),h.GOLD,4.,true)
			var line:=""
			var size:=limit(i)
			for j in size:
				var word:String=options[direction(i,j)] if row[0]==TRACK else ""
				if row[0]==BEAT:
					word=["Удар","Пауза"][int(beats(i)[j])]
					options=["Удар","Пауза"]
				elif row[0]==HAND:
					options=["Сжать","Коснуться","Раскрыть"]
					word=options[(i+j+1)%3]
				elif row[0]==ORDER:
					options=LISTS[i].duplicate()
					for z in 1+i%2:options.push_front(options.pop_back())
					word="?"
				if row[0]!=ORDER:r._fit(h,word,m.x+(j-(size-1)*.5)*(554./size),m.y+197,550./size,h.GOLD if n==j else Color("78bfb4"),h.BODY,23)
				elif j<n:line+=LISTS[i][j]+"   "
			if row[0]==ORDER:r._fit(h,line if n else "Расставь по очереди",m.x,m.y+195,580,h.GOLD,h.BODY,21)
			for j in options.size():
				var spacing:=596./options.size()
				button(h,m,str(j),options[j],(j-(options.size()-1)*.5)*spacing,276,spacing-9)
			if i==31:
				button(h,m,"reset","Сначала",-150,354,268.)
				h.button("saga_field_begin",s.field.OFFER[i],m+Vector2(150,354),274,true,67)
			else:button(h,m,"reset","Сначала",0,354,317.)
		PRINT,MIRROR:
			for j in 8:
				var angle:=TAU*j/8.
				var q:=Vector2(sin(angle),-cos(angle))
				var base:=m+Vector2(0,221)
				h.gem(base+q*53.,8 if j==offset(i) else 4,Color("79d0eb") if j==offset(i) else h.IVORY)
				if j==n:h.draw_line(base,base+q*41.,h.GOLD,5.,true)
			button(h,m,"turn","Поворот",-203,215,187.)
			button(h,m,"reflect","Зеркально",203,215,187.)
			button(h,m,"set","Совместить",0,342,410.,true)
		COURT:
			for j in 3:
				var width:=3+posmod(j-i,3)*2
				var base:=m+Vector2(181*(j-1),205)
				for side in [-1,1]:h.draw_rect(Rect2(base+Vector2(side*7*width-8,-26),Vector2(16,52)),h.GOLD)
				if n:h.words(str(width),base,21,h.IVORY)
				button(h,m,str(j),["Запад","Центр","Восток"][j],181*(j-1),284,172.)
			button(h,m,"rank","Измерить проходы",0,357,440.)
	r._fit(h,problem if problem!="" else ("Веди пальцем по полосе или нажимай кнопки." if row[0]==TRACK else "Можно отложить исследование и вернуться."),m.x,m.y+422,585,Color("eaaf78"),h.BODY,21)

class Carver extends "res://wild/places/atelier.gd":
	func window(channel:int,token:int)->Mesh:
		rng.seed=34269
		# The ownership of the token does not determine who gets the channel.
		for x in S:
			box(x*.61,.77,0,.087,1.54,.094,OAK,WOOD)
			band(x*.61,0.,.44,.076,.099,BRASS,METAL)
		box(0,.97,.0,1.19,.91,.064,DARK,STONE)
		for y in [.48,1.46]:box(.0,y,0.,1.44,.087,.18,BEAM,WOOD)
		if channel==0:
			for x in S:
				box(x*.289,.97,.036,.54,.86,.021,Color("c17736"),GLASS)
				for y in [.75,1.18]:
					box(x*.29,y,.057,.49,.377,.022,Color("fabe63"),LIGHT)
				for j in 4:
					rod(Vector3(x*(.19+j*.038),.93,.1),Vector3(x*(.173+j*.055),1.065-absf(j-1.4)*.043,.11),.014,ROSE,CLOTH,6)
				jewel(x*.245,.875,.105,.089,ROSE,CLOTH)
			box(0,.97,.073,.059,.94,.064,OAK,WOOD)
		else:
			var old:=Vector3(-.5,.68,.064)
			for j in 7:
				var next:=Vector3(-.5+.16*j,.76+.068*j+.137*sin(j*2.),.083)
				if j:rod(old,next,.012,IVORY,LIGHT,6)
				jewel(next.x,next.y,.11,.054,WATER_BLUE if j%2 else IVORY,LIGHT)
				old=next
			flag(.51,1.47,.13,.3,.41,Color("278baa"))
		if token>=0:
			var x:=-.49 if token==0 else .49
			rod(Vector3(x,1.48,.15),Vector3(x,1.23,.15),.014,WATER_BLUE,CLOTH)
			jewel(x,1.23,.15,.091,BRASS,METAL)
		return finish()

	func front(mode:int,open:bool,side:int,i:int)->Mesh:
		rng.seed=34000+i
		if i==20 and not open and side==0:
			for z in [-.21,.0,.21]:box(0,.45,z,1.52,.082,.186,OAK,WOOD)
			for x in [-.53,.53]:
				box(x,.24,0,.094,.44,.53,IRON,METAL)
				box(x,.72,-.23,.102,.86,.12,IRON,METAL)
			box(0,1.,-.22,1.45,.25,.083,BEAM,WOOD)
		else:
			box(.0,.53,.0,.114,1.06,.138,BEAM,WOOD)
			box(.0,.93,.0,1.26,.91,.10,BRONZE,METAL)
			box(.0,.93,.07,1.14,.79,.056,DARK,STONE)
			if mode in [HOURS,BEAT,PRINT,MIRROR] and open:
				for j in 12:
					var a:=TAU*j/12.
					box(.32*sin(a),.93+.32*cos(a),.116,.053,.065,.032,IVORY,STONE)
				rod(Vector3(0,.93,.12),Vector3(.22,1.10,.19),.035,BRASS,METAL)
				jewel(0,.93,.17,.069,WATER_BLUE,LIGHT)
			else:
				for j in 5:
					box(.0,1.23-.144*j,.122,.75 if j%2 else .91,.062,.03,IVORY if open else (WATER_BLUE if side==0 else BRASS),CLOTH)
				jewel(.43,.67,.15,.097,ROSE,METAL)
		return finish()
