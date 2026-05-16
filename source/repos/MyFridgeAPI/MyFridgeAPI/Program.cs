using MyFridgeAPI.Repositories;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddControllers();

// ✅ Add repositories to DI container
builder.Services.AddSingleton<UserRepository>();
builder.Services.AddSingleton<ItemsRepository>();
builder.Services.AddSingleton<FridgeRepository>();
builder.Services.AddSingleton<FridgeCatRepository>();
builder.Services.AddSingleton<CategoryRepository>();
builder.Services.AddSingleton<RecipesRepository>();
builder.Services.AddSingleton<RecipeIngredientsRepository>();
builder.Services.AddSingleton<NotificationsRepository>();
builder.Services.AddSingleton<FridgeUsersRepository>();
builder.Services.AddSingleton<ActivityLogsRepository>();
builder.Services.AddSingleton<FridgeJoinRequestRepository>();

// ✅ Enable CORS for all origins (for Flutter Desktop)
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// ✅ Use CORS
app.UseCors("AllowAll");

app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();

app.Run();