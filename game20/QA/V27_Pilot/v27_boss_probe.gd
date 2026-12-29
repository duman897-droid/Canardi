extends SceneTree
# Controlled existing vault encounter fixture, only real game fight/display.
# Never opens actual user saves; caller provides unique XDG directories.
var w
var checks=0
var failures=0
var records=[]
func _initialize():call_deferred("run")
func check(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",msg)
func capture(name:String):
 w.display()
 check(w.frame.save_png(OS.get_environment("FILM")+"/"+name+".png")==OK,"engine frame "+name)
func setup():
 var vp=SubViewport.new()
 vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="1" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w)
 w.set_process(false);w.offline=true
 w.menu="";w.s.intro_done=true;w.s.tips=false;w.s.q=5;w.s.rescued=true
 w.role=0;w.s.role=0;w.s.discipline=0;w.s.deep=[0,0,0];w.s.paths=[0];w.s.loadout=[0,0,0]
 w.s.trained=[0,1,2];w.s.training_stage=3;w.s.mastery=[0,0,0,0,0,0,0,0,0];w.s.blade=2;w.s.pot=5
 w.s.xp=w.threshold(14);w.s.equipped=[null,null,null];w.s.difficulty=0;w.s.shrines=[];w.s.vaults=[]
 w.hp=w.cap();w.roll.seed=851
 w.position_test(w.LANDMARKS[1][0]);w.foes.clear();w.wild.clear();w.enter_room(1)
 w.room_stage=2;w.room_wave=2;w.room_delay=0;w.t=3.5;w.inv=0;w.facing=Vector2.UP;w.room_step(2)
 w.life=0;w.note_left=0;w.rank_notice_left=0;w.hp=w.cap();w.camera.position=w.room_center
 return vp
func radial(e,rage:bool):
 var start:Vector2=e.p
 e.hp=roundi(e.max*0.4) if rage else e.max
 e.warn=0.0;e.wait=0.0;e.turn=0;e.stun=0.0;e.fire=false;e.root_burst=0.0
 w.player=start+Vector2(0,58);w.shots.clear();w.menu="";w.inv=0.;w.hitstop=0.;w.hp=w.cap()
 check(w.valid(w.player) and w.valid(e.p),"valid radial fixture")
 w.fight(1.0/60);var aim:Vector2=e.aim
 var radius=83 if rage else 68
 check(not e.fire and is_equal_approx(e.warn,.84) and e.radius==radius,"natural radial windup "+str(radius))
 var before_hp=w.hp;var mode="rage" if rage else "normal"
 capture(mode+"_early")
 w.fight(.31)
 check(e.warn>.28 and e.warn<.56 and e.aim==aim and e.p==start,"middle phase locked")
 capture(mode+"_middle")
 w.fight(.31)
 check(e.warn>0 and e.warn<.28 and e.aim==aim and e.p==start,"late phase locked")
 capture(mode+"_late")
 w.reduced_fx=true;capture(mode+"_reduced");w.reduced_fx=false
 w.inv=0.;e.warn=.001;w.fight(.002)
 check(w.hp<before_hp and e.root_burst>0 and e.root_burst_at==aim and e.root_burst_radius==radius,"actual release matches damage radius "+str(radius))
 check(w.shots.is_empty(),"radial release not projectile")
 capture(mode+"_release")
 records.append({"radius":radius,"aim":[aim.x,aim.y],"old_hp":before_hp,"new_hp":w.hp,"boss_position":[e.p.x,e.p.y],"boss_hp":e.hp,"boss_max":e.max,"turn":e.turn,"shot_count":w.shots.size()})
func run():
 var vp=setup();var e=w.wild[0];var c=w.room_center
 check(w.root_keeper(e) and e.id==20 and e.h==81,"canonical keeper species and data")
 var visual=w.enemy_visual(e)
 check(visual.h==(102 if w.art_manual_v27 else 82) and visual.w==(140 if w.art_manual_v27 else 112),"presentation scale only")
 check(e.p==w.wild[0].p and w.valid(e.p),"unchanged physical foot anchor is valid")
 capture("initial_idle")
 if w.art_manual_v27:
  var tag=w.v27_keeper_tag(e.p,visual.h,visual.w,"Diken Nöbetçisi  •  Sv. "+str(e.lv))
  check(tag.y-w.frame_origin.y>=96,"top HUD safe fallback")
  check(absf(tag.x-e.p.x)>visual.w*0.5,"fallback beside enlarged silhouette")
 var original_position=e.p
 radial(e,false);e.p=original_position;radial(e,true)
 # Existing UI input coordinates are unchanged at both ratios; record exact
 # positions and real attack outcomes for independent OFF/ON comparison.
 var buttons=[]
 for i in w.BUTTONS.size():
  var p=w.button_screen(i);buttons.append([p.x,p.y,w.button_size(i)])
 var joy=w.joy_screen()
 var file=FileAccess.open(OS.get_environment("FILM")+"/contract.json",FileAccess.WRITE)
 file.store_string(JSON.stringify({"records":records,"buttons":buttons,"joy":[joy.x,joy.y],"pillars":w.room_pillars(),"coins":w.s.coin,"xp":w.s.xp,"vaults":w.s.vaults}))
 print("V27_BOSS_RESULT ",checks-failures,"/",checks," art=",w.art_manual_v27," size=",visual.w,"x",visual.h)
 vp.queue_free();await process_frame;quit(1 if failures else 0)
