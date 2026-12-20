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
