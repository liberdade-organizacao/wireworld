local pd <const> = playdate
local gfx <const> = playdate.graphics

local SS = 2  -- Sprite Size
local SPRITE_BY_STATE = { }
local UPDATE_TICK = 5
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
  self.updateTick = UPDATE_TICK

  -- ##################
  -- # PUBLIC METHODS #
  -- ##################

  self.update = function()
    local boardChanged = false

    -- READING INPUT
    if pd.buttonJustPressed(pd.kButtonA) then
      switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      boardChanged = true
    end
    if pd.buttonJustPressed(pd.kButtonB) then
      switch_electron(self.wireworld, self.cursorX, self.cursorY)
      boardChanged = true
    end

    if pd.buttonIsPressed(pd.kButtonUp) and (self.cursorY > 0) then
      self.cursorY -= 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonLeft) and (self.cursorX > 0) then
      self.cursorX -= 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonDown) and (self.cursorY < self.height) then
      self.cursorY += 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonRight) and (self.cursorX < self.width) then
      self.cursorX += 1 
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end

    -- EVALUATING STATE
    if not boardChanged then
      self.updateTick -= 1

      if self.updateTick == 0 then
        self.wireworld = update_wireworld(self.wireworld)
        self.updateTick = UPDATE_TICK
      end
    end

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
    for x = 0, self.width do for y = 0, self.height do
      local state =  get_from_wireworld(self.wireworld, x, y)
      local sprite = SPRITE_BY_STATE[state] 

      if sprite ~= nil then
        sprite:draw(SS*x, SS*y)
      end
    end end
  end
  
  return self
end

