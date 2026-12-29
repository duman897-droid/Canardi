# Verify actual candidate key selection, original alpha/mask and wind cache.
extends "res://QA/V23_pilot_capture.gd"
func run():
 dir=OS.get_environment("OUT")
 vp=SubViewport.new();vp.size=Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 setup()
 reset_fixture(Vector2(3820,1100))
 var on=w.art_manual_v25
 var area=Vector2(3820,1100)
 for k in ["crown0","crownPilot0"]:
  var new_key=w.v25_crown_key(k,area)
  check(new_key==(k+"_v25r2" if on else k),"actual local tree selection "+k)
  check(w.v25_crown_key(k,Vector2(-7500,-5480))==k,"remote tree unchanged "+k)
  var old=w.tex(k).get_image()
  var chosen=w.tex(new_key).get_image()
  check(old.get_size()==chosen.get_size(),"same original bounds "+k)
  if on:
   var oa=w.pilot_canopy_mask(k,old.duplicate()).get_data()
   var ca=w.pilot_canopy_mask(new_key,chosen.duplicate()).get_data()
   var ao=old.get_data();var an=chosen.get_data()
   var equal=true
   for i in range(3,ao.size(),4):
    if ao[i]!=an[i] or oa[i]!=ca[i]:equal=false;break
   check(equal,"exact source and cover alpha "+k)
   for f in range(-4,5):
    check(w.cache.has(new_key+"_"+str(f)) and w.cache.has(new_key+"cover"+str(f)),"wind phase "+k+" "+str(f))
 for n in [204,205,228,229]:
  check(w.pilot_terrain_key(n)==("landv25" if on else "landv24")+str(n),"forest terrain "+str(n))
 for n in [203,206,227,230]:
  check(w.pilot_terrain_key(n)=="landv24"+str(n),"outside forest preserved "+str(n))
 for i in 3:
  var base=w._art_pilot.prebaked("vaultHall1_"+str(i),w.tex("vaultHall1_"+str(i)),1280,704,false)
  var alt=w.tex("v25VaultHall1_"+str(i))
  check(base!=null and alt!=null and base.get_size()==alt.get_size(),"native hall layout "+str(i))
  if base!=null and alt!=null:
   var a=base.get_image().get_data();var b=alt.get_image().get_data()
   var same=a.size()==b.size()
   if same:
    for j in range(3,a.size(),4):
     if a[j]!=b[j]:same=false;break
   check(same,"hall alpha unchanged "+str(i))
 print("ART_CONTRACT ",checks-failures,"/",checks," failures=",failures)
 w.game_audio.shutdown()
 await process_frame;await process_frame
 vp.queue_free();await process_frame;await process_frame;quit(int(failures>0))
