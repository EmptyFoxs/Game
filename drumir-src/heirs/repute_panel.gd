extends "res://domain/panel.gd"

# Four district artisans share a single grant per rank. Previewing their
# stores from the road is free. The decision belongs to a face-to-face visit.
func paint(h,r):
	var origin:=((Vector2(h.size)-Vector2(1216,676))*.5).round()
	var i:int=r.area
	var id:int=r.selected()
	var g=r.g
	var a:=origin+Vector2(0,85)
	var b:=a+Vector2(490,0)
	var mood:int=r.mood(i)
	var accent:Color=RED if mood<0 else (JADE if mood>0 else h.GOLD)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050a10f7"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Репутация",origin+Vector2(3,39),48,h.HIGHLIGHT,h.TITLE,0)
	_fit(h,"Города, где тебе доверяют    %d / %d"%[_trusted(r),r.claimed.size()],origin.x+1210,origin.y+40,581,h.GOLD,h.BODY,22,1.)
	_box(h,Rect2(a,Vector2(470,500)),accent)
	_box(h,Rect2(b,Vector2(726,500)),h.BRASS)
	_fit(h,g.wild.hub_name(i),a.x+235,a.y+57,292,h.IVORY,h.TITLE,35)
	h.button("repute17:prev","‹",a+Vector2(52,58),65,false,64)
	h.button("repute17:next","›",a+Vector2(418,58),65,false,64)
	_fit(h,r.badge(i),a.x+235,a.y+113,383,accent,h.BODY,24)
	var score:int=g.life.reputation[i]
	var track:=a+Vector2(65,169)
	h.draw_line(track,track+Vector2(340,0),Color("49504c"),6.)
	# Piecewise scale gives each of 3, 8 and 16 the same width on a phone.
	var rank:int=r.rank(i)
	var fraction:=0.
	if rank<3:
		fraction=inverse_lerp(g.life.RENOWN[rank],g.life.RENOWN[rank+1],score)
	var length:float=340.*(rank+fraction)/3.
	if length>0.:h.draw_line(track,track+Vector2(length,0),accent,6.)
	for n in 4:
		var at:=track+Vector2(340.*n/3.,0)
		h.gem(at,11,h.BRASS)
		h.gem(at,8,accent if n<=rank else h.INK)
		h.words(str(g.life.RENOWN[n]),at+Vector2(0,32),21,h.IVORY)
	_fit(h,"Слава  %d      ·      Дары  %d / 3"%[score,r.claimed[i]],a.x+235,a.y+249,412,h.GOLD,h.BODY,23)
	_bar(h,a+Vector2(35,279),400)
	_paragraph(h,r.incident(i),a+Vector2(30,308),410,100)
	_fit(h,"Ранг даёт скидку на ночлег и покупки",a.x+235,a.y+431,421,PALE,h.BODY,20)
	_fit(h,"и повышает плату за поручения.",a.x+235,a.y+461,421,PALE,h.BODY,20)
	_fit(h,"К кому обратиться в квартале",b.x+363,b.y+41,667,h.HIGHLIGHT,h.TITLE,35)
	for j in 4:
		var artisan:int=i*4+j
		var selected:=id==artisan
		var tint:Color=r.People.tint(artisan)
		var rect:=Rect2(b+Vector2(26,79+j*75),Vector2(674,65))
		h.zones["repute17:select%d"%j]=rect
		h.draw_colored_polygon(h.bevel(rect,7),Color(tint,.17 if selected else .036))
		h.rim(rect,7,tint if selected else Color("4b5155"),Color(tint,.42 if selected else .12))
		var p:=rect.get_center()
		h.gem(p+Vector2(-311,0),7,tint if selected else h.BRASS)
		_fit(h,r.People.label(artisan),p.x-289,p.y,351,tint if selected else h.IVORY,h.BODY,23,0.)
		var hint:String=r.gift(artisan) if r.claimed[i]<3 else "Просьбы   %d / 2"%g.residents.trust[artisan]
		_fit(h,hint,p.x+308,p.y,228,accent,h.BODY,21,1.)
	_paragraph(h,r.advice(i),b+Vector2(35,400),663,78)
	h.button("repute17:here","Здесь",origin+Vector2(89,633),174,false,66)
	h.button("repute17:pin","В журнал",origin+Vector2(333,633),275,false,66)
	if r.nearby():
		h.button("repute17:meet","К жителю",origin+Vector2(705,633),425,true,66)
	else:
		_fit(h,"Сначала войди в квартал",origin.x+705,origin.y+633,409,PALE,h.BODY,22)
	h.button("heirs","Назад",origin+Vector2(1076,633),273,false,66)

func _trusted(r)->int:
	var total:=0
	for i in r.claimed.size():
		if r.mood(i)>0:total+=1
	return total
