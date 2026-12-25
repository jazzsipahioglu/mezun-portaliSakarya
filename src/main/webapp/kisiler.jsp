<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kişiler</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>

<div class="container">
  <h1>Mezunlar</h1><form method="get" class="card filter"><label>Mezuniyet yılı <select name="year"><option value="">Tümü</option><% int filterYear=number(request.getParameter("year"),0); for(int y=2008;y<=2050;y++){%><option <%= y==filterYear?"selected":"" %>><%= y %></option><% } %></select></label><button class="btn">Listele</button></form>

  <div class="grid">
    <%
    try(Connection conn = getConn()){
      PreparedStatement ps = conn.prepareStatement(
        "SELECT id, first_name, last_name, city, photo_file, grad_year FROM persons WHERE (?=0 OR grad_year=?) ORDER BY id ASC"
      );
      ps.setInt(1,filterYear);ps.setInt(2,filterYear); ResultSet rs = ps.executeQuery();

      while(rs.next()){
        int id = rs.getInt("id");
        String full = (rs.getString("first_name")==null?"":rs.getString("first_name")) + " " +
                      (rs.getString("last_name")==null?"":rs.getString("last_name"));
        String city = rs.getString("city");
        String photo = rs.getString("photo_file");
        String img = avatar(photo);
    %>
      <div class="card person-card">
        <a href="kisi.jsp?id=<%= id %>">
          <img src="<%= esc(img) %>" style="width:100%; height:180px; object-fit:cover; border-radius:12px; border:1px solid var(--line);">
        </a>
        <h3 style="margin-top:10px;">
          <a href="kisi.jsp?id=<%= id %>"><%= esc(full.trim()) %></a>
        </h3>
        <div style="color:var(--muted); font-size:13px;"><%= esc(city) %> · <%= esc(rs.getString("grad_year")) %></div>
      </div>
    <%
      }
      rs.close(); ps.close();
    } catch(Exception e){
    %>
      <div class="card" style="grid-column: span 12; color:#ef4444;">
        Kişiler okunamadı: <pre>Veritabanı bağlantısını kontrol edin.</pre>
      </div>
    <%
    }
    %>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
