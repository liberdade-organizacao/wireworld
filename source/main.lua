import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

local gfx <const> = playdate.graphics

function playdate.update()
  gfx.drawText("Hello Joe!", 10, 10)

  gfx.sprite.update()
  playdate.timer.updateTimers()
end

