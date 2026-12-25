<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>

<%
request.setCharacterEncoding("UTF-8");
String msg = null;

int uid = currentUserId(session);

// title kolonu var mı? (sende bazen yoktu -> fm.title does not exist hatası buradan geliyordu)
boolean hasTitle = false;
try (Connection tmp = getConn()) {
  hasTitle = hasColumn(tmp, "forum_messages", "title");
} catch(Exception e) {
  hasTitle = false;
}

// POST: yeni mesaj
if("POST".equalsIgnoreCase(request.getMethod())){
  if(uid < 0){
    msg = "Forum mesajı yazmak için önce giriş yapmalısın.";
  } else {
    String title = request.getParameter("title");
    String message = txt(request.getParameter("message"),2000);

    if(message != null && !message.trim().isEmpty()){
      try(Connection conn = getConn()){
        if(hasTitle){
          try(PreparedStatement ps = conn.prepareStatement(
            "INSERT INTO forum_messages(user_id,title,message) VALUES(?,?,?)"
          )){
            ps.setInt(1, uid);
            ps.setString(2, (title==null?null:txt(title,120)));
            ps.setString(3, message.trim());
            ps.executeUpdate();
          }
        } else {
          try(PreparedStatement ps = conn.prepareStatement(
            "INSERT INTO forum_messages(user_id,message) VALUES(?,?)"
          )){
            ps.setInt(1, uid);
            ps.setString(2, message.trim());
            ps.executeUpdate();
          }
        }
      } catch(Exception e){
        msg = "Forum ekleme hatası: " + "İşlem tamamlanamadı.";
      }
      if(msg == null){
        response.sendRedirect("forum.jsp");
        return;
      }
    } else {
      msg="Mesaj boş olamaz.";
    }
  }
}

// Sayfalama
int pageNo = 1;
try{ pageNo = Integer.parseInt(request.getParameter("page")); }catch(Exception ex){}
if(pageNo<1) pageNo=1;
int totalPages=1;try(Connection c=getConn();Statement st=c.createStatement();ResultSet r=st.executeQuery("SELECT COUNT(*) FROM forum_messages")){if(r.next())totalPages=Math.max(1,(int)Math.ceil(r.getLong(1)/10.0));}catch(Exception e){}
pageNo=Math.min(pageNo,totalPages);
int pageSize = 10;
int offset = (pageNo-1)*pageSize;
%>
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Forum</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>



<div class="container">
  <h1>Forum</h1>

  <% if(msg!=null){ %>
    <div class="card" style="border-left:4px solid #ef4444;"><%= esc(msg) %></div>
  <% } %>

  <div class="card">
    <h3>Mesaj Ekle</h3>
    <form method="post" action="forum.jsp">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>">
      <% if(hasTitle){ %>
        <label>Başlık</label>
        <input name="title" placeholder="Kısa başlık...">
      <% } %>

      <label>Mesaj</label>
      <textarea name="message" rows="3" placeholder="Mesaj yaz..."></textarea>

      <button class="btn" type="submit">Gönder</button>
      <% if(uid < 0){ %>
        <span style="margin-left:10px; color:var(--muted); font-size:13px;">(Giriş yapmadan gönderemezsin)</span>
      <% } %>
    </form>
  </div>

  <div class="card" style="margin-top:12px;">
    <h3>Mesajlar</h3>

    <table style="width:100%; border-collapse:collapse;">
      <tr style="text-align:left; border-bottom:1px solid var(--line);">
        <th style="padding:8px;">Tarih/Saat</th>
        <th style="padding:8px;">Kim</th>
        <% if(hasTitle){ %><th style="padding:8px;">Başlık</th><% } %>
        <th style="padding:8px;">Mesaj</th>
      </tr>

      <%
      try(Connection conn = getConn()){
        String sql = hasTitle
          ? "SELECT fm.id, fm.title, fm.message, fm.created_at, u.username " +
            "FROM forum_messages fm LEFT JOIN users u ON u.id=fm.user_id " +
            "ORDER BY fm.id DESC LIMIT ? OFFSET ?"
          : "SELECT fm.id, fm.message, fm.created_at, u.username " +
            "FROM forum_messages fm LEFT JOIN users u ON u.id=fm.user_id " +
            "ORDER BY fm.id DESC LIMIT ? OFFSET ?";

        try(PreparedStatement ps = conn.prepareStatement(sql)){
          ps.setInt(1, pageSize);
          ps.setInt(2, offset);

          try(ResultSet rs = ps.executeQuery()){
            boolean any=false;
            while(rs.next()){
              any=true;
              String dt = instant(rs.getTimestamp("created_at"));
              String who = rs.getString("username");
              if(who==null) who="(silinmiş kullanıcı)";
      %>
              <tr style="border-bottom:1px solid var(--line);">
                <td class="dt" data-raw="<%= esc(dt) %>" style="padding:8px;"></td>
                <td style="padding:8px;"><%= esc(who) %></td>
                <% if(hasTitle){ %>
                  <td style="padding:8px;"><%= esc(rs.getString("title")) %></td>
                <% } %>
                <td style="padding:8px;"><%= esc(rs.getString("message")) %></td>
              </tr>
      <%
            }
            if(!any){
      %>
              <tr><td colspan="<%= hasTitle ? 4 : 3 %>" style="padding:8px; color:var(--muted);">Henüz mesaj yok.</td></tr>
      <%
            }
          }
        }
      } catch(Exception e){
      %>
        <tr>
          <td colspan="<%= hasTitle ? 4 : 3 %>" style="padding:8px; color:#ef4444;">
            Forum okunamadı: İşlem şu anda tamamlanamadı.
          </td>
        </tr>
      <%
      }
      %>
    </table>

    <div style="margin-top:12px; display:flex; gap:8px;">
      <% if(pageNo>1){ %>
        <a class="btn secondary" href="forum.jsp?page=<%= pageNo-1 %>">← Önceki</a>
      <% } %>
      <span class="muted">Sayfa <%= pageNo %> / <%= totalPages %></span><% if(pageNo<totalPages){ %><a class="btn secondary" href="forum.jsp?page=<%= pageNo+1 %>">Sonraki →</a><% } %>
    </div>

    <div style="color:var(--muted); font-size:12px; margin-top:8px;">
      Tarih/Saat: Sunucu timestamp'i tarayıcı yerel saatine JS ile çevrildi.
    </div>
  </div>
</div>



<script src="js/time.js"></script>
</body>
</html>
