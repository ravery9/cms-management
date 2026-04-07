using System;
using System.Windows;

namespace CmsManagementAuth;

public partial class LoginPage : Window
{
    public LoginPage()
    {
        InitializeComponent();
    }

    private void LoginButton_Click(object sender, RoutedEventArgs e)
    {
        string email = EmailTextBox.Text.Trim();
        string password = PasswordBox.Password.Trim();

        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
        {
            MessageBox.Show("Введите email и пароль.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        try
        {
            bool loginSuccess = DatabaseHelper.TryLogin(email, password, out string roleName);

            if (loginSuccess)
            {
                MessageBox.Show($"Вход выполнен успешно. Роль: {roleName}", "Успех", MessageBoxButton.OK, MessageBoxImage.Information);
            }
            else
            {
                MessageBox.Show("Неверный email или пароль.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show("Не удалось подключиться к базе данных.\n\n" + ex.Message,
                "Ошибка подключения",
                MessageBoxButton.OK,
                MessageBoxImage.Error);
        }
    }

    private void OpenRegistrationButton_Click(object sender, RoutedEventArgs e)
    {
        RegistrationPage registrationPage = new();
        registrationPage.Show();
        Close();
    }
}
