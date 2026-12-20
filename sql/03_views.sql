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
