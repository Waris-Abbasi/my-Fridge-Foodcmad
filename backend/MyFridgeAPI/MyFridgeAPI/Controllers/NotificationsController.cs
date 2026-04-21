using Microsoft.AspNetCore.Mvc;
using MyFridgeAPI.Models;
using MyFridgeAPI.Repositories;
using System;
using System.Collections.Generic;

namespace MyFridgeAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class NotificationsController : ControllerBase
    {
        private readonly NotificationsRepository _repo;
        private readonly ItemsRepository _itemRepo;
        private readonly FridgeUsersRepository _fridgeUsersRepo;

        public NotificationsController(
            NotificationsRepository repo,
            ItemsRepository itemRepo,
            FridgeUsersRepository fridgeUsersRepo)
        {
            _repo = repo;
            _itemRepo = itemRepo;
            _fridgeUsersRepo = fridgeUsersRepo;
        }

        // ================= GET USER NOTIFICATIONS =================
        [HttpGet("user/{userId}")]
        public ActionResult<List<Notification>> GetByUser(int userId)
        {
            return _repo.GetByUser(userId);
        }

        // ================= ADD MANUAL =================
        [HttpPost]
        public IActionResult Add([FromBody] Notification n)
        {
            _repo.Add(n);
            return Ok("Notification added");
        }

        // ================= MARK AS READ =================
        [HttpPut("read/{id}")]
        public IActionResult MarkAsRead(int id)
        {
            _repo.MarkAsRead(id);
            return Ok("Marked as read");
        }

        // ================= DELETE =================
        [HttpDelete("{id}")]
        public IActionResult Delete(int id)
        {
            _repo.Delete(id);
            return Ok("Deleted");
        }

        // ================= EXPIRY CHECK =================
        [HttpPost("check-expiry")]
        public IActionResult CheckExpiry()
        {
            var items = _itemRepo.GetAllItems();

            foreach (var item in items)
            {
                if (item.Expiry_Date <= DateTime.Now.AddDays(2))
                {
                    var users = _fridgeUsersRepo.GetByFridgeId(item.Fridge_Id);

                    foreach (var u in users)
                    {
                        // duplicate avoid
                        if (!_repo.Exists(u.U_Id, item.Item_Id, "expiry"))
                        {
                            _repo.Add(new Notification
                            {
                                U_Id = u.U_Id,
                                Item_Id = item.Item_Id,
                                Type = "expiry",
                                Message = $"{item.Item_Name} expiring soon!"
                            });
                        }
                    }
                }
            }

            return Ok("Expiry checked");
        }

        // ================= LOW STOCK CHECK =================
        [HttpPost("check-low-stock")]
        public IActionResult CheckLowStock()
        {
            var items = _itemRepo.GetAllItems();

            foreach (var item in items)
            {
                if (item.Quantity <= 2)
                {
                    var users = _fridgeUsersRepo.GetByFridgeId(item.Fridge_Id);

                    foreach (var u in users)
                    {
                        if (!_repo.Exists(u.U_Id, item.Item_Id, "low"))
                        {
                            _repo.Add(new Notification
                            {
                                U_Id = u.U_Id,
                                Item_Id = item.Item_Id,
                                Type = "low",
                                Message = $"{item.Item_Name} is low stock"
                            });
                        }
                    }
                }
            }

            return Ok("Low stock checked");
        }

        // ================= RECIPE SELECTED =================
        [HttpPost("recipe-selected")]
        public IActionResult RecipeSelected([FromBody] RecipeRequest req)
        {
            var users = _fridgeUsersRepo.GetByFridgeId(req.FridgeId);

            foreach (var u in users)
            {
                if (u.U_Id != req.UserId)
                {
                    _repo.Add(new Notification
                    {
                        U_Id = u.U_Id,
                        Type = "recipe",
                        Message = $"{req.UserName} is making {req.RecipeName} today 🍛"
                    });
                }
            }

            return Ok("Recipe notification sent");
        }
    }

    // ================= REQUEST MODEL =================
    public class RecipeRequest
    {
        public int FridgeId { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string RecipeName { get; set; }
    }
}