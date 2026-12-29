extends SceneTree
var w
var v
var out:String
var checks=0
var failed=0
func _initialize():call_deferred("run")
func capture(name):
 w.offline=true
 w.display()
 if out!="":assert(w.frame.save_png(out+"/"+name+".png")==OK)
 w.offline=false
func touch(p:Vector2):
 w.press_test(0,w.ui_screen(p),true)
 w.press_test(0,w.ui_screen(p),false)
func check(label,ok):
 checks+=1
 if not ok:
  failed+=1
  printerr("FAIL ",label)
 else:print("PASS ",label)
func place(p):
 w.menu=""
 w.t=4.0
 w.position_test(p)
 w.foes.clear()
 w.wild.clear()
 w.bolts.clear()
 w.delayed.clear()
 w.shots.clear()
 w.combat_time=0
 w.swing=0
 w.dash=0
 w.cast=0
 w.life=0
 w.target=Vector2.ZERO
 w.camera.position=p-Vector2(0,18)
 w.display()
func fixture():
 w.menu="origin"
 w.preview=0
 w.choose_origin()
 w.menu=""
 w.s.intro_done=true
 w.s.rescued=true
 w.s.q=5
 w.s.tips=false
 w.s.xp=w.threshold(6)
 w.hp=w.cap()
 w.s.coin=340
 w.s.pot=3
 w.s.letter=false
 w.s.cleared=[0,1]
 w.s.difficulty=0
 w.roll.seed=503
 w.clock=303.0
 w.light_time()
 place(w.town[1].p)
 check("fixture saved",w.save())
func open_dialogue(person,label):
 place(person.p+Vector2(-30,-15))
 place(person.p+Vector2(-30,-15))
 # Position the actual existing NPC and interact via the screen action button.
 var npc_pos=person.p-Vector2(0,15)-w.frame_origin if person==w.town[1] else w.button_screen(4)
 w.press_test(1,npc_pos,true)
 w.press_test(1,npc_pos,false)
 print("NPC ",person.p," player ",w.player," tap ",npc_pos," menu ",w.menu)
 check(label,w.menu=="smith" if person==w.town[1] else w.menu=="riza")
func finish():
 print("ECONOMY_RESULT ",checks-failed,"/",checks)
 if w.has_method("audio_cue"):
  w.game_audio.shutdown()
  await process_frame
  await process_frame
 quit(failed)
func run():
 out=OS.get_environment("FILM")
 v=SubViewport.new()
 v.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 v.world_2d=World2D.new()
 root.add_child(v)
 w=load("res://World.tscn").instantiate()
 v.add_child(w)
 w.display()
 if OS.get_environment("MODE")=="reload":
  check("reload new difficulty",w.s.get("difficulty",-1)==2)
  check("reload paid travel and death state",w.s.coin==180 and w.hp==w.cap() and w.s.pot==3 and w.s.cleared==[0,1])
  check("reload forged property",w.s.equipped[0].get("forge",0)==3 and w.s.equipped[0].power==10)
  check("reload vendor item",w.s.pack.size()==1 and w.s.pack[0].slot==1 and w.s.pack[0].school==0 and w.s.pack[0].power==7)
  check("reload exact prior quest",w.s.q==5 and w.s.shipments.is_empty())
  capture("reload")
  finish()
  return
 fixture()
 var before=not w.has_method("open_economy")
 open_dialogue(w.town[1],"Boran normal action")
 capture("smith_before" if before else "smith_after")
 if before:
  touch(Vector2(576,450))
  check("V20A no forge action",w.menu=="smith")
  open_dialogue(w.travellers[1],"Rıza normal action")
  capture("vendor_before")
  touch(Vector2(576,450))
  check("V20A no shop action",w.menu=="riza")
  place(w.stop_p(0))
  w.open_ledger(0)
  w.selected_stop=1
  capture("travel_before")
  w.s.coin=0
  touch(Vector2(868,405))
  check("V20A travel free",w.local_stop()==1 and w.s.coin==0)
  w.s.coin=200
  w.inv=0
  w.hurt(999)
  check("V20A no death cost",w.s.coin==200 and w.hp==w.cap())
  finish()
  return
 touch(Vector2(576,450))
 check("forge menu touch",w.menu=="forge")
 capture("forge_before")
 var weapon=w.s.equipped[0]
 var previous=weapon.power
 var cash=w.s.coin
 var fee=w.forge_price(weapon)
 touch(Vector2(339,378))
 check("forge quote no payment",w.economy_pending=="upgrade" and w.s.coin==cash and weapon.power==previous)
 capture("forge_confirm")
 touch(Vector2(576,532))
 check("forge rank1 paid once",weapon.get("forge",0)==1 and weapon.power==previous+2 and w.s.coin==cash-fee)
 cash=w.s.coin
 touch(Vector2(576,532))
 check("repeated confirm not spent",w.s.coin==cash and weapon.get("forge",0)==1)
 for rank in [2,3]:
  cash=w.s.coin
  fee=w.forge_price(weapon)
  touch(Vector2(339,378))
  touch(Vector2(576,532))
  check("forge rank"+str(rank),weapon.get("forge",0)==rank and w.s.coin==cash-fee)
 cash=w.s.coin
 touch(Vector2(339,378))
 touch(Vector2(576,532))
 check("forge capped",weapon.get("forge",0)==3 and w.s.coin==cash)
 weapon.locked=true
 touch(Vector2(813,378))
 touch(Vector2(576,532))
 check("locked gear protected",w.s.coin==cash and w.economy_pending=="")
 weapon.locked=false
 previous=weapon.power
 fee=w.reroll_price(weapon)
 var limits=w.reroll_limits(weapon)
 touch(Vector2(813,378))
 touch(Vector2(576,532))
 check("reroll bounded and paid once",weapon.power>=limits.x and weapon.power<=limits.y and weapon.power!=previous and weapon.get("forge",0)==3 and w.s.coin==cash-fee)
 capture("forge_after")
 touch(Vector2(1050,69))
 check("forge close",w.menu=="")
 # Preserve the quest interaction even with a reachable blacksmith.
 w.s.q=2
 w.s.ore=2
 open_dialogue(w.town[1],"quest smith touch")
 touch(Vector2(576,450))
 check("quest smith atölye blocked",w.menu=="smith")
 touch(Vector2(728,556))
 check("quest smith original choice",w.s.q==3 and w.s.ore==0 and w.s.blade==2)
 w.s.q=5
 open_dialogue(w.travellers[1],"Rıza normal touch")
 touch(Vector2(576,450))
 check("vendor menu touch",w.menu=="vendor")
 touch(Vector2(576,180))
 var a=w.vendor_item(1)
 fee=w.vendor_price(a)
 cash=w.s.coin
 touch(Vector2(576,378))
 check("vendor quote before paying",w.s.coin==cash and w.economy_pending=="buy")
 capture("vendor_confirm")
 touch(Vector2(576,532))
 check("vendor item paid",w.s.pack.size()==1 and w.s.pack[0]==a and w.s.coin==cash-fee and fee>w.item_value(a))
 capture("vendor_after")
 touch(Vector2(1050,69))
 w.s.letter=true
 open_dialogue(w.travellers[1],"Rıza letter dialogue")
 touch(Vector2(576,450))
 check("letter delivery protected",w.menu=="riza")
 cash=w.s.coin
 touch(Vector2(424,556))
 check("letter original reward",not w.s.letter and w.s.coin==cash+15)
 # Travel through existing ledger screen. Current destination isn't unlocked on purpose.
 place(w.stop_p(0))
 w.open_ledger(0)
 w.selected_stop=2
 capture("travel_after")
 cash=w.s.coin
 fee=w.route_fee(0,2)
 touch(Vector2(868,405))
 check("paid travel",w.local_stop()==2 and w.s.coin==cash-fee and w.valid(w.player))
 w.open_ledger(0)
 w.selected_stop=2
 cash=w.s.coin
 touch(Vector2(868,405))
 check("same stop free",w.local_stop()==2 and w.s.coin==cash)
 w.s.cargo=1
 w.selected_stop=0
 touch(Vector2(868,405))
 check("cargo blocks teleport",w.local_stop()==2 and w.s.coin==cash)
 w.s.cargo=-1
 w.selected_stop=3
 touch(Vector2(868,405))
 check("closed stop no cost",w.local_stop()==2 and w.s.coin==cash)
 var saved_coin=w.s.coin
 w.s.coin=0
 w.selected_stop=0
 touch(Vector2(868,405))
 check("insufficient gold no move",w.local_stop()==2 and w.s.coin==0)
 w.s.coin=saved_coin
 # Difficulty selection economics and normal lethal damage.
 w.menu=""
 w.hp=w.cap()
 w.s.difficulty=0
 w.inv=0
 w.hurt(20)
 var taken=w.cap()-w.hp
 w.hp=w.cap()
 w.s.difficulty=1
 w.inv=0
 w.hurt(20)
 check("Macera same incoming damage",w.cap()-w.hp==taken)
 w.hp=w.cap()
 w.s.difficulty=2
 w.inv=0
 w.hurt(20)
 check("Zorlu higher incoming damage",w.cap()-w.hp==taken+3)
 w.hp=w.cap()
 w.s.coin=200
 w.s.difficulty=0
 w.inv=0
 w.hurt(999)
 check("Keşif legacy no fee",w.hp==w.cap() and w.s.coin==200 and w.s.pot==3)
 w.s.difficulty=1
 w.inv=0
 w.hurt(999)
 check("Macera fee",w.hp==w.cap() and w.s.coin==190)
 w.s.coin=200
 w.s.difficulty=2
 w.inv=0
 w.hurt(999)
 check("Zorlu fee",w.hp==w.cap() and w.s.coin==180)
 w.display()
 capture("death_fee")
 check("final persisted",w.save())
 finish()
