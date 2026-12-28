extends RefCounted

# Positive IDs are the first capture. Negative IDs mark old profiles for
# which only the most recent source was saved. Append new IDs, never reorder.
const ROLES=[
	"", "boar","stag","sting","marsh","ember","frost","shade","weaver","drake","prism",
	"treant","mantis","moth","drummer","lantern","jelly","blossom","lynx","bison","toad",
	"cobra","tortoise","owl","ray","worker","scout","guard","archer","shaman","stalker","warden"
]
# Reserve separate IDs for unseen species, independent of future additions.
const UNKNOWN=1000
const SCENES=[
	"",
	"Я рыл под изгородью ход для полосатых малышей. Сам уже не пролезал.",
	"Когда седьмую липу срубили, я ещё год обходил её по кругу.",
	"В полдень я ложился на раскалённый песок. На моей спине ехали детёныши.",
	"Я носил на клешне кольцо утопленника. Раз в год на берег приходила его дочь.",
	"Раньше во мне пекли хлеб. Первый каравай всегда доставался подмастерью.",
	"Под снегом не видно капканов. Я шёл первым, а стая ступала след в след.",
	"Я собирал имена утонувших. Последнее пришлось вырезать на собственной ладони.",
	"В тумане дети теряли дорогу. Я протянул от дома до школы одну длинную нить.",
	"Мой первый полёт был падением. Мать летела рядом до самой воды.",
	"Меня вставили в окно лазарета. Я раскладывала серый свет на семь цветов.",
	"В моём дупле зимовали пчёлы. Когда я пошёл на войну, они полетели со мной.",
	"Садовник оставлял для меня одну ветку. Я охранял его яблоки до первого снега.",
	"Я летал к окну прачки. Она заслоняла ладонью свечу, чтобы я не обжёгся.",
	"Два удара звали в шахту. Третий я придумал сам, чтобы сын узнавал меня в темноте.",
	"Мне доверили последнюю лодку. Я горел на пустой пристани, пока она не вернулась.",
	"В моём колоколе от хищников пряталась рыба. Щекотно было, когда вывелись мальки.",
	"Между моих лепестков прятали письма. На том берегу их забирал тихий мальчик.",
	"Лесник оставил у пня мясо. Я принесла ему взамен единственное, что умела ловить.",
	"По моим следам стадо шло к воде. Последнюю зиму меня ждали у каждого оврага.",
	"У верфи я пела одна. Однажды из трюма мне ответили на точно такой же ноте.",
	"Ночью медь у горна долго хранила тепло. Кузнец знал и не гасил огонь до весны.",
	"На моём панцире вырезали карту отмелей. Только я помню, где был первый берег.",
	"Я учил птенцов летать беззвучно. Сам же нарочно шумел, чтобы они меня находили.",
	"Лодочник починил мне плавник красной ниткой. По ней он узнавал меня в море.",
	"В штольне я считал удары кирки за стеной. На девятый мы с братом пробили проход.",
	"Я оставлял на развилках ореховые скорлупки. Младшая сестра читала их лучше карт.",
	"Я подпирал ворота плечом, пока в щель протискивали колыбель. Отсюда эта вмятина.",
	"Мои стрелы носили записки через реку. В последней я написал всего одно слово. Жив.",
	"Я лечил страх песней. Перед первой битвой весь отряд спел её для меня.",
	"Один след я всегда заметал. Он вёл к дому человека, который однажды меня отпустил.",
	"В логове я спал у входа. Если замолкал храп хоть одного из моих, я просыпался."
]
const UNNAMED=[
	"Запах дыма. Впереди чьи-то маленькие следы. Я бегу, чтобы догнать их до темноты.",
	"Дверь дрожит под ударами. За моей спиной кто-то шепчет, что осталось ещё немного.",
	"Сначала гаснут окна. Потом звёзды. Я оставляю на тропе свой последний огонёк."
]
const CALLS=["Без зова","Помни дом","Веди меня"]
const HOME=["Вместо погони зверь прикрывает твой след.","На миг ты слышишь дыхание за надёжной дверью.","Тёплый свет ложится на рану."]
const LEAD=["Из чащи доносится короткий рык. Дорога свободна.","Страж первым идёт под удар. Бей следом.","На доспехах врага вспыхивает слабое место."]
const CAPTURE=[
	"Пока след остывал, я ещё пытался встать. Потом всё вокруг сделалось тесным.",
	"Последним я видел знакомую руку. Потом под ладонью остался один камень.",
	"В камне свет поворачивает обратно. В первый миг я подумал, что вернулся домой."]
const GROWTH=4
var origin:=[0,0,0]
var calls:=[0,0,0]
var shelter:=[0,0,0]
var pursuit:=[0,0,0]
var ward:=0.
var ward_time:=0.
var opened:=false

func fresh():
	origin.fill(0)
	calls.fill(0)
	shelter.fill(0)
	pursuit.fill(0)
	clear_ward()
	opened=false

func capture(k:int,role:String,older:=false):
	if origin[k]!=0:return
	var id:=ROLES.find(role)
	if id<=0:id=UNKNOWN+k
	origin[k]=-id if older else id

func write(cfg,section:String):
	for k in 3:
		if origin[k]==0:continue
		cfg.set_value(section,"memory30_origin%d"%k,origin[k])
		cfg.set_value(section,"memory30_call%d"%k,calls[k])
		cfg.set_value(section,"memory30_shelter%d"%k,shelter[k])
		cfg.set_value(section,"memory30_pursuit%d"%k,pursuit[k])

func read_save(cfg,s):
	fresh()
	for k in 3:
		if s.levels[k]<=0:continue
		var id=cfg.get_value(s.SECTION,"memory30_origin%d"%k,0)
		if id is int and id!=0 and id>=-UNKNOWN-2 and id<=UNKNOWN+2:
			var index:=absi(id)
			if index==UNKNOWN+k or (index<ROLES.size() and s.family(ROLES[index])==k):
				origin[k]=id
				var call_id=cfg.get_value(s.SECTION,"memory30_call%d"%k,0)
				if call_id is int and call_id in [1,2]:calls[k]=call_id
				shelter[k]=_replies(cfg,s.SECTION,"memory30_shelter%d"%k)
				pursuit[k]=_replies(cfg,s.SECTION,"memory30_pursuit%d"%k)
				continue
		var known:String=s.sources[k]
		capture(k,known if s.family(known)==k else "",true)

func _replies(cfg:ConfigFile,section:String,key:String)->int:
	var value=cfg.get_value(section,key,0)
	return value if value is int and value>=0 and value<=GROWTH else 0

func clear_ward():
	ward=0.
	ward_time=0.

func advance(dt:float):
	ward_time=maxf(0.,ward_time-dt)
	if ward_time==0.:ward=0.

func absorb(amount:float)->float:
	if ward<=0. or amount<=0.:return amount
	var remainder:=maxf(0.,amount-ward)
	clear_ward()
	return remainder

func progress(k:int,mode:int)->int:
	return shelter[k] if mode==1 else pursuit[k]

func capture_memory(k:int)->String:
	if maxi(shelter[k],pursuit[k])<2:return "После двух откликов душа расскажет о пленении."
	if origin[k]<0:return "Первое пленение осталось за пределами этой памяти."
	return CAPTURE[k]

func species(s,k:int)->String:
	var id:=absi(origin[k])
	if id<=0 or id>=ROLES.size():return "Безымянная душа"
	return s.RANGES.SHORT.get(ROLES[id],"Главарь")

func scene(k:int)->String:
	var id:=absi(origin[k])
	return SCENES[id] if id>0 and id<ROLES.size() else UNNAMED[k]

func key(k:int,mode:int)->String:
	return "souls17:call:%d:%d:%d:%d"%[k,origin[k],calls[k],mode]

func act(s,cmd:String):
	var k:int=s.view
	if cmd=="souls17:close_memory":
		opened=false
		return
	if s.levels[k]<=0 or origin[k]==0:return
	if cmd=="souls17:memory":
		opened=true
		return
	if not opened:return
	for mode in 3:
		if cmd!=key(k,mode) or mode==calls[k]:continue
		if s.g.paths.swap_lock>0.:
			s.note="Подожди четыре секунды без попаданий, чтобы сменить зов."
			return
		calls[k]=mode
		s.g.sound.play("crystal")
		s.g.save_game()
		return

# One effect on the existing third strike. Never add an attack or advance
# the counter here: several companions may be linked to the same stone.
func pulse(g,k:int,tier:int,n:float,q:Vector2,foe:Dictionary)->float:
	if calls[k]==0 or g.hp<=0.:return 0.
	var lead:bool=calls[k]==2
	if not lead:
		if g.hp>=g.max_hp:return 0.
		g.hp=minf(g.max_hp,g.hp+g.max_hp*.005*tier)
	var remembered:Array=pursuit if lead else shelter
	var mature:bool=remembered[k]==GROWTH
	if not mature:
		remembered[k]+=1
		g.save_game()
	var label:String=CALLS[calls[k]]
	var damage:=n*.08*tier if lead else 0.
	if mature:
		if lead:
			label="Охотничье эхо"
			if foe.kind=="boss":damage+=n*.04*tier
			else:
				foe.wind=0.
				foe.stun=maxf(foe.stun,.20+.12*tier)
		else:
			label="Память об укрытии"
			ward=maxf(ward,ceilf(g.max_hp*.018*tier))
			ward_time=5.
	g.floating.append({"p":q+Vector2(0,-1.38),"text":label,"life":1.08,
		"color":Color("ffbb7f") if lead else Color("8fefc2")})
	return damage
