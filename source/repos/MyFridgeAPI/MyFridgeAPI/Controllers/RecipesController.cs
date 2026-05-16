using Microsoft.AspNetCore.Mvc;
using MyFridgeAPI.Models;
using MyFridgeAPI.Repositories;
using System;
using System.Collections.Generic;
using System.Linq;

namespace MyFridgeAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class RecipesController : ControllerBase
    {
        private readonly RecipesRepository _repo;
        private readonly RecipeIngredientsRepository _ingredientRepo;
        private readonly ItemsRepository _itemsRepo;
        private readonly CategoryRepository _catRepo;
        private readonly FridgeUsersRepository _fridgeUsersRepo;
        private readonly NotificationsRepository _notificationRepo;

        public RecipesController(
            RecipesRepository repo,
            RecipeIngredientsRepository ingredientRepo,
            CategoryRepository catRepo,
            ItemsRepository itemsRepo,
            FridgeUsersRepository fridgeUsersRepo,
            NotificationsRepository notificationRepo)
        {
            _repo = repo;
            _ingredientRepo = ingredientRepo;
            _catRepo = catRepo;
            _itemsRepo = itemsRepo;
            _fridgeUsersRepo = fridgeUsersRepo;
            _notificationRepo = notificationRepo;
        }

        // 🔹 Get recipes by fridge
        [HttpGet("{fridgeId}")]
        public ActionResult<List<Recipe>> GetByFridge(int fridgeId)
        {
            return Ok(_repo.GetByFridge(fridgeId));
        }

        // 🔹 Add recipe
        [HttpPost]
        public IActionResult Post([FromBody] Recipe r)
        {
            if (r == null || string.IsNullOrWhiteSpace(r.Recipe_Name))
                return BadRequest("Recipe name is required.");

            int userId = 1;
            int newId = _repo.Add(r, userId);

            return Ok(new { Recipe_Id = newId });
        }

        // 🔹 Update recipe
        [HttpPut]
        public IActionResult Put([FromBody] Recipe r)
        {
            if (r == null || r.Recipe_Id <= 0)
                return BadRequest("Invalid recipe data.");

            int userId = 1;
            _repo.Update(r, userId);

            return Ok(new { message = "Recipe updated successfully" });
        }

        // 🔹 Delete recipe
        [HttpDelete("{id}")]
        public IActionResult Delete(int id)
        {
            int userId = 1;
            _repo.Delete(id, userId);

            return Ok(new { message = "Recipe deleted successfully" });
        }

        // 🔥 CHECK INGREDIENTS API
        [HttpGet("check-ingredients")]
        public IActionResult CheckIngredients(int fridgeId, int recipeId, int persons)
        {
            if (persons <= 0) persons = 1;

            var recipe = _repo.GetById(recipeId);
            if (recipe == null)
                return NotFound("Recipe not found");

            int servings = recipe.Servings <= 0 ? 1 : recipe.Servings;

            var ingredients = _ingredientRepo.GetByRecipeId(recipeId);
            var items = _itemsRepo.GetItemsForCheck(fridgeId);

            string Normalize(string s) => s?.Trim().ToLower() ?? "";

            decimal Convert(decimal qty, string unit)
            {
                if (string.IsNullOrWhiteSpace(unit)) return qty;

                unit = unit.ToLower();

                if (unit.Contains("kg")) return qty * 1000;
                if (unit.Contains("liter") || unit == "l") return qty * 1000;

                return qty;
            }

            var result = ingredients.Select(ing =>
            {
                decimal baseQty = Convert(ing.Quantity, ing.Unit);
                decimal totalRequired = (baseQty / servings) * persons;

                var item = items.FirstOrDefault(x =>
                    Normalize(x.Item_Name).Contains(Normalize(ing.Item_Name)) ||
                    Normalize(ing.Item_Name).Contains(Normalize(x.Item_Name))
                );

                decimal available = item != null
                    ? Convert(item.Quantity, item.Unit)
                    : 0;

                return new
                {
                    name = ing.Item_Name,
                    required = totalRequired,
                    available = available,
                    unit = ing.Unit,
                    status = available >= totalRequired ? "available" : "missing"
                };
            }).ToList();

            return Ok(result);
        }

        // 🔥 START COOKING + NOTIFICATION SYSTEM
        [HttpPost("start-cooking")]
        public IActionResult StartCooking([FromBody] CookingRequest req)
        {
            if (req == null || req.FridgeId <= 0 || req.RecipeId <= 0)
                return BadRequest("Invalid data");

            int persons = req.Persons <= 0 ? 1 : req.Persons;

            var recipe = _repo.GetById(req.RecipeId);
            if (recipe == null)
                return NotFound("Recipe not found");

            int servings = recipe.Servings <= 0 ? 1 : recipe.Servings;

            var ingredients = _ingredientRepo.GetByRecipeId(req.RecipeId);
            var items = _itemsRepo.GetItemsForCheck(req.FridgeId);

            string Normalize(string s) => s?.Trim().ToLower() ?? "";

            decimal Convert(decimal qty, string unit)
            {
                return qty;
            }

            // 🔥 NOTIFY ALL MEMBERS
            var users = _fridgeUsersRepo.GetByFridgeId(req.FridgeId);

            foreach (var u in users)
            {
                _notificationRepo.Add(new Notification
                {
                    U_Id = u.U_Id,
                    Fridge_Id = req.FridgeId,
                    Type = "recipe-start",
                    Message = $"{req.UserName} started cooking {recipe.Recipe_Name} 🍳",
                    Is_Read = false,
                    Created_At = DateTime.Now
                });
            }

            // 🔥 CONSUME ITEMS
            foreach (var ing in ingredients)
            {
                decimal baseQty = Convert(ing.Quantity, ing.Unit);
                decimal required = (baseQty / servings) * persons;

                var item = items.FirstOrDefault(x =>
                    Normalize(x.Item_Name).Contains(Normalize(ing.Item_Name)) ||
                    Normalize(ing.Item_Name).Contains(Normalize(x.Item_Name))
                );

                if (item == null) continue;

                decimal available = Convert(item.Quantity, item.Unit);

                if (available >= required)
                {
                    decimal newQty = available - required;

                    _itemsRepo.UpdateQuantity(item.Item_Id, newQty);

                    _repo.SaveLog(
                        req.UserId,
                        req.FridgeId,
                        item.Item_Id,
                        item.Item_Name,
                        "Cook",
                        (int)required,
                        $"Used in {recipe.Recipe_Name}"
                    );
                }
            }

            return Ok(new
            {
                message = "Cooking started & notifications sent 🍳"
            });
        }

        // 🔹 Cooking Request Model
        public class CookingRequest
        {
            public int FridgeId { get; set; }
            public int RecipeId { get; set; }
            public int Persons { get; set; }
            public int UserId { get; set; }
            public string UserName { get; set; }
        }

    }
}