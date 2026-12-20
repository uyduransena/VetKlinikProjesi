using System;

namespace VetKlinikAutomation.Models;

public class SahipModel
{
    public int SahipId { get; set; }
    public string Ad { get; set; } = "";
    public string Soyad { get; set; } = "";
    public string Telefon { get; set; } = "";
    public string Email { get; set; } = "";
    public string Adres { get; set; } = "";
    public DateTime KayitTarihi { get; set; }

    public string AdSoyad => $"{Ad} {Soyad}";
    public override string ToString() => AdSoyad;
}

public class HayvanModel
{
    public int HayvanId { get; set; }
    public int SahipId { get; set; }
    public string SahipAdSoyad { get; set; } = "";
    public string HayvanAdi { get; set; } = "";
    public string Tur { get; set; } = "";
    public string Cins { get; set; } = "";
    public int Yas { get; set; }
    public string Cinsiyet { get; set; } = "";

    public string Gosterim => $"{HayvanAdi} ({Tur} - {SahipAdSoyad})";
    public override string ToString() => Gosterim;
}

public class HizmetModel
{
    public int HizmetId { get; set; }
    public string HizmetAdi { get; set; } = "";
    public string Kategori { get; set; } = "";
    public decimal Ucret { get; set; }
    public string Aciklama { get; set; } = "";

    public string Gosterim => $"{HizmetAdi} ({Ucret:N2} TL)";
    public override string ToString() => Gosterim;
}

public class RandevuModel
{
    public int RandevuId { get; set; }
    public int HayvanId { get; set; }
    public string HayvanAdi { get; set; } = "";
    public string HayvanTuru { get; set; } = "";
    public string SahipAdSoyad { get; set; } = "";
    public int HizmetId { get; set; }
    public string HizmetAdi { get; set; } = "";
    public DateTime RandevuTarihi { get; set; }
    public string Durum { get; set; } = "";
    public decimal ToplamUcret { get; set; }
    public string Notlar { get; set; } = "";
}

public class LogHizmetFiyatModel
{
    public int LogId { get; set; }
    public int HizmetId { get; set; }
    public string HizmetAdi { get; set; } = "";
    public decimal EskiUcret { get; set; }
    public decimal YeniUcret { get; set; }
    public DateTime DegisimTarihi { get; set; }
    public string IslemTipi { get; set; } = "";
}

public class EnCokRandevuSahipRapor
{
    public int SahipId { get; set; }
    public string SahipAdSoyad { get; set; } = "";
    public string Telefon { get; set; } = "";
    public int ToplamRandevuSayisi { get; set; }
    public decimal ToplamHarcama { get; set; }
}

public class HizmetGelirRapor
{
    public int HizmetId { get; set; }
    public string HizmetAdi { get; set; } = "";
    public string Kategori { get; set; } = "";
    public int KullanimSayisi { get; set; }
    public decimal ToplamGelir { get; set; }
}

public class HayvanTuruRapor
{
    public string HayvanTuru { get; set; } = "";
    public int KayitliHayvanSayisi { get; set; }
    public int ToplamRandevu { get; set; }
    public decimal ToplamGelir { get; set; }
}
