using BSTU.Results.Authenticate;
using BSTU.Results.Collection;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Lab02.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ResultsController : ControllerBase
{
	public sealed record ValueRequest(string? Value);

	private readonly IResultService _service;
    private readonly IAuthenticateService _auth;

    public ResultsController(IResultService service, IAuthenticateService auth)
    {
        _service = service;
        _auth = auth;
    }

    [HttpPost("SignIn")]
    public IActionResult SignIn([FromBody] LoginRequest request)
    {
        var token = _auth.SignIn(request);
        if (token == null) return NotFound();
        return Ok(new { Token = token });
    }

    [HttpGet]
    [Authorize(Roles = "READER")]
    public IActionResult GetAll()
    {
        var results = _service.GetAll();
        if (results.Count == 0)
            return NoContent();
        return Ok(results);
    }

    [HttpGet("{id:int}")]
    [Authorize(Roles = "READER")]
    public IActionResult GetById(int id)
    {
        var result = _service.GetById(id);
        if (result == null)
            return NotFound();
        return Ok(result);
    }

    [HttpPost]
    [Authorize(Roles = "WRITER")]
    public IActionResult Add([FromBody] ValueRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Value))
            return BadRequest("Value cannot be empty.");
        var result = _service.Add(request.Value);
        return CreatedAtAction(nameof(GetById), new { id = result.Id }, result);
    }

    [HttpPut("{id:int}")]
    [Authorize(Roles = "WRITER")]
    public IActionResult Update(int id, [FromBody] ValueRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Value))
            return BadRequest("Value cannot be empty.");
        var updated = _service.Update(id, request.Value);
        if (updated == null)
            return NotFound();
        return Ok(updated);
    }

    [HttpDelete("{id:int}")]
    [Authorize(Roles = "WRITER")]
    public IActionResult Delete(int id)
    {
        var deleted = _service.Delete(id);
        if (deleted == null)
            return NotFound();
        return Ok(deleted);
    }
}
