using Avalonia.Controls;
using Avalonia.Interactivity;
using Avalonia.Media;
using Microsoft.Data.SqlClient;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using VetKlinikAutomation.Data;
using VetKlinikAutomation.Models;

namespace VetKlinikAutomation;

public partial class MainWindow : Window
{
    private readonly DatabaseHelper _db;

    private int? _seciliSahipId;
    private int? _seciliHayvanId;
    private int? _seciliHizmetId;
    private int? _seciliRandevuId;

    private List<SahipModel> _sahiplerCache = new();
    private List<HayvanModel> _hayvanlarCache = new();
    private List<HizmetModel> _hizmetlerCache = new();

    public MainWindow() : this(null) { }

    public MainWindow(string? connectionString)
    {
        _db = new DatabaseHelper(connectionString);
        InitializeComponent();
        InitComboBoxes();
        RefreshAllData();
    }

    private void InitComboBoxes()
    {
        CmbHayvanTur.ItemsSource = new[] { "Kedi", "Köpek", "Kuş", "Tavşan", "Hamster", "Diğer" };
        CmbHayvanCinsiyet.ItemsSource = new[] { "Dişi", "Erkek" };
        CmbHizmetKategori.ItemsSource = new[] { "Muayene", "Aşı", "Cerrahi", "Bakım" };
        CmbRandevuDurum.ItemsSource = new[] { "Planlandı", "Tamamlandı", "İptal" };
        TxtRandevuTarih.Text = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
    }

    private void SetStatus(string message, bool isError = false)
    {
        TxtGlobalStatus.Foreground = isError ? Brushes.Crimson : Brushes.DarkGreen;
        TxtGlobalStatus.Text = message;
        BorderStatus.IsVisible = !string.IsNullOrWhiteSpace(message);
    }

    private void ClearStatus()
    {
        TxtGlobalStatus.Text = "";
        BorderStatus.IsVisible = false;
    }

    private static string FormatError(Exception ex, string? contextMessage = null)
    {
        if (ex is SqlException sqlEx)
        {
            // Trigger RAISERROR mesajı (yalnızca ilk Türkçe mesajı al, İngilizce sistem satırını gizle)
            if (sqlEx.Number == 50000 && sqlEx.Errors.Count > 0)
            {
                string msg = sqlEx.Errors[0].Message.Trim();
                if (msg.StartsWith("HATA:", StringComparison.OrdinalIgnoreCase))
                    msg = msg.Substring(5).Trim();
                return msg;
            }

            // UNIQUE kısıtı ihlali (aynı telefon veya aynı hizmet adı)
            if (sqlEx.Number is 2627 or 2601)
                return "Bu kayıt zaten mevcut. Aynı telefon numarası veya hizmet adı tekrar eklenemez.";

            // FOREIGN KEY veya CHECK kısıtı ihlali
            if (sqlEx.Number == 547)
            {
                if (sqlEx.Message.Contains("CHECK", StringComparison.OrdinalIgnoreCase))
                    return "Girilen değer geçersiz (yaş ve ücret 0'dan küçük olamaz).";

                return contextMessage ?? "Bu kayıt başka kayıtlarla ilişkili olduğu için işlem tamamlanamadı.";
            }

            return contextMessage ?? "Veritabanı işlemi sırasında bir hata oluştu.";
        }

        return contextMessage ?? "İşlem sırasında bir hata oluştu. Lütfen bilgileri kontrol edin.";
    }

    private void RefreshAllData()
    {
        try
        {
            LoadSahipler();
            LoadHayvanlar();
            LoadHizmetler();
            LoadRandevular();
            GridRaporlar.ItemsSource = _db.GetFiyatLoglari();
            ClearStatus();
        }
        catch (Exception ex)
        {
            SetStatus(FormatError(ex, "Veriler yüklenirken bir hata oluştu."), true);
        }
    }

    private void BtnRefreshAll_Click(object? sender, RoutedEventArgs e) => RefreshAllData();

    // ==================== 1. SAHİPLER ====================

    private void LoadSahipler()
    {
        _sahiplerCache = _db.GetSahipler();
        GridSahipler.ItemsSource = _sahiplerCache;
        CmbHayvanSahip.ItemsSource = _sahiplerCache;
    }

    private void BtnSahipListele_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            LoadSahipler();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Sahipler listelenemedi."), true); }
    }

    private void BtnSahipEkle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(TxtSahipAd.Text) || string.IsNullOrWhiteSpace(TxtSahipSoyad.Text) || string.IsNullOrWhiteSpace(TxtSahipTelefon.Text))
            {
                SetStatus("Ad, Soyad ve Telefon alanları zorunludur.", true);
                return;
            }
            _db.InsertSahip(TxtSahipAd.Text.Trim(), TxtSahipSoyad.Text.Trim(), TxtSahipTelefon.Text.Trim(),
                            TxtSahipEmail.Text?.Trim() ?? "", TxtSahipAdres.Text?.Trim() ?? "");
            LoadSahipler();
            TemizleSahip();
            SetStatus("Yeni sahip kaydı eklendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Sahip eklenemedi."), true); }
    }

    private void BtnSahipGuncelle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliSahipId == null) { SetStatus("Lütfen güncellenecek bir sahip seçin.", true); return; }
            _db.UpdateSahip(_seciliSahipId.Value, TxtSahipAd.Text?.Trim() ?? "", TxtSahipSoyad.Text?.Trim() ?? "",
                            TxtSahipTelefon.Text?.Trim() ?? "", TxtSahipEmail.Text?.Trim() ?? "", TxtSahipAdres.Text?.Trim() ?? "");
            LoadSahipler();
            LoadHayvanlar();
            SetStatus("Sahip kaydı güncellendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Sahip güncellenemedi."), true); }
    }

    private void BtnSahipSil_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliSahipId == null) { SetStatus("Lütfen silinecek bir sahip seçin.", true); return; }
            int id = _seciliSahipId.Value;
            _db.DeleteSahip(id);
            LoadSahipler();
            TemizleSahip();
            SetStatus("Sahip kaydı silindi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Bu sahibe bağlı hayvan kaydı bulunduğu için silinemez."), true); }
    }

    private void BtnSahipTemizle_Click(object? sender, RoutedEventArgs e)
    {
        TemizleSahip();
        ClearStatus();
    }

    private void TemizleSahip()
    {
        _seciliSahipId = null;
        TxtSeciliSahipId.Text = "Seçili ID: -";
        TxtSahipAd.Text = "";
        TxtSahipSoyad.Text = "";
        TxtSahipTelefon.Text = "";
        TxtSahipEmail.Text = "";
        TxtSahipAdres.Text = "";
    }

    private void GridSahipler_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (GridSahipler.SelectedItem is SahipModel s)
        {
            _seciliSahipId = s.SahipId;
            TxtSeciliSahipId.Text = $"Seçili ID: {s.SahipId}";
            TxtSahipAd.Text = s.Ad;
            TxtSahipSoyad.Text = s.Soyad;
            TxtSahipTelefon.Text = s.Telefon;
            TxtSahipEmail.Text = s.Email;
            TxtSahipAdres.Text = s.Adres;
        }
    }

    // ==================== 2. HAYVANLAR ====================

    private void LoadHayvanlar()
    {
        _hayvanlarCache = _db.GetHayvanlar();
        GridHayvanlar.ItemsSource = _hayvanlarCache;
        CmbRandevuHayvan.ItemsSource = _hayvanlarCache;
    }

    private void BtnHayvanListele_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            LoadHayvanlar();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hayvanlar listelenemedi."), true); }
    }

    private void BtnHayvanEkle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (CmbHayvanSahip.SelectedItem is not SahipModel sahip ||
                string.IsNullOrWhiteSpace(TxtHayvanAdi.Text) ||
                CmbHayvanTur.SelectedItem is not string tur ||
                CmbHayvanCinsiyet.SelectedItem is not string cinsiyet ||
                !int.TryParse(TxtHayvanYas.Text, out int yas))
            {
                SetStatus("Sahip, Hayvan Adı, Tür, Yaş (sayı) ve Cinsiyet alanlarını eksiksiz doldurun.", true);
                return;
            }
            _db.InsertHayvan(sahip.SahipId, TxtHayvanAdi.Text.Trim(), tur, TxtHayvanCins.Text?.Trim() ?? "", yas, cinsiyet);
            LoadHayvanlar();
            TemizleHayvan();
            SetStatus("Yeni hayvan kaydı eklendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hayvan eklenemedi."), true); }
    }

    private void BtnHayvanGuncelle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliHayvanId == null || CmbHayvanSahip.SelectedItem is not SahipModel sahip ||
                CmbHayvanTur.SelectedItem is not string tur || CmbHayvanCinsiyet.SelectedItem is not string cinsiyet ||
                !int.TryParse(TxtHayvanYas.Text, out int yas))
            {
                SetStatus("Lütfen tablodan bir hayvan seçip tüm zorunlu alanları doldurun.", true);
                return;
            }
            _db.UpdateHayvan(_seciliHayvanId.Value, sahip.SahipId, TxtHayvanAdi.Text?.Trim() ?? "", tur,
                             TxtHayvanCins.Text?.Trim() ?? "", yas, cinsiyet);
            LoadHayvanlar();
            LoadRandevular();
            SetStatus("Hayvan kaydı güncellendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hayvan güncellenemedi."), true); }
    }

    private void BtnHayvanSil_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliHayvanId == null) { SetStatus("Lütfen silinecek bir hayvan seçin.", true); return; }
            int id = _seciliHayvanId.Value;
            _db.DeleteHayvan(id);
            LoadHayvanlar();
            TemizleHayvan();
            SetStatus("Hayvan kaydı silindi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Bu hayvana ait randevu kaydı bulunduğu için silinemez."), true); }
    }

    private void BtnHayvanTemizle_Click(object? sender, RoutedEventArgs e)
    {
        TemizleHayvan();
        ClearStatus();
    }

    private void TemizleHayvan()
    {
        _seciliHayvanId = null;
        TxtSeciliHayvanId.Text = "Seçili ID: -";
        CmbHayvanSahip.SelectedItem = null;
        TxtHayvanAdi.Text = "";
        CmbHayvanTur.SelectedItem = null;
        TxtHayvanCins.Text = "";
        TxtHayvanYas.Text = "";
        CmbHayvanCinsiyet.SelectedItem = null;
    }

    private void GridHayvanlar_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (GridHayvanlar.SelectedItem is HayvanModel h)
        {
            _seciliHayvanId = h.HayvanId;
            TxtSeciliHayvanId.Text = $"Seçili ID: {h.HayvanId}";
            CmbHayvanSahip.SelectedItem = _sahiplerCache.FirstOrDefault(s => s.SahipId == h.SahipId);
            TxtHayvanAdi.Text = h.HayvanAdi;
            CmbHayvanTur.SelectedItem = h.Tur;
            TxtHayvanCins.Text = h.Cins;
            TxtHayvanYas.Text = h.Yas.ToString();
            CmbHayvanCinsiyet.SelectedItem = h.Cinsiyet;
        }
    }

    // ==================== 3. HİZMETLER ====================

    private void LoadHizmetler()
    {
        _hizmetlerCache = _db.GetHizmetler();
        GridHizmetler.ItemsSource = _hizmetlerCache;
        CmbRandevuHizmet.ItemsSource = _hizmetlerCache;
    }

    private void BtnHizmetListele_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            LoadHizmetler();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hizmetler listelenemedi."), true); }
    }

    private void BtnHizmetEkle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(TxtHizmetAdi.Text) || CmbHizmetKategori.SelectedItem is not string kategori ||
                !TryParseDecimal(TxtHizmetUcret.Text, out decimal ucret))
            {
                SetStatus("Hizmet Adı, Kategori ve geçerli Ücret girin.", true);
                return;
            }
            _db.InsertHizmet(TxtHizmetAdi.Text.Trim(), kategori, ucret, TxtHizmetAciklama.Text?.Trim() ?? "");
            LoadHizmetler();
            TemizleHizmet();
            SetStatus("Yeni hizmet eklendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hizmet eklenemedi."), true); }
    }

    private void BtnHizmetGuncelle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliHizmetId == null || CmbHizmetKategori.SelectedItem is not string kategori ||
                !TryParseDecimal(TxtHizmetUcret.Text, out decimal ucret))
            {
                SetStatus("Lütfen tablodan bir hizmet seçip geçerli değerler girin.", true);
                return;
            }
            _db.UpdateHizmet(_seciliHizmetId.Value, TxtHizmetAdi.Text?.Trim() ?? "", kategori, ucret, TxtHizmetAciklama.Text?.Trim() ?? "");
            LoadHizmetler();
            SetStatus("Hizmet güncellendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Hizmet güncellenemedi."), true); }
    }

    private void BtnHizmetSil_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliHizmetId == null) { SetStatus("Lütfen silinecek bir hizmet seçin.", true); return; }
            int id = _seciliHizmetId.Value;
            _db.DeleteHizmet(id);
            LoadHizmetler();
            TemizleHizmet();
            SetStatus("Hizmet silindi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Bu hizmet randevularda kullanıldığı için silinemez."), true); }
    }

    private void BtnHizmetTemizle_Click(object? sender, RoutedEventArgs e)
    {
        TemizleHizmet();
        ClearStatus();
    }

    private void TemizleHizmet()
    {
        _seciliHizmetId = null;
        TxtSeciliHizmetId.Text = "Seçili ID: -";
        TxtHizmetAdi.Text = "";
        CmbHizmetKategori.SelectedItem = null;
        TxtHizmetUcret.Text = "";
        TxtHizmetAciklama.Text = "";
    }

    private void GridHizmetler_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (GridHizmetler.SelectedItem is HizmetModel hz)
        {
            _seciliHizmetId = hz.HizmetId;
            TxtSeciliHizmetId.Text = $"Seçili ID: {hz.HizmetId}";
            TxtHizmetAdi.Text = hz.HizmetAdi;
            CmbHizmetKategori.SelectedItem = hz.Kategori;
            TxtHizmetUcret.Text = hz.Ucret.ToString(CultureInfo.InvariantCulture);
            TxtHizmetAciklama.Text = hz.Aciklama;
        }
    }

    // ==================== 4. RANDEVULAR ====================

    private void LoadRandevular()
    {
        GridRandevular.ItemsSource = _db.GetRandevular();
    }

    private void CmbRandevuHizmet_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (CmbRandevuHizmet.SelectedItem is HizmetModel hz && string.IsNullOrWhiteSpace(TxtRandevuUcret.Text))
        {
            TxtRandevuUcret.Text = hz.Ucret.ToString(CultureInfo.InvariantCulture);
        }
    }

    private void BtnRandevuListele_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            LoadRandevular();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Randevular listelenemedi."), true); }
    }

    private void BtnRandevuEkle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (CmbRandevuHayvan.SelectedItem is not HayvanModel hayvan ||
                CmbRandevuHizmet.SelectedItem is not HizmetModel hizmet ||
                CmbRandevuDurum.SelectedItem is not string durum ||
                !DateTime.TryParse(TxtRandevuTarih.Text, out DateTime tarih) ||
                !TryParseDecimal(TxtRandevuUcret.Text, out decimal ucret))
            {
                SetStatus("Hayvan, Hizmet, Tarih (yyyy-MM-dd HH:mm), Durum ve Ücret alanlarını kontrol edin.", true);
                return;
            }
            _db.InsertRandevu(hayvan.HayvanId, hizmet.HizmetId, tarih, durum, ucret, TxtRandevuNotlar.Text?.Trim() ?? "");
            LoadRandevular();
            TemizleRandevu();
            SetStatus("Yeni randevu eklendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Randevu eklenemedi."), true); }
    }

    private void BtnRandevuGuncelle_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliRandevuId == null || CmbRandevuHayvan.SelectedItem is not HayvanModel hayvan ||
                CmbRandevuHizmet.SelectedItem is not HizmetModel hizmet ||
                CmbRandevuDurum.SelectedItem is not string durum ||
                !DateTime.TryParse(TxtRandevuTarih.Text, out DateTime tarih) ||
                !TryParseDecimal(TxtRandevuUcret.Text, out decimal ucret))
            {
                SetStatus("Lütfen tablodan bir randevu seçip tüm alanları geçerli doldurun.", true);
                return;
            }
            _db.UpdateRandevu(_seciliRandevuId.Value, hayvan.HayvanId, hizmet.HizmetId, tarih, durum, ucret, TxtRandevuNotlar.Text?.Trim() ?? "");
            LoadRandevular();
            SetStatus("Randevu güncellendi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Randevu güncellenemedi."), true); }
    }

    private void BtnRandevuSil_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            if (_seciliRandevuId == null) { SetStatus("Lütfen silinecek bir randevu seçin.", true); return; }
            int id = _seciliRandevuId.Value;
            _db.DeleteRandevu(id);
            LoadRandevular();
            TemizleRandevu();
            SetStatus("Randevu silindi.");
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Randevu silinemedi."), true); }
    }

    private void BtnRandevuTemizle_Click(object? sender, RoutedEventArgs e)
    {
        TemizleRandevu();
        ClearStatus();
    }

    private void TemizleRandevu()
    {
        _seciliRandevuId = null;
        TxtSeciliRandevuId.Text = "Seçili ID: -";
        CmbRandevuHayvan.SelectedItem = null;
        CmbRandevuHizmet.SelectedItem = null;
        TxtRandevuTarih.Text = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
        CmbRandevuDurum.SelectedItem = null;
        TxtRandevuUcret.Text = "";
        TxtRandevuNotlar.Text = "";
    }

    private void GridRandevular_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (GridRandevular.SelectedItem is RandevuModel r)
        {
            _seciliRandevuId = r.RandevuId;
            TxtSeciliRandevuId.Text = $"Seçili ID: {r.RandevuId}";
            CmbRandevuHayvan.SelectedItem = _hayvanlarCache.FirstOrDefault(h => h.HayvanId == r.HayvanId);
            CmbRandevuHizmet.SelectedItem = _hizmetlerCache.FirstOrDefault(hz => hz.HizmetId == r.HizmetId);
            TxtRandevuTarih.Text = r.RandevuTarihi.ToString("yyyy-MM-dd HH:mm");
            CmbRandevuDurum.SelectedItem = r.Durum;
            TxtRandevuUcret.Text = r.ToplamUcret.ToString(CultureInfo.InvariantCulture);
            TxtRandevuNotlar.Text = r.Notlar;
        }
    }

    // ==================== 5. RAPORLAR VE LOGLAR ====================

    private void BtnRaporEnPahali_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            GridRaporlar.ItemsSource = _db.GetEnPahaliHizmet();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Rapor yüklenemedi."), true); }
    }

    private void BtnRaporEnCokSahip_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            GridRaporlar.ItemsSource = _db.GetEnCokRandevuAlanSahipler();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Rapor yüklenemedi."), true); }
    }

    private void BtnRaporHizmetGelir_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            GridRaporlar.ItemsSource = _db.GetHizmetGelirAnalizi();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Rapor yüklenemedi."), true); }
    }

    private void BtnRaporHayvanTur_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            GridRaporlar.ItemsSource = _db.GetHayvanTuruAnalizi();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Rapor yüklenemedi."), true); }
    }

    private void BtnRaporFiyatLog_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            GridRaporlar.ItemsSource = _db.GetFiyatLoglari();
            ClearStatus();
        }
        catch (Exception ex) { SetStatus(FormatError(ex, "Fiyat değişim logları yüklenemedi."), true); }
    }

    private void GridRaporlar_AutoGeneratingColumn(object? sender, DataGridAutoGeneratingColumnEventArgs e)
    {
        if (e.PropertyName is "Gosterim" or "AdSoyad")
        {
            e.Cancel = true;
            return;
        }

        e.Column.Header = e.PropertyName switch
        {
            "SahipId" => "Sahip",
            "SahipAdSoyad" => "Sahip Ad Soyad",
            "HizmetId" => "Hizmet",
            "HizmetAdi" => "Hizmet Adı",
            "LogId" => "Log",
            "EskiUcret" => "Eski Ücret",
            "YeniUcret" => "Yeni Ücret",
            "DegisimTarihi" => "Değişim Tarihi",
            "IslemTipi" => "İşlem Tipi",
            "Ucret" => "Ücret",
            "Aciklama" => "Açıklama",
            "ToplamRandevuSayisi" => "Toplam Randevu",
            "ToplamHarcama" => "Toplam Harcama",
            "KullanimSayisi" => "Kullanım Sayısı",
            "ToplamGelir" => "Toplam Gelir",
            "HayvanTuru" => "Hayvan Türü",
            "KayitliHayvanSayisi" => "Kayıtlı Hayvan",
            "ToplamRandevu" => "Toplam Randevu",
            _ => e.Column.Header
        };
    }

    private static bool TryParseDecimal(string? input, out decimal result)
    {
        if (string.IsNullOrWhiteSpace(input)) { result = 0; return false; }
        var normalized = input.Trim().Replace(',', '.');
        return decimal.TryParse(normalized, NumberStyles.Number, CultureInfo.InvariantCulture, out result);
    }
}
