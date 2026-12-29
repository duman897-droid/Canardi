const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let C,g;function start(w,h){C=createCanvas(w,h);g=C.getContext('2d')}
function dot(x,y,c,w=1,h=1){g.fillStyle='#'+c;g.fillRect(Math.round(x),Math.round(y),w,h)}
function line(x,y,X,Y,c,t=1){let n=Math.max(1,Math.abs(X-x),Math.abs(Y-y));for(let i=0;i<=n;i++)dot(x+(X-x)*i/n-(t-1)/2,y+(Y-y)*i/n-(t-1)/2,c,t,t)}
function gem(x,y,r,c){for(let i=-r;i<=r;i++){let w=r-Math.abs(i);dot(x-w,y+i,c,w*2+1)}}
function save(n){fs.writeFileSync('art/'+n+'.png',C.toBuffer('image/png'))}
let ink='090e20',gold='efa741',bright='ffe48f',white='fff6e4'
for(let i=0;i<3;i++){
 let [s,m,l,a]=['582235 a43932 f9643c ffb770','123e41 13725a 3bc581 a4faad','2c215b 4944ae 5488ef 99eeff'][i].split(' ')
 for(let j=0;j<3;j++){
 start(36,36)
 if(!j){
 if(!i){
 line(5,30,29,6,ink,5);line(5,30,19,16,'924125',3);line(11,25,30,6,'4b76af',5);line(10,24,30,4,'bfefff',3);line(12,22,31,3,white)
 line(6,18,17,29,ink,4);line(6,18,17,29,gold,3);line(6,17,18,29,bright);gem(4,31,3,gold);gem(12,23,3,gold);gem(12,23,2,l)
 }else if(i==1){
 line(3,6,29,32,'b0ffde');line(5,30,30,5,gold,2);line(3,6,21,10,ink,5);line(21,10,26,16,ink,5);line(26,16,29,32,ink,5)
 for(let k=0;k<2;k++){let c=k?bright:m;line(3,6-k,18,8-k,c,3-k*2);line(18,8-k,27,17-k,c,3-k*2);line(27+k,17,29+k,32,c,3-k*2)}
 for(let k=0;k<4;k++)line(6+k,29-k,4+k,26-k,a);gem(30,5,3,white);gem(23,13,3,gold);gem(23,13,2,l)
 }else{
 line(5,31,24,12,ink,5);line(5,31,24,12,'845341',3);line(4,30,23,11,bright)
 for(let d of [-1,1]){line(18,17,24+d*7,11+d*7,gold,3);line(24+d*7,11+d*7,28+d*6,7+d*6,bright,2)}
 gem(25,10,6,s);gem(25,10,5,l);gem(25,9,3,a);gem(24,8,1,white);gem(5,31,2,gold)
 }
 }else if(j==1){
 for(let d of [-1,1]){
 for(let row=0;row<26;row++){
 let w=row<6?10+Math.floor(row*.9):row<10?14:row<17?8:Math.floor(8+(row-17)*[.1,.45,.72][i])
 for(let x=0;x<=w;x++){let c=x==w||row==25?ink:x==w-1||row==24||row==16?gold:row==17||x==w-2?s:x>6?m:l
 if(row<10&&x>=8)c=[bright,'96d966','96c9ff'][i]
 if(row<6&&x<6-row)c=ink
 if(row<7&&x==6-row)c=gold
 if(!i&&row>8&&row<16)c=row%3==0?'304571':'8094ab'
 if(i==1&&x==Math.abs(9-row))c='874329'
 if(i==2&&x<=2&&row>7)c=s
 dot(17+x*d,5+row,c)}
 }
 line(17+8*d,5,17+13*d,9,white)
 }
 gem(17,12,4,gold);gem(17,12,3,s);gem(17,12,2,a);dot(16,11,white)
 }else{
 for(let d of [-1,1])for(let j=0;j<8;j++)gem(17+d*(13-j),4+2*j,1,j%2?gold:bright)
 gem(17,21,12,ink);gem(17,21,11,gold);gem(17,21,9,s);gem(17,21,7,l);gem(17,20,4,a);gem(16,18,2,white)
 for(let d of [-1,1])line(17+d*6,24,17+d*11,[14,19,10][i],bright,2)
 }
 save('relic'+(3*i+j))
 }
 start(156,119)
 for(let y=0;y<119;y++)for(let x=0;x<156;x++){
 let v=Math.max(0,1-Math.hypot((x-78)/85,(y-73)/87));let b=Math.floor(v*13)/13
 let c=[0,2,4].map((p,j)=>Math.round(parseInt(m.slice(p,p+2),16)*b*.8+[10,17,32][j]).toString(16).padStart(2,'0')).join('')
 dot(x,y,c)
 }
 for(let r of [48,50,59])for(let k=0;k<360;k++){let t=k*Math.PI/180;if(r==59&&k%15>3)continue;dot(78+r*Math.cos(t),63+r*Math.sin(t),r==50?l:s)}
 for(let k=0;k<12;k++){let t=k*Math.PI/6;gem(78+50*Math.cos(t),63+50*Math.sin(t),2,a)}
 for(let x=0;x<156;x++){let h=29+Math.round(10*Math.cos(x*.17)+6*Math.sin(x*.38));dot(x,120-h,'111930',1,h)}
 for(let x=0;x<156;x++){let h=16+Math.round(7*Math.sin(x*.14)+8*Math.cos(x*.05));dot(x,119-h,'0c1324',1,h)}
 for(let k=0;k<3;k++)for(let x=-56+k*4;x<=56-k*4;x++){let h=Math.round(8*Math.sqrt(1-(x/(56-k*4))**2));dot(78+x,108-h-3*k,k==2?s:'1c2841',1,h*2+1);dot(78+x,108+h-3*k,k==2?l:'344361')}
 save('dais'+i)
}
