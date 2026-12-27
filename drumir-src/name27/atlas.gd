extends RefCounted

const Story=preload("res://chronicle/story.gd")
const Book=preload("res://saga/volumes.gd")
# Related subjects for each authored campaign chapter. Ranges are thematic
# cross-references, never new prerequisites or replacement save IDs.
const THEMES={
	"meet": [0,2,3,5,8,12,13,14,17,20,22,24,27,30,32,33,34,35],
	"city": [0,3,7,10,12,16,20,23,27,30,34,35,42],
	"kill": [1,3,4,5,7,9,11,16,19,23,30,31,35,39,43,46,47],
	"room": [1,2,6,8,10,13,14,15,17,18,20,21,22,23,24,25,26,27,28,29,32,34,36,40,44],
	"gather": [3,5,6,9,12,13,15,18,21,25,26,28,29,31,37,41,45],
	"dungeon": [0,1,4,7,9,11,14,15,23,26,27,31,35,36,37,38,39,40,41,42,43,44,45,46,47],
	"siege": [7,10,11,16,19,24,28,30,31,34,35,41,43,47],
	"secret": [6,8,14,22,29,32,37,38,42,46],
	"landmark": [0,3,6,18,21,24,29,32,33,36,40,44]
}
var groups:=[]
var reverse:=PackedInt32Array()
var selected:=0
var previous:="trail_map"

func _map():
	if not groups.is_empty():return
	for chapter in 48:groups.append([])
	for i in Book.CHAPTERS.size():
		var q:Array=Book.CHAPTERS[i][3]
		var candidates:Array=THEMES.get(q[0],range(48))
		var chapter:=0
		var best:=100000
		for j in 48:
			if groups[j].size()>=6:continue
			var score:int=abs(j-i*48/270)*2+groups[j].size()*9+int(j not in candidates)*28+int(j/4!=q[1])*5
			if score<best:
				chapter=j
				best=score
		groups[chapter].append(i)
		reverse.append(chapter)

func chapter_for(quest:int)->int:
	_map()
	return reverse[clampi(quest,0,reverse.size()-1)]

func quests(chapter:int)->Array:
	_map()
	return groups[chapter]

func open(t,chapter:int):
	selected=clampi(chapter,0,47)
	previous=t.g.page
	t.g.panel("trail_links27")

func command(t,cmd:String)->bool:
	if not cmd.begins_with("links27_"):return false
	if cmd=="links27_open":
		if t.g.page in ["trail_map","trail_final","trail_memories","saga"]:
			open(t,chapter_for(t.g.saga.current()) if t.g.page=="saga" else t.index)
	elif t.g.page=="trail_links27":
		match cmd:
			"links27_prev":selected=maxi(0,selected-1)
			"links27_next":selected=mini(47,selected+1)
			"links27_back":t.g.panel(previous)
			"links27_saga":
				t.g.saga.open()
				t.g.saga.return_page=previous if previous!="saga" else ""
	return true

func draw(t,h):
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("07181eef"))
	t.journal._frame(h,Rect2(c-Vector2(584,320),Vector2(1168,640)))
	h.words("ЛЕТОПИСЬ ДРУМИРА",c+Vector2(0,-273),19,h.GOLD)
	t.journal.fit(h,Story.JOURNEYS[selected].name,c+Vector2(0,-217),45,988,h.IVORY,h.TITLE)
	h.words("%02d / 48    ·    %s"%[selected+1,Story.REGIONS[selected/4]],c+Vector2(0,-153),24,h.GOLD)
	h.words("Книжная сага · связанные поручения",c+Vector2(0,-113),24,h.HIGHLIGHT)
	var list:=quests(selected)
	for n in list.size():
		var i:int=list[n]
		var q:Array=Book.CHAPTERS[i]
		var label: String="%03d   %s  ·  %s"%[i+1,q[0],t.g.wild.hub_name(q[3][1])]
		t.journal.fit(h,label,c+Vector2(0,-65+n*41),24,968,h.IVORY,h.BODY)
	h.button("links27_prev","Раньше",c+Vector2(-405,242),211,false,59)
	h.button("links27_next","Дальше",c+Vector2(405,242),211,false,59)
	h.button("links27_back","Назад",c+Vector2(-148,242),210,false,59)
	h.button("links27_saga","К саге",c+Vector2(148,242),210,true,59)
