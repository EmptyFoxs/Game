extends RefCounted
## The shot clock uses real elapsed time even when physics is paused. Every
## exit restores the original camera and actors before returning to the case.
const Stage=preload("res://cinema23/tableau.gd")
const PAGE="trail_film23"
const MAX_CLIPS=48
const MemoryShot=preload("res://chronicle/shot32.gd")
const NameShot=preload("res://name27/shot.gd")
const HouseShot=preload("res://house26/shot.gd")
const FordShot=preload("res://ford25/shot.gd")
const Tribunal=preload("res://imprint24/shot.gd")
const RECAPS=["Плата за имя","Последний наряд","Утренний отбой"]
const MINT=Color("a6edda")
var active:=false
var final:=false
var seen_mask:=0
var marks:=[]
var cues:=[]
var shot:Stage
var chapter:=-1
var elapsed:=0.
var duration:=0.
var place:=-1
var title:=""
var _replay:=false
var _old:={}
var _subtitle:=[]
var _width:=0.
var _font:=27
var _opening:=0.
var _finish:=0.
var _last_fx:=-1

func fresh():
	seen_mask=0

func read_save(cfg:ConfigFile):
	var n=cfg.get_value("chronicle","viewed23",0)
	seen_mask=n if n is int and n>=0 and n<=(1<<MAX_CLIPS)-1 else 0

func write(cfg:ConfigFile):
	cfg.set_value("chronicle","viewed23",seen_mask)

func seen(t)->bool:
	return t.index<0 or t.index>=MAX_CLIPS or bool(seen_mask&(1<<t.index))

func start(t)->bool:
	if not t.active or t.index<0 or t.index>=MAX_CLIPS or t.kind!="meet":return false
	if t.g.page not in ["","trail_case","trail_imprint24","trail_ford25","trail_house26","trail_name27"] or not t.can_touch():return false
	return _enter(t,false)

func outro(t)->bool:
	if active or t.index!=11 or t.step!=t.parts() or t.reward or t.living.ending(t)<0:return false
	# A quit after the last district receipt can resume directly at seal()
	# from the title screen. Reconstruct the realm, never the paid receipt.
	if not t.active or not is_instance_valid(t.realm):
		if not t.voyage.complete(t.index):return false
		t.g.spawn_stage(0,false,true)
		t.g.panel("")
		t.g.update_camera(1.)
	return _enter(t,true)

func _enter(t,ending:bool)->bool:
	var g=t.g
	if active or not is_instance_valid(g.hero) or not is_instance_valid(t.realm):return false
	var beats:Array
	if ending or t.index<12:beats=t.speech.scene(t,ending)
	elif t.index<16:beats=t.imprint.beats(t)
	elif t.index<20:beats=t.ford.beats(t)
	elif t.index<28:beats=t.house.beats(t)
	elif t.index<36:beats=t.name27.beats(t)
	elif t.index<40:beats=t.marsh32.beats(t)
	elif t.index<44:beats=t.forge32.beats(t)
	else:beats=t.frost32.beats(t)
	if beats.is_empty():return false
	t.speech.align_recordings(beats)
	final=ending
	_replay=g.page in ["trail_case","trail_imprint24","trail_ford25","trail_house26","trail_name27"]
	active=true
	chapter=t.index
	title=RECAPS[t.living.ending(t)] if final else t.Story.JOURNEYS[chapter].name
	_opening=2.95 if chapter==0 else 1.75 if final else 1.14
	_finish=2.6 if final else .62
	cues=beats
	marks=[_opening]
	for cue in cues:
		marks.append(float(marks.back())+maxf(.75, float(cue.duration))+.18)
	duration=float(marks.back())+_finish
	var cam:Camera3D=g.camera
	_old={"cam":cam.transform,"near":cam.near,"fov":cam.fov,"actors":g.units.visible}
	var original=t.theatre23._set
	if is_instance_valid(original):
		_old.scenery=original.visible
		original.hide()
	g.units.hide()
	g.panel(PAGE)
	cam.near=.055
	if t.index<12:shot=Stage.new()
	elif t.index<16:shot=Tribunal.new()
	elif t.index<20:shot=FordShot.new()
	elif t.index<28:shot=HouseShot.new()
	elif t.index<36:shot=NameShot.new()
	else:shot=MemoryShot.new()
	shot.name="StoryShot"
	t.realm.add_child(shot)
	shot.stage(t,ending)
	_reset(t)
	return true

func _reset(t):
	t.speech.stop()
	elapsed=0.
	place=-1
	_last_fx=-1
	_subtitle.clear()
	_width=0.
	shot.reset()
	tick(t,0.)

func command(t,cmd:String)->bool:
	if cmd=="film23_replay":
		if active and t.g.page==PAGE:_reset(t)
		elif not active and t.g.page in ["trail_case","trail_imprint24","trail_ford25","trail_house26","trail_name27"] and not (t.g.page=="trail_imprint24" and t.imprint.archive) and not (t.g.page==t.ford.PAGE and t.ford.archive) and not (t.g.page==t.house.PAGE and t.house.archive):start(t)
		return true
	if cmd=="film23_skip":
		skip(t)
		return true
	return false

func tick(t,delta:float):
	if not active:return
	var g=t.g
	if g.page!=PAGE or not is_instance_valid(shot) or t.index!=chapter:
		clear(t)
		return
	elapsed+=maxf(0.,delta)
	if elapsed>=duration:
		skip(t)
		return
	var at:=-1
	for i in marks.size():
		if elapsed>=marks[i]:at=i
		else:break
	if place!=at:
		place=at
		_subtitle.clear()
		if place>=0 and place<cues.size():
			var line:Dictionary=cues[place]
			t.speech.play(t,line.key,line.text,line.speaker)
	var start_time:float=0. if at<0 else marks[at]
	var end_time:float=marks[at+1] if at+1<marks.size() else duration
	var progress:=clampf((elapsed-start_time)/maxf(.01,end_time-start_time),0.,1.)
	var opening:bool=at<0
	var closing:bool=at>=cues.size()
	var score:float=progress-1. if opening else 3.+progress if closing else 3.*(float(at)+progress)/float(cues.size())
	var who:String=cues[at].speaker if not opening and not closing else ""
	shot.action(g.camera,elapsed,score,minf(.08,delta),who)
	var fx:int=shot.sound_at(score)
	if fx>=0 and fx>_last_fx:
		_last_fx=fx
		shot.foley(g.sound,fx)
	g.hud.queue_redraw()

func skip(t):
	if not active or t.g.page!=PAGE:return
	var done:=final
	var restore:=_replay
	if not done:seen_mask|=1<<chapter
	clear(t)
	if done:
		t.seal(false)
	else:
		if not restore:t.meeting()
		elif t.index>=36:t.g.panel("trail_case")
		elif t.index>=28:t.g.panel(t.name27.PAGE)
		elif t.index>=20:
			t.g.panel(t.house.PAGE)
		elif t.index>=16:
			t.g.panel(t.ford.PAGE)
		elif t.index>=12:
			t.g.panel(t.imprint.PAGE)
			t.speech.say(t,t.imprint.line,t.imprint.speaker)
		else:t.g.panel("trail_case")

func clear(t):
	if not active:return
	active=false
	t.speech.stop()
	var g=t.g
	if is_instance_valid(shot):
		shot.hide()
		shot.queue_free()
	shot=null
	if is_instance_valid(g.camera):
		g.camera.transform=_old.cam
		g.camera.near=_old.near
		g.camera.fov=_old.fov
	if is_instance_valid(g.units):g.units.visible=_old.actors
	if _old.has("scenery") and is_instance_valid(t.theatre23._set):t.theatre23._set.visible=_old.scenery
	_old.clear()
	_subtitle.clear()
	marks.clear()
	cues=[]
	place=-1
	chapter=-1

func wrap_text(h,text:String,width:float)->Array:
	var out:=[]
	for size in range(28,17,-1):
		var row:=""
		out=[]
		for word in text.split(" ",false):
			var proposed:String=word if row=="" else row+" "+word
			if row!="" and h.BODY.get_string_size(proposed,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
				out.append(row)
				row=word
			else:row=proposed
		if row!="":out.append(row)
		_font=size
		if out.size()<=2:return out
	return out

func draw(t,h):
	if not active:return
	var box:Vector2=h.size
	var w:=box.x
	var hgt:=box.y
	var margin:=maxf(28.,.047*w)
	var center:=w*.5
	var alpha:=1.-smoothstep(0.,.44,elapsed)
	alpha=maxf(alpha,smoothstep(duration-.35,duration,elapsed))
	if alpha>.001:h.draw_rect(Rect2(Vector2.ZERO,box),Color(.016,.026,.038,alpha))
	h.draw_rect(Rect2(0,0,w,83),Color("05090ef5"))
	h.grad(Rect2(0,83,w,45),Color("05090e9d"),Color("05090e00"),true)
	h.grad(Rect2(0,hgt-199,w,79),Color("05090e00"),Color("05090eef"),true)
	h.draw_rect(Rect2(0,hgt-120,w,120),Color("05090eef"))
	var place_name:String=t.Story.REGIONS[chapter/4].to_upper()
	var head:String=place_name+"    ·    "+("ИТОГ" if final else "ГЛАВА %02d"%(chapter+1))
	h.words(head,Vector2(margin,28),17,h.GOLD,h.BODY,0.)
	h.words(title,Vector2(margin,57),28,h.IVORY,h.TITLE,0.)
	h.button("film23_replay","Сначала",Vector2(w-margin-311,41),174,false,56)
	h.button("film23_skip","Пропустить",Vector2(w-margin-104,41),208,false,56)
	if place>=0 and place<cues.size():
		var line:Dictionary=cues[place]
		var span:=minf(1090.,w-2.*margin-40.)
		if _subtitle.is_empty() or span!=_width:
			_width=span
			_subtitle=wrap_text(h,line.text,span)
		var first:=hgt-57.-(_subtitle.size()-1)*17.
		h.words(line.speaker,Vector2(center,first-37.),24,MINT,h.TITLE)
		for i in _subtitle.size():h.words(_subtitle[i],Vector2(center,first+i*34.),_font,h.IVORY)
	else:
		var heading:="Эхо Друмира" if chapter==0 and place<0 else "Цена имени"
		if chapter>=20:heading="Дом без адреса"
		elif chapter>=16:heading="Право на отбой"
		if final:heading="Цена имени" if place<0 else "Впереди Тронные залы"
		h.words(heading,Vector2(center,hgt-76),32,h.HIGHLIGHT,h.TITLE)
		h.linework(Vector2(center,hgt-38),106)
	var left:=Vector2(margin,hgt-13)
	h.draw_line(left,Vector2(w-margin,left.y),Color("41454a"),2.)
	h.draw_line(left,left+Vector2((w-2.*margin)*elapsed/duration,0),h.GOLD,2.)
	for mark in marks:h.gem(left+Vector2((w-2.*margin)*mark/duration,0),4,h.GOLD if elapsed>=mark else h.BRASS)
