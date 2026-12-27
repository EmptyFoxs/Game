extends SceneTree
# Reach the real reply path through the pause menu. Let the reader queue
# speech as on a device with no Russian voice, without starting an OS service.
class WaitingReader extends "res://dub23/reader.gd":
	func supported()->bool:return true
	func refresh():pass

const V=preload("res://company23/voices.gd")
var failures:=0
var checks:=0
var g
var c
var t
var clipped:=0
var smallest:=21

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(b:bool,text:String):
	checks+=1
	if not b:
		failures+=1
		printerr("FAIL ",text)

func width(s:String,px:int)->float:
	return g.hud.BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x

# Mirror hud.gd's notice banner and the two-line fallback in wild/atlas.gd.
func fit(s:String):
	var window:float=g.hud.size.x
	var px:=21
	while px>16 and width(s,px)>window-691:px-=1
	if width(s,px)>window-691:
		var usable:=window-605-24
		var idx:=0
		for i in range(1,s.length()):
			if s[i]==" " and absf(float(i)-.5*s.length())<absf(float(idx)-.5*s.length()):idx=i
		var lines:=[s] if idx==0 or width(s,17)<usable else [s.left(idx),s.substr(idx+1)]
		for l in lines:
			px=17
			while px>14 and width(l,px)>usable:px-=1
			if width(l,px)>usable:clipped+=1
			check(width(l,px)<=usable,"truncated "+l)
			smallest=mini(smallest,px)
	else:
		var left:float=window*.5+66.-width(s,px)*.5-23.
		check(left>=374. and left+width(s,px)+46.<=window-230.,"bounds "+s)
		smallest=mini(smallest,px)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://fields_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	g.muted=true
	g.sound.set_enabled(false)
	t=g.trail
	t.speech=WaitingReader.new()
	c=t.company
	t.index=12
	t.decisions[0]=1
	c.party=[1,0]
	t.voyage._launch(t,0,true)
	g.hero.position=g.floor_pos(Vector2(-64,96))
	g.face=Vector2.UP
	t.kind="walk"
	g.hud.touch=true
	for n in 90:c.tick(t,1./60.)
	for size in [Vector2i(640,360),Vector2i(960,540),Vector2i(1600,720),Vector2i(2400,1080),Vector2i(1280,960),Vector2i(2340,1080)]:
		root.size=size
		await process_frame
		await process_frame
		smallest=21
		for branch in V.ROADSIDE.size():
			var id:=branch if branch<2 else branch-1
			c.clear()
			c.party=[1,0] if branch<3 else [[2,3],[3,4],[4,2]][branch-3]
			for n in 90:c.tick(t,1./60.)
			t.decisions[5]=-1 if branch==2 else 1
			for turn in 8:
				g.muted=turn<4
				var i:=turn%4
				var count:int=[0,2,3,5][i]
				c.requests[id]=count
				g.panel("pause")
				for cmd in ["company23","company23_view%d"%id,"company23_talk%d_%d"%[id,count],"company23_back","resume"]:g.command(cmd)
				check(g.page=="" and c.replies==[id],"reply queued")
				if branch==2:check(t.speech.queued.is_empty(),"silent scout in the menu")
				# Do not replace a message or cut off a previous gesture.
				g.notice_time=.5
				c.tick(t,1./60.)
				check(c.replies==[id],"protect message")
				g.notice_time=0.
				var member:Dictionary=c.march.members[id]
				var remaining:float=member.act
				for frame in 130:
					c.tick(t,1./60.)
					if remaining>float(frame+1)/60.+.001:
						check(c.replies==[id],"interrupted gesture")
					if c.replies.is_empty():break
				check(c.replies.is_empty(),"delayed reply delivered")
				if remaining>.05:
					check(member.act>1.8,"the next reply starts only after the previous gesture")
				check(member.answer==i and member.reply and member.spoken==(branch!=2) and member.act>0.,"gesture")
				check(g.notice==c.name_of(id)+"   ·   "+V.ROADSIDE[branch][i],"unexpected caption "+g.notice)
				if branch==2 or g.muted:
					check(t.speech.queued.is_empty(),"silent reply")
				else:
					check(not t.speech.queued.is_empty() and t.speech.queued[0]==V.ROADSIDE[branch][i],"speaker line")
				fit(g.notice)
				g.hud.queue_redraw()
				await process_frame
				for f in 100:c.tick(t,1./60.) # return while the previous gesture is still playing
		print("FIELDS ",size," HUD ",g.hud.size," minimum font ",smallest," clipped ",clipped," errors ",failures)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	t.set_area(false)
	g.queue_free()
	await process_frame
	print("ROADSIDE ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
