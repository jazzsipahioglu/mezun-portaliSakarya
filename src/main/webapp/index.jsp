<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%
request.setCharacterEncoding("UTF-8");
String loginUser = (String) session.getAttribute("username");
String loginRole = (String) session.getAttribute("role");
boolean loggedIn = (loginUser != null);
boolean isAdmin = (loginRole != null && "ADMIN".equalsIgnoreCase(loginRole));
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mezun Portalı - Anasayfa</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>

<div class="container">
  <section class="hero"><div><p class="eyebrow">SAKARYA ÜNİVERSİTESİ · EBT522</p><h1>Yıllar geçse de bağımız sürüyor.</h1><p>Sınıf arkadaşlarını bul, anılarını paylaş ve mezunlar topluluğuyla yeniden buluş.</p><a class="btn" href="kisiler.jsp">Mezunları keşfet</a></div><img src="uploads/photos/2008.png" alt="Mezuniyet arşivinden örnek görsel"></section>

  <div class="card" style="grid-column: span 12;">
    <h3>Hoş geldin!</h3>
    <% if (loggedIn) { %>
      <p>Oturum açık: <b><%= esc(loginUser) %></b>
        <% if(isAdmin){ %><span style="margin-left:8px;">(ADMIN)</span><% } %>
      </p>
      <form method="post" action="logout.jsp"><input type="hidden" name="csrf" value="<%= esc(csrf) %>"><button class="btn secondary">Çıkış Yap</button></form>
    <% } else { %>
      <p>Devam etmek için giriş yapabilir veya kayıt olabilirsin.</p>
      <a class="btn" href="giris.jsp">Giriş</a>
      <a class="btn secondary" href="kayit.jsp" style="margin-left:8px;">Kayıt Ol</a>
    <% } %>
  </div>

  <div class="grid">
    <div class="card">
      <h3>Kişiler</h3>
      <p>Sınıf arkadaşlarının profillerini ve mezuniyet yıllarını keşfet.</p>
      <a class="btn" href="kisiler.jsp">Kişilere Git</a>
    </div>

    <div class="card">
      <h3>Forum</h3>
      <p>Sohbete katıl, yeni mesajlar paylaş.</p>
      <a class="btn" href="forum.jsp">Forum’a Git</a>
    </div>

    <div class="card">
      <h3>Fotoğraflar</h3>
      <p>Mezuniyet yıllarımızdan fotoğraf albümleri.</p>
      <a class="btn" href="fotograflar.jsp">Fotoğraflara Git</a>
    </div>

    <div class="card">
      <h3>Videolar</h3>
      <p>Buluşma anılarını yeniden izle.</p>
      <a class="btn" href="videolar.jsp">Videolara Git</a>
    </div>

    <div class="card">
      <h3>Kim, Nerede?</h3>
      <p>Mezunların eğitim ve iş yaşamlarına göz at.</p>
      <a class="btn" href="kimnerede.jsp">Listeye Git</a>
    </div>

    <div class="card">
      <h3>Harita</h3>
      <p>Türkiye haritasını yakınlaştır ve keşfet.</p>
      <a class="btn" href="harita.jsp">Harita’ya Git</a>
    </div>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
