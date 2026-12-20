extends RefCounted

const Roster=preload("res://portraits/roster.gd")
const Figure=preload("res://portraits/figure.gd")
const Gallery=preload("res://portraits/gallery.gd")
var g
var live:=[]
var gallery:=Gallery.new()
var return_page:=""

func setup(game):g=game
func names()->Array:return Roster.PEOPLE.keys()

func identify(who:String)->String:
	var key:=who.strip_edges()
	return Roster.ALIASES.get(key,key)

func description(who:String)->String:
	var key:=identify(who)
	if not Roster.PEOPLE.has(key):return "Участник событий Друмира."
	return Roster.PEOPLE[key][2]

func spawn(root:Node3D,who:String,pos:Vector2)->Node3D:
	var actor:=Figure.new()
	root.add_child(actor)
	actor.position=Vector3(pos.x,0,pos.y)
	actor.make(identify(who))
	live.append(actor)
	return actor

func tick(dt:float,focus:Vector2):
	for i in range(live.size()-1,-1,-1):
		var actor=live[i]
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():
			live.remove_at(i)
			continue
		var p:Vector3=actor.global_position
		var d:=focus-Vector2(p.x,p.z)
		if d.length_squared()>.04:
			actor.rotation.y=lerp_angle(actor.rotation.y,atan2(d.x,d.y),1.-exp(-5.*dt))
		actor.animate(dt)

func clear():
	for actor in live:
		if is_instance_valid(actor):
			actor.hide()
			actor.queue_free()
	live.clear()

func open(who:String=""):
	if g.page!="castbook":return_page=g.page
	g.panel("castbook")
	gallery.open(self,identify(who))

func command(cmd:String)->bool:
	if g.page!="castbook":return false
	if cmd=="castbook_back":
		back()
		return true
	return gallery.command(self,cmd)

func back():
	gallery.close()
	g.panel(return_page)

func draw(h):gallery.draw(self,h)
