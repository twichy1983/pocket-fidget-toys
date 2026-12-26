/* Runs before the toys, inside the iPhone app only. It gives the page what an app can do and a web page
   on an iPhone can't: real vibration, and the motion sensor and share sheet without asking first.
   window.NATIVE is set by ToysViewController.swift. */
{
const app=window.NATIVE||{},send=m=>window.webkit?.messageHandlers?.fidget?.postMessage(m);
const set=(o,k,v)=>Object.defineProperty(o,k,{value:v,configurable:true,writable:true});

/* scores, colors and paint are kept in the page. iPhones may clear that when they run low on space, so the app has a copy to put back */
try{if(app.saved&&!localStorage.length)for(const[k,v]of Object.entries(app.saved))localStorage.setItem(k,v)}catch{}
addEventListener('visibilitychange',()=>{if(document.hidden)try{send({save:{...localStorage}})}catch{}});

/* open on one toy, for the App Store pictures */
if(app.toy)try{const s=JSON.parse(localStorage.getItem('fidget-v1')||'{}');s.toy=app.toy;localStorage.setItem('fidget-v1',JSON.stringify(s))}catch{}

/* already on the home screen, so the menu doesn't offer it */
set(navigator,'standalone',true);
/* play along with the user's own music, and follow the silent switch */
try{if(navigator.audioSession)navigator.audioSession.type='ambient'}catch{}

if(app.haptics)set(navigator,'vibrate',p=>{send({buzz:[].concat(p)});return true});
/* web pages can only copy from a secure address, which the app's own isn't */
set(navigator,'clipboard',{writeText:async t=>send({copy:String(t)})});
set(navigator,'share',async d=>send({share:{text:d.text||'',url:d.url||''}}));

if(typeof DeviceMotionEvent==='undefined')window.DeviceMotionEvent=class extends Event{};
else set(DeviceMotionEvent,'requestPermission',undefined);
/* called by the app, in units of gravity, the way iPhones report it */
window.nativeMotion=(x,y,z)=>{const e=new Event('devicemotion');e.accelerationIncludingGravity={x:x*9.81,y:y*9.81,z:z*9.81};dispatchEvent(e)};

addEventListener('error',e=>send({error:`${e.message} (${e.filename||''}:${e.lineno||0})`}));
addEventListener('unhandledrejection',e=>send({error:String(e.reason?.message||e.reason)}));
/* the sensor only runs on the toys that use it */
document.addEventListener('DOMContentLoaded',()=>{
  const tell=()=>send({tilts:['globe','glitter'].includes(document.body.dataset.toy)});
  new MutationObserver(tell).observe(document.body,{attributes:true,attributeFilter:['data-toy']});tell();send({ready:document.body.dataset.toy});
});
}
