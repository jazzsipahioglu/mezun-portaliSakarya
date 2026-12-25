# Mezun Portalı — Sakarya

Üniversite mezunlarının iletişim kurabileceği, anılarını paylaşabileceği ve birbirlerinin güncel bilgilerine ulaşabileceği sosyal paylaşım ve yıllık platformudur. Sakarya Üniversitesi EBT522 dersi kapsamında JSP, Java ve PostgreSQL kullanılarak geliştirilmiştir.

## Özellikler

- Üyelik kaydı, oturum açma ve kapatma
- Mezuniyet yılına göre filtrelenebilen kişi listesi ve kişisel profil sayfaları
- Mesaj paylaşımı ve sayfalama özellikli forum
- Fotoğraf galerisi, yorum, beğeni ve bölgesel kişi etiketleme (HTML image map)
- Video galerisi, MP4 oynatma, YouTube video gömme ve yorumlar
- Kim, Nerede, Ne Yapıyor? — mezunların güncel bilgilerinin tablo halinde sunulması
- Türkiye haritasında yakınlaştırma, uzaklaştırma ve sürükleyerek gezinme
- Normal kullanıcı ve yönetici yetkilendirmesi
- Yönetici tarafından mesaj ve yorum düzenleme/silme, kullanıcı silme ve yetki atama
- Tarih ve saat bilgilerinin ziyaretçinin yerel saat dilimine göre gösterilmesi

## Kullanılan teknolojiler

| Teknoloji | Kullanım alanı |
|---|---|
| JSP ve Java | Sunucu taraflı programlama ve oturum yönetimi |
| PostgreSQL ve JDBC | Veritabanı işlemleri |
| HTML ve CSS | Sayfa yapısı ve tasarım |
| JavaScript | Harita etkileşimi, fotoğraf etiketleme ve tarih-saat dönüşümü |
| Apache Tomcat 11 | JSP uygulama sunucusu |
| Maven ve Docker | Uygulamanın paketlenmesi ve dağıtımı |

## Proje yapısı

```text
src/main/java/       Java yardımcı sınıfları
src/main/webapp/     JSP sayfaları, stiller, betikler ve medya
sql/                 Veritabanı şeması ve örnek veriler
pom.xml              Maven proje yapılandırması
Dockerfile           Konteyner yapılandırması
```

## Yapılandırma

Uygulama, Java 17 ve üzeri ile uyumludur. Docker yapılandırmasında Java 21 ve Tomcat 11 kullanılır. Veritabanı bağlantısı ve başlangıç hesapları ortam değişkenleriyle yapılandırılır.

| Ortam değişkeni | Açıklama |
|---|---|
| `JDBC_DATABASE_URL` | PostgreSQL JDBC bağlantı adresi |
| `DB_USER` | Veritabanı kullanıcı adı |
| `DB_PASSWORD` | Veritabanı parolası |
| `ADMIN_PASSWORD` | Başlangıç yönetici hesabının parolası |
| `DEMO_PASSWORD` | İsteğe bağlı örnek normal kullanıcı hesabının parolası |

Veritabanı şeması ve örnek kayıtlar ilk bağlantıda oluşturulur. Kurgusal başlangıç profillerinin boş alanları bir defalık SQL güncellemesi ile tamamlanır. Maven paketleme komutu `mvn clean package` ile oluşturulan `target/ROOT.war`, Tomcat üzerinde çalıştırılabilir. Hesap parolaları kaynak kodda tutulmaz.

## Veri ve güvenlik

Veritabanı işlemlerinde parametreli SQL sorguları; oturum işlemlerinde yetki kontrolleri, CSRF koruması ve PBKDF2 parola özetleme kullanılır. Başlangıç verilerindeki kişi, telefon, adres ve sosyal medya bilgileri kurgusal örnek kayıtlardır; telefonlar aranabilir numaralar değildir. Harita bağlantıları yalnızca şehir merkezlerini gösterir. Kullanıcılar, yalnızca paylaşımına izin verdikleri bilgileri ve medya içeriklerini yayımlamalıdır.

Fotoğraf galerisi uygulama dizinindeki görselleri kullanır. YouTube videoları gömülmeye izin veren video bağlantılarıyla eklenebilir. Başlangıç video galerisi yerel MP4 dosyaları içerir.

## Harita kaynağı

Karayolları Genel Müdürlüğü — [Türkiye Turistik Haritası](https://www.kgm.gov.tr/SiteCollectionImages/KGMimages/Haritalar/turistik.jpg).
