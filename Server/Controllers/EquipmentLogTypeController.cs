using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class EquipmentLogTypeController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<EquipmentLogType>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<EquipmentLogType> GetById([FromRoute] int id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<EquipmentLogType> Create([FromBody] EquipmentLogType model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] int id, [FromBody] EquipmentLogType model)
    {
        if (!Equals(model.LogTypeId, id))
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
