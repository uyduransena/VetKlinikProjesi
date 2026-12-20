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


-- ============================================================================
-- VTYS Final Projesi - Veteriner Kliniği Otomasyonu (VetKlinikDB)
-- 02: Non-Clustered Index'ler ve Trigger'lar
-- ============================================================================

USE VetKlinikDB;
GO

-- ============================================================================
-- 1. NON-CLUSTERED INDEX'LER (Sık aranan ve JOIN yapılan sütunlar için)
-- ============================================================================

IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Sahipler_Telefon' AND object_id = OBJECT_ID('dbo.Sahipler'))
    DROP INDEX IX_Sahipler_Telefon ON dbo.Sahipler;
CREATE NONCLUSTERED INDEX IX_Sahipler_Telefon
ON dbo.Sahipler (telefon);
GO

IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Hayvanlar_SahipId' AND object_id = OBJECT_ID('dbo.Hayvanlar'))
    DROP INDEX IX_Hayvanlar_SahipId ON dbo.Hayvanlar;
CREATE NONCLUSTERED INDEX IX_Hayvanlar_SahipId
ON dbo.Hayvanlar (sahip_id);
GO

IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Randevular_Tarih' AND object_id = OBJECT_ID('dbo.Randevular'))
    DROP INDEX IX_Randevular_Tarih ON dbo.Randevular;
CREATE NONCLUSTERED INDEX IX_Randevular_Tarih
ON dbo.Randevular (randevu_tarihi DESC);
GO

-- ============================================================================
-- 2. TRIGGER 1: Hizmet ücreti güncellendiğinde Log_HizmetFiyat tablosuna kayıt
-- ============================================================================

CREATE OR ALTER TRIGGER dbo.trg_Hizmetler_FiyatDegisimLog
ON dbo.Hizmetler
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(ucret)
    BEGIN
        INSERT INTO dbo.Log_HizmetFiyat (hizmet_id, eski_ucret, yeni_ucret, degisim_tarihi, islem_tipi)
        SELECT
            i.hizmet_id,
            d.ucret AS eski_ucret,
            i.ucret AS yeni_ucret,
            GETDATE(),
            N'Fiyat Güncelleme'
        FROM inserted i
        INNER JOIN deleted d ON i.hizmet_id = d.hizmet_id
        WHERE i.ucret <> d.ucret;
    END
END;
GO

-- ============================================================================
-- 3. TRIGGER 2: Randevu ücreti negatif girilirse ROLLBACK ile engelleme
-- ============================================================================

CREATE OR ALTER TRIGGER dbo.trg_Randevular_NegatifUcretEngelle
ON dbo.Randevular
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted WHERE toplam_ucret < 0)
    BEGIN
        RAISERROR(N'HATA: Randevu toplam ücreti 0''dan küçük (negatif) olamaz! İşlem geri alındı.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- İlk fiyat güncelleme log kaydı
UPDATE dbo.Hizmetler
SET ucret = 650.00
WHERE hizmet_adi = N'Genel Muayene';
GO


-- ============================================================================
-- VTYS Final Projesi - Veteriner Kliniği Otomasyonu (VetKlinikDB)
-- 03: View'lar (Tüm SELECT sorguları ve Özel Rapor Sorguları için)
-- ============================================================================

USE VetKlinikDB;
GO

-- 1. Sahipler Listesi View
CREATE OR ALTER VIEW dbo.vw_Sahipler_Listesi
AS
SELECT
    sahip_id,
    ad,
    soyad,
    telefon,
    email,
    adres,
    kayit_tarihi
FROM dbo.Sahipler;
GO

-- 2. Hayvanlar Detaylı Liste View (Sahipler ile INNER JOIN)
CREATE OR ALTER VIEW dbo.vw_Hayvanlar_Detay
AS
SELECT
    h.hayvan_id,
    h.sahip_id,
    s.ad + N' ' + s.soyad AS sahip_ad_soyad,
    h.hayvan_adi,
    h.tur,
    h.cins,
    h.yas,
    h.cinsiyet
FROM dbo.Hayvanlar h
INNER JOIN dbo.Sahipler s ON h.sahip_id = s.sahip_id;
GO

-- 3. Hizmetler Listesi View
CREATE OR ALTER VIEW dbo.vw_Hizmetler_Listesi
AS
SELECT
    hizmet_id,
    hizmet_adi,
    kategori,
    ucret,
    aciklama
FROM dbo.Hizmetler;
GO

-- 4. Randevular Detaylı Liste View (4 tablo INNER JOIN)
CREATE OR ALTER VIEW dbo.vw_Randevular_Detay
AS
SELECT
    r.randevu_id,
    r.hayvan_id,
    h.hayvan_adi,
    h.tur AS hayvan_turu,
    s.ad + N' ' + s.soyad AS sahip_ad_soyad,
    r.hizmet_id,
    hz.hizmet_adi,
    r.randevu_tarihi,
    r.durum,
    r.toplam_ucret,
    r.notlar
FROM dbo.Randevular r
INNER JOIN dbo.Hayvanlar h  ON r.hayvan_id = h.hayvan_id
INNER JOIN dbo.Sahipler  s  ON h.sahip_id  = s.sahip_id
INNER JOIN dbo.Hizmetler hz ON r.hizmet_id = hz.hizmet_id;
GO

-- 5. Fiyat Değişim Logları View
CREATE OR ALTER VIEW dbo.vw_Log_HizmetFiyat
AS
SELECT
    l.log_id,
    l.hizmet_id,
    hz.hizmet_adi,
    l.eski_ucret,
    l.yeni_ucret,
    l.degisim_tarihi,
    l.islem_tipi
FROM dbo.Log_HizmetFiyat l
INNER JOIN dbo.Hizmetler hz ON l.hizmet_id = hz.hizmet_id;
GO

-- ============================================================================
-- ÖZEL SORGULAR İÇİN VIEW'LAR
-- ============================================================================

-- Özel Sorgu 1 View: En Pahalı Veteriner Hizmeti
CREATE OR ALTER VIEW dbo.vw_EnPahaliHizmet
AS
SELECT TOP 1
    hizmet_id,
    hizmet_adi,
    kategori,
    ucret,
    aciklama
FROM dbo.Hizmetler
ORDER BY ucret DESC;
GO

-- Özel Sorgu 2 View: En Çok Randevu Alan Hayvan Sahipleri
CREATE OR ALTER VIEW dbo.vw_EnCokRandevuAlanSahip
AS
SELECT
    s.sahip_id,
    s.ad + N' ' + s.soyad AS sahip_ad_soyad,
    s.telefon,
    COUNT(r.randevu_id) AS toplam_randevu_sayisi,
    ISNULL(SUM(r.toplam_ucret), 0) AS toplam_harcama
FROM dbo.Sahipler s
INNER JOIN dbo.Hayvanlar  h ON s.sahip_id  = h.sahip_id
INNER JOIN dbo.Randevular r ON h.hayvan_id = r.hayvan_id
GROUP BY s.sahip_id, s.ad, s.soyad, s.telefon;
GO

-- Özel Sorgu 3 View: Hizmet Bazlı Talep ve Toplam Gelir Analizi
CREATE OR ALTER VIEW dbo.vw_HizmetGelirAnalizi
AS
SELECT
    hz.hizmet_id,
    hz.hizmet_adi,
    hz.kategori,
    COUNT(r.randevu_id) AS kullanim_sayisi,
    ISNULL(SUM(r.toplam_ucret), 0) AS toplam_gelir
FROM dbo.Hizmetler hz
LEFT JOIN dbo.Randevular r ON hz.hizmet_id = r.hizmet_id
GROUP BY hz.hizmet_id, hz.hizmet_adi, hz.kategori;
GO

-- Özel Sorgu 4 View: Hayvan Türüne Göre Randevu ve Gelir Dağılımı
CREATE OR ALTER VIEW dbo.vw_HayvanTuruAnalizi
AS
SELECT
    h.tur AS hayvan_turu,
    COUNT(DISTINCT h.hayvan_id) AS kayitli_hayvan_sayisi,
    COUNT(r.randevu_id) AS toplam_randevu,
    ISNULL(SUM(r.toplam_ucret), 0) AS toplam_gelir
FROM dbo.Hayvanlar h
LEFT JOIN dbo.Randevular r ON h.hayvan_id = r.hayvan_id
GROUP BY h.tur;
GO


-- ============================================================================
-- VTYS Final Projesi - Veteriner Kliniği Otomasyonu (VetKlinikDB)
-- 04: Stored Procedure'ler (Her ana tablo için 4 CRUD SP + Rapor SP'leri)
-- ============================================================================

USE VetKlinikDB;
GO

-- ============================================================================
-- 1. TABLO: SAHIPLER (4 CRUD Stored Procedure)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Sahipler_Insert
    @ad      NVARCHAR(50),
    @soyad   NVARCHAR(50),
    @telefon NVARCHAR(20),
    @email   NVARCHAR(100) = NULL,
    @adres   NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Sahipler (ad, soyad, telefon, email, adres)
    VALUES (@ad, @soyad, @telefon, @email, @adres);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Sahipler_Select
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_Sahipler_Listesi
    ORDER BY sahip_id DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Sahipler_Update
    @sahip_id INT,
    @ad       NVARCHAR(50),
    @soyad    NVARCHAR(50),
    @telefon  NVARCHAR(20),
    @email    NVARCHAR(100) = NULL,
    @adres    NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Sahipler
    SET ad = @ad,
        soyad = @soyad,
        telefon = @telefon,
        email = @email,
        adres = @adres
    WHERE sahip_id = @sahip_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Sahipler_Delete
    @sahip_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Sahipler
    WHERE sahip_id = @sahip_id;
END;
GO

-- ============================================================================
-- 2. TABLO: HAYVANLAR (4 CRUD Stored Procedure)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Hayvanlar_Insert
    @sahip_id   INT,
    @hayvan_adi NVARCHAR(50),
    @tur        NVARCHAR(30),
    @cins       NVARCHAR(50) = NULL,
    @yas        INT,
    @cinsiyet   NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Hayvanlar (sahip_id, hayvan_adi, tur, cins, yas, cinsiyet)
    VALUES (@sahip_id, @hayvan_adi, @tur, @cins, @yas, @cinsiyet);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hayvanlar_Select
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_Hayvanlar_Detay
    ORDER BY hayvan_id DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hayvanlar_Update
    @hayvan_id  INT,
    @sahip_id   INT,
    @hayvan_adi NVARCHAR(50),
    @tur        NVARCHAR(30),
    @cins       NVARCHAR(50) = NULL,
    @yas        INT,
    @cinsiyet   NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Hayvanlar
    SET sahip_id = @sahip_id,
        hayvan_adi = @hayvan_adi,
        tur = @tur,
        cins = @cins,
        yas = @yas,
        cinsiyet = @cinsiyet
    WHERE hayvan_id = @hayvan_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hayvanlar_Delete
    @hayvan_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Hayvanlar
    WHERE hayvan_id = @hayvan_id;
END;
GO

-- ============================================================================
-- 3. TABLO: HIZMETLER (4 CRUD Stored Procedure)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Hizmetler_Insert
    @hizmet_adi NVARCHAR(100),
    @kategori   NVARCHAR(50),
    @ucret      DECIMAL(10,2),
    @aciklama   NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Hizmetler (hizmet_adi, kategori, ucret, aciklama)
    VALUES (@hizmet_adi, @kategori, @ucret, @aciklama);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hizmetler_Select
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_Hizmetler_Listesi
    ORDER BY hizmet_id DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hizmetler_Update
    @hizmet_id  INT,
    @hizmet_adi NVARCHAR(100),
    @kategori   NVARCHAR(50),
    @ucret      DECIMAL(10,2),
    @aciklama   NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Hizmetler
    SET hizmet_adi = @hizmet_adi,
        kategori = @kategori,
        ucret = @ucret,
        aciklama = @aciklama
    WHERE hizmet_id = @hizmet_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Hizmetler_Delete
    @hizmet_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Hizmetler
    WHERE hizmet_id = @hizmet_id;
END;
GO

-- ============================================================================
-- 4. TABLO: RANDEVULAR (4 CRUD Stored Procedure)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Randevular_Insert
    @hayvan_id      INT,
    @hizmet_id      INT,
    @randevu_tarihi DATETIME,
    @durum          NVARCHAR(20),
    @toplam_ucret   DECIMAL(10,2),
    @notlar         NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Randevular (hayvan_id, hizmet_id, randevu_tarihi, durum, toplam_ucret, notlar)
    VALUES (@hayvan_id, @hizmet_id, @randevu_tarihi, @durum, @toplam_ucret, @notlar);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Randevular_Select
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_Randevular_Detay
    ORDER BY randevu_tarihi DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Randevular_Update
    @randevu_id     INT,
    @hayvan_id      INT,
    @hizmet_id      INT,
    @randevu_tarihi DATETIME,
    @durum          NVARCHAR(20),
    @toplam_ucret   DECIMAL(10,2),
    @notlar         NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Randevular
    SET hayvan_id = @hayvan_id,
        hizmet_id = @hizmet_id,
        randevu_tarihi = @randevu_tarihi,
        durum = @durum,
        toplam_ucret = @toplam_ucret,
        notlar = @notlar
    WHERE randevu_id = @randevu_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Randevular_Delete
    @randevu_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Randevular
    WHERE randevu_id = @randevu_id;
END;
GO

-- ============================================================================
-- 5. TABLO: LOG_HIZMETFIYAT (4 CRUD Stored Procedure)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Log_HizmetFiyat_Insert
    @hizmet_id  INT,
    @eski_ucret DECIMAL(10,2),
    @yeni_ucret DECIMAL(10,2),
    @islem_tipi NVARCHAR(30) = N'Fiyat Güncelleme'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Log_HizmetFiyat (hizmet_id, eski_ucret, yeni_ucret, degisim_tarihi, islem_tipi)
    VALUES (@hizmet_id, @eski_ucret, @yeni_ucret, GETDATE(), @islem_tipi);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Log_HizmetFiyat_Select
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_Log_HizmetFiyat
    ORDER BY degisim_tarihi DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Log_HizmetFiyat_Update
    @log_id     INT,
    @hizmet_id  INT,
    @eski_ucret DECIMAL(10,2),
    @yeni_ucret DECIMAL(10,2),
    @islem_tipi NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Log_HizmetFiyat
    SET hizmet_id = @hizmet_id,
        eski_ucret = @eski_ucret,
        yeni_ucret = @yeni_ucret,
        islem_tipi = @islem_tipi
    WHERE log_id = @log_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Log_HizmetFiyat_Delete
    @log_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Log_HizmetFiyat
    WHERE log_id = @log_id;
END;
GO

-- ============================================================================
-- 6. ÖZEL RAPOR SORGULARI İÇİN STORED PROCEDURE'LER
-- (C# tarafında Query yazmadan CommandType.StoredProcedure ile çağırmak için)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_EnPahaliHizmet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_EnPahaliHizmet;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_EnCokRandevuAlanSahip
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_EnCokRandevuAlanSahip
    ORDER BY toplam_randevu_sayisi DESC, toplam_harcama DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_HizmetGelirAnalizi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_HizmetGelirAnalizi
    ORDER BY toplam_gelir DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Rapor_HayvanTuruAnalizi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vw_HayvanTuruAnalizi
    ORDER BY toplam_randevu DESC;
END;
GO
