public class Notification
{
    public int Notification_Id { get; set; }
    public int U_Id { get; set; }
    public int? Item_Id { get; set; }
    public int? Recipe_Id { get; set; }   //  NEW
    public string Type { get; set; }      //  "expiry", "low", "recipe"
    public string Message { get; set; }
    public bool Is_Read { get; set; } = false;
    public DateTime Created_At { get; set; } = DateTime.Now;
}