WIREWORLD_STATES = {
  EMPTY = 0,
  CONDUCTOR = 1,
  HEAD = 2,
  TAIL = 3
}

function new_wireworld(width, height, title)
  local board = { } 

  for i = 0, width do for j = 0, height do
    board[i + j * width] = WIREWORLD_STATES.EMPTY
  end end

  return {
    width = width,
    height = height,
    title = title,
    board = board
  }
end

function outside_boundaries(wireworld, x, y)
  return (x < 0) or (y < 0) or (x > wireworld.width) or (y > wireworld.height)
end

function get_from_wireworld(wireworld, x, y)
  if outside_boundaries(wireworld, x, y) then
    return nil
  else
    return wireworld.board[x + wireworld.width * y]
  end
end

function get_coerced_from_wireworld(wireworld, x, y)
  return get_from_wireworld(wireworld, x, y) or WIREWORLD_STATES.EMPTY
end

function set_in_wireworld(wireworld, x, y, what)
  wireworld.board[x + wireworld.width * y] = what
end

function switch_conductor(wireworld, x, y)
  if outside_boundaries(wireworld, x, y) then
    return
  end

  local state = get_coerced_from_wireworld(wireworld, x, y)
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

function update_wireworld(wireworld)
  local new_board = new_wireworld(wireworld.width, wireworld.height) 

  for i = 0, wireworld.width do for j = 0, wireworld.height do
   local current_state = get_coerced_from_wireworld(wireworld, i, j) 
   local next_state = WIREWORLD_STATES.EMPTY

   if current_state == WIREWORLD_STATES.CONDUCTOR then
     local head_count = 0

     for di = -1, 1 do for dj = -1, 1 do
       local neighbour = get_from_wireworld(wireworld, i + di, j + dj)

       if neighbour == WIREWORLD_STATES.HEAD then
         head_count = head_count + 1
       end
     end end

     if head_count == 1 or head_count == 2 then
       next_state = WIREWORLD_STATES.HEAD
     else
       next_state = WIREWORLD_STATES.CONDUCTOR
     end
   elseif current_state == WIREWORLD_STATES.HEAD then
     next_state = WIREWORLD_STATES.TAIL
   elseif current_state == WIREWORLD_STATES.TAIL then
     next_state = WIREWORLD_STATES.CONDUCTOR
   end

   new_board[i + j * wireworld.width] = next_state
  end end

  wireworld.board = new_board
  return wireworld
end

function trigger_wireworld_update(wireworld, update_tick)
  local co = coroutine.create(function()
    local new_board = new_wireworld(wireworld.width, wireworld.height) 
    local no_steps = wireworld.width * wireworld.height
    local yield_steps = math.floor(no_steps / update_tick)
    local until_yield = yield_steps

    for i = 0, wireworld.width do for j = 0, wireworld.height do
     local current_state = get_coerced_from_wireworld(wireworld, i, j) 
     local next_state = WIREWORLD_STATES.EMPTY

     if current_state == WIREWORLD_STATES.CONDUCTOR then
       local head_count = 0

       for di = -1, 1 do for dj = -1, 1 do
         local neighbour = get_from_wireworld(wireworld, i + di, j + dj)

         if neighbour == WIREWORLD_STATES.HEAD then
           head_count = head_count + 1
         end
       end end

       if head_count == 1 or head_count == 2 then
         next_state = WIREWORLD_STATES.HEAD
       else
         next_state = WIREWORLD_STATES.CONDUCTOR
       end
     elseif current_state == WIREWORLD_STATES.HEAD then
       next_state = WIREWORLD_STATES.TAIL
     elseif current_state == WIREWORLD_STATES.TAIL then
       next_state = WIREWORLD_STATES.CONDUCTOR
     end

     new_board[i + j * wireworld.width] = next_state

     until_yield = until_yield - 1
     if until_yield == 0 then
       until_yield = yield_steps
       coroutine.yield()
     end
    end end

    wireworld.board = new_board
    return wireworld
  end)

  return co
end

function clean_wireworld(wireworld)
  local new_board = new_wireworld(wireworld.width, wireworld.height) 

  for i = 0, wireworld.width do for j = 0, wireworld.height do
   local current_state = get_coerced_from_wireworld(wireworld, i, j) 
   local next_state = WIREWORLD_STATES.EMPTY

   if current_state == WIREWORLD_STATES.CONDUCTOR then
     next_state = WIREWORLD_STATES.CONDUCTOR
   elseif current_state == WIREWORLD_STATES.HEAD then
     next_state = WIREWORLD_STATES.CONDUCTOR
   elseif current_state == WIREWORLD_STATES.TAIL then
     next_state = WIREWORLD_STATES.CONDUCTOR
   end

   new_board[i + j * wireworld.width] = next_state
  end end

  return {
    board = new_board,
    width = wireworld.width,
    height = wireworld.height,
    title = wireworld.title
  }
end


