extends RefCounted
# IDBFS flushes asynchronously. Keep the same bounded DR34 mirror for an
# interrupted HTTP save as for file://. Never parse browser text as a resource.
var hosted:=false
var store
var last:={}
var warned:=false

func open():
	store=null
	if not OS.has_feature("web"):return
	var browser=JavaScriptBridge.get_interface("window")
	if browser==null:return
	var protocol:=str(browser.location.protocol)
	hosted=protocol in ["http:","https:"]
	if hosted:store=browser.drumirJournal34
	elif protocol in ["file:","content:"]:store=browser.drumirFile34

# Mark the snapshot before the temporary file is written. The revision is
# shared by the Godot file and the DR34 copy. No wall clock or mtime race.
func stamp(roster,id:int,cfg:ConfigFile):
	if not hosted or store==null or not cfg.has_section("hero"):return
	var previous:=ConfigFile.new()
	var line:=0
	var rev:=0
	if previous.load(roster.path(id))==OK:
		line=_value(previous,"line34")
		rev=_value(previous,"rev34")
	if line==0:line=1+(randi()<<16)+randi_range(0,65535)
	cfg.set_value("game","line34",line)
	cfg.set_value("game","rev34",1+mini(rev,9007199254740990))

func _value(cfg:ConfigFile,key:String)->int:
	var n=cfg.get_value("game",key,0)
	return n if n is int and n>0 and n<=9007199254740991 else 0

func _recoverable(old:ConfigFile,next:ConfigFile)->bool:
	var line:=_value(old,"line34")
	return hosted and line>0 and line==_value(next,"line34") and _value(old,"rev34")<_value(next,"rev34")

func _warn(roster):
	if warned:return
	warned=true
	roster.message="Нет автосохранения в браузере. Скопируй код героя."
	roster.g.note(roster.message,6.)

func restore(roster):
	if store==null:return
	var active:=int(store.current())
	for id in roster.SLOTS:
		var present:=FileAccess.file_exists(roster.path(id))
		if present and not hosted:continue
		var raw=store.readSlot(id)
		if not raw is String or raw.is_empty():continue
		var cfg=roster.transfer.decode(raw)
		if cfg==null:continue
		if present:
			var old:=ConfigFile.new()
			if old.load(roster.path(id))!=OK:continue
			if not _recoverable(old,cfg):
				if _value(old,"line34")>0 and _value(old,"line34")==_value(cfg,"line34") and _value(old,"rev34")==_value(cfg,"rev34"):
					last[id]=raw
				continue
		if roster._write(cfg,roster.path(id)):last[id]=raw
	if active>=0 and active<roster.SLOTS and last.has(active):
		roster.selected=active
		roster.remembered=active
	elif not last.is_empty() and not roster._valid(roster.selected):
		roster.selected=last.keys()[0]
		roster.remembered=roster.selected

func commit(roster,id:int,cfg:ConfigFile):
	if store==null or not cfg.has_section("hero"):return
	var raw:String=roster.transfer.encode(cfg)
	if raw.is_empty() or (raw!=last.get(id) and not store.writeSlot(id,raw)):
		_warn(roster)
		return
	last[id]=raw
	if id==roster.selected:select(roster)

func select(roster):
	if store!=null and last.has(roster.selected) and not store.selectSlot(roster.selected):
		_warn(roster)
