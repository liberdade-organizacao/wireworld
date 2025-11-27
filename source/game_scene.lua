local pd <const> = playdate
local gfx <const> = playdate.graphics

function loadAnimatedSprite(imagePath)
  local imageTable = gfx.imagetable.new(imagePath)
  local animation = gfx.animation.loop.new(200, imageTable, true)
  local sprite = gfx.sprite.new(animation:image()) 

  sprite:add()
  sprite.update = function()
    sprite:setImage(animation:image())
  end

  return sprite
end

function loadSprite(imagePath)
  local image = gfx.image.new(imagePath)
  local sprite = gfx.sprite.new(image) 

  sprite:add()

  return sprite
end

function GameScene()
  -- ###############
  -- # CONSTRUCTOR #
  -- ###############
  local self = { }
  self.cursorSprite = loadAnimatedSprite("sprites/cursor")
  self.conductorSprite = loadSprite("sprites/conductor")
  self.headSprite = loadSprite("sprites/head")
  self.tailSprite = loadSprite("sprites/tail")
  self.cursorX = 0
  self.cursorY = 0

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
    if pd.buttonIsPressed(pd.kButtonDown) and (self.cursorY < 120) then
      self.cursorY += 1 
    end
    if pd.buttonIsPressed(pd.kButtonRight) and (self.cursorX < 200) then
      self.cursorX += 1 
    end

    print("cursor [" .. self.cursorX .. ", " .. self.cursorY .. "]")

    return self
  end

  self.draw = function()
    gfx.clear()

    -- TODO draw wireworld

    -- draw cursor
    self.cursorSprite:moveTo(self.cursorX * 2 - 1, self.cursorY * 2 - 1)
  end

  -- ###################
  -- # PRIVATE METHODS #
  -- ###################
  
  return self
end

