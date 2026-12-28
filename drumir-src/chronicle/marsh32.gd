extends RefCounted

const CHAPTER:=36
const KEY:="marsh32_clues"
const SCALES:="bell29/beam"
const RESCUE:="bell29/rescue"
const SPILLWAY:="bell29/spillway"
var clues:=0

func read_save(cfg:ConfigFile):
	var value=cfg.get_value("chronicle",KEY,0)
	clues=value if value is int and value>=0 and value<8 else 0

func write(cfg:ConfigFile):
	if clues!=0:cfg.set_value("chronicle",KEY,clues)

func inspect(n:int,night:bool,marks:Dictionary)->String:
	if n<0 or n>=3:return ""
	clues|=1<<n
	match n:
		0:return "Лодку положило на крышу изнутри бухты. Под килем остались сорванные стропила."
		1:return "Под лунным светом полоса мокнет выше крыши. Прилив всё ещё идёт из-под солеварни." if night else "Белая соль на стропилах отмечает ночную воду. Море снаружи до крыши не дошло."
		2:return weight(marks)
	return ""

func weight(marks:Dictionary)->String:
	if marks.has(SCALES):return "Та же насечка, что на коромысле в солеварне. Из полой гири капает вода."
	return "Гиря стучит как пустая, но сочится солёной водой. На боку метка солеварни."

func witness(marks:Dictionary)->String:
	if marks.has(RESCUE):return "Лодочник узнал метку на гире. Один из спасённых в Звоннице держал такую же у камер."
	if marks.has(SPILLWAY):return "Лодочник видел, как после открытия водосброса вода ушла из гирь в старый канал."
	if clues==7:return "Лодочник сопоставил стропила, полосу соли и гирю. Поток пришёл снизу, от солеварни."
	return ""
