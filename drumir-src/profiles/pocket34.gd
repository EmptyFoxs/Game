extends RefCounted
# Only the single-file player needs this mirror. The HTTP player uses Godot's
# normal userfs. Never deserialize browser text as ConfigFile or Resource.
var store
var last:={}
var warned:=false

func open():
	store=null
	if not OS.has_feature("web"):return
	var browser=JavaScriptBridge.get_interface("window")
	if browser!=null and str(browser.location.protocol) in ["file:","content:"]:
		store=browser.drumirFile34

func _warn(roster):
	if warned:return
	warned=true
	roster.message="Нет автосохранения в браузере. Скопируй код героя."
	roster.g.note(roster.message,6.)

func restore(roster):
	if store==null:return
	var active:=int(store.current())
	for id in roster.SLOTS:
		if FileAccess.file_exists(roster.path(id)):continue
		var raw=store.readSlot(id)
		if not raw is String or raw.is_empty():continue
		var cfg=roster.transfer.decode(raw)
		if cfg!=null and roster._write(cfg,roster.path(id)):
			last[id]=raw
	if active>=0 and active<roster.SLOTS and last.has(active):
		roster.selected=active
		roster.remembered=active
	elif not last.is_empty():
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
