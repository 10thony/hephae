using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class EquipmentLogController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<EquipmentLog>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<EquipmentLog> GetById([FromRoute] long id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<EquipmentLog> Create([FromBody] EquipmentLog model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] long id, [FromBody] EquipmentLog model)
    {
        if (!Equals(model.LogId, id))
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
