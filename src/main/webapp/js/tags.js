(function(){
 var img=document.getElementById('tagPhoto');if(!img)return;
 var areas=document.querySelectorAll('#photomap area');
 function resize(){if(!img.naturalWidth)return;var x=img.clientWidth/img.naturalWidth,y=img.clientHeight/img.naturalHeight;areas.forEach(function(a){a.coords=a.dataset.original.split(',').map(function(v,i){return Math.round(Number(v)*(a.shape==='circle'&&i===2?Math.min(x,y):(i%2?y:x)));}).join(',');});}
 img.addEventListener('load',resize);window.addEventListener('resize',resize);if(img.complete)resize();
 var coords=document.getElementById('tagCoords'),shape=document.getElementById('tagShape'),first=null;
 if(coords)img.addEventListener('click',function(e){if(shape.value!=='rect'||!img.naturalWidth)return;var r=img.getBoundingClientRect(),p=[Math.round((e.clientX-r.left)*img.naturalWidth/r.width),Math.round((e.clientY-r.top)*img.naturalHeight/r.height)];if(!first){first=p;coords.value=p.join(',');}else{coords.value=[Math.min(first[0],p[0]),Math.min(first[1],p[1]),Math.max(first[0],p[0]),Math.max(first[1],p[1])].join(',');first=null;}});
})();
