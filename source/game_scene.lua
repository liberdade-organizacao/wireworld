local pd <const> = playdate
local gfx <const> = playdate.graphics

local SS = 4  -- Sprite Size
local MIN_UT = 4
local MAX_UT = 30
local TICKS_FOR_REVOLUTION = 4

function GameScene(worldFilePath)
  local self = { }

  -- ##################
  -- # PUBLIC METHODS #
  -- ##################

  -- SYSTEM CALLBACKS

  self.update = function()
    local boardChanged = false
    self.shouldRedraw = false

    -- HANDLING SIDE-EFFECTS
    if self.shouldQuit then
      self.shouldQuit = false
      return MainMenuScene()
    end

    if self.shouldSave then
      self.shouldSave = false
      return SaveGameScene(self)
    end

    -- READING INPUT
    if pd.buttonJustPressed(pd.kButtonA) then
      switch_conductor(self.wireworld, self.cursorX, self.cursorY)
      boardChanged = true
      self.shouldRedraw = true
    end
    if pd.buttonJustPressed(pd.kButtonB) then
      switch_electron(self.wireworld, self.cursorX, self.cursorY)
      boardChanged = true
      self.shouldRedraw = true
    end

    if pd.buttonIsPressed(pd.kButtonUp) and (self.cursorY > 0) then
      self.cursorY -= 1 
      self.shouldRedraw = true
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonLeft) and (self.cursorX > 0) then
      self.cursorX -= 1 
      self.shouldRedraw = true
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonDown) and (self.cursorY < (self.height - 1)) then
      self.cursorY += 1 
      self.shouldRedraw = true
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end
    if pd.buttonIsPressed(pd.kButtonRight) and (self.cursorX < (self.width - 1)) then
      self.cursorX += 1 
      self.shouldRedraw = true
      if pd.buttonIsPressed(pd.kButtonA) then
        switch_conductor(self.wireworld, self.cursorX, self.cursorY)
        boardChanged = true
      end
    end

    local crankTicks = pd.getCrankTicks(TICKS_FOR_REVOLUTION)
    self.updateTick = self.constraint(MIN_UT, self.updateTick - 3 * crankTicks, MAX_UT)

    -- EVALUATING STATE
    if boardChanged then
      coroutine.close(self.wireworldCoroutine)
      self.wireworldCoroutine = trigger_wireworld_update(self.wireworld, self.updateTick)
    else
      if self.updateTick < MAX_UT then
        local running = coroutine.resume(self.wireworldCoroutine)
        if not running then
          self.shouldRedraw = true
          self.wireworldCoroutine = trigger_wireworld_update(self.wireworld, self.updateTick)
        end
      end
    end

    return self
  end

  self.draw = function()
    if self.shouldRedraw then
      self.shouldRedraw = false

      gfx.clear()
      self.drawWireworld()
      self.drawCursor()
    end
  end

  -- MENU CALLBACKS
  
  self.quitGame = function()
    self.shouldQuit = true
  end

  self.saveGame = function()
    self.shouldSave = true
  end

  self.cleanGame = function()
    self.wireworld = clean_wireworld(self.wireworld)
  end

  self.resetMenu = function()
    local menu = pd.getSystemMenu()
    menu:removeAllMenuItems()
    menu:addMenuItem(gfx.getLocalizedText("quit"), self.quitGame)
    menu:addMenuItem(gfx.getLocalizedText("save"), self.saveGame)
    menu:addMenuItem(gfx.getLocalizedText("clean"), self.cleanGame)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  self.drawWireworld = function()
    for x = 0, (self.width - 1) do for y = 0, (self.height - 1) do
      local state =  get_from_wireworld(self.wireworld, x, y)

      if state == WIREWORLD_STATES.CONDUCTOR then
        gfx.fillRect(SS*x, SS*y, SS, SS)
      elseif state == WIREWORLD_STATES.HEAD then
        gfx.setDitherPattern(0.5)
        gfx.fillRect(SS*x, SS*y, SS, SS)
        gfx.setDitherPattern(0)
      elseif state == WIREWORLD_STATES.TAIL then
        gfx.setDitherPattern(0.25)
        gfx.fillRect(SS*x, SS*y, SS, SS)
        gfx.setDitherPattern(0)
      end
    end end
  end

  self.drawCursor = function()
    gfx.drawRect(SS*self.cursorX - 1, SS*self.cursorY - 1, 2 + SS, 2 + SS)
  end

  self.loadWireworld = function(filename)
    if filename == nil then
      return new_wireworld(self.width, self.height, "untitled")
    else
      return json.decodeFile(filename)
    end
  end

  self.constraint = function(a, x, b)
    if x < a then
      return a
    elseif x > b then
      return b
    else
      return x
    end
  end

  -- ###############
  -- # CONSTRUCTOR #
  -- ###############

  self.cursorX = 0
  self.cursorY = 0
  self.width = 400 / SS
  self.height = 240 / SS
  self.wireworld = self.loadWireworld(worldFilePath)
  self.updateTick = 4
  self.wireworldCoroutine = trigger_wireworld_update(self.wireworld, self.updateTick)
  self.shouldRedraw = false
  self.shouldQuit = false
  self.shouldSave = false

  -- setting up menu
  self.resetMenu()

  return self
end

