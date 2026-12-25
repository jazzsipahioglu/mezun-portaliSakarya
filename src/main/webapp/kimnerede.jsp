<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kim, Nerede, Ne Yapıyor?</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>

<div class="container directory-page">
  <h1>Kim, Nerede, Ne Yapıyor?</h1>

  <div class="card table-scroll">
    <table class="directory-table" style="width:100%; border-collapse:collapse;">
      <tr style="text-align:left; border-bottom:1px solid var(--line);">
        <th style="padding:8px;">Ad Soyad</th>
        <th style="padding:8px;">Şehir</th>
        <th style="padding:8px;">Adres</th>
        <th style="padding:8px;">Telefon</th>
        <th style="padding:8px;">Mezuniyet Yılı</th>
        <th style="padding:8px;">Okul</th><th style="padding:8px;">İş</th>
        <th style="padding:8px;">E-posta</th>
        <th style="padding:8px;">Web</th>
        <th style="padding:8px;">Facebook</th>
        <th style="padding:8px;">Twitter</th>
      </tr>

      <%
      try(Connection conn = getConn();
          PreparedStatement ps = conn.prepareStatement(
            "SELECT first_name,last_name,city,address,phone,grad_year,school,job,email,website,facebook,twitter " +
            "FROM persons ORDER BY id ASC"
          );
          ResultSet rs = ps.executeQuery()
      ){
        while(rs.next()){
          String full = (rs.getString("first_name")==null?"":rs.getString("first_name")) + " " +
                        (rs.getString("last_name")==null?"":rs.getString("last_name"));
      %>
        <tr style="border-bottom:1px solid var(--line);">
          <td style="padding:8px;"><%= esc(full.trim()) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("city")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("address")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("phone")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("grad_year")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("school")) %></td><td style="padding:8px;"><%= esc(rs.getString("job")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("email")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("website")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("facebook")) %></td>
          <td style="padding:8px;"><%= esc(rs.getString("twitter")) %></td>
        </tr>
      <%
        }
      } catch(Exception e){
      %>
        <tr><td colspan="11" style="padding:8px; color:#ef4444;">İşlem şu anda tamamlanamadı.</td></tr>
      <%
      }
      %>
    </table>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
