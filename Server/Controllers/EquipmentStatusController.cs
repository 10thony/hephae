using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Server.Models;

namespace Server.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class EquipmentStatusController : ControllerBase
{
    [HttpGet]
    public ActionResult<IEnumerable<EquipmentStatus>> GetAll()
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpGet("{id}")]
    public ActionResult<EquipmentStatus> GetById([FromRoute] int id)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPost]
    public ActionResult<EquipmentStatus> Create([FromBody] EquipmentStatus model)
    {
        return StatusCode(StatusCodes.Status501NotImplemented);
    }

    [HttpPut("{id}")]
    public IActionResult Update([FromRoute] int id, [FromBody] EquipmentStatus model)
    {
        if (!Equals(model.StatusId, id))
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
