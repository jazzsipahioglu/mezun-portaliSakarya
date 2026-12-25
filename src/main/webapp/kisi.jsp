<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<%
request.setCharacterEncoding("UTF-8");

int id = 0;
try { id = Integer.parseInt(request.getParameter("id")); } catch(Exception e){ id = 0; }

String err = null;
if("POST".equalsIgnoreCase(request.getMethod())){
 if(!isLogged(session)){response.sendRedirect("giris.jsp");return;}
 String comment=txt(request.getParameter("comment"),2000);
 if(!comment.isEmpty()){try(Connection c=getConn();PreparedStatement p=c.prepareStatement("INSERT INTO person_comments(person_id,user_id,name,message) VALUES(?,?,?,?)")){p.setInt(1,id);p.setInt(2,currentUserId(session));p.setString(3,who(session));p.setString(4,comment);p.executeUpdate();response.sendRedirect("kisi.jsp?id="+id);return;}catch(Exception e){err="Yorum eklenemedi.";}}
}

// kişi alanları
String first="", last="", city="", job="", email="", phone="", address="", website="", facebook="", twitter="", photo="", mapUrl="", gender="", hobbies="", school="";
Integer gradYear = null;

try(Connection conn = getConn()){
  PreparedStatement ps = conn.prepareStatement("SELECT * FROM persons WHERE id=?");
  ps.setInt(1, id);
  ResultSet rs = ps.executeQuery();
  if(rs.next()){
    first = rs.getString("first_name");
    last  = rs.getString("last_name");
    city  = rs.getString("city");
    job   = rs.getString("job");
    email = rs.getString("email");
    phone = rs.getString("phone");
    address = rs.getString("address");
    website = rs.getString("website");
    facebook = rs.getString("facebook");
    twitter  = rs.getString("twitter");
    photo = rs.getString("photo_file");
    mapUrl = rs.getString("map_url");
    gender = rs.getString("gender");
    hobbies = rs.getString("hobbies");
    school = rs.getString("school");
    try{ gradYear = (Integer)rs.getObject("grad_year"); }catch(Exception ex){ gradYear=null; }
  } else {
    err = "Kişi bulunamadı (id=" + id + ")";
  }
  rs.close(); ps.close();
} catch(Exception e){
  err = "DB hata: " + "İşlem tamamlanamadı.";
}

String fullName = ((first==null?"":first) + " " + (last==null?"":last)).trim();
String img = avatar(photo);
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kişi Profili</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>



<div class="container">
  <h1>Kişi Profili</h1>

  <% if(err!=null){ %>
    <div class="card" style="border-left:4px solid #ef4444;"><%= esc(err) %></div>
  <% } else { %>

  <div class="grid">
    <div class="card" style="grid-column: span 4;">
      <img src="<%= esc(img) %>" style="width:100%; height:320px; object-fit:cover; border-radius:12px; border:1px solid var(--line);" alt="profil">
    </div>

    <div class="card" style="grid-column: span 8;">
      <h2 style="margin-top:0;"><%= esc(fullName) %></h2>

      <p><b>Mezuniyet Yılı:</b> <%= (gradYear==null ? "-" : gradYear) %></p>
      <p><b>Şehir:</b> <%= esc(city) %></p>
      <p><b>Şimdiki okul:</b> <%= esc(school) %></p>
      <p><b>İş / Pozisyon:</b> <%= esc(job) %></p>
      <p><b>E-posta:</b> <%= esc(email) %></p>
      <p><b>Telefon:</b> <%= esc(phone) %></p>
      <p><b>Adres:</b> <%= esc(address) %></p>
      <p><b>Cinsiyet:</b> <%= esc(gender) %></p>
      <p><b>Hobiler:</b> <%= esc(hobbies) %></p>
      <p><b>Web:</b> <%= esc(website) %></p>
      <p><b>Facebook:</b> <%= esc(facebook) %></p>
      <p><b>Twitter:</b> <%= esc(twitter) %></p>

      <div style="margin-top:12px; display:flex; gap:8px; flex-wrap:wrap;">
        <% if(!safeLink(website).isEmpty()){ %>
          <a class="btn secondary" target="_blank" href="<%= esc(safeLink(website)) %>" rel="noopener noreferrer">Web sitesini aç</a>
        <% } %>
        <% if(!safeLink(facebook).isEmpty()){ %>
          <a class="btn secondary" target="_blank" href="<%= esc(safeLink(facebook)) %>" rel="noopener noreferrer">Facebook</a>
        <% } %>
        <% if(!safeLink(twitter).isEmpty()){ %>
          <a class="btn secondary" target="_blank" href="<%= esc(safeLink(twitter)) %>" rel="noopener noreferrer">Twitter</a>
        <% } %>
        <% if(!safeLink(mapUrl).isEmpty()){ %>
          <a class="btn" target="_blank" href="<%= esc(safeLink(mapUrl)) %>" rel="noopener noreferrer">📍 Haritada Aç</a>
        <% } %>
      </div>
    </div>
  </div>

  <div class="card"><h2>Yorumlar</h2>
 <% if(isLogged(session)){ %><form method="post" action="kisi.jsp?id=<%= id %>"><input type="hidden" name="csrf" value="<%= esc(csrf) %>"><label>Yorumun<textarea name="comment" maxlength="2000" required></textarea></label><button class="btn">Yorum gönder</button></form><% }else{ %><p><a href="giris.jsp">Yorum yazmak için giriş yap.</a></p><% } %>
 <div class="table-scroll"><table class="table"><thead><tr><th>Tarih / Saat</th><th>Yorumcu</th><th>Yorum</th></tr></thead><tbody>
 <% try(Connection c=getConn();PreparedStatement p=c.prepareStatement("SELECT name,message,created_at FROM person_comments WHERE person_id=? ORDER BY id DESC")){p.setInt(1,id);try(ResultSet r=p.executeQuery()){boolean any=false;while(r.next()){any=true;String dt=instant(r.getTimestamp("created_at")); %><tr><td><time data-utc="<%= esc(dt) %>"><%= esc(dt) %></time></td><td><%= esc(r.getString("name")) %></td><td><%= esc(r.getString("message")) %></td></tr><% }if(!any){ %><tr><td colspan="3">Henüz yorum yok.</td></tr><% }}}catch(Exception e){ %><tr><td colspan="3">Yorumlar alınamadı.</td></tr><% } %>
 </tbody></table></div></div>
 <% } %>
</div>

<script src="js/time.js"></script>
</body>
</html>
