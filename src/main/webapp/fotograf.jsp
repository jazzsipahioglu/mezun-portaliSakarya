<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%!
 public boolean validCoords(String sh,String co){
   if(!co.matches("[0-9]{1,5}(,[0-9]{1,5}){2,59}"))return false;
   int n=co.split(",").length;
   return ("rect".equals(sh)&&n==4)||("circle".equals(sh)&&n==3)||("poly".equals(sh)&&n>=6&&n%2==0);
 }
%>
<%
int itemId=number(request.getParameter("id"),-1);String detailPage="fotograf.jsp",commentTable="photo_comments",commentKey="photo_id";
String err=null,title="",file="";int likes=0;boolean found=false;
if(itemId<1){ response.sendRedirect("fotograflar.jsp");return; }
if("POST".equalsIgnoreCase(request.getMethod())){
 String action=request.getParameter("action");
 if(!isLogged(session)){response.sendRedirect("giris.jsp");return;}
 try(Connection c=getConn()){
   if("comment".equals(action)){
     String text=txt(request.getParameter("ctext"),2000);
     if(text.isEmpty())throw new IllegalArgumentException();
     try(PreparedStatement p=c.prepareStatement("INSERT INTO photo_comments(photo_id,user_id,name,message) VALUES(?,?,?,?)")){p.setInt(1,itemId);p.setInt(2,currentUserId(session));p.setString(3,who(session));p.setString(4,text);p.executeUpdate();}
   }else if("like".equals(action)){
     try(PreparedStatement p=c.prepareStatement("UPDATE photos SET likes=likes+1 WHERE id=?")){p.setInt(1,itemId);p.executeUpdate();}
   }else if("addtag".equals(action)){
     if(!isAdmin(session)){response.sendError(403);return;}
     String shape=txt(request.getParameter("shape"),10),coords=txt(request.getParameter("coords"),300),label=txt(request.getParameter("label"),100);
     int person=number(request.getParameter("person_id"),-1);
     if(!validCoords(shape,coords)||person<1)throw new IllegalArgumentException();
     try(PreparedStatement p=c.prepareStatement("INSERT INTO photo_tags(photo_id,person_id,shape,coords,label) VALUES(?,?,?,?,?)")){
       p.setInt(1,itemId);p.setInt(2,person);p.setString(3,shape);p.setString(4,coords);p.setString(5,label.isEmpty()?"Mezun":label);p.executeUpdate();
     }
   }
   response.sendRedirect(detailPage+"?id="+itemId);return;
 }catch(Exception e){err="İşlem kaydedilemedi. Bilgileri kontrol edin.";}
}
try(Connection c=getConn();PreparedStatement p=c.prepareStatement("SELECT title,file,likes FROM photos WHERE id=?")){
 p.setInt(1,itemId);try(ResultSet r=p.executeQuery()){if(r.next()){found=true;title=r.getString("title");file=r.getString("file");likes=r.getInt("likes");}}
}catch(Exception e){err="Fotoğraf alınamadı.";}
%>
<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Fotoğraf | Mezun Portalı</title><link rel="stylesheet" href="css/style.css"></head><body>
<%@ include file="WEB-INF/jspf/nav.jspf" %>
<main class="container"><a class="back" href="fotograflar.jsp">← Fotoğraflar</a>
<% if(err!=null){ %><p class="alert"><%= esc(err) %></p><% }if(found){ %>
<section class="card"><h1><%= esc(title) %></h1>
<img id="tagPhoto" class="tag-photo" src="uploads/photos/<%= esc(file) %>" alt="<%= esc(title) %>" usemap="#photomap">
<map name="photomap" id="photomap">
<% try(Connection c=getConn();PreparedStatement p=c.prepareStatement("SELECT shape,coords,person_id,label FROM photo_tags WHERE photo_id=? ORDER BY id")){p.setInt(1,itemId);try(ResultSet r=p.executeQuery()){while(r.next()){ %>
<area shape="<%= esc(r.getString("shape")) %>" coords="<%= esc(r.getString("coords")) %>" data-original="<%= esc(r.getString("coords")) %>" href="kisi.jsp?id=<%= r.getInt("person_id") %>" title="<%= esc(r.getString("label")) %>" alt="<%= esc(r.getString("label")) %>">
<% }}}catch(Exception e){ } %>
</map><p class="muted">Etiketli alanlar ilgili mezunun profiline açılır.</p>
<% if(isLogged(session)){ %><form method="post" action="fotograf.jsp?id=<%= itemId %>"><input type="hidden" name="csrf" value="<%= esc(csrf) %>"><input type="hidden" name="action" value="like"><button class="btn secondary">Beğen · <%= likes %></button></form><% }else{ %><p>Beğeni: <%= likes %></p><% } %>
</section>
<% if(isAdmin(session)){ %>
<section class="card"><h2>Fotoğraf etiketle</h2><p class="muted">Dikdörtgen için fotoğraf üzerinde iki köşeye tıklayın. Koordinatlar orijinal görsel boyutuna göre hesaplanır.</p>
<form method="post" action="fotograf.jsp?id=<%= itemId %>">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>"><input type="hidden" name="action" value="addtag">
<label>Şekil<select name="shape" id="tagShape"><option value="rect">Dikdörtgen (rect)</option><option value="circle">Daire (circle)</option><option value="poly">Çokgen (poly)</option></select></label>
<label>Koordinatlar<input id="tagCoords" name="coords" placeholder="50,60,200,220" required maxlength="300"></label>
<label>Mezun<select name="person_id" required><option value="">Seçiniz</option>
<% try(Connection c=getConn();Statement st=c.createStatement();ResultSet r=st.executeQuery("SELECT id,first_name,last_name FROM persons ORDER BY id")){while(r.next()){ %><option value="<%= r.getInt("id") %>"><%= esc(r.getString("first_name")+" "+r.getString("last_name")) %></option><% }}catch(Exception e){} %></select></label>
<label>Etiket başlığı<input name="label" maxlength="100"></label><button class="btn">Etiket kaydet</button></form></section>
<% } %>
<%@ include file="WEB-INF/jspf/comments.jspf" %>
<% }else{ %><p class="alert">Fotoğraf bulunamadı.</p><% } %>
</main><script src="js/tags.js"></script><script src="js/time.js"></script></body></html>
