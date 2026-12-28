extends RefCounted
## The subtitle clock owns the scene. A mute, a fast choice, loss of focus or
## an absent system language must never stall a save or prolong an encounter.
const Lines=preload("res://dub23/lines.gd")
const Bank=preload("res://listen33/bank.gd")
const PAGE="trail_dub23"
const MODES=["Все диалоги","Только записи","Выключена"]
const LEVELS=[45,65,85,100]
const PITCH=[.89,1.08,.82,1.01]
const RATE=[.98,1.03,.94,.99]
const ROLES={"Стеша":3,"Домна":1,"Аксинья":1,"Савел":0,"Ярина":3,"Гордей":2,"Мастер":0,"Мира":1,"Капитан":2,"Жрица":3,"Страж у спуска":2,"Бригадир":0,"Мел":1,"Кузнец":0,"Торговка":1,"Смотритель":2,"Барабанщик":1,"Сменщик":0,"Старый солдат":2,"Караульный":2,"Дубликат приказа":2,"Знаменосец":0,"guard":2,"merchant":1,"priest":3,"herald":0,"smith":0,"gravekeeper":2}
var mode:=0
var loudness:=2
var accent:=0
var speed:=1
var voices:=PackedStringArray()
var track:AudioStreamPlayer
var serial:=0
var queued:=[]
var _speaking:=false
var _next_try:=0
var _last_page:="pause"
var _caption:=""
var _in_focus:=true
var _sample:=0

func _setting(cfg:ConfigFile,key:String,fallback:int,limit:int)->int:
	var v=cfg.get_value("game",key,fallback)
	return v if v is int and v>=0 and v<=limit else fallback

func read_save(cfg:ConfigFile):
	mode=_setting(cfg,"dub23",0,2)
	loudness=_setting(cfg,"volume23",2,3)
	speed=_setting(cfg,"tempo23",1,2)
	accent=_setting(cfg,"accent23",0,255)
	stop()

func write(cfg:ConfigFile):
	cfg.set_value("game","dub23",mode)
	cfg.set_value("game","volume23",loudness)
	cfg.set_value("game","tempo23",speed)
	cfg.set_value("game","accent23",accent)

func supported()->bool:
	if DisplayServer.get_name()=="headless":return false
	return OS.has_feature("android") or OS.has_feature("web") or OS.get_name() in ["Windows","macOS","iOS"]

func refresh():
	if not supported():return
	voices=DisplayServer.tts_get_voices_for_language("ru")
	if voices.is_empty():
		for v in DisplayServer.tts_get_voices():
			if str(v.get("language","")).to_lower().begins_with("ru"):voices.append(str(v.id))
	_next_try=Time.get_ticks_msec()+900

func scene(t,ending:=false)->Array:
	var index:int=12+t.living.ending(t) if ending else t.index
	if index<0 or index>=Lines.ACTS.size():return []
	var beats:=[]
	for j in 3:
		var row:Array=Lines.ACTS[index][j]
		var phrase:String=row[1]
		var key:="v%02d_%d"%[index,j]
		var path:="res://dub23/"+key+".ogg"
		var duration:=maxf(2.65,1.02+phrase.length()/(12.15*RATE[row[0]]))
		if ResourceLoader.exists(path):
			var clip:AudioStream=load(path)
			if clip:duration=clip.get_length()+.22
		beats.append({"key":key,"text":phrase,"speaker":Lines.CAST[row[0]],"duration":duration})
	return beats

func stop():
	if is_instance_valid(track):track.stop()
	if _speaking and supported():DisplayServer.tts_stop()
	_speaking=false
	queued.clear()

func focus(enabled:bool):
	_in_focus=enabled
	if not enabled:stop()

func _read(phrase:String,role:int,film:bool):
	var voice:=voices[(role+accent)%voices.size()]
	var tempo:float=RATE[role]*(1. if film else [.86,1.,1.16][speed])
	serial=(serial+1)%1000000
	var words:=phrase.replace("«","").replace("»","").replace("…",". ").replace("·",", ").replace("[","").replace("]","")
	DisplayServer.tts_speak(words,voice,LEVELS[loudness],PITCH[role],tempo,serial,true)
	_speaking=true

func recording(phrase:String,speaker:String)->String:
	var role:Dictionary=Bank.TAKES.get(speaker,{})
	var key:String=role.get(phrase,"")
	return "" if key.is_empty() else "res://listen33/"+key+".ogg"

# Mute and the lack of a device voice must not change the edit.
func align_recordings(beats:Array):
	for cue in beats:
		if not cue.key.is_empty():continue
		var path:=recording(cue.text,cue.speaker)
		if path.is_empty() or not ResourceLoader.exists(path):continue
		var clip:AudioStream=load(path)
		if clip:cue.duration=maxf(3.,clip.get_length()+.22)

func play(t,key:String,phrase:String,speaker:String):
	stop()
	if mode==2 or t.g.muted or not _in_focus or phrase.is_empty():return
	var film:=not key.is_empty()
	var path:="res://dub23/"+key+".ogg" if film else recording(phrase,speaker)
	if not path.is_empty() and ResourceLoader.exists(path):
		if not is_instance_valid(track):
			track=AudioStreamPlayer.new()
			track.process_mode=Node.PROCESS_MODE_ALWAYS
			t.g.add_child(track)
		track.volume_db=linear_to_db(LEVELS[loudness]*.01)
		track.stream=load(path)
		track.play()
		return
	if mode!=0 or not supported():return
	if voices.is_empty():refresh()
	var role:int=ROLES.get(speaker,abs(speaker.hash())%4)
	if voices.is_empty():
		queued=[phrase,role,film,Time.get_ticks_msec()+2000]
		return
	_read(phrase,role,film)

func say(t,phrase:String,speaker:String):
	play(t,"",phrase,speaker)

func tick():
	if queued.is_empty():return
	var now:=Time.get_ticks_msec()
	if now>queued[3]:
		queued.clear()
		return
	if now<_next_try:return
	refresh()
	if not voices.is_empty():
		_read(queued[0],queued[1],queued[2])
		queued.clear()

func back(t):
	stop()
	t.g.panel(_last_page)

func command(t,cmd:String)->bool:
	if not cmd.begins_with("dub23"):return false
	var g=t.g
	if cmd=="dub23" and g.page in ["pause","trail_map","trail_final"]:
		_last_page=g.page
		refresh()
		_caption=""
		g.panel(PAGE)
		return true
	if g.page!=PAGE:return true
	stop()
	_caption=""
	match cmd:
		"dub23_mode":mode=(mode+1)%3
		"dub23_level":loudness=(loudness+1)%4
		"dub23_voice":
			refresh()
			accent=(accent+1)%maxi(1,voices.size())
		"dub23_speed":speed=(speed+1)%3
		"dub23_test":
			refresh()
			if g.muted:_caption="Включи общий звук в паузе."
			elif mode==2:_caption="Включи озвучку первой кнопкой."
			else:
				var pick:Array=[[0,0],[0,1],[2,0],[4,0]][_sample]
				var entry:Array=Lines.ACTS[pick[0]][pick[1]]
				play(t,"v%02d_%d"%pick,entry[1],Lines.CAST[entry[0]])
				_sample=(_sample+1)%4
				_caption=Lines.CAST[entry[0]]+"   ·   "+entry[1] if is_instance_valid(track) or not voices.is_empty() else "Нужен русский голос в настройках синтеза речи устройства."
			g.hud.queue_redraw()
			return true
		_:return true
	g.save_game()
	g.hud.queue_redraw()
	return true

func draw(t,h):
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("040910bf"))
	t.journal._frame(h,Rect2(c-Vector2(472,298),Vector2(944,596)))
	h.words("Озвучка",c+Vector2(0,-230),44,h.HIGHLIGHT,h.TITLE)
	h.words("Субтитры показываются во всех режимах",c+Vector2(0,-175),21,h.IVORY)
	h.button("dub23_mode",MODES[mode],c+Vector2(-196,-94),376,false,65)
	h.button("dub23_level","Громкость   %d%%"%LEVELS[loudness],c+Vector2(196,-94),376,false,65)
	var voice:="Проверить голоса" if voices.is_empty() else "Голос   %d / %d"%[accent%voices.size()+1,voices.size()]
	h.button("dub23_voice",voice,c+Vector2(-196,-12),376,false,65)
	h.button("dub23_speed","Синтез   ×"+["0,86","1","1,16"][speed],c+Vector2(196,-12),376,false,65)
	var hint:="Сначала звучит запись. Голос устройства читает остальные реплики."
	if voices.is_empty():hint="Записи работают без сети. Остальные реплики доступны в субтитрах."
	if mode==1:hint="Без системного голоса. Записи в городе, у костра и в главах 1–12 и 37–48."
	if mode==2:hint="Озвучка выключена. Все реплики доступны с субтитрами."
	if t.g.muted:hint="Общий звук выключен. Включить его можно в паузе."
	t.g.wild.atlas._fit(h,hint,c+Vector2(0,64),835.,21,Color("8ed8d6"))
	t.g.wild.atlas._fit(h,_caption,c+Vector2(0,127),842.,21,h.IVORY)
	h.button("trail_back","Назад",c+Vector2(-173,218),308,false,66)
	h.button("dub23_test","Послушать",c+Vector2(173,218),308,true,66)
