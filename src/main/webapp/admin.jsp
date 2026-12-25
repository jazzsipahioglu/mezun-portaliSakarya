<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%
if(!isAdmin(session)){response.sendError(403,"Yönetici yetkisi gerekli");return;}
String err=null;
String[][] groups={{"forum_messages","Forum mesajları"},{"person_comments","Kişi yorumları"},{"photo_comments","Fotoğraf yorumları"},{"video_comments","Video yorumları"}};
if("POST".equalsIgnoreCase(request.getMethod())){
 String action=request.getParameter("action"),target=request.getParameter("target");int id=number(request.getParameter("id"),-1);
 if(id<1){err="Geçersiz kayıt.";}else{
  try(Connection c=getConn()){
    if("deleteUser".equals(action)||"promote".equals(action)){
      if(id==currentUserId(session))throw new IllegalArgumentException();
      String sql="deleteUser".equals(action)?"DELETE FROM users WHERE id=? AND role<>'ADMIN'":"UPDATE users SET role='ADMIN' WHERE id=? AND role='USER'";
      try(PreparedStatement p=c.prepareStatement(sql)){p.setInt(1,id);if(p.executeUpdate()!=1)throw new IllegalArgumentException();}
    }else{
      String allowed=null;for(String[] g:groups)if(g[0].equals(target))allowed=g[0];if(allowed==null)throw new IllegalArgumentException();
      if("delete".equals(action)){try(PreparedStatement p=c.prepareStatement("DELETE FROM "+allowed+" WHERE id=?")){p.setInt(1,id);p.executeUpdate();}}
      else if("edit".equals(action)){String message=txt(request.getParameter("message"),2000);if(message.isEmpty())throw new IllegalArgumentException();try(PreparedStatement p=c.prepareStatement("UPDATE "+allowed+" SET message=? WHERE id=?")){p.setString(1,message);p.setInt(2,id);p.executeUpdate();}}
      else throw new IllegalArgumentException();
    }
    response.sendRedirect("admin.jsp");return;
  }catch(Exception e){err="İşlem yapılamadı. Kayıt ve yetkiyi kontrol edin.";}
 }
}
%>
<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Yönetim | Mezun Portalı</title><link rel="stylesheet" href="css/style.css"></head><body>
<%@ include file="WEB-INF/jspf/nav.jspf" %>
<main class="container"><h1>Yönetim paneli</h1><p class="muted">Kullanıcıların yetkilerini ve paylaşımlarını yönet.</p>
<% if(err!=null){ %><p class="alert"><%= esc(err) %></p><% } %>
<section class="card"><h2>Kullanıcılar</h2><div class="table-scroll"><table class="table"><thead><tr><th>Kullanıcı</th><th>Yetki</th><th>İşlem</th></tr></thead><tbody>
<% try(Connection c=getConn();Statement st=c.createStatement();ResultSet r=st.executeQuery("SELECT id,username,role FROM users ORDER BY id")){while(r.next()){int id=r.getInt("id");String role=r.getString("role"); %>
<tr><td><%= esc(r.getString("username")) %></td><td><%= esc(role) %></td><td><% if(!"ADMIN".equals(role)){ %><form method="post" class="actions">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>"><input type="hidden" name="id" value="<%= id %>"><button class="btn secondary" name="action" value="promote">Yönetici yap</button><button class="btn danger" name="action" value="deleteUser" onclick="return confirm('Kullanıcı silinsin mi?')">Sil</button></form><% }else{ %>Korunan yönetici<% } %></td></tr>
<% }}catch(Exception e){ %><tr><td colspan="3">Kullanıcılar alınamadı.</td></tr><% } %>
</tbody></table></div></section>
<% for(String[] g:groups){ %>
<section class="card"><h2><%= esc(g[1]) %></h2>
<% try(Connection c=getConn();Statement st=c.createStatement();ResultSet r=st.executeQuery("SELECT id,message,created_at FROM "+g[0]+" ORDER BY id DESC")){boolean any=false;while(r.next()){any=true;int id=r.getInt("id");String dt=instant(r.getTimestamp("created_at")); %>
<form method="post" class="moderation"><p class="muted">#<%= id %> · <time data-utc="<%= esc(dt) %>"><%= esc(dt) %></time></p><input type="hidden" name="csrf" value="<%= esc(csrf) %>"><input type="hidden" name="target" value="<%= g[0] %>"><input type="hidden" name="id" value="<%= id %>"><textarea name="message" rows="2" maxlength="2000"><%= esc(r.getString("message")) %></textarea><div class="actions"><button class="btn" name="action" value="edit">Düzenle</button><button class="btn danger" name="action" value="delete" onclick="return confirm('Mesaj silinsin mi?')">Sil</button></div></form>
<% }if(!any){ %><p class="muted">Kayıt yok.</p><% }}catch(Exception e){ %><p class="alert">Kayıtlar alınamadı.</p><% } %>
</section><% } %>
</main><script src="js/time.js"></script></body></html>
