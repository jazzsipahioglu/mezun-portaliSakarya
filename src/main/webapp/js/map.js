(function(){
'use strict';
var vp=document.getElementById('vp'), layer=document.getElementById('inner'), img=document.getElementById('mapImg');
var scale=1, fit=1, x=0, y=0, pointer=null, sx=0, sy=0, ready=false;
var level=document.getElementById('zoomLevel'), status=document.getElementById('mapStatus');
function clamp(v,a,b){return Math.max(a,Math.min(b,v));}
function apply(){
  if(!ready)return;
  var w=img.naturalWidth*scale,h=img.naturalHeight*scale;
  x=w<=vp.clientWidth?(vp.clientWidth-w)/2:clamp(x,vp.clientWidth-w,0);
  y=h<=vp.clientHeight?(vp.clientHeight-h)/2:clamp(y,vp.clientHeight-h,0);
  layer.style.transform='translate('+x+'px,'+y+'px) scale('+scale+')';
  level.textContent=Math.round(scale/fit*100)+'%';
}
function reset(){
  if(!ready)return;
  fit=Math.min(vp.clientWidth/img.naturalWidth,vp.clientHeight/img.naturalHeight);
  scale=fit;x=0;y=0;apply();
}
function zoom(px,py,factor){
  if(!ready)return;
  var wx=(px-x)/scale,wy=(py-y)/scale;
  scale=clamp(scale*factor,fit,fit*12);
  x=px-wx*scale;y=py-wy*scale;apply();
}
function loaded(){if(!img.naturalWidth)return; ready=true;status.textContent='Harita hazır. Sürükle veya yakınlaştır.';reset();}
img.addEventListener('load',loaded);
img.addEventListener('error',function(){status.textContent='Harita görseli yüklenemedi. Proje içindeki assets/turistik.jpg dosyasını kontrol edin.';});
if(img.complete){if(img.naturalWidth)loaded();else status.textContent='Harita görseli yüklenemedi.';}
vp.addEventListener('pointerdown',function(e){if(!ready||pointer!==null)return;pointer=e.pointerId;sx=e.clientX-x;sy=e.clientY-y;vp.setPointerCapture(pointer);vp.style.cursor='grabbing';});
vp.addEventListener('pointermove',function(e){if(e.pointerId!==pointer)return;x=e.clientX-sx;y=e.clientY-sy;apply();});
function finish(e){if(e.pointerId!==pointer)return;pointer=null;vp.style.cursor='grab';}
vp.addEventListener('pointerup',finish);vp.addEventListener('pointercancel',finish);vp.addEventListener('lostpointercapture',finish);
vp.addEventListener('wheel',function(e){e.preventDefault();var r=vp.getBoundingClientRect();zoom(e.clientX-r.left,e.clientY-r.top,e.deltaY<0?1.2:1/1.2);},{passive:false});
document.getElementById('zin').onclick=function(){zoom(vp.clientWidth/2,vp.clientHeight/2,1.4);};
document.getElementById('zout').onclick=function(){zoom(vp.clientWidth/2,vp.clientHeight/2,1/1.4);};
document.getElementById('reset').onclick=reset;
vp.addEventListener('keydown',function(e){var d=40;if(e.key==='ArrowLeft')x+=d;else if(e.key==='ArrowRight')x-=d;else if(e.key==='ArrowUp')y+=d;else if(e.key==='ArrowDown')y-=d;else if(e.key==='+'||e.key==='=')zoom(vp.clientWidth/2,vp.clientHeight/2,1.2);else if(e.key==='-')zoom(vp.clientWidth/2,vp.clientHeight/2,1/1.2);else return;e.preventDefault();apply();});
window.addEventListener('resize',reset);
})();
