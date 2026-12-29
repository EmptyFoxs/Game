extends "res://chronicle/forest34.gd"

const FROST=Color("75b4ce")
const SHELF=Color("315068")
const SNOW=Color("dbe1d4")

func ice(n,tool,split:=false):
	var p:=Pieces.new()
	p.rng.seed=1735
	# Broken faceted edge. The surface is left level for the cut-in actors.
	for j in 15:
		var x:=(j-7)*.226
		var z:=sin(j*1.89)*.088
		p.box(x,-.067,z,.229,.141,2.23,p.vary(SHELF if split and absf(x)<.58 else FROST),p.STONE)
		if not split or absf(x)>.58:
			p.box(x,.009,z-.57,.23,.014,.8+cos(j)*.28,p.vary(SNOW),p.STONE)
		var y:=.15+.2*cos(j*5.)+.25*absf(x)
		p.ring(x,-.89,0,.16,y,.018,p.vary(FROST),p.STONE,5)
		if j%3==0:p.rod(Vector3(x,.02,.97),Vector3(x+.21,.02,.66),.012,SNOW,p.STONE,6)
	tool.part(n,p,"Floe")

func text(t,who:int)->Array:
	return ["Тень",t.frost32.testimony(t)] if who==0 else words()

func words()->Array:return []
func speak(t):
	if stage==1:say(t,0)
	elif stage==t.mines.room.END:t.name27.say(t," ".join(t.mines.room.coda(t)),"Дозорный")
	else:say(t,1)

func return_button(h,c:Vector2,w:float):
	h.button("mines34_back","Вернуться",c+Vector2(0,236),w,false,59)

func frost_prompt(t,h,c,w,lines:Array):
	caption(t,h,c,w,0)
	t.journal._lines(h,lines,c+Vector2(0,10),w,20)
