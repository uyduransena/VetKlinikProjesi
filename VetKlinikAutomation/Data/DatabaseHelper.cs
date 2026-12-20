using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using Microsoft.Data.SqlClient;
using VetKlinikAutomation.Models;

namespace VetKlinikAutomation.Data;

/// <summary>
/// Tüm veritabanı işlemleri SADECE CommandType.StoredProcedure kullanılarak yapılır.
/// Hiçbir yerde düz SQL Query yazılmaz.
/// </summary>
public class DatabaseHelper
{
    private readonly string _connectionString;

    public DatabaseHelper(string? customConnectionString = null)
    {
        if (!string.IsNullOrWhiteSpace(customConnectionString))
        {
            _connectionString = customConnectionString;
            return;
        }

        string defaultKey = OperatingSystem.IsWindows() ? "VetKlinikLocalDB" : "VetKlinikDocker";
        _connectionString = ConfigurationManager.ConnectionStrings[defaultKey]?.ConnectionString
            ?? "Server=localhost,1433;Database=VetKlinikDB;User Id=sa;Password=VetKlinik2026!;TrustServerCertificate=True;";
    }

    public static string GetConfigConnectionString(string key)
    {
        return ConfigurationManager.ConnectionStrings[key]?.ConnectionString ?? "";
    }

    public void TestConnection()
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        {
            connection.Open();
        }
    }

    // ==================== 1. SAHİPLER CRUD (4 SP) ====================

    public List<SahipModel> GetSahipler()
    {
        var list = new List<SahipModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Sahipler_Select", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new SahipModel
                    {
                        SahipId = Convert.ToInt32(reader["sahip_id"]),
                        Ad = reader["ad"].ToString() ?? "",
                        Soyad = reader["soyad"].ToString() ?? "",
                        Telefon = reader["telefon"].ToString() ?? "",
                        Email = reader["email"] == DBNull.Value ? "" : reader["email"].ToString() ?? "",
                        Adres = reader["adres"] == DBNull.Value ? "" : reader["adres"].ToString() ?? "",
                        KayitTarihi = Convert.ToDateTime(reader["kayit_tarihi"])
                    });
                }
            }
        }
        return list;
    }

    public void InsertSahip(string ad, string soyad, string telefon, string email, string adres)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Sahipler_Insert", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@ad", ad);
            cmd.Parameters.AddWithValue("@soyad", soyad);
            cmd.Parameters.AddWithValue("@telefon", telefon);
            cmd.Parameters.AddWithValue("@email", string.IsNullOrWhiteSpace(email) ? DBNull.Value : email);
            cmd.Parameters.AddWithValue("@adres", string.IsNullOrWhiteSpace(adres) ? DBNull.Value : adres);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void UpdateSahip(int sahipId, string ad, string soyad, string telefon, string email, string adres)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Sahipler_Update", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@sahip_id", sahipId);
            cmd.Parameters.AddWithValue("@ad", ad);
            cmd.Parameters.AddWithValue("@soyad", soyad);
            cmd.Parameters.AddWithValue("@telefon", telefon);
            cmd.Parameters.AddWithValue("@email", string.IsNullOrWhiteSpace(email) ? DBNull.Value : email);
            cmd.Parameters.AddWithValue("@adres", string.IsNullOrWhiteSpace(adres) ? DBNull.Value : adres);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void DeleteSahip(int sahipId)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Sahipler_Delete", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@sahip_id", sahipId);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ==================== 2. HAYVANLAR CRUD (4 SP) ====================

    public List<HayvanModel> GetHayvanlar()
    {
        var list = new List<HayvanModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hayvanlar_Select", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new HayvanModel
                    {
                        HayvanId = Convert.ToInt32(reader["hayvan_id"]),
                        SahipId = Convert.ToInt32(reader["sahip_id"]),
                        SahipAdSoyad = reader["sahip_ad_soyad"].ToString() ?? "",
                        HayvanAdi = reader["hayvan_adi"].ToString() ?? "",
                        Tur = reader["tur"].ToString() ?? "",
                        Cins = reader["cins"] == DBNull.Value ? "" : reader["cins"].ToString() ?? "",
                        Yas = Convert.ToInt32(reader["yas"]),
                        Cinsiyet = reader["cinsiyet"].ToString() ?? ""
                    });
                }
            }
        }
        return list;
    }

    public void InsertHayvan(int sahipId, string hayvanAdi, string tur, string cins, int yas, string cinsiyet)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hayvanlar_Insert", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@sahip_id", sahipId);
            cmd.Parameters.AddWithValue("@hayvan_adi", hayvanAdi);
            cmd.Parameters.AddWithValue("@tur", tur);
            cmd.Parameters.AddWithValue("@cins", string.IsNullOrWhiteSpace(cins) ? DBNull.Value : cins);
            cmd.Parameters.AddWithValue("@yas", yas);
            cmd.Parameters.AddWithValue("@cinsiyet", cinsiyet);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void UpdateHayvan(int hayvanId, int sahipId, string hayvanAdi, string tur, string cins, int yas, string cinsiyet)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hayvanlar_Update", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hayvan_id", hayvanId);
            cmd.Parameters.AddWithValue("@sahip_id", sahipId);
            cmd.Parameters.AddWithValue("@hayvan_adi", hayvanAdi);
            cmd.Parameters.AddWithValue("@tur", tur);
            cmd.Parameters.AddWithValue("@cins", string.IsNullOrWhiteSpace(cins) ? DBNull.Value : cins);
            cmd.Parameters.AddWithValue("@yas", yas);
            cmd.Parameters.AddWithValue("@cinsiyet", cinsiyet);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void DeleteHayvan(int hayvanId)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hayvanlar_Delete", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hayvan_id", hayvanId);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ==================== 3. HİZMETLER CRUD (4 SP) ====================

    public List<HizmetModel> GetHizmetler()
    {
        var list = new List<HizmetModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hizmetler_Select", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new HizmetModel
                    {
                        HizmetId = Convert.ToInt32(reader["hizmet_id"]),
                        HizmetAdi = reader["hizmet_adi"].ToString() ?? "",
                        Kategori = reader["kategori"].ToString() ?? "",
                        Ucret = Convert.ToDecimal(reader["ucret"]),
                        Aciklama = reader["aciklama"] == DBNull.Value ? "" : reader["aciklama"].ToString() ?? ""
                    });
                }
            }
        }
        return list;
    }

    public void InsertHizmet(string hizmetAdi, string kategori, decimal ucret, string aciklama)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hizmetler_Insert", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hizmet_adi", hizmetAdi);
            cmd.Parameters.AddWithValue("@kategori", kategori);
            cmd.Parameters.AddWithValue("@ucret", ucret);
            cmd.Parameters.AddWithValue("@aciklama", string.IsNullOrWhiteSpace(aciklama) ? DBNull.Value : aciklama);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void UpdateHizmet(int hizmetId, string hizmetAdi, string kategori, decimal ucret, string aciklama)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hizmetler_Update", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hizmet_id", hizmetId);
            cmd.Parameters.AddWithValue("@hizmet_adi", hizmetAdi);
            cmd.Parameters.AddWithValue("@kategori", kategori);
            cmd.Parameters.AddWithValue("@ucret", ucret);
            cmd.Parameters.AddWithValue("@aciklama", string.IsNullOrWhiteSpace(aciklama) ? DBNull.Value : aciklama);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void DeleteHizmet(int hizmetId)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Hizmetler_Delete", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hizmet_id", hizmetId);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ==================== 4. RANDEVULAR CRUD (4 SP) ====================

    public List<RandevuModel> GetRandevular()
    {
        var list = new List<RandevuModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Randevular_Select", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new RandevuModel
                    {
                        RandevuId = Convert.ToInt32(reader["randevu_id"]),
                        HayvanId = Convert.ToInt32(reader["hayvan_id"]),
                        HayvanAdi = reader["hayvan_adi"].ToString() ?? "",
                        HayvanTuru = reader["hayvan_turu"].ToString() ?? "",
                        SahipAdSoyad = reader["sahip_ad_soyad"].ToString() ?? "",
                        HizmetId = Convert.ToInt32(reader["hizmet_id"]),
                        HizmetAdi = reader["hizmet_adi"].ToString() ?? "",
                        RandevuTarihi = Convert.ToDateTime(reader["randevu_tarihi"]),
                        Durum = reader["durum"].ToString() ?? "",
                        ToplamUcret = Convert.ToDecimal(reader["toplam_ucret"]),
                        Notlar = reader["notlar"] == DBNull.Value ? "" : reader["notlar"].ToString() ?? ""
                    });
                }
            }
        }
        return list;
    }

    public void InsertRandevu(int hayvanId, int hizmetId, DateTime tarih, string durum, decimal toplamUcret, string notlar)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Randevular_Insert", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@hayvan_id", hayvanId);
            cmd.Parameters.AddWithValue("@hizmet_id", hizmetId);
            cmd.Parameters.AddWithValue("@randevu_tarihi", tarih);
            cmd.Parameters.AddWithValue("@durum", durum);
            cmd.Parameters.AddWithValue("@toplam_ucret", toplamUcret);
            cmd.Parameters.AddWithValue("@notlar", string.IsNullOrWhiteSpace(notlar) ? DBNull.Value : notlar);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void UpdateRandevu(int randevuId, int hayvanId, int hizmetId, DateTime tarih, string durum, decimal toplamUcret, string notlar)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Randevular_Update", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@randevu_id", randevuId);
            cmd.Parameters.AddWithValue("@hayvan_id", hayvanId);
            cmd.Parameters.AddWithValue("@hizmet_id", hizmetId);
            cmd.Parameters.AddWithValue("@randevu_tarihi", tarih);
            cmd.Parameters.AddWithValue("@durum", durum);
            cmd.Parameters.AddWithValue("@toplam_ucret", toplamUcret);
            cmd.Parameters.AddWithValue("@notlar", string.IsNullOrWhiteSpace(notlar) ? DBNull.Value : notlar);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void DeleteRandevu(int randevuId)
    {
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Randevular_Delete", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@randevu_id", randevuId);
            connection.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ==================== 5. RAPORLAR VE LOGLAR (5 SP) ====================

    public List<LogHizmetFiyatModel> GetFiyatLoglari()
    {
        var list = new List<LogHizmetFiyatModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Log_HizmetFiyat_Select", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new LogHizmetFiyatModel
                    {
                        LogId = Convert.ToInt32(reader["log_id"]),
                        HizmetId = Convert.ToInt32(reader["hizmet_id"]),
                        HizmetAdi = reader["hizmet_adi"].ToString() ?? "",
                        EskiUcret = Convert.ToDecimal(reader["eski_ucret"]),
                        YeniUcret = Convert.ToDecimal(reader["yeni_ucret"]),
                        DegisimTarihi = Convert.ToDateTime(reader["degisim_tarihi"]),
                        IslemTipi = reader["islem_tipi"].ToString() ?? ""
                    });
                }
            }
        }
        return list;
    }

    public List<HizmetModel> GetEnPahaliHizmet()
    {
        var list = new List<HizmetModel>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Rapor_EnPahaliHizmet", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new HizmetModel
                    {
                        HizmetId = Convert.ToInt32(reader["hizmet_id"]),
                        HizmetAdi = reader["hizmet_adi"].ToString() ?? "",
                        Kategori = reader["kategori"].ToString() ?? "",
                        Ucret = Convert.ToDecimal(reader["ucret"]),
                        Aciklama = reader["aciklama"] == DBNull.Value ? "" : reader["aciklama"].ToString() ?? ""
                    });
                }
            }
        }
        return list;
    }

    public List<EnCokRandevuSahipRapor> GetEnCokRandevuAlanSahipler()
    {
        var list = new List<EnCokRandevuSahipRapor>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Rapor_EnCokRandevuAlanSahip", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new EnCokRandevuSahipRapor
                    {
                        SahipId = Convert.ToInt32(reader["sahip_id"]),
                        SahipAdSoyad = reader["sahip_ad_soyad"].ToString() ?? "",
                        Telefon = reader["telefon"].ToString() ?? "",
                        ToplamRandevuSayisi = Convert.ToInt32(reader["toplam_randevu_sayisi"]),
                        ToplamHarcama = Convert.ToDecimal(reader["toplam_harcama"])
                    });
                }
            }
        }
        return list;
    }

    public List<HizmetGelirRapor> GetHizmetGelirAnalizi()
    {
        var list = new List<HizmetGelirRapor>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Rapor_HizmetGelirAnalizi", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new HizmetGelirRapor
                    {
                        HizmetId = Convert.ToInt32(reader["hizmet_id"]),
                        HizmetAdi = reader["hizmet_adi"].ToString() ?? "",
                        Kategori = reader["kategori"].ToString() ?? "",
                        KullanimSayisi = Convert.ToInt32(reader["kullanim_sayisi"]),
                        ToplamGelir = Convert.ToDecimal(reader["toplam_gelir"])
                    });
                }
            }
        }
        return list;
    }

    public List<HayvanTuruRapor> GetHayvanTuruAnalizi()
    {
        var list = new List<HayvanTuruRapor>();
        using (SqlConnection connection = new SqlConnection(_connectionString))
        using (SqlCommand cmd = new SqlCommand("sp_Rapor_HayvanTuruAnalizi", connection))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            connection.Open();
            using (SqlDataReader reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                {
                    list.Add(new HayvanTuruRapor
                    {
                        HayvanTuru = reader["hayvan_turu"].ToString() ?? "",
                        KayitliHayvanSayisi = Convert.ToInt32(reader["kayitli_hayvan_sayisi"]),
                        ToplamRandevu = Convert.ToInt32(reader["toplam_randevu"]),
                        ToplamGelir = Convert.ToDecimal(reader["toplam_gelir"])
                    });
                }
            }
        }
        return list;
    }
}
