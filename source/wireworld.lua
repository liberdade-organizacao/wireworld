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

function outside_boundaries(wireworld, x, y)
  return (x < 0) or (y < 0) or (x > wireworld.width) or (y > wireworld.height)
end

function get_from_wireworld(wireworld, x, y)
  if outside_boundaries(wireworld, x, y) then
    return WIREWORLD_STATES.EMPTY
  else
    return wireworld.board[x + wireworld.width * y]
  end
end

function set_in_wireworld(wireworld, x, y, what)
  wireworld.board[x + wireworld.width * y] = what
end

function switch_conductor(wireworld, x, y)
  if outside_boundaries(wireworld, x, y) then
    return
  end

  local state = get_from_wireworld(wireworld, x, y)
  local nextState = WIREWORLD_STATES.EMPTY

  if state == WIREWORLD_STATES.EMPTY then
    nextState = WIREWORLD_STATES.CONDUCTOR
  end

  set_in_wireworld(wireworld, x, y, nextState)
end

function switch_electron(wireworld, x, y)
  if outside_boundaries(wireworld, x, y) then
    return
  end

  local state = get_from_wireworld(wireworld, x, y)
  local nextState = state

  if state == WIREWORLD_STATES.CONDUCTOR then
    nextState = WIREWORLD_STATES.HEAD
  end

  set_in_wireworld(wireworld, x, y, nextState)
end

