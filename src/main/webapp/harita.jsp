<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Türkiye Haritası | Mezun Portalı</title><link rel="stylesheet" href="css/style.css">
<style>
.map-viewport{height:min(62vh,620px);min-height:300px;overflow:hidden;position:relative;background:#e8eff0;border:1px solid #cbd8db;border-radius:12px;touch-action:none;cursor:grab;user-select:none}
.map-layer{position:absolute;top:0;left:0;transform-origin:0 0;will-change:transform}
.map-layer img{display:block;max-width:none;user-select:none;-webkit-user-drag:none}
.map-controls{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:14px 0}.map-controls span{margin-left:auto}
</style></head><body>
<%@ include file="WEB-INF/jspf/nav.jspf" %>
<main class="container"><h1>Türkiye Haritası</h1><p class="muted">KGM turistik haritasını sürükleyerek incele, tekerlek veya düğmelerle yakınlaştır.</p>
<div class="card"><div class="map-controls"><button class="btn" id="zin" type="button">+ Yakınlaştır</button><button class="btn secondary" id="zout" type="button">− Uzaklaştır</button><button class="btn secondary" id="reset" type="button">Sığdır</button><span id="zoomLevel" aria-live="polite">Yükleniyor…</span></div>
<div id="vp" class="map-viewport" tabindex="0" aria-label="Türkiye haritası, yön tuşları ile kaydırılabilir"><div id="inner" class="map-layer"><img id="mapImg" src="<%= request.getContextPath() %>/assets/turistik.jpg" alt="Karayolları Genel Müdürlüğü Türkiye turistik haritası" draggable="false"></div></div>
<p id="mapStatus" class="muted" role="status">Harita yükleniyor…</p><p class="muted">Kaynak: <a href="https://www.kgm.gov.tr/SiteCollectionImages/KGMimages/Haritalar/turistik.jpg" target="_blank" rel="noopener">Karayolları Genel Müdürlüğü</a></p></div></main>
<script src="js/map.js"></script></body></html>
