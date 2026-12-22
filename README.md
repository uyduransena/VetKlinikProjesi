VetKlinik Otomasyon Sistemi
Veteriner klinikleri için geliştirilmiş Hasta, Sahip, Hizmet ve Randevu Takip Otomasyonu (VTYS Final Projesi).
Uygulama C# (.NET 8 + Avalonia UI) ve Microsoft SQL Server kullanılarak geliştirilmiştir. Tüm veritabanı işlemleri (CRUD, raporlar ve log kayıtları) `CommandType.StoredProcedure` üzerinden yürütülür.
Kullanılan Teknolojiler
Veritabanı: Microsoft SQL Server (T-SQL)
Arayüz ve Backend: C# (.NET 8), Avalonia UI, `Microsoft.Data.SqlClient`
Veritabanı Yapısı
Bileşen	Detay
Tablolar (5)	`Sahipler`, `Hayvanlar`, `Hizmetler`, `Randevular`, `Log\\\_HizmetFiyat`
Stored Procedure (24)	Her tablo için 4 CRUD prosedürü (20) + özel analiz raporları (4)
View (9)	5 tablo listeleme view'ı + 4 rapor view'ı
Trigger (2)	`trg\\\_Hizmetler\\\_FiyatDegisimLog` (fiyat güncelleme logu), `trg\\\_Randevular\\\_NegatifUcretEngelle` (negatif ücret kontrolü)
Index (3)	`IX\\\_Sahipler\\\_Telefon`, `IX\\\_Hayvanlar\\\_SahipId`, `IX\\\_Randevular\\\_Tarih`
İlişki Diyagramı (ER)
```mermaid
erDiagram
    SAHIPLER ||--o{ HAYVANLAR : "sahip olur"
    HAYVANLAR ||--o{ RANDEVULAR : "randevu alır"
    HIZMETLER ||--o{ RANDEVULAR : "uygulanır"
    HIZMETLER ||--o{ LOG\\\_HIZMETFIYAT : "fiyat değişimi"

    SAHIPLER {
        int sahip\\\_id PK
        nvarchar ad
        nvarchar soyad
        nvarchar telefon UK
        nvarchar email
        nvarchar adres
        datetime kayit\\\_tarihi
    }

    HAYVANLAR {
        int hayvan\\\_id PK
        int sahip\\\_id FK
        nvarchar hayvan\\\_adi
        nvarchar tur
        nvarchar cins
        int yas
        nvarchar cinsiyet
    }

    HIZMETLER {
        int hizmet\\\_id PK
        nvarchar hizmet\\\_adi UK
        nvarchar kategori
        decimal ucret
        nvarchar aciklama
    }

    RANDEVULAR {
        int randevu\\\_id PK
        int hayvan\\\_id FK
        int hizmet\\\_id FK
        datetime randevu\\\_tarihi
        nvarchar durum
        decimal toplam\\\_ucret
        nvarchar notlar
    }

    LOG\\\_HIZMETFIYAT {
        int log\\\_id PK
        int hizmet\\\_id FK
        decimal eski\\\_ucret
        decimal yeni\\\_ucret
        datetime degisim\\\_tarihi
        nvarchar islem\\\_tipi
    }
```
Ekran Görüntüleri
Bağlantı Ekranı
![Bağlantı Ekranı](docs/images/01_login.png)
Yönetim Paneli
![Yönetim Paneli](docs/images/02_main_panel.png)
Raporlar ve Fiyat Değişim Logları
![Raporlar](docs/images/03_reports.png)
Veritabanı İlişki Diyagramı (SSMS)
![ER Diyagramı](docs/images/04_er_diagram.png)
Kurulum
Veritabanı: SQL Server Management Studio (SSMS) üzerinden `sql/00\\\_HEPSINI\\\_TEK\\\_SEFERDE\\\_CALISTIR.sql` dosyasını çalıştırın veya `backups/VetKlinikDB.bak` yedeğini geri yükleyin.
Uygulama: `VetKlinikProjesi.sln` dosyasını Visual Studio ile açıp çalıştırın. Açılan ekrandan SQL Server bağlantısını seçip giriş yapabilirsiniz.
