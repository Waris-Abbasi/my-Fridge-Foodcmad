using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using MyFridgeAPI.Models;

namespace MyFridgeAPI.Repositories
{
    public class NotificationsRepository
    {
        private readonly string _connectionString;

        public NotificationsRepository(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("MyFridgeDB");
        }

        // ================= GET BY USER =================
        public List<Notification> GetByUser(int userId, int fridgeId)
        {
            var list = new List<Notification>();

            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();

                string query = @"
                    SELECT * FROM Notifications
                    WHERE U_Id = @uid AND Fridge_Id = @fridgeId
                    ORDER BY Created_At DESC";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@uid", SqlDbType.Int).Value = userId;
                    cmd.Parameters.Add("@fridgeId", SqlDbType.Int).Value = fridgeId;

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            list.Add(new Notification
                            {
                                Notification_Id = Convert.ToInt32(reader["Notification_Id"]),
                                U_Id = Convert.ToInt32(reader["U_Id"]),
                                Fridge_Id = reader["Fridge_Id"] == DBNull.Value ? null : Convert.ToInt32(reader["Fridge_Id"]),
                                Item_Id = reader["Item_Id"] == DBNull.Value ? null : Convert.ToInt32(reader["Item_Id"]),
                                Recipe_Id = reader["Recipe_Id"] == DBNull.Value ? null : Convert.ToInt32(reader["Recipe_Id"]),
                                Type = reader["Type"]?.ToString(),
                                Message = reader["Message"]?.ToString(),
                                Is_Read = Convert.ToBoolean(reader["Is_Read"]),
                                Created_At = Convert.ToDateTime(reader["Created_At"]),

                                Sender_UserId = reader["Sender_UserId"] == DBNull.Value
                                    ? null
                                    : Convert.ToInt32(reader["Sender_UserId"]),

                                Extra_Data = reader["Extra_Data"]?.ToString()
                            });
                        }
                    }
                }
            }

            return list;
        }

        // ================= ADD NOTIFICATION =================
        public void Add(Notification n)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();

                // 1. DUPLICATE CHECK (Taki bar bar notifications na jayein)
                string checkQuery = @"
            SELECT COUNT(*) FROM Notifications
            WHERE U_Id=@uid
            AND Type=@type
            AND ISNULL(Item_Id, 0) = ISNULL(@item, 0)
            AND ISNULL(Recipe_Id, 0) = ISNULL(@recipe, 0)
            AND Is_Read=0";

                using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                {
                    checkCmd.Parameters.AddWithValue("@uid", n.U_Id);
                    checkCmd.Parameters.AddWithValue("@type", n.Type ?? "");
                    checkCmd.Parameters.AddWithValue("@item", (object?)n.Item_Id ?? 0);
                    checkCmd.Parameters.AddWithValue("@recipe", (object?)n.Recipe_Id ?? 0);

                    if ((int)checkCmd.ExecuteScalar() > 0) return;
                }

                // 2. THE FIX: Explicitly mapping Sender_UserId and Extra_Data
                string insertQuery = @"
            INSERT INTO Notifications
            (U_Id, Fridge_Id, Item_Id, Recipe_Id, Type, Message, Is_Read, Created_At, Sender_UserId, Extra_Data)
            VALUES
            (@uid, @fridgeId, @item, @recipe, @type, @msg, @read, @created, @sender, @extra)";

                using (SqlCommand cmd = new SqlCommand(insertQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@uid", n.U_Id);
                    cmd.Parameters.AddWithValue("@fridgeId", (object?)n.Fridge_Id ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@item", (object?)n.Item_Id ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@recipe", (object?)n.Recipe_Id ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@type", n.Type ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@msg", n.Message ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@read", n.Is_Read);
                    cmd.Parameters.AddWithValue("@created", n.Created_At == default ? DateTime.Now : n.Created_At);

                    // Yahan check karein ke n.Sender_UserId null toh nahi aa raha?
                    cmd.Parameters.AddWithValue("@sender", (object?)n.Sender_UserId ?? DBNull.Value);

                    // Yahan check karein ke n.Extra_Data string null toh nahi?
                    cmd.Parameters.AddWithValue("@extra", (object?)n.Extra_Data ?? DBNull.Value);

                    cmd.ExecuteNonQuery();
                }
            }
        }

        // ================= MARK AS READ =================
        public void MarkAsRead(int notificationId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();

                string query = @"UPDATE Notifications SET Is_Read = 1 WHERE Notification_Id = @id";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@id", SqlDbType.Int).Value = notificationId;
                    cmd.ExecuteNonQuery();
                }
            }
        }

        // ================= DELETE =================
        public void Delete(int notificationId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();

                string query = @"DELETE FROM Notifications WHERE Notification_Id = @id";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@id", SqlDbType.Int).Value = notificationId;
                    cmd.ExecuteNonQuery();
                }
            }
        }

        // ================= EXISTS =================
        public bool Exists(int userId, int? itemId, string type, int? fridgeId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();

                string query = @"
                    SELECT COUNT(*) FROM Notifications
                    WHERE U_Id=@uid
                    AND Fridge_Id=@fridgeId
                    AND ISNULL(Item_Id,0)=ISNULL(@item,0)
                    AND Type=@type
                    AND Is_Read=0";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@uid", SqlDbType.Int).Value = userId;
                    cmd.Parameters.Add("@fridgeId", SqlDbType.Int).Value = (object?)fridgeId ?? DBNull.Value;
                    cmd.Parameters.Add("@item", SqlDbType.Int).Value = (object?)itemId ?? DBNull.Value;
                    cmd.Parameters.Add("@type", SqlDbType.NVarChar).Value = type;

                    int count = (int)cmd.ExecuteScalar();
                    return count > 0;
                }
            }
        }
    }
}