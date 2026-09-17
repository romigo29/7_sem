using Microsoft.AspNetCore.Identity;

namespace Lab02.Initialization;

public static class Initializer
{
    public static void InitializeUsers(IApplicationBuilder app)
    {
        using var scope = app.ApplicationServices.CreateScope();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();

        var roles = new[] { "READER", "WRITER" };
        foreach (var role in roles)
        {
            if (!roleManager.RoleExistsAsync(role).Result)
                roleManager.CreateAsync(new IdentityRole(role)).Wait();
        }

        var reader = new IdentityUser { UserName = "reader" };
        if (userManager.FindByNameAsync(reader.UserName).Result == null)
        {
            userManager.CreateAsync(reader, "reader123").Wait();
            userManager.AddToRoleAsync(reader, "READER").Wait();
        }

        var writer = new IdentityUser { UserName = "writer" };
        if (userManager.FindByNameAsync(writer.UserName).Result == null)
        {
            userManager.CreateAsync(writer, "writer123").Wait();
            userManager.AddToRoleAsync(writer, "WRITER").Wait();
        }
    }
}
