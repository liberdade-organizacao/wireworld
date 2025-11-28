WIREWORLD_STATES = {
  EMPTY = 0,
  CONDUCTOR = 1,
  HEAD = 2,
  TAIL = 3
}

function new_wireworld(width, height)
  local board = { } 

  for i = 0, (width + 1) do for j = 0, (height + 1) do
    board[i + j * width] = WIREWORLD_STATES.EMPTY
  end end

  return {
    width = width,
    height = height,
    board = board
  }
end

function get_from_wireworld(wireworld, x, y)
  if (x < 0) or (y < 0) or (x > wireworld.width) or (y > wireworld.height) then
    return WIREWORLD_STATES.EMPTY
  else
    return wireworld.board[x * wireworld.width * y]
  end
end
