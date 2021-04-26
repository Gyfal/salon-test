local block = {}
local markers = {}
local lower = utf8.lower;
local CRUDConnection = false


local virtual = {}
addEvent("changeNumber", true)
addEvent("buyCar", true)
addEvent("sellCar", true)
addEvent("cancel", true)


addEventHandler("changeNumber",resourceRoot, function(newNumber)
    local client = client;
    local newNumber = lower(newNumber)
    if not pregFind(newNumber, "^[a-zа-я]{1}[0-9]{3}[a-zа-я]{2}[0-9]{3}", 16) then outputChatBox ("#FF0000[Ошибка] #FFFFFFНеправильно указан формат номера", client, 255, 255, 255, true ) return false end;
    if isPlayerHaveAuto(client) then 
        dbQuery(function(qh)
            local result = dbPoll(qh, -1)
                if result and #result > 0 then
                    outputChatBox ("#FF0000[Ошибка] #FFFFFFУказанный номер уже занят", client, 255, 255, 255, true )
                    return 
                else
                    dbExec(getDB(), "UPDATE `data` SET `number` = ? WHERE `data`.`serial` = ?", newNumber, getPlayerSerial(client))
                    outputChatBox ("#1FF000[Успешно] #FFFFFFВы успешно обновили номер автомобиля", client, 255, 255, 255, true )
                    refresh()    
                    triggerClientEvent(client, "SalonCancel", client)
                end
        end, getDB(), "SELECT * FROM data WHERE number = ? LIMIT 1", newNumber) --SELECT * FROM data WHERE login = ? LIMIT 1
    else
        outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас нет автомобиля", client, 255, 255, 255, true )
        cancelEvent()
    end 
end)


addEventHandler("sellCar", resourceRoot, function()
    if isPlayerHaveAuto(client) then 
        outputChatBox ("#1FF000[Успешно] #FFFFFFВы продали автомобиль", client, 255, 255, 255, true )
        dbExec(getDB(), "DELETE FROM `data` WHERE `serial` = ?", getPlayerSerial(client))
        if isElement(getElementData(client, "vehicle"))  then 
            destroyElement(getElementData(client, "vehicle"))
        end
        refresh()   
    else 
        outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас нет автомобиля", client, 255, 255, 255, true )
    end 
end)

-- Проверка на деньги/Наличие автомобиля
addEventHandler("buyCar", resourceRoot, function(idCar, number, color)
    if not (tonumber(color[1]) and tonumber(color[2]) and tonumber(color[3])) then return false end
    if client and tonumber(idCar) and number then
        if isPlayerHaveAuto(client) then outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас уже есть автомобиль", client, 255, 255, 255, true ) return; end 

        -- Если деньги есть и нет автомобиля
        if getPlayerMoney(client) > GLOBAL_VEHICLE[idCar]["price"] then 
            seachNumber(number, idCar,color, client)
        else    
            outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас недостаточно денег", client, 255, 255, 255, true )
        end
    end 
end)

addCommandHandler("tp", function(user)
    setElementDimension(user, 0)
    setElementPosition(user, GLOBAL_PICKUP[1][1] - 2, GLOBAL_PICKUP[1][2] -2, GLOBAL_PICKUP[1][3])
end)

-- Поиск номера и оформление авто
function seachNumber(num, idCar, colorCar, client)
    if not isDBLoad() then return end
    local num = lower(num)
    if not pregFind(num, "^[a-zа-я]{1}[0-9]{3}[a-zа-я]{2}[0-9]{3}", 16) then outputChatBox ("#FF0000[Ошибка] #FFFFFFНеправильно указан формат номера", client, 255, 255, 255, true ) return false end;
    dbQuery(function(qh)
        local result = dbPoll(qh, -1)
            if result and #result > 0 then
                outputChatBox ("#FF0000[Ошибка] #FFFFFFУказанный номер уже занят", client, 255, 255, 255, true )
                return 
            else 
                local queryString = dbPrepareString( getDB(), "INSERT INTO `data` (`serial`, `number`, `car`, `color`) VALUES")
                queryString = queryString .. dbPrepareString( getDB(), "(?, ?, ?, ?)", getPlayerSerial(client), num, GLOBAL_VEHICLE[idCar]["id"], toJSON(colorCar))
                    
                triggerClientEvent(client, "SalonCancel", client)
                dbExec(getDB(), queryString)
                
                
                takePlayerMoney(client, GLOBAL_VEHICLE[idCar]["price"])
                outputChatBox ("#1FF000[Успешно] #FFFFFFВы успешно купили автомобиль", client, 255, 255, 255, true )
                refresh()
                
            end
    end, getDB(), "SELECT * FROM data WHERE number = ? LIMIT 1", num) --SELECT * FROM data WHERE login = ? LIMIT 1
end 





function resetSP(user)
    client = client and client or user
    fadeCamera (client, true)
    setCameraTarget ( client, nil)
    setElementInterior ( client, 0 )
    setElementFrozen(client, false)
    setElementDimension(client, 0)
    setElementPosition(client, GLOBAL_PICKUP[1][1] - 2, GLOBAL_PICKUP[1][2] -2, GLOBAL_PICKUP[1][3])
    showCursor(client, false)
    setElementData(client, "salon > sp" , false)
    setElementData(client, "salon > virtual", 0)
    virtual[client] = nil;
end
addEventHandler("cancel", resourceRoot, resetSP)






local markers = {}
-- Создание маркеров входа
function createMarker()
    -- for k, v in pairs(GLOBAL_PICKUP) do
    --     markers[#markers] = createPickup(v[1], v[2], v[3], 3, 1318, 1)
    -- end 
end
addEventHandler("onResourceStart", resourceRoot, createMarker)

for k, v in pairs(GLOBAL_PICKUP) do
   markers[#markers + 1] = createPickup(v[1], v[2], v[3], 3, 1318, 1)
 end 


 -- Первый марке ( Покупка авто)
addEventHandler("onPickupHit", markers[1] , function(user)
   if not isDBLoad() then cancelEvent() end

   virtual[user] = checkVirtual()
   print(virtual[user])
   setElementInterior ( user, 1 )
   setElementDimension(user, virtual[user])
   setElementPosition ( user, 1400, -18, 1003 + 20 )
   setElementFrozen(user, true)
   fadeCamera(user, true, 5)
   setCameraMatrix(user, 1400, -18, 1003 + 1, 515, 150, 700 )
   setElementData(user, "salon > virtual", virtual[user])
   triggerClientEvent(user, "salonInit", user)
   setElementData(user, "salon > sp" , true)
end)


-- второй маркер ( Продажа авто )
addEventHandler("onPickupHit", markers[2] , function(user)
    if not isDBLoad() then cancelEvent() end
    if isPlayerHaveAuto(user) then
        triggerClientEvent(user,"confirmSell",user)
    else
        outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас нет автомобиля", user, 255, 255, 255, true )
    end 
 end)

 -- Третий маркер ( Смена номера авто )
 addEventHandler("onPickupHit", markers[3] , function(user)
    if isPlayerHaveAuto(user) then
        triggerClientEvent(user, "changeNumber", user)
    else
        outputChatBox ("#FF0000[Ошибка] #FFFFFFУ вас нет автомобиля", user, 255, 255, 255, true )
    end 
 end)
 

 function checkVirtual()
    local dimension = 101;
    for k, v in pairs(virtual) do
        if v > dimension then dimension = v end 
    end
    return dimension + 1
 end 


addEventHandler( "onResourceStop", resourceRoot,
    function( resource )
        for client, v in pairs(virtual) do
            resetSP(client)
        end 
   end
)

addEventHandler ( "onPlayerQuit", root, function()
   -- destroyElement(virtual[source]["handle"])
    virtual[source] = nil
end)





