// Rebuild the UI textures with Node and sharp. TGA stores bottom-up BGRA pixels.
const sharp=require('sharp'),fs=require('fs')
async function texture(name,w,h,body){
 const W=2**Math.ceil(Math.log2(w*1.6)),H=2**Math.ceil(Math.log2(h*1.6))
 const svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+W+'" height="'+H+'" viewBox="0 0 '+w+' '+h+'" preserveAspectRatio="none">'+body+'</svg>'
 const pixels=await sharp(Buffer.from(svg)).ensureAlpha().flip().raw().toBuffer()
 for(let n=0;n<pixels.length;n+=4){const red=pixels[n];pixels[n]=pixels[n+2];pixels[n+2]=red}
 const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(W,12);head.writeUInt16LE(H,14);head[16]=32;head[17]=8
 fs.writeFileSync('Buffection/Media/'+name+'.tga',Buffer.concat([head,pixels]))
}
function box(x,y,w,h,r,color,stroke="none"){
 return '<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+color+'" stroke="'+stroke+'" stroke-width=".8"/>'
}
let bg='<defs><radialGradient id="glow" cx="95%" cy="1%" r="62%"><stop stop-color="#351329"/><stop offset="1" stop-color="#090915"/></radialGradient><linearGradient id="card" x2="1" y2="1"><stop stop-color="#211c28"/><stop offset="1" stop-color="#15131e"/></linearGradient></defs>'
bg+=box(.5,.5,419,551,18,'url(#glow)','#453546')
for(const [y,h] of [[94,176],[284,98],[396,101]])bg+=box(14,y,392,h,14,'url(#card)','#504153')
for(const y of [141,182,223])bg+=box(32,y,356,.65,0,'#534859')
texture('Panel',420,552,bg)
texture('Heart',24,22,'<path fill="#f43159" d="M12 21C9 18 0 12 0 7A6.5 6.5 0 0 1 12 3.6 A6.5 6.5 0 0 1 24 7C24 12 15 18 12 21Z"/>')
for(const on of [true,false]){
 const col=on?'#fe9677':'#392f40'
 texture(on?'Active':'Idle',84,39,box(0,0,84,39,13,col))
 texture(on?'On':'Off',64,26,box(0,0,64,26,13,col)+box(on?41:3,3,20,20,10,'#faf9fb'))
}
texture('Badge',76,26,box(0,0,76,26,13,'#98335b'))
texture('Close',16,16,'<path stroke="#faf9fb" stroke-width="2.4" stroke-linecap="round" d="M2 2L14 14M14 2L2 14"/>')
// Monochrome emote glyphs inherit the button foreground color.
const glyphs={
 SALUTE:'<path d="M5.2 6.1A9.5 9.5 0 1 1 4.1 16M2 14l4.8-5.8 5-.7-3.5 3.3-3.6 5.3ZM12 12v.7m5-.7v.7M12.5 16.4h4"/>',
 THANK:'<path d="M12 21 3.6 12.5C-2 6.5 6.1-.6 12 6.1 17.9-.6 26 6.5 20.4 12.5Z"/>',
 BOW:'<circle cx="18.3" cy="10" r="2.7"/><path d="M4 21l2.2-13q.4-2.6 3.1-1.6l4.8 2.2M6.3 8l3.3 13m1-13 1.7 6.5 4 2.7M14 4l2-2m3 3 2-1"/>',
 CHEER:'<path d="M3 21 7 8l9 9Z M6 13l5 5 M12 9q-.6-4 3-6 M16 12q2-3 6-2 M19 15l2 1 M6 4l1 1 M19 6l1-2"/><circle cx="16" cy="7" r=".6" fill="white"/>',
 WAVE:'<g stroke-width="1.55"><path d="M7.6 13 3.9 6.6q-.8-1.4.5-2.1 1.2-.6 2 1l3 5.2-3.5-6.3q-.7-1.4.6-2.1 1.1-.6 2 1l3.5 6.2-2.5-5q-.7-1.4.6-2 1.1-.5 1.9.9l3 5.8-1.2-2.5q-.6-1.4.6-2 1.1-.4 1.9 1.1l3.2 6.9c3.5 7.6-5.3 12.1-10.7 7.6L3 15.4q-1.4-1.3-.3-2.4 1-1 2.3-.2l3.9 2.6Z M18 2q3 1 4 5 M2 19l2 2"/></g>'
}
for(const [id,shape] of Object.entries(glyphs)){
 texture(id,24,24,'<g fill="none" stroke="white" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">'+shape+'</g>')
}
texture('Check',16,16,'<path d="M2 8.5 6 12.5 14 3.5" fill="none" stroke="#291724" stroke-linecap="round" stroke-linejoin="round" stroke-width="2.4"/>')
// Buff Back has its own compact rounded window, independent of the settings panel.
texture('Return',284,346,'<defs><radialGradient id="t" cx="98%" cy="0%" r="80%"><stop stop-color="#42172f"/><stop offset="1" stop-color="#12101b"/></radialGradient></defs>'+box(1,1,282,344,16,'url(#t)','#784255'))
texture('SpellFrame',60,60,box(1,1,58,58,6,'#ff9b79'))
// Journal UI and original vector achievement artwork
texture('Journal',510,590, bg.split('</defs>')[0]+'</defs>'+box(1,1,508,588,18,'url(#glow)','#57465c'))
texture('Card',224,76,box(1,1,222,74,10,'#231d2b','#49394c'))
texture('Row',464,57,box(1,1,462,55,8,'#211d2b','#44394a'))
texture('Star',24,24,'<path fill="white" d="M12 0Q13 11 24 12Q13 13 12 24Q11 13 0 12Q11 11 12 0"/>')
function ramp(id,a,b,c){
 return '<linearGradient id="'+id+'" x2="0" y2="1"><stop stop-color="'+a+'"/><stop offset=".48" stop-color="'+b+'"/><stop offset="1" stop-color="'+c+'"/></linearGradient>'
}
for(const secret of [false,true]){
 const [light,mid,deep,back,shine]=secret?['#ffffff','#c2c8e8','#646887','#190e28','#8d41ee']:['#fff4bf','#f0b343','#945014','#22120d','#fa9026']
 let body='<defs>'+ramp('metal',light,mid,deep)+ramp('bg',back,'#100d16',back)+'<radialGradient id="a"><stop stop-color="'+shine+'" stop-opacity=".85"/><stop offset="1" stop-color="'+shine+'" stop-opacity="0"/></radialGradient></defs><ellipse cx="243" cy="69" rx="240" ry="68" fill="url(#a)"/>'
 body+=box(35,21,414,98,22,'url(#bg)','url(#metal)')
 body+=box(39,25,406,90,19,'none',mid)
 for(const x of [0,1]){
 body+='<g transform="'+(x?'translate(484 0) scale(-1 1)':'')+'" fill="url(#metal)" stroke="'+deep+'" stroke-width=".8">'
 for(let i=0;i<4;i++)body+='<path transform="translate('+i*5+' '+i*13+')" d="M53 49 Q25 45 4 22 Q8 53 47 60 L54 65Z"/>'
 body+='</g>'
 }
 for(const y of [22,118])body+='<path d="M152 '+y+'q70 0 90 -13q20 13 90 13q-70 0 -90 13q-20 -13 -90 -13" fill="url(#metal)"/><path d="M242 '+(y-9)+'l8 9 -8 9 -8 -9Z" fill="'+shine+'" stroke="'+light+'"/>'
 body+='<circle cx="87" cy="70" r="44" fill="url(#metal)"/><circle cx="87" cy="70" r="40" fill="'+back+'" stroke="'+light+'"/>'
 texture(secret?'Silver':'Gold',484,140,body)
}
const icons=[
'M32 51C-17 18 19 2 32 20C45 2 81 18 32 51Z',
'M32 32C4 -7 -1 33 21 34C4 48 24 60 32 37C40 60 60 48 43 34C65 33 60 -7 32 32ZM32 40V26L26 18M32 26L38 18',
'M32 8L52 17V31Q50 47 32 56Q14 47 12 31V17Z M22 31L29 38 43 23',
'M23 10H41V16H37V24C66 51 49 55 32 55S-2 51 27 24V16H23ZM17 39Q27 33 33 39T47 39',
'M10 24L21 30 32 14 43 30 54 24 49 45H15ZM17 50H47M27 37L32 32 37 37 32 42Z',
'M12 46L34 24 40 30 18 52ZM24 16L32 8 55 31 47 39Z M12 14L18 20M48 46L54 52',
'M32 7L38 25 57 32 38 39 32 57 26 39 7 32 26 25Z M32 22V42M22 32H42',
'M11 27H53V52H11ZM8 19H56V29H8ZM32 19C9 18 21 0 32 19C43 0 55 18 32 19V52',
'M10 25H54Q52 43 32 46Q12 43 10 25ZM20 51H44M20 20Q15 16 21 9M32 20Q27 16 33 9M44 20Q39 16 45 9',
'M11 32A21 21 0 1 0 53 32A21 21 0 1 0 11 32ZM40 23C23 13 18 32 32 32S41 51 23 42M32 16V48',
'M10 30V22Q32 0 54 22V30ZM10 34H54V52H10ZM28 29V40H36V29ZM17 34V51M47 34V51',
'M9 17L29 28V37L9 48ZM55 17L35 28V37L55 48ZM27 26H37V39H27Z',
'M11 15Q22 10 32 18Q42 10 53 15V49Q42 44 32 52Q22 44 11 49ZM32 19V51M16 23L26 26M38 26L48 23',
'M11 30A21 21 0 0 1 47 17L53 24H40M53 24V11M53 34A21 21 0 0 1 17 47L11 40H24M11 40V53',
'M8 24H54L44 14M54 24L44 34M56 40H10L20 30M10 40L20 50',
'M16 10H48V55L32 43 16 55ZM32 36C7 17 27 14 32 23C37 14 57 17 32 36Z',
'M32 9L38 24 55 25 42 36 46 53 32 44 18 53 22 36 9 25 26 24Z',
'M12 16H52V52H12ZM12 26H52M22 10V20M42 10V20M22 37L29 44 43 31',
'M29 7Q50 19 47 31L53 25Q60 54 32 55Q6 54 12 28L20 34Q18 19 29 7ZM32 30Q15 51 32 54Q46 51 32 30',
'M40 9A24 24 0 1 0 55 40A24 24 0 0 1 40 9ZM44 18V32M37 25H51',
'69','404',
'M32 9L51 17V32Q48 48 32 55Q16 48 13 32V17ZM27 21H37V28H44V38H37V45H27V38H20V28H27Z',
'M32 7L36 24 53 14 42 30 58 36 39 39 44 56 32 44 20 56 25 39 6 36 22 30 11 14 28 24Z','?']
icons.forEach((shape,i)=>{
 let color=['#ef547f','#ff5376','#49c3b4','#72bdff','#ea5ba0','#ee843a','#ffe07b'][i%7]
 if(i===24)color='#92859d'
 const core=shape.length<=3?'<text x="32" y="42" font-size="'+(shape.length===3?23:31)+'" text-anchor="middle" fill="#fff5df" font-weight="bold" font-family="DejaVu Sans">'+shape+'</text>':'<path d="'+shape+'" fill="url(#gem)" fill-rule="evenodd" stroke="#fff1cd" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"/>'
 texture('Award'+(i+1),64,64,'<defs>'+ramp('gem',color,'#ffb873',color)+'<radialGradient id="halo"><stop stop-color="'+color+'"/><stop offset="1" stop-color="#1b1025"/></radialGradient></defs><circle cx="32" cy="32" r="31" fill="url(#halo)" stroke="'+color+'"/>'+core)
})
// Home dashboard icons, drawn in the Embers accent.
const homeIcons={
 General:'<circle cx="24" cy="24" r="13"/><circle cx="24" cy="24" r="5"/>'+Array.from({length:8},(_,i)=>'<path transform="rotate('+45*i+' 24 24)" d="M21 11V6H27V11"/>').join(''),
 Replies:'<path d="M7 10Q7 6 13 6H35Q41 6 41 12V28Q41 34 35 34H22L11 42V34Q7 34 7 28Z M15 17H33 M15 24H26"/>',
 Back:'<path d="M19 8L6 21L19 34 M7 21H30C45 21 45 39 30 39"/>',
 Stats:'<path d="M6 39V27H13V39Z M20 39V17H27V39Z M34 39V7H41V39Z"/>',
 Ranks:'<path d="M10 34L5 14L16 22L24 8L32 22L43 14L38 34Z M12 40H36"/>',
 Awards:'<circle cx="24" cy="18" r="13"/><path d="M15 28L9 42L19 39L24 43L29 39L39 42L33 28"/>',
 Heart:'<path d="M24 41C17 35 4 25 4 15C4 3 19 2 24 13C29 2 44 3 44 15C44 25 31 35 24 41Z"/>'
}
for(const [id,path] of Object.entries(homeIcons)) texture('Home'+id,48,48,'<g stroke="#feaa8d" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" fill="none">'+path+'</g>')
texture('Tile',225,93,box(1,1,223,91,12,'#201929','#59425a'))
texture('Intro',420,324,bg.split('</defs>')[0]+'</defs>'+box(1,1,418,322,17,'url(#glow)','#57465c'))
