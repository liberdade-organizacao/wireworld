local pd <const> = playdate
local gfx <const> = playdate.graphics

function GameScene()
  -- ###############
  -- # CONSTRUCTOR #
  -- ###############
  local self = { }

  -- ##################
  -- # PUBLIC METHODS #
  -- ##################

  self.update = function()
    if pd.buttonIsPressed(pd.kButtonA) then
      return MainMenuScene()
    end

    return self
  end

  self.draw = function()
    gfx.clear()
    gfx.drawText("Hi from game scene", 10, 10)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  return self
end

