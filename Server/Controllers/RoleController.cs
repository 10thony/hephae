using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class RoleController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<Role>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<Role> GetById([FromRoute] int id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<Role> Create([FromBody] Role model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] int id, [FromBody] Role model)
    {
        if (!Equals(model.RoleId, id))
        {
            return BadRequest("Route id does not match model key.");
        }

        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpDelete("{id}")]
    public IActionResult Delete([FromRoute] int id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }
}
