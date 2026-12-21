extends "res://domain/panel.gd"

# The same ordinary doors, route planning and combat restrictions apply when
# entering via this page. Reading the guide never grants travel or a reward.
const NAMES=["Турнир Ветеранов","Песчаный червь","Король василисков","Тайник Клопа","Сердце Хроноса","Водяной портал","Аукцион координат"]
const PLACES=["Восточный замок","Фронтир","Пещеры Арха","Подземелья","Часы без стрелок","Осада замка","Открытый мир"]
const HUES=[Color("ffd291"),Color("f3a65c"),Color("b5d375"),Color("eac186"),Color("e9a1ab"),Color("7cd7f4"),Color("b8a2fb")]
const LORE=["«Срыв»  ·  главы 23–24","«Дорога домой»  ·  главы 10–11","«Война»  ·  глава 4","«Срыв»  ·  глава 10    /    «Битва»  ·  глава 6","«Инферно»  ·  глава 15","«Война»  ·  глава 5","«Срыв»  ·  глава 20"]
const STORY=[
	"Испытай оба набора против одной и той же тройки. Когда Ловчий исчезнет, подойди к голубым следам и зажги факел. Судья сравнит время, потерю здоровья, расход маны и срывы атак.",
	"Заметь вал песка и вымани червя к опоре моста. Поставь метку и проследи за ним до фонтана или добей ради трофея.",
	"На последнем издыхании василиск покрывается базальтом. Пока он неуязвим, прерви атаки двух сородичей. Возвращайся к королю, когда панцирь треснет.",
	"Открой сундук и проверь план этажа. Следуй за сквозняком в потайную комнату. Подбери момент для отмычки, потрать свиток или сбей петли. Шум привлечёт стражу.",
	"В большом зале подними решётку рычагом. На плане выбери «Сердце Хроноса». Три удара сердца открывают ниши с кристаллами. Берегись ускоренных ловушек.",
	"У Крепости Йаванны в каньоне или у других ворот нажми «Водяной портал» в начале осады. Выбери русло. Поток смоет сапёров и на 10 секунд закроет проход для обеих сторон.",
	"Подойди к кристаллу или эссенции вне боя. Если добыча началась, отмени её. Сравни ставки кланов. После продажи жила будет занята до восстановления."]
var g
var pick:=0
var note:=""

func _init(game):g=game
func back():g.panel("adventure")

func command(cmd:String)->bool:
	if cmd=="legends_open" and g.page=="adventure":
		note=""
		g.panel("legends14")
		return true
	if g.page!="legends14":return false
	if cmd=="legend_back":back()
	elif cmd.begins_with("legend_row_"):
		pick=clampi(int(cmd.get_slice("_",2)),0,NAMES.size()-1)
		note=""
	elif cmd=="legend_go":_go()
	g.hud.queue_redraw()
	return true

func _go():
	var l=g.locals
	var w=g.wild
	if pick==0:
		if not g.folio.allowed():note="Войди в город, чтобы записаться."
		else:g.arena14.command("vet_open")
	elif pick in [1,2]:
		if l.hostile() or (w.active and w.danger()) or g.folio.walking():
			note="Выйди из испытания и заверши бой."
			return
		if not (g.in_city or w.active or l.active):
			note="Охота доступна в городе и в открытом мире."
			return
		g.hunts14.command("hunt_worm" if pick==1 else "hunt_basilisk")
		if g.page=="legends14":note="Вернись в город или на мирный участок карты."
	elif pick in [3,4]:
		if l.hostile():
			if l.kind=="dungeon":
				g.panel("")
				l.command("guide_open")
			return
		g.region_book.open(g,20 if pick==4 else l.area())
	elif pick==5:
		if l.hostile() or (w.active and w.danger()):note="Сначала закончи бой или покинь подземелье."
		else:
			g.panel("")
			g.command("council")
	else:
		if w.active:
			g.panel("")
			g.command("world_map")
		else:note="Выйди за ворота и найди кристалл или эссенцию."

func _sigil(h,at:Vector2,col:Color):
	# Seven heraldic marks. All points are relative to the centre of the seal.
	h.draw_circle(at,58,Color("0a141c"))
	h.draw_arc(at,54,0,TAU,72,col.darkened(.46),1.5,true)
	for i in 12:
		var v:=Vector2.UP.rotated(TAU*i/12.)
		h.draw_line(at+v*47,at+v*51,col,1.4,true)
	match pick:
		0:
			for side in [-1,1]:
				var v:=Vector2(side,-1)
				h.draw_line(at-v*24,at+v*26,col,6.,true)
				h.draw_line(at-v*15+v.orthogonal()*9,at-v*15-v.orthogonal()*9,col,4.,true)
				h.gem(at-v*26,5,col)
		1:
			for n in 3:h.draw_arc(at+Vector2(0,22),40-n*9,PI+.27,TAU-.27,36,col,4,true)
			h.gem(at+Vector2(0,-30),7,col)
		2:
			for side in [-1,1]:h.draw_arc(at+Vector2(0,side*21),39,(-.99 if side<0 else PI-.99),(.99 if side<0 else PI+.99),30,col,3,true)
			h.gem(at,12,col)
		3:
			h.draw_rect(Rect2(at-Vector2(26,22),Vector2(52,44)),col,false,3,true)
			h.draw_line(at+Vector2(-26,-4),at+Vector2(26,-4),col,3,true)
			h.gem(at,9,col)
		4:
			for side in [-1,1]:
				var v:=Vector2(0,side*30)
				h.draw_polyline(PackedVector2Array([at,at+v-Vector2(20,0),at+v+Vector2(20,0),at]),col,3,true)
			h.gem(at,6,col)
		5:
			for j in 3:
				var wave:=PackedVector2Array()
				for i in 49:wave.append(at+Vector2((i-24)*1.35,13*(j-1)+sin(i*.178)*6.))
				h.draw_polyline(wave,col,3.,true)
		6:
			for i in [-1,0,1]:
				var p:=at+Vector2(i*21,abs(i)*9-6)
				h.gem(p,18,col)
				h.gem(p,12,INSET)
				h.gem(p,6,col)

func paint(h):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("13242c"),Color("080e14"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Легенды Друмира",o+Vector2(6,36),49,h.IVORY,h.TITLE,0)
	h.words("КНИЖНЫЕ СОБЫТИЯ     /     %02d из 07"%(pick+1),o+Vector2(1206,42),20,JADE,h.BODY,1.)
	for i in NAMES.size():
		var b:=Rect2(o+Vector2(0,89+81*i),Vector2(454,72))
		var c:Color=HUES[i] if i==pick else DULL
		h.zones["legend_row_"+str(i)]=b
		_box(h,b,HUES[i] if i==pick else DULL.darkened(.52))
		if pick==i:h.draw_colored_polygon(h.bevel(b.grow(-4),7),Color(c,.095))
		h.gem(b.position+Vector2(30,36),8 if i==pick else 5,c)
		_fit(h,NAMES[i],b.position.x+57,b.position.y+35,349,c,h.BODY,25,0.)
		h.words("›",b.position+Vector2(422,34),37,c)
	var ink:Color=HUES[pick]
	var p:=o+Vector2(480,89)
	_box(h,Rect2(p,Vector2(735,558)),ink)
	_sigil(h,p+Vector2(97,91),ink)
	_fit(h,PLACES[pick],p.x+182,p.y+60,513,ink,h.BODY,23,0.)
	_fit(h,NAMES[pick],p.x+182,p.y+110,519,h.IVORY,h.TITLE,44,0.)
	h.draw_line(p+Vector2(40,171),p+Vector2(695,171),Color(ink,.35),1.3,true)
	_paragraph(h,STORY[pick],p+Vector2(40,199),650,172)
	_fit(h,LORE[pick],p.x+40,p.y+391,635,ink,h.BODY,21,0.)
	var action:String=["На турнир","Начать охоту","Начать охоту","Подземелья","Ко входу","Совет кланов","Карта мира"][pick]
	if pick in [3,4] and g.locals.hostile():action="План этажа"
	if note!="":_fit(h,note,p.x+365,p.y+438,660,RED,h.BODY,21)
	elif pick in [1,2]:
		var medals:=PackedStringArray()
		for i in ([1,2] if pick==1 else [0]):
			medals.append(("✓ " if g.hunts14.won(i) else "◇ ")+g.hunts14.RECORDS[i])
		_fit(h,"Трофеи    "+"    ·    ".join(medals),p.x+40,p.y+431,655,JADE,h.BODY,19,0.)
	h.button("legend_go",action,p+Vector2(234,498),396,true,65)
	h.button("legend_back","Назад",p+Vector2(569,498),242,false,65)
