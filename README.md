# Mezun Portalı — Sakarya (EBT522)
Sosyal paylaşım ve mezunlar platformu. JSP, Java, JDBC ve PostgreSQL ile hazırlanmıştır. HTML, CSS ve JavaScript kullanılır. Eski proje kaynakları ve kullanıcının sağladığı görseller/video dosyaları temel alınmıştır.

## Özellikler
- Anasayfa, kayıt, giriş, güvenli oturum kapatma.
- Mezuniyet yılına göre filtrelenen kişi listesi, profiller ve yorumlar.
- Forumda mesaj ekleme ve 10 kayıtlık sayfalama.
- Fotoğraf galerisi, yorum, beğeni; yönetici tarafından kalıcı HTML image map (shape/coords) etiketleri.
- Videolar, yerel MP4 ve YouTube bağlantısı ekleme, gömülü sessiz autoplay ve yorumlar.
- Kim, Nerede, Ne Yapıyor? (PostgreSQL tablosundan üye bilgileri).
- KGM turistik Türkiye haritası: proje içinden yükleme, başlangıçta otomatik sığdırma, sürükleme, yakınlaştırma, uzaklaştırma, sıfırlama ve klavye desteği.
- Yönetici: forum ve üç yorum türünü düzenleme/silme, normal kullanıcı silme ve yönetici atama. Yönetici hesapları yanlışlıkla silmeye karşı korunur.
- UTC zaman damgalarını tarayıcı saatine dönüştürme.
- Parametreli SQL, parola özeti (PBKDF2), CSRF koruması, HTML çıktı kaçışları.

## GitHub
ZIP dosyasını açın. GitHub deponuzun ana dizinine bu dosya ve klasörleri yükleyin: `src`, `sql`, `pom.xml`, `Dockerfile`, `README.md`, `.gitignore`, `.dockerignore`. Üstte başka bir proje klasörü katmanı oluşmamalı. Sıkıştırılmış ZIP'i tek dosya olarak göndermeyin.

## Render — PostgreSQL ve Web Service
1. Render > New > Postgres: yeni, boş PostgreSQL veritabanı oluşturun (varsa Free). DB ve Web Service aynı bölgeyi seçsin. Mevcut eski veritabanını bu demo için kullanmayın.
2. New > Web Service > GitHub bağlantısını yetkilendirin ve mezun-portaliSakarya deposunu seçin, branch: main.
3. Language/Runtime: Docker. Root Directory boş (repo kökü), Dockerfile Path: ./Dockerfile, Instance: Free.
4. Environment Variables:
   - PORT = 8080
   - JDBC_DATABASE_URL = jdbc:postgresql://INTERNAL_HOST:5432/DATABASE_NAME?sslmode=require
   - DB_USER = Render PostgreSQL kullanıcı adı
   - DB_PASSWORD = Render PostgreSQL parolası
   - ADMIN_PASSWORD = yalnızca bu demo için güçlü ve benzersiz bir parola (en az 10 karakter, tercihen 15+)
   - DEMO_PASSWORD = normal demo hesabı için farklı bir parola (en az 10 karakter)
5. Health Check Path (kullanılabiliyorsa): /health.jsp
6. Deploy; logları inceleyin. Ana sayfa public Render URL'sinde, test /health.jsp sayfası DB sağlıklıysa OK döndürür.
7. İlk DB bağlantısı şemayı ve örnek verileri bir kez kurar; SQL dosyalarını ayrıca çalıştırmayın. Başlangıç verileri 30 örnek profil, üç albüm ve üç yerel videodur.
8. Girişler: admin ve demo. İki parolayı Render panelinde siz oluşturursunuz. Şifreleri kodda/GitHub'da saklamayın. Var olan hesapların parolası deploy tekrarında üzerine yazılmaz; ilk oluşturma içindir.

Render'ın ücretsiz PostgreSQL'i 30 gün sonra sona erer; ücretsiz Web Service boşta kaldığında uyuyabilir. Teslim tarihinden önce erişim ve veritabanı süresi kontrol edilmelidir.
Render Docker sadece dağıtım içindir; uygulama kodu JSP/Java ve PostgreSQL'dir. Tomcat 11 / Java 17+ hedeflenmiştir.

## Yeni bilgisayarda yerel kurulum (isteğe bağlı)
JDK 17+ (ders örneklerinde JDK 25), Eclipse Enterprise Java, Apache Tomcat 11, PostgreSQL ve pgAdmin kurun. Maven projesini Eclipse'te Existing Maven Projects olarak içe aktarın; Tomcat 11'e ekleyin. PostgreSQL'de boş mezun_portali veritabanı oluşturun. Çalıştırma ortamına JDBC_DATABASE_URL (jdbc:postgresql://localhost:5432/mezun_portali), DB_USER, DB_PASSWORD, ADMIN_PASSWORD ve DEMO_PASSWORD tanımlayın. Eclipse ortam değişkenlerini Tomcat Run Configuration > Environment bölümüne ekleyin. Maven WAR paketleme: mvn clean package. Çıkan target/ROOT.war Tomcat webapps klasörüne kurulabilir. Başlangıç URL'si: http://localhost:8080/.

## Önemli notlar
- Eski DB yedeği, gerçek giriş bilgileri, iç .git klasörü ve derlenmiş dosyalar taşınmadı. Orijinal ZIP değiştirilmedi.
- Örnek profiller gerçek kişi bilgileri olarak sunulmaz. Görseller/videolar önceki projeden geldi. Kamuya yayımlamadan önce paylaşım yetkisi ve kişilerin izni kontrol edilmelidir. Gerçek adres, telefon ve e-posta paylaşmayın.
- YouTube gömme işlevi mevcut. Yönetici yalnızca paylaşım izni bulunan ve gömülmeye açık bir YouTube video bağlantısı eklemelidir. Varsayılan üç video yereldir; henüz dış YouTube videosu eklenmedi.
- Fotoğraf ekleme hazır proje görselleriyle sınırlıdır. Yeni dosyalar önce projeye eklenmelidir.
- Eski SQL şemasındaki uyumsuzluklar giderildi; yeni demo kurulumu temiz bir PostgreSQL veritabanını hedefler.
- Kaynak harita: https://www.kgm.gov.tr/SiteCollectionImages/KGMimages/Haritalar/turistik.jpg (önceki proje içindeki JPEG, çözünürlük korunarak dosya boyutu azaltıldı).

## Kabul testleri (Render üzerinde tamamlanacak)
1. /health.jsp OK, anasayfa ve tüm menüler açılır.
2. Kayıt formunda radio, checkbox, combobox, textarea, şifre, e-posta, reset vb. çalışır; yeni kullanıcı ile giriş.
3. Normal kullanıcı forum mesajı ve kişi, fotoğraf, video yorumu ekler; tarihler tarayıcı saatinde görünür.
4. 10'dan fazla forum mesajı eklenince ikinci sayfa oluşur.
5. Harita sığar, zoom +/-, sürükleme, reset çalışır; telefonda ve masaüstünde kontrol.
6. Admin normal kullanıcının mesaj/yorumunu düzenler ve siler; kullanıcı silme/yetki atama; normal kullanıcı admin.jsp açamaz.
7. Fotoğraf etiketini yönetici ekler; etiket bölgesine tıklandığında kişi profili açılır.
8. Yerel video ve izinli YouTube video test edilir. Chrome/Edge/Firefox ve mobil görünüm kontrol edilir.
