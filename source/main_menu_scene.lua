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
    gfx.drawText("*Welcome to Wireworld Simulator*", 20, 10)

    for i, option in pairs(self.options) do
      gfx.drawText(option.text, 20, 10 + 16 * i)
    end

    gfx.drawText("->", 8, 10 + self.index * 16)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  self.newRootOptions = function()
    return {
      {
        text = "New project",
        callback = function()
          return GameScene(nil)
        end
      },
      {
        text = "Load projects",
        callback = function()
          self.index = 1
          self.options = self.newLoadProjectOptions()
          return self
        end
      },
      {
        text = "Help",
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
        text = "Back",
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
        text = "Back",
        callback = backCallback
      },
      {
        text = "Press the arrow keys to move the cursor",
        callback = backCallback
      },
      {
        text = "Press A to add/remove conductors",
        callback = backCallback
      },
      {
        text = "Press B to create a new electron",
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

