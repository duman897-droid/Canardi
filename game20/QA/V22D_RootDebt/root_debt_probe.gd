extends SceneTree
const Store=preload("res://SaveStore.gd")
var w
var d
var checks=0
var ticks=0
var out=""
var mode=""
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:
  push_error("root debt: "+label)
  quit(1)
  assert(ok,label)
func touch(p,anchor="center"):
 var v=w.ui_screen(p,anchor)
 w.press_test(7,v,true);w.press_test(7,v,false)
func button(i):
 var p=w.button_screen(i)
 w.press_test(7,p,true);w.press_test(7,p,false)
func tick(v=Vector2.ZERO,attack=false):
 ticks+=1;w.t+=1.0/60
 w.routines();w.game(1.0/60,v,attack)
func walk(dest,max_ticks=500):
 for j in max_ticks:
  if w.player.distance_to(dest)<9:break
  tick(w.player.direction_to(dest))
 check(w.player.distance_to(dest)<12,"ordinary walk "+str(dest))
func fixture_position(p):
 # Long-route scenarios use legal checkpoint setup; no direct quest transition, damage or rewards.
 w.position_test(p)
 check(w.valid(w.player),"legal travel checkpoint "+str(p))
 for i in 190:tick()
func capture(name):
 if out.is_empty():return
 var old=w.offline
 w.offline=true;w.display()
 check(w.frame.save_png(out+"/"+name+".png")==OK,"engine "+name)
 w.offline=old
func choice(n):touch(Vector2(424 if n==1 else 728,556))
func ada():
 fixture_position(w.travellers[0].p+Vector2(0,12))
 # Ada roams; follow by ordinary walking for accurately targeted tap.
 w.camera.position=w.player-Vector2(0,18);w.display()
 if w.player.distance_to(w.travellers[0].p)>80:
  for j in 350:
   if w.player.distance_to(w.travellers[0].p)<45:break
   tick(w.player.direction_to(w.travellers[0].p))
 w.camera.position=w.player-Vector2(0,18);w.display()
 var p=w.travellers[0].p-w.frame_origin-Vector2(0,15)
 w.press_test(7,p,true);w.press_test(7,p,false)
 check(w.menu=="ada","normal Ada contact")
 touch(Vector2(576,386))
 check(w.menu=="root_debt","ordinary Ada optional quest button")
func boran():
 fixture_position(w.town[1].p+Vector2(0,25))
 # NPC walks while at-rest wait runs. Refresh to his legal current contact point.
 if w.player.distance_to(w.town[1].p)>70:
  w.position_test(w.town[1].p+Vector2(0,24))
  check(w.valid(w.player) and w.player.distance_to(w.town[1].p)<98,"legal current moving smith contact")
 print("SMITH_CONTACT gap=",w.player.distance_to(w.town[1].p)," nearby=",w.near()," player=",w.player," NPC=",w.town[1].p)
 w.camera.position=w.player-Vector2(0,18);w.display()
 var p=w.town[1].p-w.frame_origin-Vector2(0,15)
 w.press_test(7,p,true);w.press_test(7,p,false)
 check(w.menu=="smith","normal Boran interaction")
 touch(Vector2(576,386))
 check(w.menu=="root_debt","ordinary Boran optional overlay")
func open_sluice():
 fixture_position(d.SLUICE+Vector2(0,50))
 walk(d.SLUICE)
 button(4)
 check(w.menu=="root_debt" and d.speaker=="sluice","normal sluice action")
func start():
 check(w.s.q==5 and w.s.rescued and d.stage()==0,"completed prior save eligible")
 check(not w.s.has("root_debt"),"old record begins without optional field")
 var coin=w.s.coin;var xp=w.s.xp
 ada();capture("offer");choice(1)
 check(d.stage()==1 and w.s.coin==coin and w.s.xp==xp and w.menu=="","ordinary accept no payout")
 fixture_position(Vector2(1100,945))
 walk(Vector2(1100,900));walk(Vector2(2025,900),1000)
 button(4)
 check(w.menu=="root_debt" and d.speaker=="bridge","bridge approached through normal movement and opened")
 capture("bridge_before");choice(1)
 check(d.stage()==2 and w.s.coin==coin and w.s.xp==xp,"bridge clue saved")
 w.map_mark=Vector2(1234,900);w.goal_name="Manuel"
 check(w.goal().begins_with("Manuel"),"manual map pin takes precedence")
 w.map_mark=Vector2.ZERO
 fixture_position(d.CROSSROADS);button(4)
 check(d.stage()==2 and w.menu=="","optional caravan evidence no payout or state gate")
 fixture_position(w.counter_pos(0))
 # When fixture contains open nearest market stop, actual ledger trip rather than teleporting full long route.
 if w.stop_open(14):
  button(4)
  check(w.menu=="ledger","existing caravan counter opened")
  var fee=w.route_fee(w.local_stop(),14)
  var prior=w.s.coin
  touch(Vector2(143+14%5*113,158+int(14/5)*64))
  touch(Vector2(868,405))
  check(w.menu=="" and w.s.coin==prior-fee and w.player.distance_to(w.stop_p(14))<1,"ordinary paid caravan travel")
 open_sluice();capture("sluice_before");choice(1)
 check(d.stage()==3 and w.menu=="root_debt","both branches exposed")
 capture("choices")
func paid(terminal):
 var previous=w.s.duplicate(true);var before_hp=w.hp
 ada();capture("return")
 choice(1)
 check(d.stage()==terminal and w.menu=="","terminal paid state")
 check(w.s.coin==previous.coin+40 and w.s.xp==previous.xp+60,"exact once 40g / 60xp")
 for f in ["q","round","rescued","vaults","marks","pack","oaths","ore","letter","delivered","hunt_done"]:
  check(w.s[f]==previous[f],"reward leaves "+f+" unchanged")
 ada();choice(1)
 check(d.stage()==terminal and w.s.coin==previous.coin+40 and w.s.xp==previous.xp+60,"repeat contact never pays twice")
 touch(Vector2(363,38),"left")
 check(w.menu=="journal","ordinary journal open")
 capture("journal_terminal")
 touch(Vector2(971,102))
func drain_audio():
 if w.game_audio!=null:w.game_audio.shutdown()
 await process_frame;await process_frame
 w.queue_free();await process_frame;await process_frame
func run():
 mode=OS.get_environment("MODE");out=OS.get_environment("CAPTURES")
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false);d=w._root_debt
 w.menu="" if not w.save_warning else w.menu
 check(not w.save_warning,"no migration/save warning")
 if mode=="legacy":
  check(w.s.q==5 and w.s.rescued and not w.s.has("root_debt"),"legacy completed record without optional field")
  var before=w.s.duplicate(true)
  ada();choice(1)
  check(d.stage()==1 and w.s.q==before.q and w.s.coin==before.coin and w.s.xp==before.xp and w.s.pack==before.pack,"legacy offer saves only new optional quest state")
  check(Store.read_record(Store.CURRENT,true).root_debt==1,"legacy optional state migrated into valid current record")
 elif mode=="legacy_reload":
  check(d.stage()==1 and w.s.q==5 and w.s.rescued,"legacy cold restart retains accepted optional quest")
 elif mode in ["rollback_reward","rollback_ore"]:
  if mode=="rollback_reward":ada()
  else:boran()
  var original=w.s.duplicate(true)
  var hp=w.hp
  var committed=FileAccess.get_sha256(Store.CURRENT)
  var tmp=ProjectSettings.globalize_path(Store.CURRENT+".tmp")
  check(DirAccess.make_dir_absolute(tmp)==OK,"simulated external write blockage")
  choice(1)
  check(w.menu=="root_debt" and d.stage()==original.root_debt and w.s==original and w.hp==hp,"failed transaction restores whole state and HP")
  check(FileAccess.get_sha256(Store.CURRENT)==committed and Store.read_record(Store.CURRENT,true)!=null,"failed transaction preserves good record bytes")
  capture("rollback_feedback")
  check(DirAccess.remove_absolute(tmp)==OK,"temporary failure removed")
  choice(1)
  if mode=="rollback_reward":check(d.stage()==9 and w.s.coin==original.coin+40 and w.s.xp==original.xp+60,"retry pays once after failed save")
  else:check(d.stage()==7 and w.s.ore==original.ore-3,"retry charges once after failed save")
 elif mode=="reload":
  var before=w.s.duplicate(true)
  check(d.stage() in [9,10],"cold reload terminal")
  open_sluice();choice(1)
  walk(d.SLUICE+Vector2(75,30));capture("sluice_reloaded")
  check(d.stage()==before.root_debt and w.s.coin==before.coin and w.s.xp==before.xp,"cold reload no extra payout")
  fixture_position(d.BRIDGE);capture("bridge_reloaded")
  fixture_position(w.MILL+Vector2(90,175));capture("village_result")
  print("RELOAD ",w.s.root_debt," coin=",w.s.coin," xp=",w.s.xp)
 elif mode=="resume_b":
  check(d.stage()==7,"cold restart after material cost")
  var ore=w.s.ore
  open_sluice();choice(1)
  check(d.stage()==8 and w.s.ore==ore,"built path no extra material debit")
  walk(d.SLUICE+Vector2(75,30));capture("sluice_after")
  paid(10)
 else:
  start()
  if mode.begins_with("a"):
   check(1 in w.s.vaults or mode=="a_uncleared","preexisting completion fixture")
   choice(1);check(d.pending==4 and d.stage()==3,"preview not committed")
   choice(2);check(d.pending==0 and d.stage()==3,"cancel preview no debit")
   choice(1);choice(1)
   check(d.stage()==4 and w.menu=="","confirmed nature branch")
   if mode=="a_uncleared":
    open_sluice();choice(1)
    check(d.stage()==4 and w.menu=="","cannot reopen without guardian")
    fixture_position(w.LANDMARKS[1][0]);button(4)
    check(w.vault==1,"existing dungeon entry unchanged")
    # Normal attack held, ordinary movement, potion and gate action; no direct damage.
    var prior=w.s.pack.size()
    for phase in 3:
     var aim=w.room_center+Vector2(0,-82)
     for j in 8500:
      if w.room_wave>phase:break
      var target=w.closest()
      if w.hp<0.36*w.cap() and w.s.pot>0:button(3)
      if target==null:tick(w.player.direction_to(aim) if w.player.distance_to(aim)>46 else Vector2.ZERO);continue
      var delta=w.player.direction_to(target.p) if w.player.distance_to(target.p)>55 else Vector2.ZERO
      tick(delta,true)
     check(w.vault==1 and w.room_wave==phase+1,"normal combat clears room "+str(phase))
     walk(w.room_center+Vector2(0,-185))
     for i in 190:tick()
     button(4)
    check(w.vault<0 and 1 in w.s.vaults and w.s.pack.size()==prior+1,"normal vault completion preserves one original item reward")
   open_sluice();choice(1)
   check(d.stage()==6,"natural channel restored after valid guardian record")
   walk(d.SLUICE+Vector2(75,30));capture("sluice_after");paid(9)
  else:
   var ore=w.s.ore
   check(ore<3,"insufficient ore fixture")
   choice(2);check(d.pending==0 and d.stage()==3 and w.s.ore==ore,"insufficient material no branch commitment")
   capture("insufficient")
   # Supply acquisition from existing normal resource touch, legal nearby gathering scenario.
   touch(Vector2(1072,62))
   # Find actual rock near loaded region, position legally and normal world touch.
   while w.s.ore<3:
    var found=false
    for center in [Vector2(9010,-742),Vector2(9000,-1200),Vector2(9600,-1200),Vector2(8400,-1200),Vector2(9000,0),Vector2(3400,900)]:
     w.position_test(center)
     for a in w.resources():
      if a.k!="rock" or not w.valid(a.p):continue
      fixture_position(a.p)
      var rock=a.p-w.frame_origin-Vector2(0,15)
      w.display();rock=a.p-w.frame_origin-Vector2(0,15)
      var old=w.s.ore
      w.press_test(7,rock,true);w.press_test(7,rock,false)
      if w.s.ore>old:found=true;break
     if found:break
    check(found,"normal resource touch yields existing ore")
   ore=w.s.ore
   open_sluice();choice(2)
   check(d.pending==5 and d.stage()==3,"stone option preview")
   choice(2);check(d.pending==0 and d.stage()==3 and w.s.ore==ore,"stone cancel no debit")
   choice(2);choice(1)
   check(d.stage()==5 and w.s.ore==ore,"stone branch confirmed without material debit yet")
   boran();capture("boran");choice(1)
   check(d.stage()==7 and w.s.ore==ore-3,"once-only three ore construction")
   check(not d.button("smith"),"repeat smith cannot debit")
   print("MID_SAVE ",d.stage()," remaining ore=",w.s.ore)
 print("ROOT_DEBT_RESULT mode=",mode," checks=",checks," ticks=",ticks," stage=",d.stage()," coin=",w.s.coin," xp=",w.s.xp)
 await drain_audio();quit()
