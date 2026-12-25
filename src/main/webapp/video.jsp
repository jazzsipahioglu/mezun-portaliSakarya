<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%
int itemId=number(request.getParameter("id"),-1);String detailPage="video.jsp",commentTable="video_comments",commentKey="video_id";
String err=null,title="",url="";int likes=0;boolean found=false;
if(itemId<1){response.sendRedirect("videolar.jsp");return;}
if("POST".equalsIgnoreCase(request.getMethod())){
 if(!isLogged(session)){response.sendRedirect("giris.jsp");return;}
 try(Connection c=getConn()){
  String action=request.getParameter("action");
  if("comment".equals(action)){
   String text=txt(request.getParameter("ctext"),2000);if(text.isEmpty())throw new IllegalArgumentException();
   try(PreparedStatement p=c.prepareStatement("INSERT INTO video_comments(video_id,user_id,name,message) VALUES(?,?,?,?)")){p.setInt(1,itemId);p.setInt(2,currentUserId(session));p.setString(3,who(session));p.setString(4,text);p.executeUpdate();}
  }else if("like".equals(action)){try(PreparedStatement p=c.prepareStatement("UPDATE videos SET likes=likes+1 WHERE id=?")){p.setInt(1,itemId);p.executeUpdate();}}
  response.sendRedirect(detailPage+"?id="+itemId);return;
 }catch(Exception e){err="İşlem kaydedilemedi.";}
}
try(Connection c=getConn();PreparedStatement p=c.prepareStatement("SELECT title,video_url,likes FROM videos WHERE id=?")){
 p.setInt(1,itemId);try(ResultSet r=p.executeQuery()){if(r.next()){found=true;title=r.getString("title");url=r.getString("video_url");likes=r.getInt("likes");}}
}catch(Exception e){err="Video alınamadı.";}
%>
<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Video | Mezun Portalı</title><link rel="stylesheet" href="css/style.css"></head><body>
<%@ include file="WEB-INF/jspf/nav.jspf" %>
<main class="container"><a class="back" href="videolar.jsp">← Videolar</a>
<% if(err!=null){ %><p class="alert"><%= esc(err) %></p><% }if(found){ %>
<section class="card"><h1><%= esc(title) %></h1>
<% String ytid=youtubeId(url);if(!ytid.isEmpty()){ %>
<iframe class="player" src="https://www.youtube-nocookie.com/embed/<%= esc(ytid) %>?autoplay=1&amp;mute=1&amp;playsinline=1" title="<%= esc(title) %>" allow="autoplay; encrypted-media; picture-in-picture" allowfullscreen></iframe>
<% }else if(localVideo(url)){ %><video class="player" controls autoplay muted playsinline preload="metadata" poster="<%= esc(videoThumb(url)) %>"><source src="<%= esc(url) %>" type="video/mp4">Tarayıcınız videoyu desteklemiyor.</video><% }else{ %><p>Video kaynağı geçersiz.</p><% } %>
<p class="muted">Otomatik oynatma sessiz başlar; ses açma düğmesini kullanabilirsiniz.</p>
<% if(isLogged(session)){ %><form method="post" action="video.jsp?id=<%= itemId %>"><input type="hidden" name="csrf" value="<%= esc(csrf) %>"><input type="hidden" name="action" value="like"><button class="btn secondary">Beğen · <%= likes %></button></form><% }else{ %><p>Beğeni: <%= likes %></p><% } %>
</section><%@ include file="WEB-INF/jspf/comments.jspf" %>
<% }else{ %><p class="alert">Video bulunamadı.</p><% } %>
</main><script src="js/time.js"></script></body></html>
