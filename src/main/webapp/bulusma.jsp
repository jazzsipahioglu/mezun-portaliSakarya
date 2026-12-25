<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mezunlar Buluşması</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>

<div class="container">
  <h1>🎉 Mezunlar Buluşması</h1>
  <p style="color:var(--muted);">Son eklenen 3 fotoğraf + 3 video</p>

  <h2 style="margin-top:24px;">📸 Son Fotoğraflar</h2>
  <div class="grid">
    <%
      try(Connection con = getConn()){
        try(PreparedStatement ps = con.prepareStatement(
          "SELECT id, title, file, likes, created_at FROM photos ORDER BY id DESC LIMIT 3"
        )){
          try(ResultSet rs = ps.executeQuery()){
            boolean any=false;
            while(rs.next()){
              any=true;
              int id = rs.getInt("id");
              String title = rs.getString("title");
              String file = rs.getString("file");
              String src = (file==null || file.trim().isEmpty()) ? "img/default-avatar.png" : ("uploads/photos/" + file);
    %>
      <div class="card">
        <img src="<%= esc(src) %>" style="width:100%; height:220px; object-fit:cover; border-radius:12px;">
        <h3 style="margin-top:10px;"><%= esc(title) %></h3>
        <div style="color:var(--muted); font-size:13px;"><time data-utc="<%= esc(instant(rs.getTimestamp("created_at"))) %>"><%= esc(instant(rs.getTimestamp("created_at"))) %></time></div>
        <div style="margin-top:10px;">
          <a class="btn" href="fotograf.jsp?id=<%= id %>">Detay</a>
          <span style="margin-left:10px;">❤️ <b><%= rs.getInt("likes") %></b></span>
        </div>
      </div>
    <%
            }
            if(!any){
    %>
      <div class="card" style="grid-column:span 12;">Henüz fotoğraf yok. <a href="fotograflar.jsp">Fotoğraflara git</a></div>
    <%
            }
          }
        }
      } catch(Exception e){
    %>
      <div class="card" style="grid-column:span 12; color:#ef4444;">Foto çekme hatası: İşlem şu anda tamamlanamadı.</div>
    <%
      }
    %>
  </div>

  <h2 style="margin-top:24px;">🎬 Son Videolar</h2>
  <div class="grid">
    <%
      try(Connection con = getConn()){
        try(PreparedStatement ps = con.prepareStatement(
          "SELECT id, title, video_url, likes, created_at FROM videos ORDER BY id DESC LIMIT 3"
        )){
          try(ResultSet rs = ps.executeQuery()){
            boolean any=false;
            while(rs.next()){
              any=true;
              int id = rs.getInt("id");
              String title = rs.getString("title");
              String url = rs.getString("video_url");
    %>
      <div class="card">
        <img src="<%= esc(videoThumb(url)) %>" data-fallback="img/default-avatar.png" alt="Video küçük resmi" style="width:100%;height:220px;object-fit:cover;border-radius:12px;">
        <a class="btn" href="video.jsp?id=<%= id %>">Videoyu İzle</a>
        <h3 style="margin-top:10px;"><%= esc(title) %></h3>
        <div style="color:var(--muted); font-size:13px;"><time data-utc="<%= esc(instant(rs.getTimestamp("created_at"))) %>"><%= esc(instant(rs.getTimestamp("created_at"))) %></time></div>
        <div style="margin-top:10px;">❤️ <b><%= rs.getInt("likes") %></b></div>
      </div>
    <%
            }
            if(!any){
    %>
      <div class="card" style="grid-column:span 12;">Henüz video yok. <a href="videolar.jsp">Videolara git</a></div>
    <%
            }
          }
        }
      } catch(Exception e){
    %>
      <div class="card" style="grid-column:span 12; color:#ef4444;">Video çekme hatası: İşlem şu anda tamamlanamadı.</div>
    <%
      }
    %>
  </div>

</div>
<script src="js/time.js"></script>
</body>
</html>
