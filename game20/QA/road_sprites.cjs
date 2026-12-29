const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let C,g,seed=2026;const rnd=n=>Math.floor(((seed=seed*16807%2147483647)/2147483647)*n)
const ink='21192e',dr='482335',br='7f4334',wood='b76a37',gold='eca84c',lt='ffe6a2',bone='ffefc7',red='bd3b3c',deep='71243d'
function start(w,h){C=createCanvas(w,h);g=C.getContext('2d')}
function put(x,y,w,h,c){g.fillStyle='#'+c;g.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h))}
function save(n){fs.writeFileSync('art/road'+n+'.png',C.toBuffer('image/png'))}
function dot(x,y,r,c){for(let k=-r;k<=r;k++){let w=Math.round(Math.sqrt(r*r-k*k));put(x-w,y+k,w*2+1,1,c)}}
function beam(x,y,w,h){put(x,y,w,h,ink);put(x+1,y+1,w-2,h-2,br);put(x+1,y+1,w-2,1,gold);put(x+1,y+1,1,h-2,wood)}
function lamp(x,y){put(x-2,y,5,9,ink);put(x-3,y+2,7,5,br);put(x-2,y+2,5,5,gold);put(x-1,y+2,3,4,lt);put(x,y+3,1,3,'ffffff');put(x-3,y+1,7,1,ink);put(x-3,y+7,7,1,ink)}
start(72,94)
for(let y=23;y<93;y++){
 let w=16+Math.floor((y-23)/8),x=36-w
 put(x,y,w*2,1,ink);put(x+2,y,w*2-4,1,y>80?'786058':'d8ab7e')
 for(let a=x+2;a<70-x;a+=3)put(a,y,2,1,y>80?['938279','554553','b3a48b'][rnd(3)]:a<23?'a26852':a>46?'bd8963':['f5d49b','ecd4ac','f5d49b','ffedbc'][rnd(4)])
}
for(let y of [31,48,77,89])beam(y<50?14:9,y,y<50?44:54,5)
for(let x of [17,30,43,53])beam(x,51,4,27)
for(let x of [21,50]){put(x-3,58,7,11,ink);put(x-2,59,5,9,gold);put(x-2,60,2,7,'663542');put(x+1,60,2,7,'663542');put(x-3,63,7,1,wood)}
dot(36,69,8,dr);put(28,69,17,23,dr)
for(let x=30;x<=42;x+=3){let y=64+Math.floor((x-36)**2/10);put(x,y,2,91-y,wood);put(x,y,1,91-y,br)}
for(let y of [72,85])put(29,y,15,2,ink)
put(39,78,2,2,gold);lamp(25,72)
for(let y=2;y<=30;y++){let r=Math.floor((y-2)*.85+Math.max(0,y-25)*1.3);put(35-r,y,r*2+3,1,ink)
 for(let x=37-r;x<36+r;x++){let v=(y+Math.floor(Math.abs(x-35)*.3))%5;put(x,y,1,1,v==0?deep:v==1?'ffb05d':x<32?'9e283f':['d84c35','ef593d','c93c36'][rnd(3)])}}
beam(6,30,60,4);dot(36,3,3,ink);dot(36,3,2,gold)
for(let j=0;j<20;j++){let x=(j<10?4:51)+rnd(16),y=89+rnd(4);dot(x,y,2,'385332');dot(x,y-2,1,'819939');put(x,y-2,1,1,j%2?lt:'ef8b42')}
save('Mill')
for(let j=0;j<24;j++){
 start(94,94)
 for(let n=0;n<4;n++){
 let a=Math.PI*(j/48+n/2),c=Math.cos(a),s=Math.sin(a)
 function p(r,w,col,size=2){put(46+c*r-s*w,46+s*r+c*w,size,size,col)}
 for(let i=0;i<44;i++)for(let z=-2;z<=(i>=13?9:2);z++)p(i,z,ink)
 for(let i=0;i<43;i++)for(let z=-1;z<=(i>=14?8:1);z++)p(i,z,z<=1?[wood,gold,br][z+1]:i%8===0?br:i>39||i<17?red:z==8?'ba8854':z<4?'e7bc81':bone,1)
 }
 dot(47,47,6,ink);dot(47,47,5,wood);dot(47,47,4,gold);dot(47,47,3,br);dot(46,46,1,lt);save('Sail'+j)
}
for(let j=0;j<7;j++){
 let dc=['146261','4e3970','34609b','376b48','993136','ac4928','63294a'][j],hi=['37bfa0','a577cf','6cbaed','8cbb4e','ec5c39','ed8d35','e05a75'][j]
 start(76,50)
 for(let x of [7,64])beam(x,10,5,39)
 put(10,12,55,24,dr);for(let x=12;x<65;x+=6)put(x,12,5,20,br)
 for(let i=0;i<3;i++){beam(9+i*19,33,20,14);for(let z=0;z<28;z++){let x=12+i*19+rnd(14),y=30+rnd(6);dot(x,y,2,ink);dot(x,y,1,[red,'6eaa3e',gold][i]);put(x,y-1,1,1,lt)}}
 for(let y=0;y<20;y++){
 let d=Math.floor(y/3);put(7-d,y,62+2*d,1,ink)
 if(y>1)for(let x=9-d;x<67+d;x++){let k=(x-9+d)*9/(58+2*d),shade=k%1<.17||y>16;put(x,y,1,1,Math.floor(k)%2?shade?'dcaa6c':bone:shade?dc:hi)}
 }
 for(let i=0;i<9;i++){let x=6+i*8;dot(x,19,4,ink);dot(x,19,3,i%2?lt:dc);put(x-2,18,5,2,i%2?bone:hi)}
 beam(7,0,62,3);lamp(6,22);lamp(69,22)
 for(let y of [37,44])beam(7,y,61,4)
 save('Market'+j)
}
for(let j=0;j<8;j++){
 start(42,32)
 beam(0,17,42,4);beam(4,8,33,11)
 for(let i=0;i<3;i++){dot(10+i*10,9,6,ink);dot(10+i*10,9,5,[wood,'a84338','468d70'][i]);put(8+i*10,5,4,2,lt)}
 beam(3,11,35,6)
 for(let x of [10,30]){dot(x,24,7,ink);dot(x,24,6,gold);dot(x,24,5,dr)
 for(let i=0;i<6;i++){let a=Math.PI*(i/3+j/24);for(let z=1;z<6;z++)put(x+z*Math.cos(a),24+z*Math.sin(a),1,1,wood)}
 dot(x,24,2,ink);dot(x,24,1,lt)}
 save('Cart'+j)
}
for(let j=0;j<6;j++){
 start(35,21)
 for(let i=0;i<49;i++){let x=rnd(30),h=6+rnd(10),y=20-rnd(5);for(let z=0;z<h;z++)put(x+Math.sin(j*1.04)*z*.21,y-z,1,1,z<4?'885126':'d49b2f');x+=Math.sin(j*1.04)*h*.21;put(x,y-h,2,5,'eaaa38');put(x,y-h,1,3,lt)}
 save('Grain'+j)
}
for(let j=0;j<6;j++){
 start(26,54);beam(5,7,5,45);beam(1,8,24,4);beam(3,48,10,6);lamp(20,12)
 for(let y=0;y<22;y++){let x=9+Math.round(1.5*Math.sin(j+y*.25));put(x,22+y,12,1,ink);put(x+1,22+y,10,1,y%19<2?gold:'157573');if(Math.abs(y-10)<5)put(x+3+Math.abs(y-10)/2,22+y,6-Math.abs(y-10),1,lt)}
 dot(7,5,4,ink);dot(7,5,3,wood);dot(6,4,1,lt);save('Flag'+j)
}
