import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"
import "CoreLibs/animation"
import "CoreLibs/keyboard"
import "CoreLibs/crank"

import "wireworld"
import "game_scene"
import "main_menu_scene"
import "save_game_scene"

-- #########
-- # SETUP #
-- #########

SCENE = MainMenuScene()

-- ########
-- # LOOP #
-- ########

function playdate.update()
  SCENE = SCENE.update()
  SCENE.draw()
 
  playdate.graphics.sprite.update()
  playdate.timer.updateTimers()
end

