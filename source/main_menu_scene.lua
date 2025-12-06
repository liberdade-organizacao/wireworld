local pd <const> = playdate
local gfx <const> = playdate.graphics

function MainMenuScene()
  local self = { }
  
  -- ##################
  -- # PUBLIC METHODS #
  -- ##################
  
  self.update = function()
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

    return self
  end

  self.draw = function()
    gfx.clear()
    gfx.drawLocalizedText("welcome", 20, 10)

    for i, option in pairs(self.options) do
      local x = 20
      local y = 10 + (16 * i)

      if option.text ~= nil then
        gfx.drawText(option.text, x, y)
      else
        gfx.drawLocalizedText(option.textKey, x, y)
      end
    end

    gfx.drawText("->", 8, 10 + self.index * 16)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  self.newRootOptions = function()
    return {
      {
        textKey = "new_project",
        callback = function()
          return GameScene(nil)
        end
      },
      {
        textKey = "load_projects",
        callback = function()
          self.index = 1
          self.options = self.newLoadProjectOptions()
          return self
        end
      },
      {
        textKey = "help",
        callback = function()
          self.index = 1
          self.options = self.newHelpOptions()
          return self
        end
      }
    }
  end

  self.newLoadProjectOptions = function()
    local options = {
      {
        textKey = "back",
        callback = function()
          self.index = 1
          self.options = self.newRootOptions()
          return self
        end
      }
    }

    if not pd.file.isdir("./projects") then
      pd.file.mkdir("./projects")
    end

    for i, file in pairs(pd.file.listFiles("./projects")) do
      table.insert(options, {
        text = file,
        callback = function()
          return GameScene("./projects/" .. file)
        end
      })
    end

    return options
  end

  self.newHelpOptions = function()
    local backCallback = function()
      self.index = 1
      self.options = self.newRootOptions()
      return self
    end

    return {
      {
        textKey = "back",
        callback = backCallback
      },
      {
        textKey = "help_arrows",
        callback = backCallback
      },
      {
        textKey = "help_a",
        callback = backCallback
      },
      {
        textKey = "help_b",
        callback = backCallback
      },
      {
        textKey = "help_crank",
        callback = backCallback
      }
    }
  end

  -- ###############
  -- # CONSTRUCTOR #
  -- ###############

  self.index = 1
  self.options = self.newRootOptions() 

  local menu = pd.getSystemMenu()
  menu:removeAllMenuItems()

  return self
end

