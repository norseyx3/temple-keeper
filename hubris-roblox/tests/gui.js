// Lays the dumped screens out the way Roblox would, near enough to spot overlaps and cut-off words.
const FONT={Merriweather:'700 S Georgia,serif',GothamBold:'700 S Arial,sans-serif',Gotham:'400 S Arial,sans-serif',FredokaOne:'800 S "Arial Rounded MT Bold",Arial,sans-serif'};
const J={Left:'flex-start',Center:'center',Right:'flex-end',Top:'flex-start',Bottom:'flex-end'};
function build(n,parent,W,H,scale){
  if(n.k==='ScreenGui'){const s=n.kids.find(k=>k.k==='UIScale');const d=document.createElement('div');d.style.cssText=`position:absolute;left:0;top:0;transform-origin:0 0;transform:scale(${s?s.s:1});z-index:${n.order}`;document.body.append(d);for(const k of n.kids)if(k.size)build(k,d,innerWidth,innerHeight);return}
  const d=document.createElement('div');parent.append(d);
  let w=n.size[0]*W+n.size[1],h=n.size[2]*H+n.size[3];
  let x=n.pos[0]*W+n.pos[1],y=n.pos[2]*H+n.pos[3];
  const s=d.style;s.position='absolute';s.boxSizing='border-box';s.width=w+'px';s.height=h+'px';s.zIndex=n.z;
  if(n.clear<1){const v=parseInt(n.bg.slice(1),16);s.background=`rgba(${v>>16},${v>>8&255},${v&255},${1-n.clear})`}
  const get=k=>n.kids.find(q=>q.k===k),c=get('UICorner'),st=get('UIStroke'),pad=get('UIPadding'),list=get('UIListLayout'),grid=get('UIGridLayout');
  if(c)s.borderRadius=c.r+'px'; if(st&&st.clear<1)s.boxShadow=`0 0 0 ${st.t}px ${st.c}`; if(n.rot)s.transform=`rotate(${n.rot}deg)`; if(n.clip||n.k==='ScrollingFrame')s.overflow='hidden';
  if(n.text!==undefined&&n.text!==''){const t=document.createElement('div');t.style.cssText=`display:flex;width:100%;height:100%;align-items:${J[n.ay]};justify-content:${J[n.ax]};text-align:${n.ax.toLowerCase()};color:${n.tc};opacity:${1-n.tt};font:${(FONT[n.font]||FONT.Gotham).replace('S',n.ts+'px')};line-height:1.15;text-shadow:${n.stroke<1?`0 0 2px rgba(0,0,0,${1-n.stroke}),0 0 2px rgba(0,0,0,${1-n.stroke}),0 1px 1px rgba(0,0,0,${1-n.stroke})`:"none"};white-space:pre-wrap`;const i=document.createElement('div');if(n.rich)i.innerHTML=n.text;else i.textContent=n.text;t.append(i);d.append(t);
    if(n.auto.includes('Y')){t.style.height='auto';h=Math.max(h,t.offsetHeight);s.height=h+'px'}
    else if(i.offsetHeight>h+3||i.offsetWidth>w+3)(window.OVER=window.OVER||[]).push(n.text.slice(0,50)+` (${i.offsetWidth}x${i.offsetHeight} in ${Math.round(w)}x${Math.round(h)})`)}
  if(n.img&&IMG[n.img]){const v=document.createElement('canvas'),g=v.getContext('2d'),[a,b,e,f]=n.rect;v.width=w*2;v.height=h*2;v.style.cssText=`position:absolute;left:0;top:0;width:${w}px;height:${h}px;opacity:${1-n.faint};border-radius:inherit`;
    g.drawImage(IMG[n.img],a,b,e,f,0,0,w*2,h*2);if(n.tint!=='#ffffff'){g.globalCompositeOperation='multiply';g.fillStyle=n.tint;g.fillRect(0,0,w*2,h*2);g.globalCompositeOperation='destination-in';g.drawImage(IMG[n.img],a,b,e,f,0,0,w*2,h*2)}d.append(v)}
  const kids=n.kids.filter(k=>k.size),l=pad?pad.l:0,t=pad?pad.t:0;
  if(list||grid)kids.sort((a,b)=>a.order-b.order);
  let far=0,cx=l,cy=t;
  const made=kids.map(k=>{const r=build(k,d,w-2*l,h-2*t);if(list){if(list.way==='Horizontal'){r.d.style.left=cx+'px';r.d.style.top=t+'px';cx+=r.w+list.gap}else{r.d.style.left=(list.ha==='Right'?w-r.w:list.ha==='Center'?(w-r.w)/2:l)+'px';r.d.style.top=cy+'px';cy+=r.h+list.gap}}
    if(grid){r.d.style.width=grid.cell[1]+'px';r.d.style.height=grid.cell[3]+'px';if(cx+grid.cell[1]>w){cx=0;cy+=grid.cell[3]+grid.pad[3]}r.d.style.left=cx+'px';r.d.style.top=cy+'px';cx+=grid.cell[1]+grid.pad[1]}
    far=Math.max(far,r.y+r.h);return r});
  if(grid)kids.forEach((k,i)=>{const q=made[i].d;q.replaceWith(build({...k,size:[0,grid.cell[1],0,grid.cell[3]],pos:[0,parseFloat(q.style.left),0,parseFloat(q.style.top)]},d,w,h).d)});
  if(n.auto.includes('Y')&&!n.text){h=Math.max(h,list?cy:far);s.height=h+'px'}
  if(!list){x-=n.anchor[0]*w;y-=n.anchor[1]*h}
  s.left=x+'px';s.top=y+'px';return{d,w,h,x,y}}
const fix=n=>{n.kids=Array.isArray(n.kids)?n.kids:[];n.kids.forEach(fix)};DATA.forEach(fix);
const IMG={};Promise.all([1,2].map(i=>new Promise(ok=>{const m=new Image();m.onload=()=>{IMG[i]=m;ok()};m.onerror=ok;m.src=`img${i}.png`}))).then(()=>{for(const n of DATA)build(n)});
