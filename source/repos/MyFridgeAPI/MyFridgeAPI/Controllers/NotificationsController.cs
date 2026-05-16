using Microsoft.AspNetCore.Mvc;
using MyFridgeAPI.Models;
using MyFridgeAPI.Repositories;
using System;
using System.Collections.Generic;
using System.Text.Json;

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
        [HttpGet("user/{userId}/{fridgeId}")]
        public ActionResult<List<Notification>> GetByUser(int userId, int fridgeId)
        {
            return _repo.GetByUser(userId, fridgeId);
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
                if (item.Expiry_Date == null)
                    continue;

                var today = DateTime.Now.Date;
                var expiry = item.Expiry_Date.Value.Date;

                var users = _fridgeUsersRepo.GetByFridgeId(item.Fridge_Id);

                foreach (var u in users)
                {
                    // EXPIRED
                    if (expiry < today)
                    {
                        if (!_repo.Exists(u.U_Id, item.Item_Id, "expired", item.Fridge_Id))
                        {
                            _repo.Add(new Notification
                            {
                                U_Id = u.U_Id,
                                Sender_UserId = null,
                                Fridge_Id = item.Fridge_Id,
                                Item_Id = item.Item_Id,
                                Type = "expired",
                                Message = $"{item.Item_Name} has expired ❌",
                                Is_Read = false,
                                Created_At = DateTime.Now,
                                Extra_Data = null
                            });
                        }
                    }

                    // EXPIRY SOON
                    else if (expiry <= today.AddDays(2))
                    {
                        if (!_repo.Exists(u.U_Id, item.Item_Id, "expiry", item.Fridge_Id))
                        {
                            _repo.Add(new Notification
                            {
                                U_Id = u.U_Id,
                                Sender_UserId = null,
                                Fridge_Id = item.Fridge_Id,
                                Item_Id = item.Item_Id,
                                Type = "expiry",
                                Message = $"{item.Item_Name} expiring soon ⏳",
                                Is_Read = false,
                                Created_At = DateTime.Now,
                                Extra_Data = null
                            });
                        }
                    }
                }
            }

            return Ok("Expiry checked");
        }

        // ================= LOW STOCK =================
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
                        if (!_repo.Exists(u.U_Id, item.Item_Id, "low", item.Fridge_Id))
                        {
                            _repo.Add(new Notification
                            {
                                U_Id = u.U_Id,
                                Sender_UserId = null,
                                Fridge_Id = item.Fridge_Id,
                                Item_Id = item.Item_Id,
                                Type = "low",
                                Message = $"{item.Item_Name} is low stock",
                                Is_Read = false,
                                Created_At = DateTime.Now,
                                Extra_Data = null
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
                        Sender_UserId = req.UserId,
                        Fridge_Id = req.FridgeId,
                        Type = "recipe",
                        Message = $"{req.UserName} is making {req.RecipeName} 🍛",
                        Is_Read = false,
                        Created_At = DateTime.Now,
                        Extra_Data = JsonSerializer.Serialize(req)
                    });
                }
            }

            return Ok("Recipe notification sent");
        }

        // ================= SEND RECIPE REQUEST =================
        [HttpPost("send-recipe-request")]
        public IActionResult SendRecipeRequest([FromBody] SendRecipeRequest req)
        {
            _repo.Add(new Notification
            {
                U_Id = req.TargetUserId,
                Sender_UserId = req.UserId,
                Fridge_Id = req.FridgeId,
                Recipe_Id = req.RecipeId,
                Type = "recipe-request",
                Message = $"{req.UserName} wants you to cook {req.RecipeName} 🍳",
                Is_Read = false,
                Created_At = DateTime.Now,
                Extra_Data = JsonSerializer.Serialize(req)
            });

            return Ok("Recipe request sent");
        }

        // ================= MISSING INGREDIENTS =================
        [HttpPost("send-missing-ingredients")]
        public IActionResult SendMissingIngredients([FromBody] MissingIngredientsRequest req)
        {
            var users = _fridgeUsersRepo.GetByFridgeId(req.FridgeId);

            foreach (var ingredient in req.Ingredients)
            {
                string msg = $"Missing: {ingredient.Name} | {ingredient.Quantity} {ingredient.Unit}";

                foreach (var u in users)
                {
                    _repo.Add(new Notification
                    {
                        U_Id = u.U_Id,
                        Sender_UserId = req.UserId,
                        Fridge_Id = req.FridgeId,
                        Recipe_Id = req.RecipeId,
                        Type = "ingredient-missing",
                        Message = msg,
                        Is_Read = false,
                        Created_At = DateTime.Now,
                        Extra_Data = JsonSerializer.Serialize(ingredient)
                    });
                }
            }

            return Ok("Missing ingredients sent");
        }

        // ================= CLAIM INGREDIENT =================
        [HttpPost("claim-ingredient")]
        public IActionResult ClaimIngredient([FromBody] ClaimIngredientRequest req)
        {
            var users = _fridgeUsersRepo.GetByFridgeId(req.FridgeId);

            foreach (var u in users)
            {
                _repo.Add(new Notification
                {
                    U_Id = u.U_Id,
                    Sender_UserId = req.UserId,
                    Fridge_Id = req.FridgeId,
                    Recipe_Id = req.RecipeId,
                    Type = "ingredient-claimed",
                    Message = $"{req.UserName} is bringing {req.IngredientName} 🛒",
                    Is_Read = false,
                    Created_At = DateTime.Now,
                    Extra_Data = JsonSerializer.Serialize(req)
                });
            }

            return Ok("Ingredient claimed");
        }
    }

    // ================= MODELS =================

    public class RecipeRequest
    {
        public int FridgeId { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string RecipeName { get; set; }
    }

    public class SendRecipeRequest
    {
        public int FridgeId { get; set; }
        public int RecipeId { get; set; }
        public int UserId { get; set; }   // sender
        public string UserName { get; set; }
        public int TargetUserId { get; set; }
        public string RecipeName { get; set; }
    }

    public class MissingIngredientsRequest
    {
        public int FridgeId { get; set; }
        public int RecipeId { get; set; }
        public int UserId { get; set; }
        public List<MissingIngredientDto> Ingredients { get; set; }
    }

    public class ClaimIngredientRequest
    {
        public int FridgeId { get; set; }
        public int RecipeId { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string IngredientName { get; set; }
    }

    public class MissingIngredientDto
    {
        public string Name { get; set; }
        public double Quantity { get; set; }
        public string Unit { get; set; }
    }
}