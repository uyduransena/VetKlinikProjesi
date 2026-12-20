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
