<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<%
request.setCharacterEncoding("UTF-8");

// POST: yeni foto post ekleme (opsiyonel — sende vardı, koruyorum)
String msg = null;

Integer uid = (Integer) session.getAttribute("uid");
if ("POST".equalsIgnoreCase(request.getMethod())) {
  if (!isAdmin(session)) {
    msg = "Post eklemek için giriş gerekli.";
  } else {
    String file = request.getParameter("file");
    String title = request.getParameter("title");
    if (file != null) file = file.trim();
    if (title != null) title = title.trim();
    if (file == null || !file.matches("(2008|2009|2010)\\.png|([1-9]|[12][0-9]|30)\\.jpg")) {
      msg = "Dosya adı boş olamaz.";
    } else {
      if (title == null || title.isEmpty()) title = "Fotoğraf";
      try (Connection con = getConn();
           PreparedStatement ps = con.prepareStatement("INSERT INTO photos(title, file) VALUES(?,?)")) {
        ps.setString(1, txt(title,120));
        ps.setString(2, file);
        ps.executeUpdate();
        response.sendRedirect("fotograflar.jsp");
        return;
      } catch (Exception e) {
        msg = "Ekleme hatası: " + "İşlem tamamlanamadı.";
      }
    }
  }
}
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Fotoğraflar</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>



<div class="container">
  <h1>Fotoğraflar</h1>
  <p style="color:var(--muted);">
    Mezuniyet albümlerini ve hatıra fotoğraflarını keşfet.
  </p>

  <% if (msg != null) { %>
    <div class="card" style="border-left:4px solid #ef4444;"><%= esc(msg) %></div>
  <% } %>

  <!-- Yeni foto ekleme (isteğe bağlı) -->
  <% if(isAdmin(session)){ %><div class="card" style="grid-column: span 12;">
    <h3>+ Yeni Fotoğraf Ekle</h3>
    <div style="font-size:13px; color:var(--muted);">
      Arşivde bulunan örnek görsellerden birini seç.
    </div>

    <form method="post" action="fotograflar.jsp">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>">
      <label>Foto Dosya Adı</label>
      <select name="file"><% for(int n=1;n<=30;n++){ %><option><%= n %>.jpg</option><% } %></select>

      <label>Başlık</label>
      <input name="title" placeholder="örn: 2011 Mezuniyet">

      <button class="btn" type="submit">Post Ekle</button>
      <% if (!isAdmin(session)) { %>
        <span style="margin-left:10px; color:var(--muted); font-size:13px;">(Post eklemek için giriş gerekli)</span>
      <% } %>
    </form>
  </div>

  <% } %>
  <div class="grid">
    <%
    Connection con=null;
    PreparedStatement ps=null;
    ResultSet rs=null;
    try{
      con = getConn();

      // yorum sayısı için subquery (photo_comments yoksa hata verir; sende var diye varsayıyorum)
      ps = con.prepareStatement(
        "SELECT p.id, p.title, p.file, p.likes, p.created_at, " +
        " (SELECT COUNT(*) FROM photo_comments c WHERE c.photo_id = p.id) AS comment_count " +
        "FROM photos p ORDER BY p.id DESC"
      );
      rs = ps.executeQuery();

      boolean any = false;
      while(rs.next()){
        any = true;
        int pid = rs.getInt("id");
        String title = rs.getString("title");
        String file  = rs.getString("file");
        int likes = rs.getInt("likes");
        String created = instant(rs.getTimestamp("created_at"));
        int ccount = rs.getInt("comment_count");

        String thumb = (file == null || file.trim().isEmpty())
          ? "img/default-avatar.png"
          : "uploads/photos/" + file.trim();
    %>

      <div class="card">
        <a href="fotograf.jsp?id=<%= pid %>" style="text-decoration:none; color:inherit;">
          <img src="<%= esc(thumb) %>"
               style="width:100%; height:190px; object-fit:cover; border-radius:12px; border:1px solid var(--line);">
          <h3 style="margin-top:10px;"><%= esc(title) %></h3>
        </a>

        <div style="color:var(--muted); font-size:12px;">
          <time data-utc="<%= esc(created) %>"><%= esc(created) %></time>
          · ❤️ <b><%= likes %></b>
          · 💬 <b><%= ccount %></b>
        </div>

        <div style="margin-top:10px;">
          <a class="btn" href="fotograf.jsp?id=<%= pid %>">Detay</a>
        </div>
      </div>

    <%
      }
      if(!any){
    %>
      <div class="card" style="grid-column: span 12;">
        Henüz fotoğraf yok.
      </div>
    <%
      }
    } catch(Exception e){
    %>
      <div class="card" style="grid-column: span 12; border-left:4px solid #ef4444;">
        Fotoğraflar okunamadı: İşlem şu anda tamamlanamadı.
      </div>
    <%
    } finally {
      try{ if(rs!=null) rs.close(); }catch(Exception ex){}
      try{ if(ps!=null) ps.close(); }catch(Exception ex){}
      try{ if(con!=null) con.close(); }catch(Exception ex){}
    }
    %>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
