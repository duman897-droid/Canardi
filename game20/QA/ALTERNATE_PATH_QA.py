from pathlib import Path
p=Path("World.gd");s=p.read_text();start=s.index('func verify_training():')
a=s[:start];b=s[start:]
b=b.replace('func verify_training():\n','func verify_training():\n var school=int(OS.get_environment("PATH_SCHOOL"))\n assert(school in [0,1,2])\n var root=school*7\n var other=((school+1)%3)*7\n var deaths=0\n var combat_ticks=0\n')
b=b.replace(' buy_path(0)\n assert(s.paths==[0]',' buy_path(root)\n assert(s.paths==[root]')
b=b.replace(' buy_path(7)\n assert(not has_path(7))',' buy_path(other)\n assert(not has_path(other))')
b=b.replace('tap(PATH_POS[0],0)','tap(PATH_POS[root],0)')
b=b.replace('  var dir=player.direction_to(enemy.p) if player.distance_to(enemy.p)>57 else Vector2.ZERO\n  game(1.0/60,dir,true)', '''  var dist=player.distance_to(enemy.p)
  var reach=57 if school==0 else 245
  var dir=player.direction_to(enemy.p) if dist>reach else (enemy.p.direction_to(player) if school!=0 and dist<100 else Vector2.ZERO)
  game(1.0/60,dir,true)
  combat_ticks+=1
  if player.x<1900 and s.q!=2:
   deaths+=1
   break''')
b=b.replace(' assert(s.q==2 and s.training_stage==2 and s.ore==2)', ' print("ALT_FIRST_HUNT school=",school," q=",s.q," hp=",hp," pot=",s.pot," ticks=",combat_ticks," deaths=",deaths," remaining=",foes.size()," xp=",s.xp)\n assert(s.q==2 and s.training_stage==2 and s.ore==2)')
b=b.replace('  var dir=player.direction_to(enemy.p) if player.distance_to(enemy.p)>60 else Vector2.ZERO\n  if player.distance_to(enemy.p)<120 and vortex<=0:action(2)\n  if enemy.warn>0 and enemy.aim.distance_to(player)<enemy.radius:action(1)\n  game(1.0/60,dir,true)', '''  var dist=player.distance_to(enemy.p)
  var reach=60 if school==0 else 225
  var dir=player.direction_to(enemy.p) if dist>reach else (enemy.p.direction_to(player) if school!=0 and dist<135 else Vector2.ZERO)
  if dist<(120 if school!=1 else 280) and vortex<=0:
   press_test(4,BUTTONS[2],true)
   press_test(4,BUTTONS[2],false)
  if enemy.warn>0 and enemy.aim.distance_to(player)<enemy.radius:
   press_test(4,BUTTONS[1],true)
   press_test(4,BUTTONS[1],false)
  game(1.0/60,dir,true)
  combat_ticks+=1
  if player.x<1900 and s.q!=4:
   deaths+=1
   break''')
b=b.replace(' assert(s.q==4 and level()>=3)',' print("ALT_BOSS school=",school," q=",s.q," hp=",hp," pot=",s.pot," ticks=",combat_ticks," deaths=",deaths," xp=",s.xp)\n assert(s.q==4 and level()>=3)')
p.write_text(a+b)
