local pd <const> = playdate
local gfx <const> = playdate.graphics

function SaveGameScene(gameScene)
  local self = { }

  -- ##################
  -- # PUBLIC METHODS #
  -- ##################

  self.update = function()
    -- handling side-effects
    if self.shouldEdit then
      self.shouldEdit = false
      pd.keyboard.show(self.worldTitle)
    elseif self.shouldSave then
      self.saveGame()
      self.gameScene.resetMenu()
      return self.gameScene
    elseif self.shouldCancel then
      self.gameScene.resetMenu()
      return self.gameScene
    end

    -- handling input
    if pd.keyboard.isVisible() then
      self.worldTitle = pd.keyboard.text
    else
      if pd.buttonJustPressed(pd.kButtonA) then
        return self.options[self.index].callback()
      elseif pd.buttonJustPressed(pd.kButtonUp) then
        self.index -= 1
        if self.index == 0 then
          self.index = #self.options
        end
      elseif pd.buttonJustPressed(pd.kButtonDown) then
        self.index += 1
        if self.index > #self.options then
          self.index = 1
        end
      end
    end

    return self
  end

  self.draw = function()
    gfx.clear()
    gfx.drawText(self.getWorldTitle(), 20, 10)
    for i, option in pairs(self.options) do
      gfx.drawText(option.text, 20, 10 + 16 * i)
    end
    gfx.drawText("->", 8, 10 + 16 * self.index)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  self.getWorldTitle = function()
    if #self.worldTitle == 0 then
      return ""
    else
      return "*" .. self.worldTitle .. "*"
    end
  end

  self.saveGame = function()
    self.gameScene.wireworld.title = self.worldTitle
    local cleanWireworld = clean_wireworld(self.gameScene.wireworld)
    json.encodeToFile(cleanWireworld.title .. ".json", cleanWireworld)
  end

  -- ###############
  -- # CONSTRUCTOR #
  -- ###############

  self.gameScene = gameScene
  self.worldTitle = self.gameScene.wireworld.title
  self.index = 1
  self.options = {
    {
      text = "Edit",
      callback = function()
        self.shouldEdit = true
        return self
      end
    },
    {
      text = "Save",
      callback = function()
        self.shouldSave = true
        return self
      end
    },
    {
      text = "Cancel",
      callback = function()
        self.shouldCancel = true
        return self
      end
    }
  }
  self.shouldEdit = true
  self.shouldSave = false
  self.shouldCancel = false

  -- setting up menu
  local menu = pd.getSystemMenu()
  menu:removeAllMenuItems()

  return self
end

