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
          return GameScene("untitled")
        end
      },
      {
        text = "Load projects",
        callback = function()
          self.index = 1
          self.options = self.newLoadProjectOptions()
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

    -- TODO list saved projects

    return options
  end

  -- ###############
  -- # CONSTRUCTOR #
  -- ###############

  self.index = 1
  self.options = self.newRootOptions() 

  return self
end

