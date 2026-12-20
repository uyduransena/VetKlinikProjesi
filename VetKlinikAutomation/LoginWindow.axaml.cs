using Avalonia.Controls;
using Avalonia.Interactivity;
using Avalonia.Media;
using System;
using System.Collections.Generic;
using VetKlinikAutomation.Data;

namespace VetKlinikAutomation;

public partial class LoginWindow : Window
{
    private sealed record ConnectionProfile(string Name, string ConfigKey);

    private readonly List<ConnectionProfile> _profiles = new()
    {
        new ConnectionProfile("Windows — SQL Server LocalDB ((localdb)\\MSSQLLocalDB)", "VetKlinikLocalDB"),
        new ConnectionProfile("Windows — SQL Server Express (.\\SQLEXPRESS)", "VetKlinikWindows"),
        new ConnectionProfile("Windows — Varsayılan SQL Server (localhost)", "VetKlinikWindowsLocal"),
        new ConnectionProfile("macOS / Docker — SQL Server (localhost,1433)", "VetKlinikDocker")
    };

    public LoginWindow()
    {
        InitializeComponent();
        CmbProfile.ItemsSource = _profiles;
        CmbProfile.DisplayMemberBinding = new Avalonia.Data.Binding(nameof(ConnectionProfile.Name));
        CmbProfile.SelectedIndex = OperatingSystem.IsWindows() ? 0 : 3;
    }

    private void CmbProfile_SelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (CmbProfile.SelectedItem is ConnectionProfile profile)
        {
            TxtConnectionString.Text = DatabaseHelper.GetConfigConnectionString(profile.ConfigKey);
        }
    }

    private void BtnConnect_Click(object? sender, RoutedEventArgs e)
    {
        try
        {
            string connStr = TxtConnectionString.Text?.Trim() ?? "";
            var db = new DatabaseHelper(connStr);
            db.TestConnection();

            TxtStatus.Foreground = Brushes.DarkGreen;
            TxtStatus.Text = "Veritabanı bağlantısı başarılı! Ana panel açılıyor...";

            var mainWindow = new MainWindow(connStr);
            mainWindow.Show();
            this.Close();
        }
        catch (Exception ex)
        {
            TxtStatus.Foreground = Brushes.Crimson;
            TxtStatus.Text = "Bağlantı hatası: " + ex.Message;
        }
    }
}
