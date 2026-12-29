const tones=document.querySelectorAll('[data-tone]');
const wordmarks=['trikala-cobalt.svg','trikala-madder.svg','trikala-olive.svg'];
function ink(i){
 if(!['0','1','2'].includes(i))i='0';
 document.querySelector('.brand img').setAttribute('src',wordmarks[i]);
 document.documentElement.dataset.ink=i;
 tones.forEach(b=>b.setAttribute('aria-pressed',b.dataset.tone===i));
 document.querySelectorAll('a[href*=".html"]').forEach(a=>{
 const url=new URL(a.href);url.searchParams.set('ink',i);a.href=url;
 });
}
tones.forEach(b=>b.onclick=()=>ink(b.dataset.tone));
ink(new URLSearchParams(location.search).get('ink')||'0');
document.addEventListener('DOMContentLoaded',()=>{
 const items=[...document.querySelectorAll('#works a:not(.has-journal)')];
 if(!items.length)return;
 const d=document.createElement('dialog');
 d.innerHTML='<button aria-label="Close">×</button><img><div><button aria-label="Previous">←</button><i></i><button aria-label="Next">→</button></div>';
 document.body.append(d);
 let n;
 function show(i){
 n=(i+items.length)%items.length;
 const a=items[n],photo=d.querySelector('img');
 photo.src=a.href;photo.alt=a.querySelector("img").alt;d.querySelector('i').textContent=a.textContent;
 }
 items.forEach((a,i)=>a.onclick=e=>{e.preventDefault();show(i);d.showModal()});
 const [close,prev,next]=d.querySelectorAll('button');
 close.onclick=()=>d.close();prev.onclick=()=>show(n-1);next.onclick=()=>show(n+1);
 d.onkeydown=e=>{if(e.key==='ArrowLeft')prev.click();if(e.key==='ArrowRight')next.click()};
});
