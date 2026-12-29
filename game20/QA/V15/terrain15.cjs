const sharp=require('sharp'),fs=require('fs')
let w=14400,h=9600,buf=Buffer.alloc(w*h*3),nav=Buffer.alloc(1800*1200*3),path=new Uint8Array(w*h)
let seed=13478,R=()=>((seed=seed*16807%2147483647)/2147483647)
const S=Math.sin,C=Math.cos,D=Math.hypot,A=Math.abs,T=Math.PI*2,min=Math.min,max=Math.max
let noise=Float32Array.from({length:65536},()=>R()-.5)
function N(x,y,k){let u=x/k,v=y/k,i=Math.floor(u),j=Math.floor(v),a=u-i,b=v-j,t=(i+j*257)&65535;return (noise[t]*(1-a)+noise[(t+1)&65535]*a)*(1-b)+(noise[(t+257)&65535]*(1-a)+noise[(t+258)&65535]*a)*b}
const {cities,ids,camps,raids,lakes,poi,rx,region}=require("./world15.cjs")
let by=[-7410,-3900,-1110,900,3750,6710],home=[1100,900],cross=[2390,900]
function dab(x,y,r){x=Math.round((x+12000)/2);y=Math.round((y+9600)/2);let z=Math.ceil((r+80)/2)
 for(let a=-z;a<=z;a++)for(let b=-z;b<=z;b++){let k=(y+a)*w+x+b;if(x+b<0||y+a<0||x+b>=w||y+a>=h)continue;let val=80+r-2*Math.sqrt(a*a+b*b);if(val>path[k])path[k]=Math.min(255,val)}}
function road(a,b,r=38,bend=95){let dx=b[0]-a[0],dy=b[1]-a[1],d=D(dx,dy),m=Math.ceil(d/15),ph=R()*T;for(let i=0;i<=m;i++){let t=i/m,s=S(t*Math.PI)*(S(ph+T*t)*.85+.25*S(t*T*3))*min(d*.12,bend);dab(a[0]+dx*t+s*dy/d,a[1]+dy*t-s*dx/d,r)}}
const dist=(p,q)=>D(p[0]-q[0],p[1]-q[1])
function dry(a,b){
 for(let j=0;j<=32;j++){let x=a[0]+(b[0]-a[0])*j/32,y=a[1]+(b[1]-a[1])*j/32
 if((x-rx(y))*(a[0]-rx(a[1]))<=0||A(x-rx(y))<137)return false
 for(let l of lakes)if(((x-l[0])/(l[2]+95))**2+((y-l[1])/(l[3]+95))**2<1)return false}
 return true}
for(let sign of [-1,1]){
 let todo=[...cities,...camps,...raids,...poi.flat(),...by.map(y=>[rx(y)+sign*310,y]),...lakes.map(l=>[l[0],l[1]+l[3]+150])].filter(p=>sign*(p[0]-rx(p[1]))>0)
 let done=[sign<0?home:cross]
 while(todo.length){
 let best=Infinity,pair
 for(let [k,a] of todo.entries())for(let b of done)if(dist(a,b)<best&&dry(a,b)){best=dist(a,b);pair=[k,b]}
 if(!pair){console.log("unconnected",todo);break}
 let [k,b]=pair,a=todo.splice(k,1)[0];road(a,b,36,62);done.push(a)
 }
 for(let a of cities.concat(raids,poi.flat())){
 if(sign*(a[0]-rx(a[1]))<0)continue
 let near=done.filter(b=>a!=b&&dry(a,b)).sort((b,c)=>dist(a,b)-dist(a,c))
 if(near.length>1&&dist(a,near[1])<4000)road(a,near[1],26,34)
 }}
for(let y of by)road([rx(y)-310,y],[rx(y)+310,y],48,0)
road(home,cross,49,0);road([378,900],home);road([1100,520],[1100,1400],35,0);road(cross,[3460,900],44,0);dab(1100,900,130);dab(2390,900,174)
for(let [i,[x,y]] of cities.entries()){
 let cx=([u,v])=>[x+u,y+v]
 let axes=[[-640,0],[640,0],[0,500],[0,-480]]
 for(let dest of axes)road([x,y],cx(dest),dest[1]?43:56,0)
 for(let u of [-310,310])road(cx([u,-335]),cx([u,345]),34,0)
 for(let v of [-287,310])road(cx([-510,v]),cx([510,v]),33,0)
 dab(x,y,126)
}
for(let [x,y] of poi.flat())dab(x,y,116)
let grass=[[94,149,67],[48,113,86],[194,219,237],[64,137,124],[196,141,55],[215,150,80],[89,67,95]],soil=[[185,140,87],[161,128,94],[141,163,187],[135,118,80],[167,104,58],[236,183,109],[140,82,68]]
async function bake(){
let zones=new Uint8Array(1800*1200)
for(let r=0;r<1200;r++)for(let c=0;c<1800;c++){
 let x=c*16-11992,y=r*16-9592,z=r*1800+c
 zones[z]=region(x,y);nav[z*3]=zones[z];nav[z*3+1]=path[(r*8+4)*w+c*8+4]
}
await sharp(nav,{raw:{width:1800,height:1200,channels:3}}).png().toFile('art/guide.png')

for(let j=0;j<h;j++){
 let y=j*2-9600,river=rx(y)
 let nearby=lakes.filter(l=>A(y-l[1])<l[3]+150)
 for(let i=0;i<w;i++){
 let x=i*2-12000,k=j*w+i,n=N(x,y,104),m=N(x,y,29),fine=R()-.5
 let b=zones[(j>>3)*1800+(i>>3)]
 let ii=min(w-1,max(0,i+Math.round(28*n+70*N(x,y,365)))),jj=min(h-1,max(0,j+Math.round(19*m+67*N(y,x,325))))
 let other=zones[(jj>>3)*1800+(ii>>3)],mix=b==other?0:.62,dist=0
 let water=A(x-river)-92+m*9+fine*6
 for(let l of nearby){let d=((x-l[0])/l[2])**2+((y-l[1])/l[3])**2;if(d<2)water=min(water,(Math.sqrt(d)-1)*l[3]+n*23+m*9+fine*5)}
 let ed=80-path[k]+m*23+n*18+fine*10
 let col=ed<0?soil:grass
 let tone=Math.round((n*25+m*13+N(x,y,354)*35+fine*4)/10)*10
 if(ed<0&&ed>-7)tone-=21
 if(ed>0&&ed<12)tone-=9
 if(dist>2940&&dist<3020)tone-=10
 for(let l=0;l<3;l++){
 let v=col[b][l]*(1-mix)+col[other][l]*mix+tone; if(mix>0&&dist<3320)v-=Math.sin(mix*Math.PI)*[20,26,16][l]
 if(water<15)v=[97,94,63][l]+tone
 if(water<0)v=[19,94,128][l]+max(0,1+water/47)*[41,77,48][l]+tone*.48
 if(water<0&&water>-6)v+=59
 if(water<15&&b===2&&mix<.6)v=v*.69+[150,205,234][l]*.31
 buf[3*k+l]=min(255,max(0,v))
 }
 if(water>22 && R()<(col===grass && b!==2&&b!==5&&b!==6 ? .012 : .004) && i>5 && j>6 && i<w-6){
 let grassland=col===grass && ![2,5,6].includes(b)
 function dot(dx,dy,t){for(let c=0;c<3;c++){let off=(k+dx+w*dy)*3+c;buf[off]=max(0,min(255,buf[off]+t*(c==2?.66:1)))}}
 if(grassland){
 dot(-1,0,-16);dot(0,0,-20);dot(1,0,-14);dot(0,-1,22);dot(1,-2,25)
 if(R()<.45){dot(-2,-1,14);dot(-3,-2,26);dot(2,-1,14);dot(3,-2,21)}
 }else {dot(0,0,-18);dot(1,0,-12);dot(0,-1,16);if(R()<.5)dot(-1,-1,14)}
 }
 }}
await sharp(buf,{raw:{width:w,height:h,channels:3},limitInputPixels:false}).resize(900,600).png().toFile('art/atlas.png')
let outline=Buffer.alloc(800*534*4)
for(let y=1;y<534;y++)for(let x=1;x<800;x++){
 let u=x*36-12000,v=y*36-9612
 if(region(u,v)!=region(u-36,v)||region(u,v)!=region(u,v-36)){
 let k=(y*800+x)*4;outline.set([255,234,160,230],k);outline.set([40,25,45,195],k-4)
 }}
await sharp(outline,{raw:{width:800,height:534,channels:4}}).png().toFile("art/borders.png")
for(let j=0;j<16;j++){
let line=[]
for(let i=0;i<24;i++){
let data=Buffer.alloc(600*600*3)
for(let y=0;y<600;y++){let start=((j*600+y)*w+i*600)*3;buf.copy(data,y*1800,start,start+1800)}
line.push(sharp(data,{raw:{width:600,height:600,channels:3}}).png({compressionLevel:6}).toFile('art/land'+(j*24+i)+'.png'))
}
await Promise.all(line)}
}
bake()
