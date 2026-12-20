-- ============================================================================
-- VTYS Final Projesi - Veteriner Kliniği Otomasyonu (VetKlinikDB)
-- 01: Veritabanı, İlişkili Tablolar (5 Tablo) ve Örnek Veriler
-- ============================================================================

IF DB_ID('VetKlinikDB') IS NULL
BEGIN
    CREATE DATABASE VetKlinikDB;
END
GO

USE VetKlinikDB;
GO

-- SQL Server yeniden başladığında IDENTITY değerlerinin +1000 sıçramasını engelle
ALTER DATABASE SCOPED CONFIGURATION SET IDENTITY_CACHE = OFF;
GO

-- Tekrar çalıştırılabilirlik için mevcut tabloları bağımlılık sırasına göre temizle
IF OBJECT_ID('dbo.Log_HizmetFiyat', 'U') IS NOT NULL DROP TABLE dbo.Log_HizmetFiyat;
IF OBJECT_ID('dbo.Randevular', 'U')      IS NOT NULL DROP TABLE dbo.Randevular;
IF OBJECT_ID('dbo.Hayvanlar', 'U')       IS NOT NULL DROP TABLE dbo.Hayvanlar;
IF OBJECT_ID('dbo.Hizmetler', 'U')       IS NOT NULL DROP TABLE dbo.Hizmetler;
IF OBJECT_ID('dbo.Sahipler', 'U')        IS NOT NULL DROP TABLE dbo.Sahipler;
GO

-- 1. Tablo: Sahipler (Evcil Hayvan Sahipleri)
CREATE TABLE dbo.Sahipler (
    sahip_id     INT IDENTITY(1,1) PRIMARY KEY,
    ad           NVARCHAR(50)  NOT NULL,
    soyad        NVARCHAR(50)  NOT NULL,
    telefon      NVARCHAR(20)  NOT NULL UNIQUE,
    email        NVARCHAR(100) NULL,
    adres        NVARCHAR(200) NULL,
    kayit_tarihi DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

-- 2. Tablo: Hayvanlar (Sahipler tablosuna FK ile bağlı)
CREATE TABLE dbo.Hayvanlar (
    hayvan_id  INT IDENTITY(1,1) PRIMARY KEY,
    sahip_id   INT          NOT NULL,
    hayvan_adi NVARCHAR(50) NOT NULL,
    tur        NVARCHAR(30) NOT NULL, -- Kedi, Köpek, Kuş, Tavşan vb.
    cins       NVARCHAR(50) NULL,
    yas        INT          NOT NULL CHECK (yas >= 0),
    cinsiyet   NVARCHAR(10) NOT NULL, -- Dişi / Erkek
    CONSTRAINT FK_Hayvanlar_Sahipler
        FOREIGN KEY (sahip_id) REFERENCES dbo.Sahipler(sahip_id)
);
GO

-- 3. Tablo: Hizmetler (Veteriner Muayene, Aşı, Operasyon vb.)
CREATE TABLE dbo.Hizmetler (
    hizmet_id  INT IDENTITY(1,1) PRIMARY KEY,
    hizmet_adi NVARCHAR(100) NOT NULL UNIQUE,
    kategori   NVARCHAR(50)  NOT NULL, -- Muayene, Aşı, Cerrahi, Bakım
    ucret      DECIMAL(10,2) NOT NULL CHECK (ucret >= 0),
    aciklama   NVARCHAR(250) NULL
);
GO

-- 4. Tablo: Randevular (Hayvanlar ve Hizmetler tablolarına FK ile bağlı)
CREATE TABLE dbo.Randevular (
    randevu_id     INT IDENTITY(1,1) PRIMARY KEY,
    hayvan_id      INT           NOT NULL,
    hizmet_id      INT           NOT NULL,
    randevu_tarihi DATETIME      NOT NULL,
    durum          NVARCHAR(20)  NOT NULL DEFAULT N'Planlandı', -- Planlandı, Tamamlandı, İptal
    toplam_ucret   DECIMAL(10,2) NOT NULL,
    notlar         NVARCHAR(250) NULL,
    CONSTRAINT FK_Randevular_Hayvanlar
        FOREIGN KEY (hayvan_id) REFERENCES dbo.Hayvanlar(hayvan_id),
    CONSTRAINT FK_Randevular_Hizmetler
        FOREIGN KEY (hizmet_id) REFERENCES dbo.Hizmetler(hizmet_id)
);
GO

-- 5. Tablo: Log_HizmetFiyat (Hizmetler tablosuna FK ile bağlı, Trigger doldurur)
CREATE TABLE dbo.Log_HizmetFiyat (
    log_id         INT IDENTITY(1,1) PRIMARY KEY,
    hizmet_id      INT           NOT NULL,
    eski_ucret     DECIMAL(10,2) NOT NULL,
    yeni_ucret     DECIMAL(10,2) NOT NULL,
    degisim_tarihi DATETIME      NOT NULL DEFAULT GETDATE(),
    islem_tipi     NVARCHAR(30)  NOT NULL DEFAULT N'Fiyat Güncelleme',
    CONSTRAINT FK_Log_HizmetFiyat_Hizmetler
        FOREIGN KEY (hizmet_id) REFERENCES dbo.Hizmetler(hizmet_id)
        ON DELETE CASCADE
);
GO

-- ============================================================================
-- Örnek Test Verileri
-- ============================================================================

INSERT INTO dbo.Sahipler (ad, soyad, telefon, email, adres) VALUES
(N'Ahmet',  N'Yılmaz',  N'05321112233', N'ahmet.yilmaz@example.com',  N'Burdur Merkez'),
(N'Zeynep', N'Kaya',    N'05332223344', N'zeynep.kaya@example.com',   N'Antalya Muratpaşa'),
(N'Mehmet', N'Demir',   N'05343334455', N'mehmet.demir@example.com',  N'Isparta Merkez'),
(N'Elif',   N'Şahin',   N'05354445566', N'elif.sahin@example.com',    N'Burdur Bucak'),
(N'Can',    N'Öztürk',  N'05365556677', N'can.ozturk@example.com',    N'Burdur Merkez');
GO

INSERT INTO dbo.Hayvanlar (sahip_id, hayvan_adi, tur, cins, yas, cinsiyet) VALUES
(1, N'Pamuk',  N'Kedi',   N'Van Kedisi',        3, N'Dişi'),
(1, N'Karabaş',N'Köpek',  N'Golden Retriever',  4, N'Erkek'),
(2, N'Boncuk', N'Kedi',   N'British Shorthair', 2, N'Dişi'),
(3, N'Paşa',   N'Köpek',  N'Alman Kurdu',       5, N'Erkek'),
(4, N'Limon',  N'Kuş',    N'Muhabbet Kuşu',     1, N'Erkek'),
(5, N'Mırnav', N'Kedi',   N'Tekir',             2, N'Dişi');
GO

INSERT INTO dbo.Hizmetler (hizmet_adi, kategori, ucret, aciklama) VALUES
(N'Genel Muayene',        N'Muayene',  600.00,  N'Temel fiziksel kontrol ve ateş ölçümü'),
(N'Karma Aşı',            N'Aşı',      850.00,  N'Yıllık karma koruyucu aşı uygulaması'),
(N'Kuduz Aşısı',          N'Aşı',      500.00,  N'Yasal zorunlu kuduz aşısı'),
(N'Kısırlaştırma',        N'Cerrahi',  3500.00, N'Anestezi ve operasyon dahil kısırlaştırma'),
(N'Diş Taşı Temizliği',   N'Bakım',    1400.00, N'Ultrasonik diş taşı temizliği'),
(N'İç-Dış Parazit',       N'Bakım',    450.00,  N'Parazit damla ve tablet uygulaması');
GO

INSERT INTO dbo.Randevular (hayvan_id, hizmet_id, randevu_tarihi, durum, toplam_ucret, notlar) VALUES
(1, 1, '2026-11-10 10:00:00', N'Tamamlandı', 600.00,  N'Sağlık durumu iyi'),
(1, 2, '2026-11-18 14:30:00', N'Tamamlandı', 850.00,  N'Yıllık karma aşı yapıldı'),
(2, 3, '2026-11-22 11:00:00', N'Tamamlandı', 500.00,  N'Kuduz aşısı kartına işlendi'),
(2, 5, '2026-12-01 15:00:00', N'Tamamlandı', 1400.00, N'Diş temizliği sorunsuz geçti'),
(3, 4, '2026-12-03 09:30:00', N'Tamamlandı', 3500.00, N'Operasyon başarılı, kontrol 1 hafta sonra'),
(4, 1, '2026-12-05 16:00:00', N'Tamamlandı', 600.00,  N'Rutin kontrol'),
(4, 6, '2026-12-10 13:00:00', N'Tamamlandı', 450.00,  N'Parazit uygulaması tamam'),
(5, 1, '2026-12-12 10:30:00', N'Tamamlandı', 600.00,  N'Tüy bakımı önerildi'),
(6, 2, '2026-12-15 11:30:00', N'Planlandı',  850.00,  N'İlk karma aşı randevusu'),
(1, 6, '2026-12-22 14:00:00', N'Planlandı',  450.00,  N'Parazit takibi');
GO
