using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class ActivityLogController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<ActivityLog>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<ActivityLog> GetById([FromRoute] long id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<ActivityLog> Create([FromBody] ActivityLog model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] long id, [FromBody] ActivityLog model)
    {
        if (!Equals(model.ActivityId, id))
        {
            return BadRequest("Route id does not match model key.");
        }

        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpDelete("{id}")]
    public IActionResult Delete([FromRoute] long id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }
}
