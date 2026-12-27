extends RefCounted

# A lamp can only be moved once. The second decision belongs to the people at
# that lamp. The knot can only be finished at the other end of the walk.
const NAMES=[["Аксинья","Савел"],["Ярина","Гордей"]]
const STORY=[
	[
		"Я гляжу, из будки свет. А отец всё стоит за дверью. Ты чего не входил, пап?",
		"Думал, опять сборщик. С меня за тот рейс до сих пор требуют пошлину.",
		"Я стукнула ложкой по чашке. Два раза, потом один. Как мы в тумане.",
		"Вот тогда я и вошёл. Что привязать к веслу, чтобы следующий не боялся?"
	],[
		"Карта велела идти прямо. Я ещё спросила, где у моста перила.",
		"Какие перила, Ярина? Там две сваи из воды торчат! Ты ж велела разуться.",
		"А сам уже в воду лез! Я на весле огонь увидела. Так мы и вышли на дорогу.",
		"У будки ещё люди ждут переправы. Как им показать, куда идти?"
	]]
const REPLIES=[
	["Я затяну петлю так, чтобы её можно было развязать одной рукой.",
	"[Мел повторяет стук на фляге. Из будки отвечают. Он сияет.]",
	"Держит ложку левой. Я угадал про пропил. Дай-ка подточу ей край.",
	"Савел трёт ладони. Я оставлю мазь. Дочь сама ему передаст.",
	"Два удара и один. Долго я учил сигналы. А этот знаю с детства."],
	["По воде видны старые сваи. К такой даже лодку уже не привяжешь.",
	"[Мел зачёркивает мост на карте Ярины и рисует рядом пару сухих сапог.]",
	"На левом сапоге даже пряжку не застегнул. Дай-ка подтяну.",
	"Белые полосы на его ногах от холода. Хорошо, что не пошли вброд.",
	"Веди нас последним, Гордей. Кто однажды чуть не отстал, оглянется первым."]]
const REQUEST=[
	["Кто угодно должен знать, что здесь пустят к огню. Возьми охру. Покажи путь всем.",
	"Сборщик тоже увидит стрелку. Лучше наш узел. Лодочники его узнают."],
	["Хватит уже рисовать мосты. Оставим у будки стрелку к настоящей дороге.",
	"Если сборщик найдёт обход, опять поставит шлагбаум. Оставь знак для проводников."]]
const ENDING=[
	["Зашёл чужой человек. Спросил, где платить. А Аксинья поставила третью чашку.",
	"Я нашёл у порога два весла. Одно новое, другое моё. Узел узнали."],
	["У весла собралась целая очередь. Пришлось чертить новую карту прямо на земле.",
	"Проводники уже водят здесь людей по двое. Сборщик всё караулит свой мост."]]

var lit_day:=0
var request:=0 # 1 = public arrow, 2 = discreet signal
var tied:=false
var beat:=0
var party:=[]
var cord:=""
var missed:=false

func reset():
	lit_day=0
	request=0
	tied=false
	close()

func close():
	beat=0
	party.clear()
	cord=""
	missed=false

func read_save(cfg:ConfigFile,result:int):
	reset()
	if result==0:return
	# dev1 had no date. Its original reward and light are already committed.
	var day=cfg.get_value("explore","light_day28",0)
	if day is int and day>=0 and day<=1000000000:lit_day=day
	var sign=cfg.get_value("explore","sign28",0)
	if sign is int and sign in [1,2]:
		request=sign
		tied=is_same(cfg.get_value("explore","tied28",false),true)

func write(cfg:ConfigFile):
	cfg.set_value("explore","light_day28",lit_day)
	cfg.set_value("explore","sign28",request)
	cfg.set_value("explore","tied28",tied)

func ready(a)->bool:
	return a.result!=0 and (lit_day==0 or a.g.watch.day()>lit_day)

func audience(a)->bool:
	return ready(a) and a.scene==2-a.result

func errand(a)->bool:
	return ready(a) and request!=0 and a.scene==a.result-1

func pattern(result:int)->String:
	return ["ЛЛП","ПЛП"][result-1] if request==1 else ["ППЛ","ЛПЛ"][result-1]

func guide(a)->String:
	var target:String="к веслу на востоке" if a.result==1 else "к будке на западе"
	return "Вернись "+target+". "+("Закрепи стрелку" if request==1 else "Завяжи тайный узел")+" по образцу."

func recap(result:int)->String:
	if result==1:return "Стрелка зовёт всех к огню. В будке теперь три чашки." if request==1 else "Синий узел привёл старых друзей Савела. У двери пара вёсел."
	return "Стрелка у будки ведёт к веслу. На дороге появилась новая карта." if request==1 else "У будки тайный узел. Проводники ходят в обход пошлины."

func hint(a)->String:
	if tied:return recap(a.result)
	if request:return guide(a)
	var where:String="у будки" if a.result==1 else "у весла"
	return ("Поговори с лодочниками " if a.result==1 else "Поговори с путниками ")+where+"."

func begin(a):
	close()
	for id in a.g.trail.company.party:
		if id is int and id>=0 and id<5 and not id in party:party.append(id)
	_speak(a)

func line(a)->Array:
	var r:int=a.result-1
	if tied:return [1 if r==0 else 0,ENDING[r][request-1]]
	if request:return [request-1,REQUEST[r][request-1]]
	if beat<4:return [beat%2,STORY[r][beat]]
	var id:int=party[beat-4]
	return [id+2,REPLIES[r][id]]

func speaker(a,id:int)->String:
	if id<2:return NAMES[a.result-1][id]
	return a.g.trail.company.name_of(id-2)

func _speak(a):
	var row:=line(a)
	a.cue(row[0] if row[0]<2 else -1)
	if row[1].begins_with("["):a.g.trail.speech.stop()
	else:a.g.trail.speech.say(a.g.trail,row[1],speaker(a,row[0]))

func command(a,cmd:String):
	if not (audience(a) or errand(a)) or a.w.pos().distance_to(a.POINTS[a.scene])>a.w.DIST:return
	if audience(a):
		if request:return
		if beat<3+party.size():
			if cmd!="wander28_next":return
			beat+=1
		else:
			if not cmd in ["wander28_arrow","wander28_secret"]:return
			request=1 if cmd=="wander28_arrow" else 2
			a.g.save_game()
		a.note=""
		_speak(a)
	elif not tied and cmd in ["wander28_left","wander28_right"]:
		cord+=("Л" if cmd=="wander28_left" else "П")
		missed=not pattern(a.result).begins_with(cord)
		if missed:
			cord=""
		elif cord.length()==3:
			tied=true
			a.rebuild()
			a.g.sound.play("rune")
			a.g.save_game()

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var title:String
	var body:String
	var sub:=""
	var place:String=a.SIGNS[a.scene]
	if audience(a):
		var row:=line(a)
		title=speaker(a,row[0])
		body=row[1]
		if request:
			sub=hint(a)
		elif beat<3+party.size():
			h.button("wander28_next","Дальше",c+Vector2(0,43),450,true,66)
		else:
			sub="Какой знак оставить "+("у весла?" if a.result==1 else "у будки?")
			h.button("wander28_arrow","Стрелку для всех",c+Vector2(0,-12),450,true,62)
			h.button("wander28_secret","Узел для своих",c+Vector2(0,60),450,false,62)
		if a.result==1:h.button("wander28_rest","Отдохнуть",c+Vector2(0,144),450,false,62)
	else:
		title="Путевая стрелка" if request==1 else "Тайный узел"
		body=recap(a.result) if tied else "Проведи концы ленты через петлю в этом порядке."
		if not tied:
			var parts:=PackedStringArray()
			for i in 3:parts.append("левый" if pattern(a.result)[i]=="Л" else "правый")
			sub="   ·   ".join(parts)
			for i in 3:
				var pos:=c+Vector2((i-1)*88,14)
				h.gem(pos,13,h.GOLD if i<cord.length() else Color("506976"))
			atlas._fit(h,"Лента выскользнула. Начни заново." if missed else "Петля %d из 3"%(cord.length()+1),c+Vector2(0,65),476.,20,h.IVORY)
			h.button("wander28_left","Левый",c+Vector2(-116,149),215,false,67)
			h.button("wander28_right","Правый",c+Vector2(116,149),215,false,67)
	h.words(place.to_upper()+"     /     "+a.g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	atlas._fit(h,title,c+Vector2(0,-221),492.,46,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),222.)
	atlas._two_lines(h,body,c+Vector2(0,-125),493.,22,h.IVORY)
	if sub!="":atlas._two_lines(h,sub,c+Vector2(0,-63),492.,19,h.BLUE)
	if a.note!="":atlas._two_lines(h,a.note,c+Vector2(0,205),484.,17,h.GOLD)
	h.button("wander28_back","В путь",c+Vector2(0,255),450,false,65)
