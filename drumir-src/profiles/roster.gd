extends RefCounted

# Slot zero is the untouched path of the original single-hero release. All new
# heroes get their own save. Choosing "New" alone never moves the active slot.
const Hero = preload("res://character.gd")
const Transfer = preload("res://profiles/transfer.gd")
const ROWS=3
const SLOTS=36
var g
var base:=""
var selected:=0
var remembered:=0
var archive:=false
var has_legacy:=false

func _source(id:int)->String:
	if not archive:return path(id)
	return g.LEGACY_SAVE if id==0 else g.LEGACY_SAVE+".hero"+str(id+1)+".cfg"

func _archive(enabled:bool):
	archive=enabled
	page=0
	message=""
	_refresh()

var cards:=[]
var page:=0
var message:=""
var transfer=Transfer.new()

func setup(game):
	g=game
	base=g.save_path
	if base==g.SAVE:
		archive=true
		for i in SLOTS:
			if FileAccess.file_exists(_source(i)):
				has_legacy=true
				break
		archive=false
	var index:=ConfigFile.new()
	if index.load(base+".profiles")==OK:
		var id:int=clampi(int(index.get_value("heroes","active",0)),0,SLOTS-1)
		# An externally restored single-hero backup takes priority over an
		# older selection. Other slots remain available in the roster.
		if id!=0 and index.get_value("heroes","original","missing")==_fingerprint() and _valid(id):
			selected=id
		remembered=id
	g.save_path=path(selected)

func _fingerprint()->String:
	return FileAccess.get_sha256(base) if FileAccess.file_exists(base) else ""

func path(id:int)->String:
	return base if id==0 else base+".hero"+str(id+1)+".cfg"

func _valid(id:int)->bool:
	var cfg:=ConfigFile.new()
	return id>=0 and id<SLOTS and cfg.load(path(id))==OK and Hero.new().read_save(cfg)

func _write(cfg:ConfigFile,target:String)->bool:
	var temp:=target+".tmp"
	if cfg.save(temp)!=OK:return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(target))==OK

func _vacant()->int:
	for id in SLOTS:
		if not FileAccess.file_exists(path(id)):return id
		# The settings menu may have written a file before the first hero.
		if id==0:
			var cfg:=ConfigFile.new()
			if cfg.load(path(id))==OK and not cfg.has_section("hero"):return id
	return -1

func prepare()->bool:
	var slot:=_vacant()
	if slot<0:
		open()
		message="Все места заняты"
		return false
	selected=slot
	g.save_path=path(selected)
	return true

# Updating this pointer after the save is committed also protects an existing
# hero against app shutdown while the next one is still being designed.
func committed():
	if not g.has_save or remembered==selected:return
	var index:=ConfigFile.new()
	index.set_value("heroes","active",selected)
	if selected!=0:index.set_value("heroes","original",_fingerprint())
	if _write(index,base+".profiles"):
		remembered=selected
	else:push_warning("Cannot save active hero selection")

func label()->String:
	var name:String=g.build.hero_name
	if name.length()>10:name=name.left(9)+"…"
	return "Герои   ·   "+name

func _refresh():
	cards.clear()
	for id in SLOTS:
		var cfg:=ConfigFile.new()
		if not FileAccess.file_exists(_source(id)) or cfg.load(_source(id))!=OK:continue
		var hero=Hero.new()
		if not hero.read_save(cfg):continue
		var xp:=maxi(0,int(cfg.get_value("city","xp",0)))
		cards.append({"id":id,"hero":hero,"xp":xp,"silver":maxi(0,int(cfg.get_value("city","silver",0)))})
	page=clampi(page,0,_pages()-1)
	g.hud.zones.clear()

func _pages()->int:
	return maxi(1,ceili(cards.size()/float(ROWS)))

func open():
	archive=false
	g.panel("profiles")
	message=""
	_refresh()
	for j in cards.size():
		if cards[j].id==selected:page=floori(j/float(ROWS))

func _activate(id:int)->bool:
	var previous:=selected
	selected=id
	g.save_path=path(id)
	g.load_profile()
	if not g.has_save:
		selected=previous
		g.save_path=path(selected)
		g.load_profile()
		return false
	g.tune_rendering()
	g.sun.shadow_enabled=g.shadows
	g.sound.set_enabled(not g.muted)
	committed()
	return true

func _play(id:int):
	if not _valid(id):
		message="Не удалось прочитать героя"
		return
	if selected!=id or not g.has_save:
		if not _activate(id):
			message="Не удалось открыть сохранение"
			return
	g.panel("title")
	g.command("continue")

func rename(value:String,id:int):
	var cfg:=ConfigFile.new()
	var name:String=Hero.new().clean_name(value)
	if name.is_empty() or not _valid(id) or cfg.load(path(id))!=OK:
		message="Не удалось изменить имя"
		return
	cfg.set_value("hero","name",name)
	if not _write(cfg,path(id)):
		message="Не удалось записать имя"
		return
	if selected==id:g.build.hero_name=name
	elif id==0:
		remembered=-1
		committed()
	_refresh()
	message="Новое имя   ·   "+name

func import_hero(code:String)->bool:
	var cfg=transfer.decode(code)
	if cfg==null:
		message="Проверь код героя и версию игры"
		return false
	var slot:=_vacant()
	if slot<0:
		message="Все места заняты"
		return false
	if not _write(cfg,path(slot)):
		message="Ошибка записи героя"
		return false
	# On an empty installation settings and the first save share a path.
	# Load the imported hero before allowing any settings to be saved.
	if not g.has_save and not _activate(slot):
		message="Не удалось открыть сохранение"
		return false
	_refresh()
	for i in cards.size():
		if cards[i].id==slot:page=floori(i/float(ROWS))
	message="Герой добавлен   ·   "+str(cfg.get_value("hero","name",""))
	return true

func export_hero(id:int)->String:
	if not _valid(id):return ""
	var cfg:=ConfigFile.new()
	if cfg.load(path(id))!=OK:return ""
	return transfer.encode(cfg)

func back():
	if g.hud.creator.editing():
		g.hud.creator.keyboard.cancel()
	elif transfer.opened:
		transfer.close()
		g.hud.zones.clear()
	elif archive:_archive(false)
	else:g.panel("title")

func command(cmd:String)->bool:
	if cmd in ["confirm","profiles"] and g.page=="title":
		open()
		return true
	if g.page!="profiles":return false
	if g.hud.creator.editing():
		g.hud.creator.keyboard.press(cmd)
		return true
	if cmd=="heroes_back":
		back()
		return true
	if cmd=="heroes_archive" and has_legacy and not transfer.opened:
		_archive(not archive)
		return true
	if archive:
		if cmd=="heroes_prev":page=maxi(0,page-1)
		if cmd=="heroes_next":page=mini(_pages()-1,page+1)
		for entry in cards:
			if cmd=="restore"+str(entry.id):
				var old:=ConfigFile.new()
				if old.load(_source(entry.id))==OK:
					var text:=transfer.encode(old)
					archive=false
					if not import_hero(text):archive=true
					break
		g.hud.zones.clear()
		return true
	if transfer.opened:
		if cmd=="transfer_copy":
			transfer.copy()
		elif cmd=="transfer_paste":
			transfer.paste()
		elif cmd=="transfer_confirm":
			if import_hero(transfer.input.text):transfer.close()
			else:transfer.note=message
		return true
	message=""
	match cmd:
		"new":
			if _vacant()<0:message="Все места заняты"
			else:g.begin_creation()
		"heroes_prev":page=maxi(0,page-1)
		"heroes_next":page=mini(_pages()-1,page+1)
		"heroes_import":transfer.open(g.hud)
		_:
			for info in cards:
				var suffix:=str(info.id)
				if cmd=="hero_play"+suffix:
					_play(info.id)
					break
				if cmd=="hero_rename"+suffix:
					g.hud.creator.keyboard.open(info.hero.hero_name,rename.bind(info.id))
					break
				if cmd=="hero_copy"+suffix:
					var code:=export_hero(info.id)
					if code!="":transfer.open(g.hud,code)
					else:message="Не удалось подготовить код"
					break
	g.hud.zones.clear()
	return true

func draw(h):
	if h.creator.editing():
		h.creator.keyboard.draw()
		return
	h.cover_art()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("080a10b8"))
	if transfer.opened:
		transfer.draw(h)
		return
	var c:Vector2=(h.size*.5).round()
	var panel:=Rect2(c-Vector2(571,329),Vector2(1142,658))
	h.draw_leather(panel,.055)
	h.rim(panel,16,h.GOLD,h.BRASS)
	h.rim(panel.grow(-6),12,Color("705233"),Color("483626"))
	h.words("Архив" if archive else "Герои",c+Vector2(-515,-258),50,h.IVORY,h.TITLE,0)
	if has_legacy:h.button("heroes_archive","К героям" if archive else "Архив",c+Vector2(-232,-259),167,false,53)
	h.words(message if message!="" else ("Возврат создаст отдельную копию героя" if archive else "У каждого героя свой путь и отдельное сохранение"),c+Vector2(508,-261),21,h.GOLD if message!="" else h.BLUE,h.BODY,1)
	h.linework(c+Vector2(0,-198),454)
	if cards.is_empty():
		h.words("Здесь появятся твои герои",c+Vector2(0,-42),40,h.IVORY,h.TITLE)
		h.words("Создай героя или вставь код с другого устройства",c+Vector2(0,20),24,h.BLUE)
	for i in ROWS:
		var n:=page*ROWS+i
		if n>=cards.size():break
		var info:Dictionary=cards[n]
		var hero=info.hero
		var id:=str(info.id)
		var y:float=c.y-126+i*117
		var row:=Rect2(c.x-525,y-51,1050,102)
		var current:bool=info.id==selected and g.has_save and not archive
		h.draw_colored_polygon(h.bevel(row,10),Color("372c20") if current else Color("17181ce6"))
		h.rim(row,10,h.GOLD if current else Color("73604a"),h.BRASS if current else Color("3b332a"))
		h.medallion(Vector2(c.x-468,y),33,[1,6,7][hero.job])
		h.creator._label(hero.hero_name,Vector2(c.x-410,y-15),31,320,h.HIGHLIGHT if current else h.IVORY,0,true)
		h.words("%s   ·   %s"%[hero.RACES[hero.race],hero.JOBS[hero.job]],Vector2(c.x-409,y+21),19,h.BLUE,h.BODY,0)
		h.words("%d опыта"%info.xp,Vector2(c.x-16,y-14),18,h.IVORY)
		h.words("%d серебра"%info.silver,Vector2(c.x-16,y+15),18,h.GOLD)
		if archive:
			h.button("restore"+id,"Вернуть героя",Vector2(c.x+333,y),311,true,68)
			continue
		h.button("hero_rename"+id,"Имя",Vector2(c.x+121,y),106,false,69)
		h.button("hero_copy"+id,"Код",Vector2(c.x+242,y),106,false,69)
		h.button("hero_play"+id,"Играть",Vector2(c.x+405,y),189,true,69)
	var y:=c.y+243
	h.button("heroes_back","Назад",Vector2(c.x-448,y),157,false,72)
	if not archive:h.button("heroes_import","Вставить код",Vector2(c.x-232,y),216,false,72)
	if _pages()>1:
		if page>0:h.button("heroes_prev","‹",Vector2(c.x-54,y),82,false,72)
		h.words("%d / %d"%[page+1,_pages()],Vector2(c.x+66,y),22,h.GOLD)
		if page<_pages()-1:h.button("heroes_next","›",Vector2(c.x+185,y),82,false,72)
	if not archive and cards.size()<SLOTS:h.button("new","Создать героя",Vector2(c.x+389,y),276,true,72)
