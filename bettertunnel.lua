local tArgs = {...}
if #tArgs ~= 1 then
    print("Usage: bettertunnel <length>")
    return
end

local length
if(tonumber(tArgs[1]) > 1) then
    length = tonumber(tArgs[1])
else
    print("Length must be greater than 1")
end

-- x,y,z
-- Blocks away from origin position
local pos = {0,0,0}

-- yaw, roll,
-- Measured counterclockwise from turtles facing position
local rotation = {0,0}

local collected = 0

-- Wraps rotation to be within range 0 -> 3
local function rotation_wrapper(rotation_num)
    while rotation_num > 3 do
        rotation_num = rotation_num - 4
    end

    while rotation_num < 0 do
        rotation_num = rotation_num + 4
    end

    return rotation_num
end

local function return_to_chest(go_back)
    print("Returning to chest")
    local x_pos = pos[1]
    turnLeft()
    turnLeft()
    goForward(math.abs(x_pos))
    unload(true)
    if(go_back) then
        turnLeft()
        turnLeft()
        goForward(math.abs(x_pos))
    end
end


local function digUpDown()
    -- Dig until all overhead gravel is gone.
    while turtle.detectUp() do
        turtle.digUp()
        sleep(0.25)
    end

    if turtle.detectDown() then
        turtle.digDown()
    end
end

-- Stolen from excavate program
function unload( _bKeepOneFuelStack )
	print( "Unloading items..." )
	for n=1,16 do
		local nCount = turtle.getItemCount(n)
		if nCount > 0 then
			turtle.select(n)
			local bDrop = true
			if _bKeepOneFuelStack and turtle.refuel(0) then
				bDrop = false
				_bKeepOneFuelStack = false
			end
			if bDrop then
				turtle.drop()
			end
		end
	end
	collected = 0
	turtle.select(1)
end

-- Also stolen from excavate
function inventoryFull()
	local bFull = true
	local nTotalItems = 0
	for n=1,16 do
		local nCount = turtle.getItemCount(n)
		if nCount == 0 then
			bFull = false
		end
		nTotalItems = nTotalItems + nCount
	end

	if nTotalItems > collected then
		collected = nTotalItems
	end

	if bFull then
		print( "No empty slots left." )
		return true
	end
	return false
end

function digForward()
    while turtle.detect() do
        turtle.dig()
        sleep(0.25)
    end
end

function turnLeft()
    turtle.turnLeft()
    rotation[1] = rotation_wrapper(rotation[1] + 1)
    print("rotation " .. tostring(rotation[1]))
end

function turnRight()
    turtle.turnRight()
    rotation[1] = rotation_wrapper(rotation[1] - 1)
    print("rotation " .. tostring(rotation[1]))
end

function goForward(blocks)
    local i = 0
    while(turtle.getFuelLevel() < blocks) do
        turtle.refuel(1)
    end
    while(i < blocks) do
        digForward()

        while not turtle.forward() do
            digForward()
        end
        -- Update position vector
        if rotation[1] == 0 then -- FORWARD
            pos[1] = pos[1] +  1
        elseif rotation[1] == 2 then -- BACKWARD
            pos[1] = pos[1] - 1
        elseif rotation[1] == 1 then -- LEFT
            pos[2] = pos[2] - 1
        elseif rotation[1] == 3 then -- RIGHT
            pos[2] = pos[2] + 1
        end

        i = i +1
        print("X Pos " .. tostring(pos[1]))
        print("Y Pos " .. tostring(pos[2]))
        print("Z Pos " .. tostring(pos[3]))
    end
end

while pos[2] ~= length do
    if(turtle.getFuelLevel() < 5) then
        turtle.refuel(1)
    end
    digUpDown()

    -- Dig blocks to the left
    turnLeft()
    goForward(1)
    digUpDown()

    -- Dig blocks to the right
    turnRight()
    turnRight()

    goForward(2)
    digUpDown()

    -- Return to origin
    turnLeft()
    turnLeft()
    goForward(1)
    turnRight()

    -- Dig forward
    goForward(1)

    if(inventoryFull()) then
        return_to_chest(true)
    end
end
return_to_chest(false)
