local pd <const> = playdate
local gfx <const> = playdate.graphics

local SS = 2  -- Sprite Size
local SPRITE_BY_STATE = { }
SPRITE_BY_STATE[WIREWORLD_STATES.CONDUCTOR] = gfx.image.new("sprites/conductor")
SPRITE_BY_STATE[WIREWORLD_STATES.HEAD] = gfx.image.new("sprites/head")
SPRITE_BY_STATE[WIREWORLD_STATES.TAIL] = gfx.image.new("sprites/tail")

function loadAnimation(imagePath)
  local imageTable = gfx.imagetable.new(imagePath)
  return gfx.animation.loop.new(200, imageTable, true)
end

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
    -- READING INPUT
    if pd.buttonJustPressed(pd.kButtonA) then
      switch_conductor(self.wireworld, self.cursorX, self.cursorY)
    end
    if pd.buttonJustPressed(pd.kButtonB) then
      switch_electron(self.wireworld, self.cursorX, self.cursorY)
    end

    if pd.buttonIsPressed(pd.kButtonUp) and (self.cursorY > 0) then
      self.cursorY -= 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      end
    end
    if pd.buttonIsPressed(pd.kButtonLeft) and (self.cursorX > 0) then
      self.cursorX -= 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      end
    end
    if pd.buttonIsPressed(pd.kButtonDown) and (self.cursorY < self.height) then
      self.cursorY += 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      end
    end
    if pd.buttonIsPressed(pd.kButtonRight) and (self.cursorX < self.width) then
      self.cursorX += 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      end
    end

    -- EVALUATING STATE
    -- TODO get next wireworld state if the board hasn't changed

    return self
  end

  self.draw = function()
    gfx.clear()
    self.drawWireworld()
    self.cursorAnimation:draw((SS*self.cursorX) - 1, (SS*self.cursorY) - 1)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################

  self.drawWireworld = function()
    for x = 0, (self.width + 1) do for y = 0, (self.height + 1) do
      local state =  get_from_wireworld(self.wireworld, x, y)
      local sprite = SPRITE_BY_STATE[state] 

      if sprite ~= nil then
        sprite:draw(SS*x, SS*y)
      end
    end end
  end
  
  return self
end

