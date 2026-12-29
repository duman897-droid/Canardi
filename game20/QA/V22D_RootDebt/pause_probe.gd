extends SceneTree
const Store=preload("res://SaveStore.gd")
var w
var checks=0
var failed=0
var ticks=0
var out=""
var mode=""
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:
  failed+=1
  push_error("story probe: "+label)
  quit(1)
  assert(ok,label)
func touch(p,anchor="center"):
 var screen=w.ui_screen(p,anchor)
 w.press_test(7,screen,true)
 w.press_test(7,screen,false)
func button(i):
 var p=w.button_screen(i)
 w.press_test(7,p,true)
 w.press_test(7,p,false)
func tick(v=Vector2.ZERO,attack=false):
 ticks+=1
 w.t+=1.0/60
 w.routines()
 w.game(1.0/60,v,attack)
func walk(dests):
 for dest in dests:
  for j in 1200:
   if w.player.distance_to(dest)<8:break
   tick(w.player.direction_to(dest),false)
  check(w.menu=="" and w.player.distance_to(dest)<12,"walk "+str(dest))
func capture(name):
 if out.is_empty():return
 var old=w.offline
 w.offline=true
 w.display()
 check(w.frame.save_png(out+"/"+name+".png")==OK,"engine "+name)
 w.offline=old
func journal(name):
 touch(Vector2(363,38),"left")
 check(w.menu=="journal","actual journal open")
 capture(name)
 touch(Vector2(971,102))
 check(w.menu=="","actual journal close")
func mina():
 if w.player.distance_to(w.town[0].p)>=96:
  walk([Vector2(940,948),Vector2(940,830)])
 button(4)
 check(w.menu=="mina","ordinary contact Mina")
func children_visible():
 var a=[]
 w.children(a)
 return a.size()==2
func start_repeat():
 check(w.s.q==5 and w.s.rescued and children_visible(),"old completed save and rescued children visible")
 check(w._root_debt.stage()==5 and w._root_debt.button("smith"),"optional chosen case available after rescue")
 var start_round=w.s.round
 var prior_coin=w.s.coin
 var prior_xp=w.s.xp
 var prior_pot=w.s.pot
 var prior_pack=w.s.pack.duplicate(true)
 var prior_oaths=w.s.oaths.duplicate()
 var prior_marks=w.s.marks.duplicate()
 var prior_vaults=w.s.vaults.duplicate()
 mina()
 capture("repeat_offer")
 touch(Vector2(424,556))
 check(w.menu=="" and w.s.q==1 and w.s.round==start_round+1,"normal New Sefer enters repeat")
 check(w.s.rescued and children_visible(),"rescue and both visible children preserved")
 check(w._root_debt.stage()==5 and not w._root_debt.active() and not w._root_debt.button("smith") and w._root_debt.objects().is_empty(),"pending optional branch suspended during repeat")
 check(w.s.coin==prior_coin and w.s.xp==prior_xp and w.s.pot==prior_pot+2,"existing new-hunt resource delta unchanged")
 check(w.s.pack==prior_pack and w.s.oaths==prior_oaths and w.s.marks==prior_marks and w.s.vaults==prior_vaults,"prior equipment/oaths/seals/vaults not changed")
 check(w.s.hunt_done.is_empty() and w.foes.size()==4,"repeat actual four-foe hunt initialized")
 print("REPEAT_STATE q=",w.s.q," round=",w.s.round," rescued=",w.s.rescued," goal=",w.goal()," msg=",w.msg)
 capture("repeat_world")
 journal("repeat_journal")
 mina()
 capture("repeat_active")
 touch(Vector2(1072,62))
 check(w.menu=="","active repeat dialogue closed")
 if mode!="before":
  check(w.repeat_hunt(),"round derived repeat narrative")
  check(w.story_steps()[0].contains("nöbet") and w.story_hint().contains("Köprü"),"repeat distinct journal and hint sources")
  check(w.goal().contains("nöbet"),"repeat goal uses contract naming")
func learn_row(row):
 if w.skill_ready(row):return
 for i in 250:tick()
 touch(Vector2(59,55),"left")
 check(w.menu=="class","class menu opened normally")
 touch(Vector2(907,349+61*row))
 touch(Vector2(1064,62))
 check(w.menu=="" and w.skill_ready(row),"ordinary skill learn row "+str(row))
func defeat_hunt():
 walk([Vector2(960,900),Vector2(2025,900),Vector2(2150,900)])
 var pre=w.s.coin
 var xp=w.s.xp
 var ore=w.s.ore
 for j in 7000:
  if w.s.q==2:break
  if w.hp<55 and w.s.pot>0:button(3)
  if w.menu!="" and w.menu!="loot":break
  var enemy=w.closest()
  if enemy==null:break
  var dir=w.player.direction_to(enemy.p) if w.player.distance_to(enemy.p)>57 else Vector2.ZERO
  tick(dir,true)
 check(w.s.q==2 and w.s.hunt_done.size()==4 and w.foes.is_empty() and w.s.ore>=ore+2,"ordinary four quest enemy combat completed")
 check(w.s.xp>=xp+100 and w.s.coin>=pre+32,"existing four quest rewards earned")
 capture("hunt_loot")
 touch(Vector2(424,556))
 check(w.menu=="" and w.player.distance_to(Vector2(1100,945))<5,"normal loot return to village")
 learn_row(1)
 for i in 220:tick()
 walk([Vector2(1321,900),Vector2(1321,845)])
 button(4)
 check(w.menu=="smith","ordinary contact Boran")
 capture("forge_dialogue")
 var ore_before=w.s.ore
 check(w._root_debt.stage()==5 and not w._root_debt.button("smith"),"no optional stone spend while Boran main story requires ore")
 touch(Vector2(576,386))
 check(w.menu=="smith" and w.s.ore==ore_before,"ordinary click on absent optional button no ore loss")
 touch(Vector2(728,556))
 check(w.s.q==3 and w.s.blade==2 and w.s.ore==ore_before-2,"normal Kor choice consumes two ore as before")
 walk([Vector2(1321,900),Vector2(2025,900),Vector2(2350,900)])
 var pre_boss_coin=w.s.coin
 var pre_boss_xp=w.s.xp
 var pre_boss_pack=w.s.pack.size()
 for j in 12000:
  if w.s.q==4:break
  if w.hp<55 and w.s.pot>0:button(3)
  if w.menu!="" and w.menu!="loot":break
  var enemy=w.closest()
  if enemy==null:break
  var dir=w.player.direction_to(enemy.p) if w.player.distance_to(enemy.p)>60 else Vector2.ZERO
  if w.player.distance_to(enemy.p)<120 and w.vortex<=0:button(2)
  if enemy.get("warn",0)>0 and enemy.has("radius") and enemy.aim.distance_to(w.player)<enemy.radius:button(1)
  tick(dir,true)
 check(w.s.q==4 and w.foes.is_empty(),"ordinary boss defeated")
 check(w.s.xp>=pre_boss_xp+120 and w.s.coin>=pre_boss_coin+50 and w.s.pack.size()>=pre_boss_pack+1,"existing boss XP, gold and loot")
 capture("boss_loot")
 touch(Vector2(424,556))
 check(w.menu=="" and w.player.distance_to(Vector2(1100,945))<5,"boss loot normal village return")
 mina()
 capture("complete_dialogue")
 var coin_before=w.s.coin
 var xp_before=w.s.xp
 var rr=w.s.round
 touch(Vector2(424,556))
 check(w.menu=="" and w.s.q==5 and w.s.rescued and children_visible(),"normal Mina completion preserved rescued children")
 check(w.s.coin==coin_before+80 and w.s.xp==xp_before and w.s.round==rr,"completion exact +80 once and no round/XP change")
 check(w._root_debt.stage()==5 and w._root_debt.button("smith") and w._root_debt.active(),"optional branch resumes after actual watch completion")
 touch(Vector2(424,556))
 check(w.s.coin==coin_before+80 and w.s.q==5,"repeated stray confirmation cannot duplicate completion")
 touch(Vector2(158,119),"left")
 if w.menu=="journal":
  capture("completed_journal")
  touch(Vector2(971,102))
 capture("completed_world")
 var rec=Store.read_record(Store.CURRENT,true)
 check(rec.q==5 and rec.rescued and rec.round==rr and rec.coin==coin_before+80,"completion actually saved")
 print("COMPLETE q=",w.s.q," round=",w.s.round," coin=",w.s.coin," xp=",w.s.xp," pot=",w.s.pot," ticks=",ticks," strikes=",w.strikes," msg=",w.msg)
func run():
 out=OS.get_environment("CAPTURES")
 mode=OS.get_environment("MODE")
 w=load("res://World.tscn").instantiate()
 var vp=SubViewport.new()
 vp.world_2d=World2D.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 root.add_child(vp)
 vp.add_child(w)
 w.set_process(false)
 if mode=="first":
  check(w.menu=="origin" and w.s.round==1 and not w.s.rescued,"normal new character before rescue")
  touch(Vector2(218,280));touch(Vector2(918,557));touch(Vector2(1034,34))
  check(w.menu=="" and w.s.intro_done and not w.repeat_hunt(),"first story intro remains original")
  mina()
  capture("first_offer")
  touch(Vector2(424,556))
  check(w.s.q==1 and not w.s.rescued and not children_visible(),"first quest still missing children")
  journal("first_journal")
  defeat_hunt()
  check(w.s.round==1 and not w.repeat_hunt(),"first completed original round")
 elif mode in ["before","repeat","legacy_repeat"]:
  start_repeat()
  if mode=="repeat":defeat_hunt()
 elif mode in ["reload","legacy_reload"]:
  if mode=="reload":
   check(w.s.round>=2 and w.s.q==5 and w.s.rescued and children_visible() and w.repeat_hunt(),"cold restart repeat completion and children persisted")
   check(w._root_debt.stage()==5 and w._root_debt.button("smith"),"pending case survives cold restart after watch")
   journal("cold_complete")
  else:
   check(w.s.round>=2 and w.s.q==1 and w.s.rescued and children_visible() and w.repeat_hunt(),"cold restart legacy repeat and children persisted")
   journal("cold_repeat")
  check(Store.read_record(Store.CURRENT,true).coin==w.s.coin,"reload no duplicated reward")
  print("RELOAD q=",w.s.q," round=",w.s.round," coin=",w.s.coin," xp=",w.s.xp," rescued=",w.s.rescued)
 else:
  check(false,"unknown mode")
 if w.game_audio!=null:w.game_audio.shutdown()
 await process_frame
 await process_frame
 vp.queue_free()
 await process_frame
 await process_frame
 print("STORY_AUDIT ",mode," ",checks-failed,"/",checks," TICKS ",ticks)
 quit(failed)
