<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="WEB-INF/jspf/db.jspf" %>
<%@ page import="java.sql.*" %>
<%
request.setCharacterEncoding("UTF-8");

String msg = null;
String err = null;

if ("POST".equalsIgnoreCase(request.getMethod())) {

  String username = request.getParameter("username");
  String password = request.getParameter("password");

  String firstName = request.getParameter("first_name");
  String lastName  = request.getParameter("last_name");
  String city      = request.getParameter("city");
  String job       = request.getParameter("job");
  String email     = request.getParameter("email");
  String phone     = request.getParameter("phone");
  String address   = request.getParameter("address");
  String website   = request.getParameter("website");
  String facebook  = request.getParameter("facebook");
  String twitter   = request.getParameter("twitter");
  String mapUrl    = request.getParameter("map_url");
  String photoFile = request.getParameter("photo_file");
  String gender    = request.getParameter("gender");
  String[] hobbiesArray = request.getParameterValues("hobbies");
  String hobbies = hobbiesArray==null?"":String.join(", ", hobbiesArray);
  String school = request.getParameter("school");

  Integer gradYear = null;
  try { gradYear = Integer.parseInt(request.getParameter("grad_year")); } catch(Exception ex){}

  if (username == null || username.trim().isEmpty() || password == null || password.length()<10 || password.length()>128 || txt(firstName,80).isEmpty() || txt(lastName,80).isEmpty() || !username.matches("[A-Za-z0-9_.-]{3,50}") || "admin".equalsIgnoreCase(username) || "demo".equalsIgnoreCase(username) || gradYear==null || gradYear<2008 || gradYear>2050 || !"yes".equals(request.getParameter("consent"))) {
    err = "Kullanıcı adı 3–50 karakter, şifre 10–128 karakter olmalı; ad, soyad, mezuniyet yılı ve paylaşım onayı zorunlu.";
  } else {
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
      con = getConn();
      con.setAutoCommit(false);

      // users insert
      ps = con.prepareStatement(
        "INSERT INTO users(username,password,role) VALUES(?,?, 'USER') RETURNING id"
      );
      ps.setString(1, username.trim());
      ps.setString(2, DBUtil.hashPassword(password));
      rs = ps.executeQuery();

      int userId = -1;
      if (rs.next()) userId = rs.getInt(1);

      rs.close(); ps.close();

      // persons insert (kolonların DB’de olduğu varsayımıyla; sende bu yapı var)
      ps = con.prepareStatement(
        "INSERT INTO persons(user_id, first_name, last_name, gender, hobbies, city, address, phone, job, email, website, facebook, twitter, photo_file, grad_year, map_url, school) " +
        "VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)"
      );
      ps.setInt(1, userId);
      ps.setString(2, txt(firstName,80));
      ps.setString(3, txt(lastName,80));
      ps.setString(4, txt(gender,20));
      ps.setString(5, txt(hobbies,200));
      ps.setString(6, txt(city,80));
      ps.setString(7, txt(address,200));
      ps.setString(8, txt(phone,30));
      ps.setString(9, txt(job,120));
      ps.setString(10, txt(email,120));
      ps.setString(11, txt(website,200));
      ps.setString(12, txt(facebook,120));
      ps.setString(13, txt(twitter,120));
      ps.setString(14, avatar(photoFile).startsWith("uploads/")?photoFile:null);
      if (gradYear == null) ps.setNull(15, java.sql.Types.INTEGER); else ps.setInt(15, gradYear);
      ps.setString(16, txt(safeLink(mapUrl),300));
      ps.setString(17, txt(school,120));

      ps.executeUpdate();
      ps.close();

      con.commit();
      response.sendRedirect("giris.jsp?ok=1");
      return;

    } catch (Exception e) {
      try { if(con!=null) con.rollback(); } catch(Exception ex){}
      String m = e.getMessage();
      if (m != null && m.toLowerCase().contains("duplicate")) {
        err = "Bu kullanıcı adı zaten kullanılıyor.";
      } else {
        err = "Kayıt hatası: " + "İşlem tamamlanamadı.";
      }
    } finally {
      try { if(rs!=null) rs.close(); } catch(Exception ex){}
      try { if(ps!=null) ps.close(); } catch(Exception ex){}
      try { if(con!=null) con.close(); } catch(Exception ex){}
    }
  }
}
%>

<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kayıt Ol</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="WEB-INF/jspf/nav.jspf" %>

<div class="container">
  <h1>Kayıt Ol</h1>

  <% if (err != null) { %>
    <div class="card" style="border-left:4px solid #ef4444;">
      <b><%= esc(err) %></b>
    </div>
  <% } %>

  <div class="card" style="grid-column: span 12;">
    <form method="post" action="kayit.jsp">
<input type="hidden" name="csrf" value="<%= esc(csrf) %>">
      <h3>Hesap Bilgileri</h3>
      <label>Kullanıcı Adı *</label>
      <input name="username" required>

      <label>Şifre *</label>
      <input name="password" type="password" minlength="10" maxlength="128" required autocomplete="new-password">

      <hr>

      <h3>Profil</h3>
      <label>Ad</label><input name="first_name" maxlength="80" required>
      <label>Soyad</label><input name="last_name" maxlength="80" required>

      <label>Mezuniyet Yılı (2008–2050)</label>
      <select name="grad_year" required>
        <option value="">Seç</option>
        <% for(int y=2008; y<=2050; y++){ %>
          <option value="<%= y %>"><%= y %></option>
        <% } %>
      </select>

      <fieldset><legend>Cinsiyet</legend><label class="choice"><input type="radio" name="gender" value="Kadın"> Kadın</label><label class="choice"><input type="radio" name="gender" value="Erkek"> Erkek</label><label class="choice"><input type="radio" name="gender" value="Belirtmiyorum" checked> Belirtmiyorum</label></fieldset>
      <fieldset><legend>Hobiler</legend><% for(String hobby:new String[]{"Spor","Kitap","Müzik","Sinema","Gezi","Teknoloji"}){ %><label class="choice"><input type="checkbox" name="hobbies" value="<%= hobby %>"> <%= hobby %></label><% } %></fieldset>
      <label>Şehir</label><select name="city"><option value="">Seçiniz</option><option>Adana</option><option>Adıyaman</option><option>Afyonkarahisar</option><option>Ağrı</option><option>Amasya</option><option>Ankara</option><option>Antalya</option><option>Artvin</option><option>Aydın</option><option>Balıkesir</option><option>Bilecik</option><option>Bingöl</option><option>Bitlis</option><option>Bolu</option><option>Burdur</option><option>Bursa</option><option>Çanakkale</option><option>Çankırı</option><option>Çorum</option><option>Denizli</option><option>Diyarbakır</option><option>Edirne</option><option>Elazığ</option><option>Erzincan</option><option>Erzurum</option><option>Eskişehir</option><option>Gaziantep</option><option>Giresun</option><option>Gümüşhane</option><option>Hakkâri</option><option>Hatay</option><option>Isparta</option><option>Mersin</option><option>İstanbul</option><option>İzmir</option><option>Kars</option><option>Kastamonu</option><option>Kayseri</option><option>Kırklareli</option><option>Kırşehir</option><option>Kocaeli</option><option>Konya</option><option>Kütahya</option><option>Malatya</option><option>Manisa</option><option>Kahramanmaraş</option><option>Mardin</option><option>Muğla</option><option>Muş</option><option>Nevşehir</option><option>Niğde</option><option>Ordu</option><option>Rize</option><option>Sakarya</option><option>Samsun</option><option>Siirt</option><option>Sinop</option><option>Sivas</option><option>Tekirdağ</option><option>Tokat</option><option>Trabzon</option><option>Tunceli</option><option>Şanlıurfa</option><option>Uşak</option><option>Van</option><option>Yozgat</option><option>Zonguldak</option><option>Aksaray</option><option>Bayburt</option><option>Karaman</option><option>Kırıkkale</option><option>Batman</option><option>Şırnak</option><option>Bartın</option><option>Ardahan</option><option>Iğdır</option><option>Yalova</option><option>Karabük</option><option>Kilis</option><option>Osmaniye</option><option>Düzce</option><option>Yurt dışı</option></select>
      <label>Adres</label><textarea name="address" rows="2"></textarea>
      <label>Telefon</label><input type="tel" name="phone" maxlength="30">
      <label>Şimdiki okul</label><input name="school" maxlength="120"><label>İş / Pozisyon</label><input name="job">
      <label>E-posta</label><input type="email" name="email" maxlength="120">
      <label>Website</label><input name="website">
      <label>Facebook</label><input name="facebook">
      <label>Twitter</label><input name="twitter">
      <label>Profil fotoğrafı (örnek görseller)</label><select name="photo_file"><option value="">Varsayılan avatar</option><% for(int n=1;n<=30;n++){ %><option value="<%= n %>.jpg">Örnek fotoğraf <%= n %></option><% } %></select>
      <label>Google Maps Link</label><input name="map_url" placeholder="https://maps.google.com/...">

      <p class="muted">Bu eğitim demosunda gerçek adres, telefon ve özel iletişim bilgisi paylaşmayın. Profil bilgilerinin sitede görüneceğini unutmayın.</p><label class="choice"><input type="checkbox" name="consent" value="yes" required> Örnek profil bilgilerimin gösterilmesini kabul ediyorum.</label><div class="actions"><button class="btn" type="submit">Kayıt Ol</button><button class="btn secondary" type="reset">Temizle</button></div>
    </form>
  </div>
</div>

<script src="js/time.js"></script>
</body>
</html>
