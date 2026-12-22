# VetKlinik Otomasyon Sistemi

Veteriner klinikleri için geliştirilmiş Hasta, Sahip, Hizmet ve Randevu Takip Otomasyonu (VTYS Final Projesi).

Uygulama C# (.NET 8 + Avalonia UI) ve Microsoft SQL Server kullanılarak geliştirilmiştir. Tüm veritabanı işlemleri (CRUD, raporlar ve log kayıtları) `CommandType.StoredProcedure` üzerinden yürütülür.

## Kullanılan Teknolojiler

- **Veritabanı:** Microsoft SQL Server (T-SQL)
- **Arayüz ve Backend:** C# (.NET 8), Avalonia UI, `Microsoft.Data.SqlClient`

## Veritabanı Yapısı

| Bileşen | Detay |
| :--- | :--- |
| Tablolar (5) | `Sahipler`, `Hayvanlar`, `Hizmetler`, `Randevular`, `Log_HizmetFiyat` |
| Stored Procedure (24) | Her tablo için 4 CRUD prosedürü (20) + özel analiz raporları (4) |
| View (9) | 5 tablo listeleme view'ı + 4 rapor view'ı |
| Trigger (2) | `trg_Hizmetler_FiyatDegisimLog` (fiyat güncelleme logu), `trg_Randevular_NegatifUcretEngelle` (negatif ücret kontrolü) |
| Index (3) | `IX_Sahipler_Telefon`, `IX_Hayvanlar_SahipId`, `IX_Randevular_Tarih` |

## İlişki Diyagramı (ER)

```mermaid
erDiagram
    SAHIPLER ||--o{ HAYVANLAR : sahip_olur
    HAYVANLAR ||--o{ RANDEVULAR : randevu_alir
    HIZMETLER ||--o{ RANDEVULAR : uygulanir
    HIZMETLER ||--o{ LOG_HIZMETFIYAT : fiyat_degisimi

    SAHIPLER {
        int sahip_id PK
        nvarchar ad
        nvarchar soyad
        nvarchar telefon UK
        nvarchar email
        nvarchar adres
        datetime kayit_tarihi
    }

    HAYVANLAR {
        int hayvan_id PK
        int sahip_id FK
        nvarchar hayvan_adi
        nvarchar tur
        nvarchar cins
        int yas
        nvarchar cinsiyet
    }

    HIZMETLER {
        int hizmet_id PK
        nvarchar hizmet_adi UK
        nvarchar kategori
        decimal ucret
        nvarchar aciklama
    }

    RANDEVULAR {
        int randevu_id PK
        int hayvan_id FK
        int hizmet_id FK
        datetime randevu_tarihi
        nvarchar durum
        decimal toplam_ucret
        nvarchar notlar
    }

    LOG_HIZMETFIYAT {
        int log_id PK
        int hizmet_id FK
        decimal eski_ucret
        decimal yeni_ucret
        datetime degisim_tarihi
        nvarchar islem_tipi
    }
