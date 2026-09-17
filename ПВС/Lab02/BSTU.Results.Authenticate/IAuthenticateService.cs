namespace BSTU.Results.Authenticate;

public record LoginRequest(string Login, string Password);

public interface IAuthenticateService
{
    string? SignIn(LoginRequest request);
}

