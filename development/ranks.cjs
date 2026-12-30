// Pack the approved emblem sheet as transparent bottom-up BGRA game textures.
const sharp=require("sharp"),fs=require("fs")
const path=require('node:path')
const mediaDir=path.join(__dirname,'..','Buffection','Media')
async function pack(i,x,y,w,h){
 const source=await sharp(path.join(__dirname,'hearts.png')).extract({left:x,top:y,width:w,height:h}).ensureAlpha().raw().toBuffer()
 for(let n=0;n<source.length;n+=4){
   let a=Math.min(1,Math.max(0,(Math.max(source[n],source[n+1],source[n+2])-31)/39))
   source[n+3]=Math.round(255*a)
 }
 const pixels=await sharp(source,{raw:{width:w,height:h,channels:4}}).resize(256,128,{fit:"fill"}).flip().raw().toBuffer()
 for(let n=0;n<pixels.length;n+=4){let r=pixels[n];pixels[n]=pixels[n+2];pixels[n+2]=r}
 const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(256,12);head.writeUInt16LE(128,14);head[16]=32;head[17]=8
 fs.writeFileSync(path.join(mediaDir,'Rank'+i+'.tga'),Buffer.concat([head,pixels]))
}
;[[121,108,290,161],[621,102,290,165],[123,367,290,161],[621,365,290,164],[116,628,300,160],[604,626,324,160],[101,887,330,170],[590,885,352,171],[73,1159,386,200],[567,1159,396,204]].forEach((r,i)=>pack(i+1,...r))
