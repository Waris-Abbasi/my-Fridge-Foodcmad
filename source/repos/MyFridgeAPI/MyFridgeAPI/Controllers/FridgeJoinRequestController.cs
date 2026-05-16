using Microsoft.AspNetCore.Mvc;
using MyFridgeAPI.Repositories;

[Route("api/[controller]")]
[ApiController]
public class FridgeJoinRequestController : ControllerBase
{
    private readonly FridgeJoinRequestRepository _repo;
    private readonly FridgeUsersRepository _userRepo;

    public FridgeJoinRequestController(
        FridgeJoinRequestRepository repo,
        FridgeUsersRepository userRepo)
    {
        _repo = repo;
        _userRepo = userRepo;
    }

    [HttpPost("send")]
    public IActionResult Send(int fridgeId, int userId)
    {
        _repo.SendRequest(fridgeId, userId);
        return Ok("Request Sent");
    }

    [HttpGet("get/{fridgeId}")]
    public IActionResult Get(int fridgeId)
    {
        return Ok(_repo.GetRequests(fridgeId));
    }

    [HttpPost("handle")]
    public IActionResult Handle(int requestId, string action)
    {
        _repo.HandleRequest(requestId, action, _userRepo);
        return Ok("Updated");
    }
}