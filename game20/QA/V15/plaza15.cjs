const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let C,g,seed=2026;const rnd=n=>Math.floor(((seed=seed*16807%2147483647)/2147483647)*n)
const ink='21192e',dr='482335',br='7f4334',wood='b76a37',gold='eca84c',lt='ffe6a2',bone='ffefc7',red='bd3b3c',deep='71243d'
function start(w,h){C=createCanvas(w,h);g=C.getContext('2d')}
function put(x,y,w,h,c){g.fillStyle='#'+c;g.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h))}
function save(n){fs.writeFileSync('art/city'+n+'.png',C.toBuffer('image/png'))}
const palettes=['674e49 927668 a88b73 b5967d d5b793 793c36 f6c258','364c42 597359 65815e 788d67 95ab74 284e49 e1c169','476784 7698b5 92b5cf a6c7d8 cce1e4 548aaf e1fafa','422935 834d3c 93593f a36544 c78957 34566a f6d38a','633a2c a35e3f ab6a45 bc7850 d79258 743d2d f5b943','875244 c98358 de9662 e19d6c f3c888 187b83 ffd06b','312133 513746 594051 644652 876156 3e273b fb6c2d']
for(let i=0;i<7;i++){
 start(400,220)
 let c=palettes[i].split(' ')
 for(let y=-110;y<110;y++)for(let x=-200;x<200;x++){
  let u=Math.abs(x),v=Math.abs(y),a=Math.atan2(y*1.3,x),r=Math.hypot(x,y*1.3)
  let d=[Math.max(u-104,v-74,u+v-149),Math.min(r-76,Math.abs(v-.49*u)-14),u+v*1.45-123,Math.max(u-145,v-54),Math.min(Math.max(u-134,v-41),Math.max(u-56,v-84)),Math.max(u-98,v-72),Math.min(Math.max(u-82,v-87),Math.max(u-157,v-34))][i]
  d=Math.min(d,Math.max(v-16,u-182),Math.max(u-18,v-99))
  if(d>0&&rnd(34)<d+20)continue
  let row=Math.floor((y+112)/8),wx=i==3?54:16,X=x+240+row*(wx/2),ix=X%wx,iy=(y+112)%8
  let k=(ix==0||iy==7)?0:iy==0?4:1+Math.abs(Math.floor(12*Math.sin(Math.floor(X/wx)*71+row*13)))%3
  if(i==3&&ix==2&&iy==3)k=0
  if(d<=0&&d>-5)k=d>-1.3||d<-4?0:4
  let radius=[41,46,56,34,47,56,48][i], n=[4,3,6,2,5,8,4][i]
  let z=Math.abs(Math.cos(n*a/2)),star=r/radius-(.32+.63*z*z*z*z)
  if(r<radius+4 && i!=3){
    if(r>radius-2)k=r>radius||r<radius-1?5:6
    if(star<0)k=star>-.06||r<8?6:5
    if(i==2&&z>.997)k=6
    if(i==6&&Math.abs(u-v*1.3)<1.6)k=6
  }
  if(i==3&&Math.abs(v-46)<4&&u<143)k=5
  if(i==5&&Math.abs(u-87)<6&&v<65)k=(row%2)?5:6
  put(200+x,110+y,1,1,c[k])
 }
 save('Plaza'+i)
}
