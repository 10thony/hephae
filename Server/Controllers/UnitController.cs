using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class UnitController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<Unit>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<Unit> GetById([FromRoute] int id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<Unit> Create([FromBody] Unit model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] int id, [FromBody] Unit model)
    {
        if (!Equals(model.UnitId, id))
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
