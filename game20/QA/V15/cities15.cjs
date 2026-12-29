const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let C,g,seed=2026;const rnd=n=>Math.floor(((seed=seed*16807%2147483647)/2147483647)*n)
const ink='21192e',dr='482335',br='7f4334',wood='b76a37',gold='eca84c',lt='ffe6a2',bone='ffefc7',red='bd3b3c',deep='71243d'
function start(w,h){C=createCanvas(w,h);g=C.getContext('2d')}
function put(x,y,w,h,c){g.fillStyle='#'+c;g.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h))}
function save(n){fs.writeFileSync('art/city'+n+'.png',C.toBuffer('image/png'))}
function dot(x,y,r,c){for(let k=-r;k<=r;k++){let w=Math.round(Math.sqrt(r*r-k*k));put(x-w,y+k,w*2+1,1,c)}}
function beam(x,y,w,h){put(x,y,w,h,ink);put(x+1,y+1,w-2,h-2,br);put(x+1,y+1,w-2,1,gold);put(x+1,y+1,1,h-2,wood)}
function lamp(x,y){put(x-2,y,5,9,ink);put(x-3,y+2,7,5,br);put(x-2,y+2,5,5,gold);put(x-1,y+2,3,4,lt);put(x,y+3,1,3,'ffffff');put(x-3,y+1,7,1,ink);put(x-3,y+7,7,1,ink)}
const ramps=[['76243b','c03939','fc7342','dfb381','b98967'],['163f41','1b8265','8bc753','9d673f','794636'],['293957','457cc0','c0ebff','b2cfe4','7599bc'],['382642','754381','dc8671','8e5d46','644035'],['783241','b85828','ffbb3c','ffcf81','c18759'],['1c4360','16849b','65e1c6','f0c077','c7794b'],['1d182e','4d455e','d05245','726479','554656']]
function masonry(x,y,w,h,u,v){
 put(x,y,w,h,ink)
 for(let j=2;j<h-2;j+=4)for(let i=1;i<w-2;i++)put(x+i,y+j,1,3,(i+(j%8)*.8|0)%8>0&&rnd(5)?u:v)
}
function arch(x,y,w,h,c){
 for(let i=0;i<w;i++){let a=Math.round(w/2-Math.sqrt(Math.max(0,(w/2)**2-(w/2-i)**2)));put(x+i,y+a,1,h-a,c)}
}
function window(x,y,light){
 arch(x-5,y-2,11,16,dr);arch(x-4,y-1,9,14,ink);arch(x-3,y,7,12,light)
 put(x,y,1,13,dr);put(x-4,y+6,9,1,br);put(x-5,y+12,11,2,wood)
}
function roof(x,y,w,h,n){
 let [d,b,a]=ramps[n]
 for(let j=0;j<h;j++){
  let f=j/h,z=[.5+.5*f,Math.sqrt(f)*.76+.24*f**6,.1+.9*f,.32+.68*Math.sqrt(f),.45+.55*f**2,.54+.42*Math.sqrt(Math.max(0,1-(f-.63)**2*2)),.18+.82*f][n],r=Math.ceil(w*z/2)
  if(n==5&&j<9)r=2+j*2
  put(x-r-1,y+j,2*r+3,1,ink)
  for(let i=-r+1;i<r;i++){
   let k=(j+Math.round(Math.abs(i)*.14))%5,c=k===0?d:k===1?a:i< -r*.65||((i+((j/5)|0)*3+128)%7===0)?d:b
   if(n==2&&(k<2||j>h-5||Math.abs(i)>r-4))c=k?'e7ffff':a
   if(n==5)c=(Math.abs(i)+j*.1)%8<1.5?gold:i<0?b:a
   if(n==6&&i%9==0)c='f26c38'
   put(x+i,y+j,1,1,c)
  }
 }
 beam(x-Math.floor(w/2),y+h-1,w,4)
 if(n===5||n===1||n===4){for(let j=1;j<7;j++)for(let s of [-1,1])put(x+s*(w/2+j-3),y+h-j,2,5,gold)}
 if(n===2||n===3)for(let i=0;i<w;i+=5)put(x-w/2+i,y+h,2,rnd(6)+2,n===2?'cbf6ff':'7f9962')
 if(n===0||n===4)beam(x-w*.22,y-2,w*.44,5)
 dot(x,y-1,3,ink);dot(x,y-2,2,gold)
}
for(let n=0;n<7;n++){
 let [d,b,a,u,v]=ramps[n]
 for(let type=0;type<3;type++){
  let high=type==1,h=high?116:84,w=high?55:73,x=60,y=high?55:45
  start(120,h)
  let l=x-Math.floor(w/2)
  if(n==3||n==1)for(let i=0;i<5;i++)beam(l+i*16,h-19,6,18)
  let floor=h-((n==1||n==3)?9:3)
  masonry(l,y,w,floor-y,u,v)
  if(high)for(let j=0;j<6;j++)beam(l+j*9,y-4,6,14)
  for(let z of [-1,1]){
   let xp=x+z*(Math.floor(w/2)-4)
   beam(xp-3,y,6,floor-y)
   for(let yy=y+5;yy<floor-12;yy+=21)window(x+z*(high?15:21),yy,n===6?'ff7636':lt)
   if(high){
    let cx=x+z*38
    masonry(cx-10,51,21,60,u,v)
    roof(cx,21+4*(n%2),29,32-4*(n%2),n)
    window(cx,66,gold);beam(cx-11,89,23,5)
    for(let j=0;j<3;j++)put(cx-6+5*j,96,3,8,d)
   }
  }
  beam(l-2,floor-6,w+4,5)
  if(high)beam(l-2,y+21,w+4,5)
  if(type==2){masonry(l+6,12,12,28,u,v);beam(l+4,10,16,5)}
  roof(60,high?8:14,high?68:88,high?47:31,n)
  if(high&&[1,3,4].includes(n))roof(60,7,52,25,n)
  if(n==6||n==0)for(let j=0;j<4;j++)masonry(l+j*(w-7)/3,y-4,7,8,u,v)
  let door=type==2?47:60
  arch(door-10,floor-24,21,24,ink);arch(door-8,floor-22,17,22,br)
  for(let j=-6;j<8;j+=3)put(door+j,floor-17,2,16,wood)
  put(door-8,floor-14,17,2,ink);put(door+3,floor-9,2,2,gold)
  for(let j=0;j<3;j++)put(door-12-j*2,floor-3+j*2,24+j*4,2,['554158','aa8e81','73657a'][j])
  if(type==2)for(let i=0;i<8;i++)put(56+i*4,floor-25,4,8+i%2*3,i%2?lt:b)
  if(high){dot(x,65,8,ink);dot(x,65,6,gold);dot(x,65,5,d);put(x-1,61,3,8,a);put(x-4,64,9,2,lt)}
  for(let z of [-1,1])lamp(door+z*12,floor-21)
  for(let i=0;i<32;i++){let xx=l+(i%2?(w-17):0)+rnd(14),yy=h-3-rnd(3);dot(xx,yy,2,n===2?'95bedb':n===6?d:'385142');dot(xx,yy-2,1,n===2?'ecffff':i%3?'799345':a)}
  save('Block'+(n*3+type))
 }
 start(60,115)
 masonry(13,36,35,76,u,v)
 for(let y of [45,70,96]){beam(8,y,45,5);for(let i=0;i<3;i++)window(20+i*10,y+7,gold)}
 roof(30,6,51,35,n);save('Tower'+n)
 start(91,68)
 arch(8,4,76,63,ink);arch(10,6,72,61,v);arch(17,12,58,55,dr);arch(20,15,52,52,ink)
 for(let i=0;i<14;i++){let ang=(i+.5)*Math.PI/14;dot(46+31*Math.cos(ang),42-30*Math.sin(ang),4,ink);dot(46+31*Math.cos(ang),42-30*Math.sin(ang),3,i%2?u:v)}
 for(let x of [5,70]){masonry(x,31,16,34,u,v);beam(x-2,26,20,6);beam(x-2,61,20,6);lamp(x+8,37)}
 dot(46,11,8,ink);dot(46,11,6,a);dot(46,11,4,b);put(45,6,2,10,lt)
 for(let j=0;j<5;j++)put(25-j*2,57+j*2,41+j*4,2,j%2?u:v)
 save('Vault'+n)
 start(26,31);arch(4,3,18,24,ink);arch(6,4,14,22,'797584');arch(7,5,11,21,'b7ac9c')
 put(12,9,2,12,dr);put(9,12,8,2,dr);put(1,25,24,4,ink);put(2,25,21,2,'867984')
 dot(5,25,3,'516742');dot(7,24,1,a);save('Stone'+n)
 start(640,352)
 put(0,0,640,352,'0e111f')
 for(let y=44;y<318;y+=12)for(let x=53-(y%24?0:10);x<586;x+=22){
   put(x,y,21,11,['343445','424053','3b394f'][rnd(3)]);put(x,y,21,1,'57556a')
   for(let j=0;j<4;j++)put(x+rnd(19),y+rnd(10),2,1,'313144')
 }
 for(let y of [25,322])masonry(25,y,590,25,'474358','302c43')
 for(let x of [25,591])masonry(x,30,24,295,'484358','302c43')
 for(let x=70;x<600;x+=105){masonry(x,7,27,56,'514859','343145');beam(x-2,57,32,7);lamp(x+13,39)}
 for(let y of [68,297]){put(57,y,528,4,d);put(58,y,525,1,a)}
 for(let i=0;i<4;i++){let f=100-i*14;for(let j=0;j<360;j++){let q=j*Math.PI/180;put(320+f*Math.cos(q),182+f*.7*Math.sin(q),2,2,i%2?d:b)}}
 for(let j=0;j<6+n;j++){let q=j*2*Math.PI/(6+n);dot(320+84*Math.cos(q),182+59*Math.sin(q),4,d);dot(320+84*Math.cos(q),182+59*Math.sin(q),2,a)}
 for(let x of [53,563])for(let y of [75,275]){masonry(x,y-20,22,38,'56475d','343145');beam(x-2,y-25,26,7);lamp(x+11,y-12)}
 save('Hall'+n)
}
