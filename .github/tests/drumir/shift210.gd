extends "names210.gd"

func go():
	await start_eight(210,shift210)

func shift210(clue:int):
	# Use both memorial outcomes. The temple answer must always be the call.
	await pair210(0,clue)

func pending210(n:int)->bool:
	var s=g.saga
	if not ok(l.active and l.region==19 and s.current()==210 and s.paid==210 and Names210.live(s) and not s.tracing and not s.ready() and not g.siege.active,"no credit or travel during the switch"):return false
	if not ok(Names210.stage(s)==n and Names210.result(s,840)<0 and Names210.result(s,841)<0,"preserve the unfinished task "+str([n,Names210.stage(s),l.kind])):return false
	if l.kind=="city":return ok(l.saga_site()=="temple","guide back to the temple")
	var keys:=Names210.SITES
	if not ok(l.kind=="temple" and l.sites.has_all(keys.slice(0,3)) and l.saga_site()==keys[[1,2,1,0,1][n]],"correct next stop after switching"):return false
	return ok(l.sites[keys[0]].title==("Вернуть лист" if n==4 else "Назвать имя" if n==3 else "Взять список"),"the ledger offers the correct action")

func roundtrip210(n:int):
	var room:int=l.root.get_instance_id()
	await venue("exit")
	if not failed.is_empty() or not pending210(n):return
	if not ok(l.kind=="city" and not l.sites.has(Names210.SITES[0]),"ledger remains in the temple"):return
	await portable67()
	if not failed.is_empty() or not pending210(n):return
	await venue("temple")
	if not failed.is_empty() or not pending210(n):return
	ok(l.kind=="temple" and l.root.get_instance_id()!=room,"rebuild the temple after the street transfer")

func roll210(side:int,reverse:=false):
	if not ok(side==0,"complete the call after returning the blank sheet"):return
	var keys:=Names210.SITES
	await venue("temple")
	if not failed.is_empty() or not pending210(0):return
	for j in [1,2]:
		await station151(keys[j])
		if not failed.is_empty() or not pending210(j):return
	if reverse:await roundtrip210(2)
	if not failed.is_empty():return
	await station151(keys[0])
	if not failed.is_empty() or not pending210(4):return
	if not reverse:await roundtrip210(4)
	if not failed.is_empty():return
	if not ok(l.sites[keys[1]].title=="Медная печать" and l.sites[keys[2]].title=="Серебряная печать","no strikes converted to seals"):return
	await station151(keys[0])
	if not failed.is_empty() or not pending210(0):return
	await roundtrip210(0)
	if not failed.is_empty():return
	if not ok(not g.saga.witness.progress.has(840) and l.sites[keys[1]].title=="Медный звон" and l.sites[keys[2]].title=="Серебряный звон","returning the blank resets both bells across DR34"):return
	for n in 3:
		await station151(keys[[1,2,1][n]])
		if not failed.is_empty() or not pending210(n+1):return
	await roundtrip210(3)
	if not failed.is_empty():return
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(840)==[19,"temple",0] and not g.saga.witness.progress.has(840),"confirm only the fresh call with Orcus"):return
	print("SHIFT210 ",reverse," ",taps," taps ",reloads," DR34 ",local_steps," steps")
