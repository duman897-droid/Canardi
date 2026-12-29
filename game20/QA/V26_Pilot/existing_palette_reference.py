"""Independent Python transcription of V25 ArtPilot actor palette selection.
This is an offline approximation for source review, not a Godot capture.
All opaque source palette colors have fixed deterministic bins.
"""
import colorsys,numpy as np
COLORS=['3a302a','55463a','78634e','a4896d','c4af90','433a32','695344','8c735a','b59b7b','d9c3a1','343941','515963','75808c','9ba3ab','c1c9cd','263e2d','385b3e','4f7d4c','6ca35f','a2cf73','2d4652','426d7c','5b94ab','7eb7cc','b2d8df','333245','4d5071','6979a0','91a2be','bbc8d7','412b29','6e413b','a65d57','ce7870','e4a795','594833','80694c','ae925f','d4b477','ede0a0','211d1c','d34945','4194c2','ffce60']
def rgb(s):return tuple(bytes.fromhex(s))
def oklab(c):
 s=np.array(c)/255
 s=np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4)
 l,m,z=np.maximum(np.array([[.4122214708,.5363325363,.0514459929],[.2119034982,.6806995451,.1073969566],[.0883024619,.2817188376,.6299787005]])@s,0)**(1/3)
 return np.array([.2104542553*l+.7936177850*m-.0040720468*z,1.9779984951*l-2.4285922050*m+.4505937099*z,.0259040371*l+.7827717662*m-.8086757660*z])
labs=np.array([oklab(rgb(c)) for c in COLORS])
def map_actor(src):
 center=tuple(min(255,(v&248)+4) for v in rgb(src));h,s,v=colorsys.rgb_to_hsv(*np.array(center)/255)
 all_=set(range(44));ink={40};foliage=set(range(15,20));roof=set(range(30,35));gold=set(range(35,40));water=set(range(20,25));slate=set(range(25,30));wood=set(range(0,5));earth=set(range(5,10))
 if v<.15 or s<.18:allowed=all_
 elif .16<=h<.49:allowed=foliage|ink
 elif h<.065 or h>=.91:allowed=roof|ink|{41}
 elif .49<=h<.78:allowed=water|slate|ink|{42}
 elif h>=.78:allowed=slate|roof|ink|{42}
 elif h>=.10:allowed=gold|earth|wood|ink|{43}
 else:allowed=roof|gold|wood|earth|ink|{41,43}
 q=oklab(center)-labs;d=1.05*q[:,0]**2+1.40*(q[:,1]**2+q[:,2]**2)
 if s>.5:d[41:]*=.85
 for i in range(44):
  if i not in allowed:d[i]=np.inf
 return COLORS[int(d.argmin())]
if __name__=='__main__':
 from build_keeper import SOURCE
 for key,col in SOURCE.items():print(key,col,map_actor(col))
