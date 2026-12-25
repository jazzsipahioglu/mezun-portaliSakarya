# Geliştirme kontrolleri
- Java yardımcı kodu derlendi; JSP sayfalarının Java scriptlet/declaration/ifade parçaları birleştirilip Java derleyicisiyle kontrol edildi (gerçek Tomcat JSP derlemesi yerine geçmez).
- PBKDF2 doğru parola/kötü parola/düz metin parola kontrolü başarılı.
- JavaScript sözdizimi kontrolleri; harita JS davranışı simüle edilmiş DOM üzerinde 7 kontrol başarılı (sığdırma, zoom+, pan, zoom-, reset, mobil yeniden boyutlanma, tekerlek).
- Yerel statik dosya bağlantıları kontrol edildi.
- Gerçek PostgreSQL, Maven/Tomcat ve tarayıcı çalışma testi bu ortamda yapılamadı; Render'a yükledikten sonra README'deki kabul testleri gerekli.
