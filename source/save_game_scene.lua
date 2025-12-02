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
      if self.saveGame() then
        self.gameScene.resetMenu()
        return self.gameScene
      else
        self.shouldSave = false
      end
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
    gfx.drawText(self.errorMessage, 20, 10 + 16 * (1 + #self.options))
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
    if #self.worldTitle == 0 then
      self.errorMessage = "Project name can't be empty"
      return false
    end

    if not pd.file.isdir("./projects") then
      pd.file.mkdir("./projects")
    end

    self.gameScene.wireworld.title = self.worldTitle
    local cleanWireworld = clean_wireworld(self.gameScene.wireworld)
    local filename = "./projects/" .. cleanWireworld.title .. ".json"
    json.encodeToFile(filename, cleanWireworld)
    return true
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
  self.errorMessage = ""

  -- setting up menu
  local menu = pd.getSystemMenu()
  menu:removeAllMenuItems()

  return self
end

