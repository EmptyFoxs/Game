extends "res://chronicle/families34.gd"

func text(t,who:int)->Array:return t.name27.lines(t)[who]

func say(t,who:int):
	var row:=text(t,who)
	t.name27.say(t,row[1],row[0])

func decide(t,answer:int):
	# Establish only this chapter's evidence. The council will recheck
	# every caller against the living witnesses. No signature on Iva's behalf.
	t.name27.proof|=1<<(t.index-t.name27.FIRST)
	t.mines.resolve(t,answer)

func press_plate(n,tool):
	var p:=Pieces.new()
	for s in [-1.,1.]:
		for d in [-1.,1.]:p.box(1.261*s,.368,.796*d,.158,.614,.175,p.SLATE,p.STONE)
	p.box(0,.716,0,2.964,.264,2.087,p.SLATE,p.STONE)
	for s in [-1.,1.]:p.box(0,.844,.953*s,2.964,.047,.112,p.IRON,p.METAL)
	tool.part(n,p,"Basalt")

func wall(n,tool):
	var p:=Pieces.new()
	p.rng.seed=413
	for s in [-1.,1.]:
		for k in 8:
			for j in 2:
				var x:float=s*(.753+j*.617)
				p.box(x,.148+k*.289,-.622,.607,.278,.628,p.vary(p.SLATE),p.STONE)
		p.box(s*.528,1.041,-.248,.122,2.095,.167,p.BEAM,p.WOOD)
		for y in [.364,.909,1.558,1.936]:p.box(s*.519,y,-.209,.148,.074,.155,p.BRONZE,p.METAL)
	p.box(.0,2.143,-.533,1.138,.236,.655,p.SLATE,p.STONE)
	for j in 6:p.box((j-2.5)*.132,1.,-.537,.117,2.,.154,p.OAK,p.WOOD)
	for k in 9:p.box((k-4)*.372,.017,.228,.364,.07,1.406,p.vary(p.SLATE),p.STONE)
	tool.part(n,p,"Gate")
