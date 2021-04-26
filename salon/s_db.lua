
local lower = utf8.lower;
local CRUDConnection; 
local vehicleInfo = {}

function getDB()
    return CRUDConnection;
end 

function isDBLoad()
    return CRUDConnection and true or false;
end

function refresh()
    dbQuery(function(qh)
        local result = dbPoll(qh, -1)
              vehicleInfo = result;
    end, CRUDConnection, "SELECT * FROM data")
end 

local function CreateMySQLConnection()
    local players = getElementsByType ( "player" )
    -- Go through every player
        for playerKey, playerValue in ipairs(players) do
            -- Spawn them at the desired coordinates
            setElementPosition ( playerValue, GLOBAL_PICKUP[1][1] - 2, GLOBAL_PICKUP[1][2] -2, GLOBAL_PICKUP[1][3])
            fadeCamera ( playerValue, true)
            
            setCameraTarget ( playerValue, nil)
            setElementInterior ( playerValue, 0 )
        end

    CRUDConnection = dbConnect( "mysql", "dbname=players;host=127.0.0.1;charset=utf8", "root", "", "share=1")
    
    -- CRUDConnection = dbConnect( "mysql", "dbname=salon;host=127.0.0.1;charset = utf8",  "root", "", "share=1")
    if CRUDConnection then 
        print("[AUTOSHOP]: БД успешно загружено")       
       refresh()        
    else
        print("[AUTOSHOP]: Нет подключения К БД !!!!")
        setTimer(CreateMySQLConnection, 300, 1, false)
    end
end




function isPlayerHaveAuto(player)
    local player = getPlayerSerial(player)
    if not vehicleInfo    then return false end
    if not CRUDConnection then  return false   end 
    for k, v in pairs(vehicleInfo) do
        if player == v["serial"] then
            return true
        end 
    end
    return false 
end 




addCommandHandler("sed", function()
    --seachNumber("a000xx000")
end)


--SELECT * FROM `user`

addEventHandler("onResourceStart", resourceRoot, CreateMySQLConnection)





function giveCar ( )
    if isPlayerHaveAuto(source) then
        local serial = getPlayerSerial(source);
        for k, v in pairs(vehicleInfo) do
            if v["serial"] == serial then
                local color = fromJSON(v["color"])
                local x, y, z = getElementPosition ( source ) -- get the player's position
                local rotZ = getElementRotation ( source ) -- get the player's rotation around the Z axis in degrees
                x = x + ( ( math.cos ( math.rad ( rotZ ) ) ) * 5 ) -- calculate the X position of the vehicle
                y = y + ( ( math.sin ( math.rad ( rotZ ) ) ) * 5 ) -- calculate the Y position of the vehicle


                local newVehicle = createVehicle ( v["car"], x, y, z + 1, 0, 0, rotZ )
                setElementData(source, "vehicle", newVehicle, false)
                setVehicleColor(newVehicle, color[1],color[2],color[3] )
                return
            end 
        end
    end 
end
addEventHandler ( "onPlayerJoin", root, giveCar )




addEventHandler ( "onPlayerQuit", root, function()
    if getElementData(source, "vehicle") and isElement(getElementData(source, "vehicle")) then 
        destroyElement(getElementData(source, "vehicle"))
    end
end)


