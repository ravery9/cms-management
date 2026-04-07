using System.Windows;

namespace CmsManagementAuth;

public partial class RegistrationPage : Window
{
    public RegistrationPage()
    {
        InitializeComponent();
    }

    private void RegisterButton_Click(object sender, RoutedEventArgs e)
    {
        string fullName = FullNameTextBox.Text.Trim();
        string email = EmailTextBox.Text.Trim();
        string password = PasswordBox.Password.Trim();
        string confirmPassword = ConfirmPasswordBox.Password.Trim();

        if (string.IsNullOrWhiteSpace(fullName) ||
            string.IsNullOrWhiteSpace(email) ||
            string.IsNullOrWhiteSpace(password) ||
            string.IsNullOrWhiteSpace(confirmPassword))
        {
            MessageBox.Show("Заполните все поля.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        if (password != confirmPassword)
        {
            MessageBox.Show("Пароли не совпадают.", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        MessageBox.Show("Регистрация в разработке", "Информация", MessageBoxButton.OK, MessageBoxImage.Information);
    }

    private void OpenLoginButton_Click(object sender, RoutedEventArgs e)
    {
        LoginPage loginPage = new LoginPage();
        loginPage.Show();
        Close();
    }
}
