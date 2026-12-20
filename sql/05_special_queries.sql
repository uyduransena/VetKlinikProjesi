-- ============================================================================
-- VTYS Final Projesi - Veteriner Kliniği Otomasyonu (VetKlinikDB)
-- 05: Özel Sorgular (Analiz Sorguları)
-- ============================================================================

USE VetKlinikDB;
GO

-- 1. En pahalı veteriner hizmeti
SELECT TOP 1
    hizmet_id,
    hizmet_adi,
    kategori,
    ucret
FROM dbo.Hizmetler
ORDER BY ucret DESC;

-- 2. En çok randevu alan (en sadık) hayvan sahibi ve toplam harcaması
SELECT TOP 1
    s.sahip_id,
    s.ad + N' ' + s.soyad AS sahip_ad_soyad,
    COUNT(r.randevu_id) AS toplam_randevu_sayisi,
    SUM(r.toplam_ucret) AS toplam_harcama
FROM dbo.Sahipler s
INNER JOIN dbo.Hayvanlar  h ON s.sahip_id  = h.sahip_id
INNER JOIN dbo.Randevular r ON h.hayvan_id = r.hayvan_id
GROUP BY s.sahip_id, s.ad, s.soyad
ORDER BY toplam_randevu_sayisi DESC, toplam_harcama DESC;

-- 3. En çok gelir getiren hizmetler sıralaması
SELECT
    hz.hizmet_adi,
    hz.kategori,
    COUNT(r.randevu_id) AS kullanim_sayisi,
    ISNULL(SUM(r.toplam_ucret), 0) AS toplam_gelir
FROM dbo.Hizmetler hz
LEFT JOIN dbo.Randevular r ON hz.hizmet_id = r.hizmet_id
GROUP BY hz.hizmet_adi, hz.kategori
ORDER BY toplam_gelir DESC;

-- 4. Hayvan türüne göre randevu ve gelir dağılımı
SELECT
    h.tur AS hayvan_turu,
    COUNT(DISTINCT h.hayvan_id) AS kayitli_hayvan_sayisi,
    COUNT(r.randevu_id) AS toplam_randevu,
    ISNULL(SUM(r.toplam_ucret), 0) AS toplam_gelir
FROM dbo.Hayvanlar h
LEFT JOIN dbo.Randevular r ON h.hayvan_id = r.hayvan_id
GROUP BY h.tur
ORDER BY toplam_randevu DESC;
GO
