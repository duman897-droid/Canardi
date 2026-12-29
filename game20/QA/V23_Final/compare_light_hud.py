"""Exact PNG RGBA comparison + experimentally sampled actor alpha/lightness.
Frames are Godot's existing offline software Image renderer: not native GLES screenshots/FPS.
"""
import argparse
import json
from pathlib import Path
from PIL import Image
import numpy as np

def image(path):
    return np.asarray(Image.open(path).convert("RGBA"))

def read_records(path):
    return json.loads((path/"records.json").read_text())

def compare(baseline, other, label, require_identical):
    ra=read_records(baseline); rb=read_records(other)
    print(label, "record sets", len(ra), len(rb))
    if set(ra)!=set(rb):
        print("MISSING",set(ra)-set(rb),"EXTRA",set(rb)-set(ra))
        return False
    good=True
    for name in sorted(ra):
        a=image(baseline/(name+".png")); b=image(other/(name+".png"))
        if a.shape!=b.shape:
            print("DIM FAIL",name,a.shape,b.shape);good=False;continue
        diff=np.any(a!=b,axis=2)
        changes=int(diff.sum())
        print("PIXEL",label,name,"changed",changes,"/",diff.size)
        if require_identical and changes:good=False
        for key in ("player","viewport","hour","clock","t","hp","cap","bar_rect","at_rest","swing","combat_time","vault","inn_position","outside_player"):
            if key in ra[name] and ra[name][key]!=rb[name].get(key):
                print("STATE DIFF",label,name,key,ra[name][key],rb[name].get(key))
                good=False
    return good

def hero_pixels(root,name):
    rec=read_records(root)[name]["actor"]
    a=image(root/(name+".png"))
    mask=image(root/rec["mask_file"])[:,:,3]>0
    y,x,h,w=rec["y"],rec["x"],rec["h"],rec["w"]
    if x<0 or y<0 or x+w>a.shape[1] or y+h>a.shape[0]:
        raise AssertionError("hero capture outside view")
    assert mask.shape==(h,w)
    rgb=a[y:y+h,x:x+w,:3]
    return rgb,mask

def metrics(root,name):
    rgb,mask=hero_pixels(root,name)
    vals=rgb[mask].astype(float)
    if len(vals)==0:
        raise AssertionError("empty actual hero alpha sample")
    luma=vals@np.array([0.2126,0.7152,0.0722])
    max_ch=vals.max(axis=1)
    sat=(max_ch-vals.min(axis=1))/np.maximum(1,max_ch)
    green=(vals==[177,207,87]).all(axis=1).sum()
    return {"n":len(vals),"luma":float(luma.mean()),"sat":float(sat.mean()),"green_exact":int(green),"luma_p10":float(np.percentile(luma,10)),"luma_p90":float(np.percentile(luma,90))}

def match_hero_pixels(a,b,name):
    x,ma=hero_pixels(a,name);y,mb=hero_pixels(b,name)
    # Palette must retain same silhouette. Report exact alpha difference rather
    # than compare different masks as if they were the same artist geometry.
    if ma.shape!=mb.shape:
        print("MASK SHAPE DIFF",name,ma.shape,mb.shape);return
    common=ma&mb
    lum=lambda z:z[common].astype(float)@np.array([.2126,.7152,.0722])
    print("COMMON MASK",name,"common",int(common.sum()),"changed alpha",int((ma!=mb).sum()),"base/candidate mean luma",lum(x).mean(),lum(y).mean())

def main():
    p=argparse.ArgumentParser()
    for name in ("baseline","off","on"):p.add_argument(name,type=Path)
    p.add_argument("--suite",choices=("local","scope"),default="local")
    args=p.parse_args()
    baseline,off,on=args.baseline,args.off,args.on
    good=compare(baseline,off,"off",True)
    good=compare(baseline,on,"on",args.suite=="scope") and good
    if args.suite=="local":
        vals={}
        for mode,root in [("baseline",baseline),("off",off),("on",on)]:
            vals[mode]={}
            for name in ("square_full","square_hurt","forest_day","forest_night") + (("square_wide_overlap",) if "square_wide_overlap" in read_records(root) else ()):
                data=metrics(root,name)
                vals[mode][name]=data
                print("ACTOR_METRIC",mode,name,json.dumps(data))
            ratio=vals[mode]["forest_night"]["luma"]/max(1,vals[mode]["forest_day"]["luma"])
            vals[mode]["night_ratio"]=ratio
            print("NIGHT_RATIO",mode,ratio)
        # Existing exact green overlay is the negative control. Do not silently
        # accept a fixture if the known baseline defect was not reproduced.
        negative_control="square_wide_overlap" if "square_wide_overlap" in vals["baseline"] else "square_full"
        if vals["baseline"][negative_control]["green_exact"]<1:
            print("FAIL baseline exact scarf-particle overlap not reproduced",negative_control)
            good=False
        if vals["on"]["square_full"]["green_exact"]!=0 or vals["on"][negative_control]["green_exact"]!=0:
            print("FAIL exact green particle remains on hero alpha")
            good=False
        # Provisional objective readability threshold, not a claim of user
        # preference or phone image quality. Preserve darkness outside actor.
        old=vals["baseline"]["forest_night"]["luma"]
        new=vals["on"]["forest_night"]["luma"]
        if not (new>old and vals["on"]["night_ratio"]>=vals["baseline"]["night_ratio"]+0.05):
            print("FAIL night actor luma/relative daylight did not improve")
            good=False
        match_hero_pixels(baseline,on,"forest_day")
        match_hero_pixels(baseline,on,"forest_night")
        (on/"actor_metrics.json").write_text(json.dumps(vals,indent=2))
    print("COMPARE_RESULT",args.suite,"PASS" if good else "FAIL")
    return 0 if good else 1

if __name__=="__main__":raise SystemExit(main())
