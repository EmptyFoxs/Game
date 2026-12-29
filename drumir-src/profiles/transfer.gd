extends RefCounted

# A transport format for a single save. No script paths, Resources, constructed
# objects, executable text or serialized ConfigFile input cross this boundary.
const PREFIX="DR34"
const LIMIT=262144
const MAX_CODE=360000
const Hero=preload("res://character.gd")
const SECTIONS=["hero","game","city","story","chronicle","path","expedition_1","expedition_2","expedition_3",
	"talents","workshop","explore","packs","voices","beacons","caravan","life","saga","district","transport","council","bag","people","crafting","frontier","domain","titans","hunts14","exp15","realm15","retinue","relics","elements","touch16","forge17",
	"souls17","estate17","events17","repute17","guild17","trials17","evolve17","legacy20"]
const CITY_LIMITS={"bag":2,"weapon":3,"armor":3,"patrol":3,"courier":4,"gate33":7}
var opened:=false
var importing:=false
var input:LineEdit
var note:=""
var invalid:=false

func _pack(v:Variant,depth:int)->Variant:
	if depth>12:
		invalid=true
		return null
	match typeof(v):
		TYPE_STRING,TYPE_BOOL,TYPE_INT,TYPE_NIL:return v
		TYPE_FLOAT:return ["f",v]
		TYPE_VECTOR2:return ["v",v.x,v.y]
		TYPE_VECTOR2I:return ["i",v.x,v.y]
		TYPE_DICTIONARY:
			var d:=["d"]
			for k in v:
				d.append(_pack(k,depth+1))
				d.append(_pack(v[k],depth+1))
			return d
		TYPE_ARRAY:
			var a:=["a"]
			for x in v:a.append(_pack(x,depth+1))
			return a
		_:invalid=true
	return null

func _number(x:Variant)->bool:
	return (x is int or x is float) and is_finite(float(x)) and absf(float(x))<=9007199254740991.

func _unpack(v:Variant,depth:int)->Variant:
	if depth>12 or invalid:
		invalid=true
		return null
	if v==null or v is bool:return v
	if v is String and v.length()<=256:return v
	if _number(v) and int(v)==v:return int(v)
	if v is Array and not v.is_empty() and v.size()<8192:
		match v[0]:
			"f":
				if v.size()==2 and _number(v[1]):return float(v[1])
			"i","v":
				if v.size()==3 and _number(v[1]) and _number(v[2]) and absf(v[1])<1000000. and absf(v[2])<1000000.:
					if v[0]=="v":return Vector2(v[1],v[2])
					return Vector2i(int(v[1]),int(v[2]))
			"a":
				var a:=[]
				for i in range(1,v.size()):a.append(_unpack(v[i],depth+1))
				return a
			"d":
				if v.size()%2==1:
					var d:={}
					for i in range(1,v.size(),2):
						var key=_unpack(v[i],depth+1)
						if not (key is String or key is int or key is Vector2i) or d.has(key):
							invalid=true
							return null
						d[key]=_unpack(v[i+1],depth+1)
					return d
	invalid=true
	return null

func encode(cfg:ConfigFile)->String:
	var fields:={}
	for section in cfg.get_sections():
		fields[section]={}
		for key in cfg.get_section_keys(section):
			var value=cfg.get_value(section,key)
			# Some DEV19 local saves predate the portable off-duty flag.
			# Normalise only the unplaced bearer, never other coordinates.
			if section=="saga" and key=="ribbon34" and value is Array and value.size()==3 and value[2] is Vector2 and value[2]==Vector2.INF:
				value=[value[0],value[1],null]
			fields[section][key]=value
	invalid=false
	var raw:=JSON.stringify(_pack(fields,0),"",false,true).to_utf8_buffer()
	if invalid or raw.size()>LIMIT:return ""
	var data:=Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE))
	if data.is_empty():return ""
	return PREFIX+"."+(PREFIX+"."+data).sha256_text().left(16)+"."+data

func _identity(fields:Dictionary)->bool:
	var hero=fields.get("hero")
	if not hero is Dictionary or not hero.get("name") is String or not hero.get("stats") is Array:return false
	if hero.stats.size()!=5 or hero.name!=Hero.new().clean_name(hero.name):return false
	for n in hero.stats:
		if not n is int or n<0 or n>25:return false
	for key in ["race","class","dye"]:
		if not hero.get(key) is int:return false
	return true

func _record(data:Dictionary,source:String)->bool:
	var rec=data.get("story" if source=="voices" else "voyage",{})
	if not rec is Dictionary:return false
	for key in rec:
		if not key is String:return false
		var v=rec[key]
		match key:
			"wheels":
				if not v is Vector2i:return false
			"rescue","act":
				if not v is String:return false
			"steps":
				if not v is Array or v.size()!=4:return false
				for n in v:
					if not n is int:return false
			"side","facts":
				if not v is Dictionary:return false
				for k in v:
					if not k is String or not (v[k] is int or v[k] is bool or v[k] is String):return false
					if k in ["riot","claws"] and not v[k] is int:return false
			"selected","started","hunt":
				if not v is bool:return false
			_:
				if not _number(v):return false
	return true

func _valid_fields(fields:Dictionary)->bool:
	if fields.size()>64 or not _identity(fields):return false
	for section in fields:
		if not section is String or section not in SECTIONS:return false
		var data=fields[section]
		if not data is Dictionary or data.size()>500:return false
		if section in ["voices","beacons"] and not _record(data,section):return false
		for key in data:
			if not key is String or key.length()>80 or not key.is_valid_identifier():return false
			var x=data[key]
			if section=="chronicle" and key=="lamp33" and (not x is int or x<0 or x>2):return false
			if section=="talents" and key in ["n00","n01","n10","n11","n20","n21","n30","n31"]:
				if not x is String or x!=Hero.new().clean_name(x):return false
				continue
			if section=="touch16":
				if key=="minimal":
					if not x is bool:return false
				elif key not in ["button_size","reach","rise"] or not x is int or x not in range(3):return false
			if section=="game" and key in ["adaptive","battery"] and not x is bool:return false
			if section=="game" and key=="shadow_mode22" and (not x is int or x<0 or x>2):return false
			if section=="game" and key=="frame_cap" and (not x is int or x not in [30,60]):return false
			if section=="hunts14" and (key!="trophies" or not x is int or x<0 or x>7):return false
			if section=="district":
				match key:
					"origin","kind":
						if not x is String:return false
					"at":
						if not x is Vector2:return false
					"layouts":
						if not x is Dictionary or x.size()>36:return false
						for k in x:
							if not k is int or k<0 or k>=36 or not x[k] is int or x[k]<1 or x[k]>12:return false
					"marks":
						if not x is Dictionary:return false
						for k in x:
							if not k is String or not x[k] is bool:return false
					"urban","active":
						if not x is bool:return false
					_:
						if not _number(x):return false
			if section in ["transport","titans"] and not x is int:return false
			if section=="city" and key in CITY_LIMITS:
				if not x is int or x<0 or x>CITY_LIMITS[key]:return false
			if section=="packs" and key=="guardians":
				if not x is Dictionary:return false
				for k in x:
					if not k is int or not x[k] is bool:return false
			if (section=="game" and key in ["muted","shadow"]) or (section=="city" and key=="home") or (section=="explore" and key=="active") or (section=="story" and key=="quest"):
				if not x is bool:return false
			if section=="story" and key=="gift":
				if not x is int or x < -1 or x>2:return false
			if section in ["city","explore","path"] or section.begins_with("expedition_"):
				if key in ["position","at","pin","ingress"] and not x is Vector2:return false
				if key in ["known","empty"] and not x is Dictionary:return false
				if key=="known":
					for k in x:
						if not k is int or not x[k] is bool:return false
				if key=="empty":
					for k in x:
						if not k is String or not _number(x[k]):return false
			if section in ["city","game","story","chronicle","talents","workshop","path","caravan","explore"] or section.begins_with("expedition_"):
				if key not in ["position","at","pin","ingress","known","empty","orders"] and not (x is int or x is bool or x is float):return false
	return true

func decode(code:String)->ConfigFile:
	if code.length()>MAX_CODE:return null
	var parts:=code.strip_edges().split(".",true,3)
	if parts.size()!=3 or parts[0]!=PREFIX or parts[2].length()<8:return null
	if parts[1]!=(PREFIX+"."+parts[2]).sha256_text().left(16):return null
	var data:=Marshalls.base64_to_raw(parts[2])
	if data.is_empty():return null
	var raw:=data.decompress_dynamic(LIMIT,FileAccess.COMPRESSION_DEFLATE)
	if raw.is_empty() or raw.size()>LIMIT:return null
	var parser:=JSON.new()
	if parser.parse(raw.get_string_from_utf8())!=OK:return null
	invalid=false
	var fields=_unpack(parser.data,0)
	if invalid or not fields is Dictionary or not _valid_fields(fields):return null
	var cfg:=ConfigFile.new()
	for section in fields:
		for key in fields[section]:cfg.set_value(section,key,fields[section][key])
	if not Hero.new().read_save(cfg):return null
	return cfg

func open(h,code:=""):
	if input==null:
		input=LineEdit.new()
		input.name="HeroTransfer"
		input.placeholder_text="Код героя"
		input.max_length=MAX_CODE
		input.virtual_keyboard_enabled=false
		input.select_all_on_focus=true
		input.add_theme_font_override("font",h.BODY)
		input.add_theme_font_size_override("font_size",22)
		input.add_theme_color_override("font_color",h.IVORY)
		h.add_child(input)
	importing=code.is_empty()
	note=""
	opened=true
	input.editable=importing
	input.text=code
	input.show()
	input.grab_focus()
	input.select_all()
	h.zones.clear()

func close():
	if not opened:return
	input.text=""
	input.release_focus()
	input.hide()
	opened=false

func paste():
	var s:=DisplayServer.clipboard_get().strip_edges()
	if s.length()>=MAX_CODE:
		note="Код слишком длинный"
	elif s.is_empty():
		note="Скопируй код и вставь его в поле"
	else:
		input.text=s
		note="Код вставлен. Нажми «Добавить героя»"

func copy():
	DisplayServer.clipboard_set(input.text)
	input.select_all()
	note="Сохрани скопированный код в заметках"

func draw(h):
	var c:Vector2=(h.size*.5).round()
	input.visible=h.size.x>=h.size.y
	var panel:=Rect2(c-Vector2(490,251),Vector2(980,502))
	h.draw_leather(panel,.06)
	h.rim(panel,15,h.GOLD,h.BRASS)
	h.words("Перенос героя" if importing else "Код героя",c+Vector2(0,-184),46,h.IVORY,h.TITLE)
	h.linework(c+Vector2(0,-145),285)
	h.words("Вставь код героя из версии 0.34 с другого устройства." if importing else "Скопируй код и перенеси его на другое устройство.",c+Vector2(0,-96),24,h.IVORY)
	h.words("Герой займёт новое место. Остальные сохранения останутся." if importing else "В меню «Герои» выбери «Вставить код».",c+Vector2(0,-57),23,h.BLUE)
	input.position=c+Vector2(-431,-15)
	input.size=Vector2(862,65)
	h.words(note,c+Vector2(0,90),21,h.GOLD)
	h.button("heroes_back","Назад",c+Vector2(-323,169),211,false,74)
	if importing:
		h.button("transfer_paste","Вставить",c+Vector2(-70,169),237,false,74)
		h.button("transfer_confirm","Добавить героя",c+Vector2(257,169),343,true,74)
	else:
		h.button("transfer_copy","Скопировать код",c+Vector2(225,169),409,true,74)
