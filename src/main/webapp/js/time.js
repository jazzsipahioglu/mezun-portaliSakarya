document.querySelectorAll('time[data-utc], .dt[data-raw]').forEach(function(el){
  var raw=el.dataset.utc || el.dataset.raw;
  var dt=new Date(raw);
  if(!isNaN(dt.getTime()))el.textContent=dt.toLocaleString('tr-TR',{dateStyle:'medium',timeStyle:'short'});
});
document.querySelectorAll('img[data-fallback]').forEach(function(img){
  img.addEventListener('error',function(){if(!img.dataset.failed){img.dataset.failed='1';img.src=img.dataset.fallback;}});
});
