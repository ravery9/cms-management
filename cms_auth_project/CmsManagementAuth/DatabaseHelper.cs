using MySql.Data.MySqlClient;

namespace CmsManagementAuth;

public static class DatabaseHelper
{
    public static bool TryLogin(string email, string password, out string roleName)
    {
        roleName = string.Empty;

        string query = @"
            SELECT r.name
            FROM users u
            INNER JOIN roles r ON u.role_id = r.id
            WHERE u.email = @email AND u.password_hash = @password AND u.is_active = 1
            LIMIT 1;";

        using var connection = new MySqlConnection(DbSettings.ConnectionString);
        connection.Open();

        using var command = new MySqlCommand(query, connection);
        command.Parameters.AddWithValue("@email", email);
        command.Parameters.AddWithValue("@password", password);

        object result = command.ExecuteScalar();

        if (result == null)
        {
            return false;
        }

        roleName = result.ToString();
        return true;
    }
}
