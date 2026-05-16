using MyFridgeAPI.Models;
using MyFridgeAPI.Repositories;
using System.Data.SqlClient;

public class FridgeJoinRequestRepository
{
    private readonly string _connectionString;

    public FridgeJoinRequestRepository(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("MyFridgeDB");
    }

    // Send Request
    public void SendRequest(int fridgeId, int userId)
    {
        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            conn.Open();

            string query = @"INSERT INTO FridgeJoinRequests (Fridge_Id, U_Id, Status)
                             VALUES (@fridgeId, @userId, 'Pending')";

            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@fridgeId", fridgeId);
                cmd.Parameters.AddWithValue("@userId", userId);
                cmd.ExecuteNonQuery();
            }
        }
    }

    // Get Pending Requests
    public List<FridgeJoinRequest> GetRequests(int fridgeId)
    {
        var list = new List<FridgeJoinRequest>();

        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            conn.Open();

            string query = @"SELECT * FROM FridgeJoinRequests
                             WHERE Fridge_Id=@fridgeId AND Status='Pending'";

            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@fridgeId", fridgeId);

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new FridgeJoinRequest
                        {
                            Request_Id = (int)reader["Request_Id"],
                            Fridge_Id = (int)reader["Fridge_Id"],
                            U_Id = (int)reader["U_Id"],
                            Status = reader["Status"].ToString()
                        });
                    }
                }
            }
        }

        return list;
    }

    // Handle Request
    public void HandleRequest(int requestId, string action, FridgeUsersRepository userRepo)
    {
        using (SqlConnection conn = new SqlConnection(_connectionString))
        {
            conn.Open();

            // Get request data
            string getQuery = "SELECT * FROM FridgeJoinRequests WHERE Request_Id=@id";

            int fridgeId = 0, userId = 0;

            using (SqlCommand cmd = new SqlCommand(getQuery, conn))
            {
                cmd.Parameters.AddWithValue("@id", requestId);

                using (var reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        fridgeId = (int)reader["Fridge_Id"];
                        userId = (int)reader["U_Id"];
                    }
                }
            }

            // Update status
            string status = action == "accept" ? "Accepted" : "Rejected";

            string updateQuery = @"UPDATE FridgeJoinRequests 
                                   SET Status=@status 
                                   WHERE Request_Id=@id";

            using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
            {
                cmd.Parameters.AddWithValue("@status", status);
                cmd.Parameters.AddWithValue("@id", requestId);
                cmd.ExecuteNonQuery();
            }

            // If accepted → add to FridgeUsers
            if (action == "accept")
            {
                userRepo.Add(new FridgeUser
                {
                    Fridge_Id = fridgeId,
                    U_Id = userId,
                    Role = "Member"
                });
            }
        }
    }
}