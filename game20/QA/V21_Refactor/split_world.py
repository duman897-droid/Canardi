#!/usr/bin/env python3
"""V21 mechanical World split. Apply once to the integrated, pre-split game root.

Copies current implementations, not stale source text; validates anchors before writes.
Run as: python split_world.py /path/to/game20
"""
from pathlib import Path
import re,sys
root=Path(sys.argv[1]).resolve()
wp=root/'World.gd'; pp=root/'Painter.gd'; source=wp.read_text(); painter=pp.read_text()
if 'WorldCombat.gd' in source: raise SystemExit('Already split')
HUD="""hero_health_bar lifecycle_panel controls_panel settings_panel radar hud conversation atlas
portrait class_panel book_draw book_icon aim_hud economy_draw loot_icon pack_rarity_edge pack_small_lock
pack_equip_row pack_draw raid_hud raid_map clock_draw intro_hud journal_draw story_guide status_panel
tail speech ambient_talk draw_paths ledger_draw draw_origin draw_discipline draw_oath exam_hud
performance_overlay""".split()
# Keep input and world drawing in World. Move actual control/menu layout and drawing, not state duplication.
COMBAT="""hurt damage action move_field fight game fx impact_feedback player_hit_feedback pixel_streak
contact_texture paint_contact aim_point cast_skill fire update_fx draw_fx basic_power aimed start_aim
move_aim aim_pos clear_aim release_aim aim_tick skill_radius paint_aim strike_power scale_enemy
raid_tick raid_kill reset_room_fx room_step wave_defeated earn_practice oath_hit
""".split()
QA="""pilot run_tests position_test press_test check_controls verify_map record_route showcase_frame
check_skills test_mastery drag_test test_aim check_raids film_raid check_life film_life test_story
film_story preview_ui verify_paths verify_combos path_film verify_training test_roads film_roads
check_realms film_realms snap_class check_origin check_persistence film_origin start_teacher_test check_oaths
oath_reload film_oaths change_class trained_fixture""".split()
# All owner members and inherited functions. Exact lexical names only.
members=set()
for p in [wp,pp,root/'Land.gd',root/'Frontier.gd']:
 members.update(re.findall(r'^(?:var|const|func) ([A-Za-z_]\w*)',p.read_text(),re.M))
members.update(['get_tree','get_viewport','get_window','get_node','queue_free','add_child','remove_child','has_node',
                'get_parent','is_inside_tree','call','call_deferred','set_process','set_physics_process',
                'get_process_delta_time','get_physics_process_delta_time','create_tween','get_canvas_transform',
                'get_global_transform','get_viewport_rect','get_global_mouse_position','get_local_mouse_position',
                'get_child_count','get_children','get_path','global_position','position','visible','name','z_index',
                'set_process_input','set_process_unhandled_input','emit_signal','get_script','get_node_or_null',
                'get_world_2d'])
# Names of members used in newly-added methods by other workers are included above.
# GDScript strings/comments are opaque; no rewrite after a property-access dot.
TOKEN=re.compile(r'(?P<comment>\#[^\n]*)|(?P<string>"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\')|(?P<id>\b[A-Za-z_]\w*\b)')
HEAD=re.compile(r'^func ([A-Za-z_]\w*)\((.*?)\)(?:\s*(->\s*[^:]+))?:(.*)$')
def arg_split(s):
 out=[];start=0;dep=0;quote=None;esc=False
 for i,c in enumerate(s):
  if quote:
   if esc: esc=False
   elif c=='\\':esc=True
   elif c==quote:quote=None
  elif c in "'\"":quote=c
  elif c in '([{':dep+=1
  elif c in ')]}':dep-=1
  elif c==',' and dep==0:out.append(s[start:i].strip());start=i+1
 if s[start:].strip():out.append(s[start:].strip())
 return out
def method_parts(txt):
 head,*rest=txt.splitlines(keepends=True)
 m=HEAD.match(head.rstrip('\n'))
 if not m: raise ValueError('Unsupported header '+head)
 name,args,ret,inline=m.groups()
 params=arg_split(args); names=[re.match(r'\w+',p).group() for p in params]
 # Defaults remain in the World forwarding interface; component receives explicit arguments.
 cargs=', '.join(p.split('=',1)[0].strip() for p in params)
 body=(' '+inline.lstrip()+'\n' if inline.strip() else '')+''.join(rest)
 return name,head.rstrip('\n'),names,cargs,ret or '',body
def qualify(body,names=()):
 locals=set(names)
 for line in body.splitlines():
  # declarations and lambda parameter names are local, not owner members
  for m in re.finditer(r'\b(?:var|const)\s+(\w+)|\bfor\s+(\w+)\s+in\b',line):
   locals.add(m[1] or m[2])
  for m in re.finditer(r'\bfunc\s*\((.*?)\)',line):
   locals.update(re.match(r'\w+',p).group() for p in arg_split(m[1]))
 def replace(m):
  if not m.group('id'):return m.group()
  n=m.group()
  if n=='self':return 'world'
  if n not in members or n in locals:return n
  if n=='mini' and body[m.end():].lstrip().startswith('('):return n  # builtin; owner mini is an ImageTexture
  if m.start() and body[m.start()-1] in '.$':return n
  # String dictionary keys are already excluded; field accesses excluded above.
  return 'world.'+n
 return TOKEN.sub(replace,body)
def emit(txt):
 name,head,args,cargs,ret,body=method_parts(txt)
 return f'func {name}({cargs}){(" "+ret.strip()) if ret else ""}:\n'+qualify(body,args).rstrip()+'\n\n'
def wrap(txt,module):
 name,head,args,cargs,ret,body=method_parts(txt)
 # preserve exact public declaration, excluding inline expression
 h=head[:head.find(':',head.rfind(')'))+1] if '->' not in head else head[:head.find(':',head.index('->'))+1]
 # With inline bodies and typed argument headers use the component's original public signature.
 method=module+'.'+name+'('+', '.join(args)+')'
 if module=='_qa':
  # Tests remain callable on source tree. Absent optional QA script is a benign no-op in release.
  return h+'\n var q=_qa_driver()\n if q!=null:return q.'+name+'('+', '.join(args)+')\n\n'
 return h+'\n '+('' if ret.strip()=='-> void' else 'return ')+method+'\n\n'
def segment(s,start,end):
 i=s.index(start);j=s.index(end,i+len(start));return i,j,s[i:j]
def hook(s,start,end,hook_name,replace,strip_return=False):
 i,j,b=segment(s,start,end)
 if strip_return:
  b=re.sub(r'(?m)^([ \t]+)return[ \t]*$',r'\1return true',b)
  # only bare return at depth >1; return true for one-line bare returns too
  b=re.sub(r':return[ \t]*$',':return true',b,flags=re.M)
  b = b.rstrip() + '\n return false\n'
 hooks[hook_name]=b
 return s[:i]+replace+s[j:]
# Move QA launch/setup bodies out, but preserve execution order of normal lifecycle.
hooks={}
source=hook(source,' demo="--film"',' if offline:roll.seed=851','configure',' if _qa!=null:_qa.configure()\n')
# formerly Painter.prepare() set offline for two CLI modes, so configure restores it
hooks['configure']=' offline="--film" in OS.get_cmdline_user_args() or "--test" in OS.get_cmdline_user_args()\n'+hooks['configure']
source=hook(source,' if world_video:\n  film_max=496',' for id in ["upcut"','prepare_scene',' if _qa!=null:_qa.prepare_scene()\n')
source=hook(source,' if oath_test:\n  check_oaths()',' if origin_test or origin_film:', 'after_world', ' if _qa!=null and _qa.after_world():return\n',True)
source=hook(source,' if origin_test or origin_film:\n  s.intro_done=false',' elif not offline and OS.get_environment("CANARDI_TEST")', 'prepare_origin',' if _qa!=null and _qa.prepare_origin():pass\n')
# prepare_origin is true when the original if branch ran, preserving the following elif.
hooks['prepare_origin']=hooks['prepare_origin'].rstrip()+'\n  return true\n return false\n'
source=hook(source,' if origin_test:\n  check_origin()',' if menu=="" and not s.intro_done','after_origin',' if _qa!=null and _qa.after_origin():return\n',True)
# preserve any changes inside save warning handling performed by recovery worker.
source=hook(source,' if OS.get_environment("OATH_RELOAD")=="yes":\n  oath_reload()','\nfunc award_xp(', 'after_ready',' if _qa!=null:_qa.after_ready()\n\n')
# original _ready returns are irrelevant after this final callback, leave plain returns intact.
source=hook(source,' if OS.get_environment("CANARDI_TEST")=="yes" and "--save-probe" in OS.get_cmdline_user_args():return',' if menu!="":\n  clear_aim()','skip_frame',' if _qa!=null and _qa.skip_frame():return\n',True)
source=hook(source,' if ai or report or travel or origin_test or OS.get_environment("CLASS_CHECK")=="yes":return',' if menu=="origin":\n  t+=minf(dt,0.05)','before_origin_frame',' if _qa!=null and _qa.before_origin_frame():return\n',True)
source=hook(source,' if realm_film:\n  film_realms()',' if menu=="intro":\n  intro_step(minf(dt,0.05))','before_intro_frame',' if _qa!=null and _qa.before_intro_frame():return\n',True)
source=hook(source,' if living_demo:\n  film_life()',' dt=min(dt,0.04)','after_intro_frame',' if _qa!=null and _qa.after_intro_frame():return\n',True)
# The grid assertion is QA-only. Offline renderer itself is a required QA evidence path.
i,j,b=segment(painter,' if offline and "--grid-check" in OS.get_cmdline_user_args():',' in_world=false\n for entry in labels')
hooks['grid_check']=b
painter=painter[:i]+' if offline and has_method("_grid_check_qa"):call("_grid_check_qa")\n'+painter[j:]
painter=painter.replace(' offline="--film" in OS.get_cmdline_user_args() or "--test" in OS.get_cmdline_user_args()\n','',1)
# Eager only for source-tree developer CLI fixtures, never production export. Source probes can lazy-load.
cfg=' if _qa!=null:_qa.configure()\n'
assert source.count(cfg)==1, 'QA configure hook missing or duplicated'
source=source.replace(cfg,'',1)
rdy=source.index('func _ready():\n')
rdy_prepare=source.index(' prepare()\n',rdy)
source=source[:rdy_prepare]+(' if not OS.get_cmdline_user_args().is_empty() or OS.get_environment("CANARDI_TEST")=="yes" or OS.get_environment("CLASS_CHECK")=="yes" or OS.get_environment("OATH_RELOAD")=="yes":_qa_driver()\n'+cfg)+source[rdy_prepare:]
# Parse top-level method spans, excluding comments at top level.
pat=re.compile(r'^func (\w+)\([^\n]*\)[^\n]*(?:\n[ \t][^\n]*)*(?:\n[ \t][^\n]*|\n(?=[ \t]))*',re.M)
# more reliable: use line spans until next top-level declaration/comment or EOF. Blank lines inside allowed.
lines=source.splitlines(keepends=True); spans={}
for i,l in enumerate(lines):
 m=re.match(r'^func (\w+)\(',l)
 if not m:continue
 j=i+1
 while j<len(lines) and (lines[j][0] in ' \t' or not lines[j].strip()):j+=1
 spans[m[1]]=(i,j,''.join(lines[i:j]))
for group in [HUD,COMBAT,QA]:
 for name in group:
  if name not in spans and name!='performance_overlay':raise ValueError('Missing expected method '+name)
def component(names):
 return 'extends RefCounted\n\n# Behavior moved from World; one explicit authoritative owner.\nvar world\n\nfunc _init(owner):\n world=owner\n\n'+''.join(emit(spans[n][2]) for n in names if n in spans)
hud=component(HUD); combat=component(COMBAT); qa=component(QA)
# Hook helpers reference all owner fields; no new game data/state.
for name,body in hooks.items():
 qa+=f'func {name}():\n'+qualify(body).rstrip()+'\n\n'
repls=[]
for names,component_name in [(HUD,'_hud_view'),(COMBAT,'_combat'),(QA,'_qa')]:
 for n in names:
  if n in spans:
   i,j,txt=spans[n];repls.append((i,j,wrap(txt,component_name)))
for i,j,rep in sorted(repls,reverse=True):lines[i:j]=[rep]
source=''.join(lines)
setup='''extends "res://Frontier.gd"
# Composition: World owns the authoritative game state; components own behavior.
var _hud_view=preload("res://WorldHUD.gd").new(self)
var _combat=preload("res://WorldCombat.gd").new(self)
var _qa=null
var _qa_checked=false

# Optional source-only harness; its path is not a preloaded release dependency.
func _qa_driver():
 if not _qa_checked:
  _qa_checked=true
  var path="res://QA/WorldQA.gd"
  if ResourceLoader.exists(path):_qa=load(path).new(self)
 return _qa

func _grid_check_qa():
 var q=_qa_driver()
 if q!=null:q.grid_check()
'''
source=source.replace('extends "res://Frontier.gd"\n',setup,1)
# Inherited typed methods and fields still live on World. A no-QA APK always has frame logic.
# Build all text before writes; failed anchors leave originals untouched.
(root/'WorldHUD.gd').write_text(hud)
(root/'WorldCombat.gd').write_text(combat)
(root/'QA/WorldQA.gd').write_text(qa)
wp.write_text(source);pp.write_text(painter)
print('Split world',len(source.splitlines()),'HUD',len(hud.splitlines()),'combat',len(combat.splitlines()),'QA',len(qa.splitlines()))
