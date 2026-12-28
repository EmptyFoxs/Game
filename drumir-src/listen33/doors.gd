extends RefCounted
## At the last checkpoint of the Lamp Room the player has two voices,
## one shared memory, and no timer. The same information is in subtitles.
const LINES={
	"ask":["merchant","За дверями двое. Оба зовут одного отца. Я спросила, что он починил в фонаре. Послушай, как отвечают."],
	"dent":["Сын стража","Дужку. Папа её выправил. А вот вмятину оставил. В неё как раз орех помещается."],
	"glass":["Отзвук","Стекло. Папа вставил новое стекло. Мы с ним светили в окна, пока мама не проснулась."],
	"empty":["merchant","За этой дверью пусто. Труба ведёт к другому дому. Слышишь? Тот мальчишка уже завтракает."],
	"hand":["Сын стража","Дай руку. Я сам вылезу. Только не говори папе, что мне было страшно. Он тоже начнёт бояться."],
}
const NOTE:="Мальчишку с мятым фонарём я отправил в Ламповую. А потом из трубы донёсся его голос. Сразу с двух сторон."
const PAGE:="lamp33"
const KEY:="lamp33"
const FOUND:=1
const WRONG:=2
var result:=0
var heard:=0
var line:="ask"
var left:=0

func read_save(cfg:ConfigFile):
	var value=cfg.get_value("chronicle",KEY,0)
	result=value if value is int and value in [FOUND,WRONG] else 0

func write(cfg:ConfigFile):
	if result:cfg.set_value("chronicle",KEY,result)

func available(v,t)->bool:
	return v.active and not v.replay and v.chapter==0 and v.row==4 and v.col==v.COUNT and not (v.reports[0]&16) and t.g.town.data.gate33&1

func show(v,t):
	heard=0
	left=clampi(t.choice(0),0,1)
	v._panel(t,PAGE)
	_play(t,"hand" if result==FOUND else "empty" if result==WRONG else "ask")

func _play(t,id:String):
	line=id
	var cue:Array=LINES[id]
	t.speech.say(t,cue[1],cue[0])
	t.g.hud.queue_redraw()

func command(v,t,cmd:String):
	if not available(v,t) or v.screen!=PAGE or t.g.page!=v.PAGE:return
	if cmd=="voy_next":
		if result==FOUND:v._report(t)
		return
	if result==FOUND:return
	if cmd in ["voy_left","voy_right"]:
		var side:=int(cmd=="voy_right")
		heard|=1<<side
		_play(t,"dent" if side==left else "glass")
	elif cmd in ["voy_unbolt0","voy_unbolt1"] and heard==3:
		result=FOUND if int(cmd.right(1))==left else WRONG
		t.g.save_game()
		_play(t,"hand" if result==FOUND else "empty")
	elif cmd=="voy_recall":_play(t,"ask")

func _door(h,p:Vector2,side:int,focus:bool):
	var col:Color=h.HIGHLIGHT if focus else Color("779798")
	var edge:=Rect2(p-Vector2(70,61),Vector2(140,126))
	h.draw_rect(edge,Color("111e23"))
	h.draw_circle(p-Vector2(0,59),70,Color("111e23"))
	h.draw_arc(p-Vector2(0,59),70,PI,TAU,32,col,3.,true)
	for i in range(-4,5):
		var x:=float(i)*15.
		var top:=p+Vector2(x,-59.-sqrt(4624.-x*x))
		h.draw_line(top,p+Vector2(x,65),Color("543833") if i%2 else Color("684838"),13.)
	for dy in [-46.,29.]:
		h.draw_line(p+Vector2(-69,dy),p+Vector2(69,dy),Color("253335"),13.)
		for dx in [-57.,57.]:h.gem(p+Vector2(dx,dy),4,col)
	var stud:=p+Vector2(36.-72.*side,-7.)
	h.draw_circle(stud,10,col,false,3.,true)
	h.gem(stud-Vector2(0,10),6,col)
	if focus:
		for i in 3:h.draw_arc(p-Vector2(0,76),14.+10.*i,PI*1.17,PI*1.83,20,h.GOLD,2.,true)

func draw(t,h,c:Vector2):
	var atlas=t.g.wild.atlas
	h.words("ЛАМПОВАЯ    /    ДВЕ ДВЕРИ",c+Vector2(0,-267),19,h.GOLD)
	var who:="Торговка" if line in ["ask","empty"] else "Сын стража" if line=="hand" else "За левой дверью" if (line=="dent")==(left==0) else "За правой дверью"
	h.words(who,c+Vector2(0,-222),34,h.HIGHLIGHT,h.TITLE)
	atlas._two_lines(h,LINES[line][1],c+Vector2(0,-163),936.,25,h.IVORY)
	if result==FOUND:
		_door(h,c+Vector2(0,40),left,true)
		h.words("Мальчишка идёт домой с торговкой.",c+Vector2(0,157),24,Color("9de9d8"))
		h.button("voy_next","Дальше",c+Vector2(0,238),360,true,66)
		return
	for i in 2:
		var x:=(i*2-1)*223.
		var id:="dent" if i==left else "glass"
		_door(h,c+Vector2(x,34),i,line==id)
		var label:="Слева" if i==0 else "Справа"
		if heard&(1<<i):label+="   ·   "+("Дужка" if i==left else "Стекло")
		h.button("voy_left" if i==0 else "voy_right",label,c+Vector2(x,146),402,line==id,63)
		if heard==3:h.button("voy_unbolt"+str(i),"Открыть левую" if i==0 else "Открыть правую",c+Vector2(x,236),402,true,66)
	if heard!=3:h.button("voy_recall","Повторить вопрос",c+Vector2(0,239),376,false,61)
	if t.g.town.data.gate33&2:
		h.words("Труба",c+Vector2(0,-26),19,h.GOLD)
		h.words("гудит",c+Vector2(0,1),19,h.IVORY)
		h.words("справа" if left==0 else "слева",c+Vector2(0,28),19,h.IVORY)
