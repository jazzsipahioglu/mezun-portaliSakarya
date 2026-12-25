<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<%
request.setCharacterEncoding("UTF-8");

String msg = null;
if ("1".equals(request.getParameter("ok"))) msg = "Kayıt başarılı. Şimdi giriş yapabilirsin.";

if ("POST".equalsIgnoreCase(request.getMethod())) {
  String username = request.getParameter("username");
  String password = request.getParameter("password");

  try(Connection conn = getConn();
      PreparedStatement ps = conn.prepareStatement("SELECT id, role, password FROM users WHERE username=?")){
    ps.setString(1, username);
    
    try(ResultSet rs = ps.executeQuery()){
      if(rs.next() && DBUtil.checkPassword(password,rs.getString("password"))){
        request.changeSessionId();
        session.setAttribute("uid", rs.getInt("id"));
        session.setAttribute("role", rs.getString("role"));
        session.setAttribute("username", username);
        response.sendRedirect("index.jsp");
        return;
      } else {
        msg = "Hatalı kullanıcı adı veya şifre.";
      }
    }
  } catch(Exception e){
    msg = "Giriş hatası: " + "İşlem tamamlanamadı.";
  }
}
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Oturum Aç</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>



<div class="container">
  <h1>Oturum Aç</h1>

  <% if(msg!=null){ %>
    <div class="card" style="border-left:4px solid #ef4444;"><%= esc(msg) %></div>
  <% } %>

  <div class="card">
    <form method="post" action="giris.jsp">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>">
      <label>Kullanıcı Adı</label>
      <input name="username" required>

      <label>Şifre</label>
      <input name="password" type="password" required>

      <button class="btn" type="submit">Giriş Yap</button>
      <a class="btn secondary" href="kayit.jsp" style="margin-left:8px;">Kayıt Ol</a>
    </form>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
