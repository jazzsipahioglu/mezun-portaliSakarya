<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>



<%
request.setCharacterEncoding("UTF-8");
String err = null;

int uid = currentUserId(session);

// Yeni video ekle
if("POST".equalsIgnoreCase(request.getMethod())){
  if(!isAdmin(session)){
    err = "Video eklemek için yönetici olmalısın.";
  } else {
    String title = request.getParameter("title");
    String url = request.getParameter("video_url");

    if(localVideo(url) || !youtubeId(url).isEmpty()){
      if(title == null || title.trim().isEmpty()) title = "Video";

      try(Connection con = getConn();
          PreparedStatement ps = con.prepareStatement("INSERT INTO videos(title, video_url) VALUES(?,?)")){
        ps.setString(1, txt(title,120));
        ps.setString(2, url.trim());
        ps.executeUpdate();
        response.sendRedirect("videolar.jsp");
        return;
      } catch(Exception e){
        err = "DB hata: " + "İşlem tamamlanamadı.";
      }
    } else {
      err = "Geçerli bir YouTube bağlantısı ya da yerel video seçin.";
    }
  }
}
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Videolar</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>



<div class="container">
  <h1>Videolar</h1>

  <% if(err != null){ %>
    <div class="card" style="border-left:4px solid #ef4444;"><%= esc(err) %></div>
  <% } %>

  <% if(isAdmin(session)){ %><div class="card" style="grid-column: span 12;">
    <h3>+ Yeni Video Ekle</h3>
    <div style="font-size:13px; color:var(--muted);">
      YouTube linki veya yerel video yolu yazabilirsin:
      <ul style="margin-top:6px;">
        <li>YouTube: https://www.youtube.com/watch?v=...</li>
        <li>Yerel: uploads/videos/2008.mp4</li>
      </ul>
    </div>

    <form method="post" action="videolar.jsp">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>">
      <label>Başlık</label>
      <input name="title" placeholder="örn: 2010 Mezunlar Buluşması">

      <label>Video URL</label>
      <input name="video_url" placeholder="örn: YouTube bağlantısı veya uploads/videos/2010.mp4">

      <button class="btn" type="submit">Ekle</button>
      <% if(!isAdmin(session)){ %>
        <span style="margin-left:10px; color:var(--muted); font-size:13px;">(Giriş yapmadan ekleyemezsin)</span>
      <% } %>
    </form>

    
  </div>

  <% } %>
  <div class="grid">
  <%
    try(Connection con = getConn();
        PreparedStatement ps = con.prepareStatement(
          "SELECT id, title, video_url, likes, created_at FROM videos ORDER BY id DESC"
        );
        ResultSet rs = ps.executeQuery()){

      boolean any=false;
      while(rs.next()){
        any=true;
        int id = rs.getInt("id");
        String title = rs.getString("title");
        String url = rs.getString("video_url");
        int likes = rs.getInt("likes");
        String dt = instant(rs.getTimestamp("created_at"));

        boolean yt = !youtubeId(url).isEmpty();
        String thumb = videoThumb(url);
  %>
      <div class="card">
        <a href="video.jsp?id=<%= id %>" style="text-decoration:none; color:inherit;">
          <img src="<%= esc(thumb) %>" data-fallback="img/default-avatar.png"
               style="width:100%; height:190px; object-fit:cover; border-radius:12px; border:1px solid var(--line);">
          <h3 style="margin-top:10px;"><%= esc(title) %></h3>
        </a>

        <div style="color:var(--muted); font-size:12px;"><time data-utc="<%= esc(dt) %>"><%= esc(dt) %></time></div>
        <div style="color:var(--muted); font-size:12px; margin-top:4px;"><%= yt ? "YouTube" : "MP4" %></div>

        <div style="margin-top:10px; display:flex; gap:8px;">
          <a class="btn" href="video.jsp?id=<%= id %>">Detay</a>
          <span class="btn secondary" style="cursor:default;">❤️ <%= likes %></span>
        </div>
      </div>
  <%
      }
      if(!any){
  %>
      <div class="card" style="grid-column: span 12; color:var(--muted);">
        Henüz video yok.
      </div>
  <%
      }
    } catch(Exception e){
  %>
    <div class="card" style="grid-column: span 12; color:#ef4444;">
      DB Hata: <pre>Veritabanı bağlantısını kontrol edin.</pre>
    </div>
  <%
    }
  %>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
