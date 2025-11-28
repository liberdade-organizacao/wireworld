local pd <const> = playdate
local gfx <const> = playdate.graphics

function loadAnimation(imagePath)
  local imageTable = gfx.imagetable.new(imagePath)
  return gfx.animation.loop.new(200, imageTable, true)
end

local SPRITE_BY_STATE = { }
SPRITE_BY_STATE[WIREWORLD_STATES.CONDUCTOR] = gfx.image.new("sprites/conductor")
SPRITE_BY_STATE[WIREWORLD_STATES.HEAD] = gfx.image.new("sprites/head")
SPRITE_BY_STATE[WIREWORLD_STATES.TAIL] = gfx.image.new("sprites/tail")

function GameScene()
  -- ###############
  -- # CONSTRUCTOR #
  -- ###############
  local self = { }
  self.cursorAnimation = loadAnimation("sprites/cursor")
  self.cursorX = 0
  self.cursorY = 0
  self.width = 200
  self.height = 120
  self.wireworld = new_wireworld(self.width, self.height)

  -- ##################
  -- # PUBLIC METHODS #
  -- ##################

  self.update = function()
    if pd.buttonIsPressed(pd.kButtonUp) and (self.cursorY > 0) then
      self.cursorY -= 1 
    end
    if pd.buttonIsPressed(pd.kButtonLeft) and (self.cursorX > 0) then
      self.cursorX -= 1 
    end
    if pd.buttonIsPressed(pd.kButtonDown) and (self.cursorY < self.height) then
      self.cursorY += 1 
    end
    if pd.buttonIsPressed(pd.kButtonRight) and (self.cursorX < self.width) then
      self.cursorX += 1 
    end

    print("cursor [" .. self.cursorX .. ", " .. self.cursorY .. "]")

    return self
  end

  self.draw = function()
    gfx.clear()
    self.drawWireworld()
    self.cursorAnimation:draw((2*self.cursorX) - 1, (2*self.cursorY) - 1)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################

  self.drawWireworld = function()
    for x = 0, (self.width + 1) do for y = 0, (self.height + 1) do
      local state =  get_from_wireworld(self.wireworld, x, y)
      local sprite = SPRITE_BY_STATE[state] 

      if sprite ~= nil then
        sprite:draw(2*x, 2*y)
      end
    end end
  end
  
  return self
end

