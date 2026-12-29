const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const ink='120f24',iron='515473',steel='b6c8d5',snow='fff9e2',gold='d78937',h='ffdb6a',dark='663133',skin='dd8753',sun='ffbe79'
for(let i=0;i<3;i++){
const [deep,mid,lite,gem]=['501c38 b7273d f65a37 ffa24d','153742 216c57 68bb55 bdf879','2b2556 46439e 7f82e9 98f9ff'][i].split(' ')
let C,g
function start(w,H){C=createCanvas(w,H);g=C.getContext('2d')}
function p(x,y,w,H,c){g.fillStyle='#'+c;g.fillRect(Math.round(x),Math.round(y),w,H)}
function row(x,y,r,c){p(x-r,y,r*2+1,1,c)}
function diamond(x,y,r,c){for(let j=-r;j<=r;j++)row(x,y+j,r-Math.abs(j),c)}
function save(name){fs.writeFileSync('art/'+name+'.png',C.toBuffer('image/png'))}
for(let f=0;f<4;f++){
start(26,28)
let bob=f%2,leg=[-1,0,1,0][f],x=12
for(let d of [-1,1]){
let X=x+d*(3+Math.abs(leg)),Y=26-Math.max(d*leg,0)
p(X-2,19,5,Y-17,ink);p(X-1,20,3,Y-21,iron);p(X-1,Y-2,3,2,dark);p(X-1,Y-2,2,1,gold)
}
g.translate(0,bob)
for(let j=0;j<13;j++){
let r=5+Math.floor(j/(i==0?6:4)),X=x+(j>7?leg:0)
row(X,12+j,r,ink);if(j<12)row(X,12+j,r-1,deep)
if(j>4&&j<11){p(X-r+1,j+12,1,1,lite);p(X+r-2,j+12,2,1,mid)}
if(j==10)row(X,22,r-1,gold)
}
for(let j=0;j<10;j++){let r=4+Math.floor(j/4);row(x,13+j,r,ink);row(x,13+j,r-1,i==0?iron:mid);p(x-2,13+j,2,1,i?lite:steel);p(x+2,13+j,1,1,deep)}
for(let d of [-1,1]){
 let X=x+6*d,Y=13+leg*d
 p(X-2,Y,5,8,ink);p(X-1,Y+2,3,4,mid);p(X-1,Y+5,3,1,gold);p(X-1,Y+6,3,1,skin)
 diamond(X,Y+1,3,ink);diamond(X,Y+1,2,i==0?steel:lite);row(X,Y+2,1,i==0?iron:mid);row(X,Y+3,1,gold)
}
row(x,19,5,dark);row(x,20,5,ink);diamond(x,19,1,h);p(x,19,1,1,gem)
for(let j=0;j<12;j++){let r=[3,5,6,7,7,7,7,7,6,6,5,3][j];row(x,j+2,r,ink);row(x,j+2,r-1,i==0?iron:deep)}
p(7,7,11,5,dark);p(8,7,9,4,skin);p(9,8,7,3,sun)
for(let d of [-1,1]){let X=x+d*3;row(X,8,1,ink);p(X,9,1,2,ink);p(X,9,1,1,gem);p(X+d,11,1,1,dark)}
if(!i){
for(let j=0;j<5;j++){row(x,11+j,5-j,iron);row(x,11+j,4-j,steel);p(x-1,11+j,2,1,snow)}
p(11,11,3,1,dark);row(x,5,6,steel);row(x,6,6,mid);row(x,7,6,deep);diamond(x,6,1,h)
for(let j=0;j<5;j++)p(4-j,6+j,2,2,j%2?mid:lite)
p(19,8,4,11,ink);p(20,8,2,10,steel);p(20,8,1,9,snow);p(21,7,1,1,steel);p(17,17,8,2,dark);p(17,17,8,1,h);p(20,19,2,4,gold)
}else if(i==1){
for(let j=0;j<7;j++){row(x,1+j,Math.min(j+2,7),ink);row(x,1+j,Math.min(j+1,6),j==6?gold:mid);p(x-j,1+j,1,1,lite)}
for(let j=0;j<5;j++)row(x,12+j,5-j, j==0?gem:mid)
for(let j=0;j<21;j++){let X=19+Math.round(5*Math.sin(Math.PI*j/20));p(19,j+5,1,1,steel);p(X-1,5+j,2,1,dark);p(X,5+j,1,1,h)}
p(19,18,5,1,gold);diamond(23,17,1,gem)
}else{
for(let j=0;j<7;j++){let r=j<6?j+1:10;row(x+Math.max(0,4-j),j+1,r,ink);row(x+Math.max(0,4-j),j+1,r-1,j==5?gold:mid)}
diamond(x,6,2,gold);diamond(x,6,1,gem)
for(let j=0;j<7;j++){p(7-(j>>2),10+j,2,1,steel);p(16+(j>>2),10+j,2,1,snow)}
p(21,10,2,16,dark);p(21,9,1,16,gold);diamond(21,9,4,ink);diamond(21,9,3,mid);diamond(21,9,2,gem);diamond(21,8,1,snow)
}
save('guideMaster'+(i*4+f))
start(48,62)
for(let j=0;j<3;j++){let y=60-j*4;for(let z=0;z<5;z++){row(24,y-z,22-j*4-Math.abs(z-2),ink);row(24,y-z,21-j*4-Math.abs(z-2),[ink,iron,iron,steel,ink][z])}}
for(let x of [9,39]){
 p(x-3,21,7,34,ink);p(x-2,22,5,30,iron);p(x-2,22,1,29,steel)
 for(let y of [24,46]){row(x,y,4,ink);row(x,y-1,4,gold);row(x,y-2,4,h)}
 diamond(x,17,4,deep);diamond(x,17,3,lite);diamond(x,17,1,gem)
}
for(let j=0;j<35;j++){
 let r=Math.min(9,j+1,39-j);row(24,15+j,r,ink);row(24,15+j,r-1,deep);if(j>4)row(24,15+j,r-3,mid)
}
for(let k=0;k<3;k++){diamond(24,27+f%2,10-2*k,[gold,ink,deep][k])}
for(let j=0;j<15;j++){row(24,6+j,Math.min(19,j+3),ink);row(24,6+j,Math.min(18,j+2),j%4==3?gold:j%4==0?lite:deep)}
diamond(24,7,5,ink);diamond(24,7,4,gold);diamond(24,7,3,mid);diamond(24,7,2,gem)
for(let k=0;k<3;k++){let y=40-k*5-f;diamond(24,y,1,gem)}
save('oathStone'+(i*4+f))
}
}
// Enamel seals
for(let i=0;i<3;i++){
 const C=createCanvas(40,40),g=C.getContext('2d'),c=['#ff5a37','#5ce98f','#69c4ff'][i]
 for(let y=0;y<40;y++)for(let x=0;x<40;x++){
  let u=x-20,v=y-20,r=Math.hypot(u,v),a=Math.atan2(v,u),s=Math.sin((4+i)*a)
  if(r>16+2*Math.cos(8*a))continue
  g.fillStyle=r>15?'#754827':r>13?'#ffcf69':r>11?'#432039':r>10?c:r<3?'#ffefaa':r<4+6*s*s?c:'#122137'
  g.fillRect(x,y,1,1)
 }
 fs.writeFileSync('art/oathLoot'+i+'.png',C.toBuffer('image/png'))
}
for(let i=0;i<3;i++){
 const C=createCanvas(94,40),g=C.getContext('2d'),dark=['#5c2032','#164743','#243e64'][i],mid=['#a03935','#237059','#445ea1'][i]
 for(let y=0;y<40;y++)for(let x=0;x<94;x++){
 let u=Math.abs(x-47),v=Math.abs(y-20),d=Math.max(u-44,v-19,u+v-52)
 if(d>0)continue
 g.fillStyle=d==0?'#322337':d==-1||d==-4?'#efb959':d>=-4||Math.abs(u+v-12)<=1||Math.abs(u+v-31)<=1?dark:Math.abs(u+v-15)==0||u+v==3?'#ffce72':mid
 g.fillRect(x,y,1,1)
 }
 fs.writeFileSync('art/oathRug'+i+'.png',C.toBuffer('image/png'))
}
