
-- Основное окно
local ans = {
    input = {}
}

local rex, settings = {}, {}
local sizeWin = {x=100, y=300}
local picSize = Vector2(1000, 385)

-- Импорт функций DGS
loadstring(exports.dgs:dgsImportFunction())()

local Font = dgsCreateFont( "font/verdana.ttf", 40 )  -- Create DGS custom font
local Font1 = dgsCreateFont( "font/verdana.ttf", 60 )  -- Create DGS custom font

local numberZnak = dxCreateTexture( "img/number.png" ); -- Картинка номерного знака
local screenW, screenH = guiGetScreenSize() 
local center = Vector2(screenW/2, screenH/2)


local BLACK = tocolor(0, 0, 0)



-- Загрузка GUI салона
addEvent("salonInit", true)
addEventHandler("salonInit", localPlayer, function() salonMenu(); end)

-- Удаление GUI при выходе из салона
addEvent("SalonCancel", true)
addEventHandler("SalonCancel",localPlayer, function() destroyAll(); end)

-- Изменение номера авто
addEvent("changeNumber", true)
addEventHandler("changeNumber", localPlayer, function() main(false); end)

-- Подтверждение продажи авто
addEvent("confirmSell", true)
addEventHandler("confirmSell", localPlayer, function() sellCar(); end)



-- Меню автосалона
function salonMenu()
    local rgb = {}    
    showCursor(true)

    -- Создание ТС
    rex['car'] = createVehicle (GLOBAL_VEHICLE[1]["id"], posCar[1], posCar[2], posCar[3], 0, 0, -45)
    setElementInterior (rex['car'] , 1 )
    setElementDimension(rex['car'] , getElementData(localPlayer, "salon > virtual"))
    rgb = {getVehicleColor(rex['car'], false)}
    rex["carID"] = 1;


    -- Создание GUI ( Стрелок, кнопок )
    rex["left"] = dgsCreateButton ( 50, center.y - (sizeWin.y/2), sizeWin.x, sizeWin.y, "<<<", false);
    rex["right"] = dgsCreateButton ( screenW - (sizeWin.x) - 50, center.y - (sizeWin.y/2), sizeWin.x, sizeWin.y, ">>>", false);
    rex["picker"] = dgsCreateColorPicker("HSVRing",center.x - 100,center.y + 200,200,200,false)
    rex["buy"] = dgsCreateButton ( center.x - 400 , center.y + 250, 200, 75, "Купить", false);
    rex["cancel"] = dgsCreateButton ( center.x + 200 , center.y + 250, 200, 75, "Отмена", false);

    
    -- Обработка кнопок
    addEventHandler("onDgsColorPickerChange",rex["picker"],function(RGB,HSL,HSV)
        rgb = {
            RGB[1], RGB[2], RGB[3]
        }
        setVehicleColor(rex['car'],RGB[1], RGB[2], RGB[3])
    end, false)

    addEventHandler ( "onDgsMouseClickUp", rex["right"],  function()  changeCar(true);  end, false)

    addEventHandler ( "onDgsMouseClickUp", rex["left"],   function()  changeCar(false );end, false)

    addEventHandler ( "onDgsMouseClickUp", rex["buy"],    function()  main(true, rgb)   end, false)

    addEventHandler ( "onDgsMouseClickUp", rex["cancel"], function()  destroyAll();     end, false)


end 


-- Удаление GUI

function destroyAll()
    triggerServerEvent("cancel", resourceRoot)
    for k, v in pairs(rex) do
        if isElement(v) then 
            destroyElement(v)
        end
    end 
    if isAlready(ans["window"]) then
        destroyElement (ans["window"])
    end
    ans = {
        input = {}
    }
    rex = {}
end
            


-- Измена автомобиля в салоне
function changeCar(bool)
    rex["carID"] = bool and rex["carID"] + 1 or rex["carID"] - 1
    
    if rex['car']:getModel() > 600 then rex['car']:setModel(GLOBAL_VEHICLE[1]["id"]) end
    if rex['car']:getModel() <= 400 then rex['car']:setModel(GLOBAL_VEHICLE[#GLOBAL_VEHICLE]["id"]) end

    if rex["carID"] < 1 then rex["carID"] = #GLOBAL_VEHICLE; end
    if not GLOBAL_VEHICLE[rex["carID"]] then rex["carID"] = 1; end
    

    rex['car']:setModel(GLOBAL_VEHICLE[rex["carID"]]["id"])
    rex['car']:setPosition(posCar[1], posCar[2], posCar[3])
    rex['car']:setRotation(0, 0, -45)
end



addEventHandler("onClientResourceStart", resourceRoot,
    function()
       outputChatBox "[Подсказка]: Чтобы активировать CRUD нажмите L"
       
      bindKey( "L", "down", sellCar ) 
    end
)
    --

function subMain ()
    main(true)
end 


-- Выбор номерного знака
function main(bool, colorCar)
    if isAlready(ans["window"]) then
        destroyElement (ans["window"])
        ans = {
            input = {}
        }
        showCursor(false)
        return 
    end 

    local msg = bool and "Укажите желаемый формат номера авто" or "Укажите новой номер автомобиля"

    ans["window"] = dgsCreateWindow(screenW/2 - picSize.x / 2, screenH/2 - picSize.y / 2, picSize.x , picSize.y, "Автосалон", false, _, _, _, tocolor(255,255,255,0), numberZnak, tocolor(255,255,255,255), tocolor(255,0,0,0), false)
    dgsWindowSetMovable (  ans["window"], false )
    dgsWindowSetSizable (  ans["window"], false )

    ans["label"] = dgsCreateLabel(0.3, 0.1, 0.95, 0.5, msg ,true, ans["window"], color or 0xFFF00000, 2,2)

    ans["input"][1] = dgsCreateEdit(0.205, 0.39, 0.078, 0.23, "А", true, ans["window"], tocolor(0, 0, 0 ), 1, 1, _, tocolor(255,255,255))
    dgsSetFont(ans["input"][1], Font)
    dgsSetProperty(ans["input"][1],"alignment",{"center","center"})
    dgsSetProperty ( ans["input"][1], "maxLength" , 1 )
    dgsSetProperty(ans["input"][1],"caretColor", tocolor(255,0,0))


    ans["input"][2] = dgsCreateEdit(0.285, 0.32, 0.235, 0.295, "000", true, ans["window"], tocolor(0, 0, 0 ), 1, 2, _, tocolor(255,255,255, 255))
    dgsSetFont(ans["input"][2], Font1)
    dgsSetProperty(ans["input"][2],"alignment",{"center","center"})
    dgsSetProperty ( ans["input"][2] , "maxLength" , 3 )
    dgsSetProperty ( ans["input"][2] , "padding" , { -15 , 0})
    dgsSetProperty(ans["input"][2],"caretColor", tocolor(255,0,0))

    ans["input"][3] = dgsCreateEdit(0.526, 0.37, 0.15, 0.246, "АА", true, ans["window"], tocolor(0, 0, 0 ), 1, 1, _, tocolor(255,255,255, 255))
    dgsSetFont(ans["input"][3], Font)
    dgsSetProperty(ans["input"][3],"alignment",{"center","center"})
    dgsSetProperty ( ans["input"][3] , "maxLength" , 2 )
    dgsSetProperty(ans["input"][3],"caretColor", tocolor(255,0,0))
    dgsSetProperty ( ans["input"][3] , "padding" , { -15 , 0})

    ans["input"][4] = dgsCreateEdit(0.705, 0.314, 0.11, 0.23, "777", true, ans["window"], tocolor(0, 0, 0 ), 1, 2, _, tocolor(255,255,255))
    dgsSetFont(ans["input"][4], Font)
    dgsSetProperty(ans["input"][4],"alignment",{"center","center"})
    dgsSetProperty ( ans["input"][4] , "maxLength" , 3 )
    dgsSetProperty ( ans["input"][4] , "padding" , { 0 , 0})
    dgsSetProperty(ans["input"][4],"caretColor", tocolor(255,0,0))

    dgsSetInputMode("no_binds_when_editing") -- Отключение всего чтоб ничего не мешало печатать ;)


    
    ans["create"] = dgsCreateButton ( 0.17, 0.8, 0.3, 0.1, "Сохранить", true, ans["window"]);

    addEventHandler ( "onDgsMouseClickUp", ans["create"], function()
        local test = {}
        for k, v in pairs(ans["input"]) do
            test[k] =  dgsGetText(v)
        end
        local new = table.concat(test)
        if bool then 
            triggerServerEvent("buyCar", resourceRoot, rex["carID"], new, colorCar)
        else
            triggerServerEvent("changeNumber", resourceRoot, new)
        end 
    end, false)


    ans["back"] = dgsCreateButton ( 0.55, 0.8, 0.3, 0.1, "Отменить", true, ans["window"]);

    addEventHandler ( "onDgsMouseClickUp", ans["back"], function()
        destroyElement (ans["window"])
        ans = {
            input = {}
        }
        if not bool then
            showCursor(false)
        end 
    end, false)

    showCursor(true)

    --triggerServerEvent("buyCar", resourceRoot, rex["carID"])
end


sellMenu = {}
function sellCar()
   if isAlready(sellMenu["window"]) then
       destroySell()
       return 
   end 
   sellMenu["window"] =  dgsCreateWindow(100,50,500,200,"Продать авто",false)
   --getVehicleName
   sellMenu["label"] = dgsCreateLabel(0.23, 0.2, 0.8, 0.3, "Вы действительно хотите продать свой майбах?" ,true, sellMenu["window"], color or 0xFFF00000,1,1) 	
   sellMenu["yes"] = dgsCreateButton ( 0.17, 0.4, 0.3, 0.2, "Продать", true,  sellMenu["window"]);
   sellMenu["no"] = dgsCreateButton ( 0.55, 0.4, 0.3, 0.2, "Отмена", true,    sellMenu["window"]);
   showCursor(true)

   dgsWindowSetMovable (  sellMenu["window"], false )
   dgsWindowSetSizable (  sellMenu["window"], false )
   dgsCenterElement(sellMenu["window"])
   
   addEventHandler ( "onDgsMouseClickUp", sellMenu["yes"], function()
    triggerServerEvent("sellCar", resourceRoot)
    destroySell()
   end, false)

    addEventHandler ( "onDgsMouseClickUp", sellMenu["no"], function() destroySell()  end, false)

end 


function destroySell()
    destroyElement (sellMenu["window"])
    sellMenu["window"] = nil
    showCursor(false)
end 

addEventHandler("onClientKey", root, function(btn)
  if btn == "escape" and getElementData(localPlayer, "salon > sp") then
      destroyAll();
      cancelEvent();
  end
end)








-- Создание текста на пикапе с возможность обходить обьект(Чтоб сквозь стены не смотреть)
function dxDrawTextOnElement(x,y,z,text,height,distance,R,G,B,alpha,size,font,offset)
	local x2, y2, z2 = getCameraMatrix()
	local distance = distance or 20
	local height = height or 1

	if (isLineOfSightClear(x, y, z, x2, y2, z2,true,false,false,false,false)) then
		local sx, sy = getScreenFromWorldPosition(x, y, z+height)
		if(sx) and (sy) then
			local distanceBetweenPoints = getDistanceBetweenPoints3D(x, y, z, x2, y2, z2)
			if(distanceBetweenPoints < distance) then
				dxDrawText(text, sx+2, offset and sy + offset or sy+2, sx, sy, tocolor(R or 255, G or 255, B or 255, alpha or 255), (size or 1)-(distanceBetweenPoints / distance), font or "arial", "center", "top",false,false,false,true)
			end
		end
	end
end




addEventHandler("onClientRender", getRootElement(), 
function ()
    for k, v in pairs(GLOBAL_PICKUP) do 
        dxDrawTextOnElement(v[1],v[2],v[3],v[4],1,15,236,147,106,255,2,"default")
    end
    if rex["carID"] then
        local nameCar = getVehicleNameFromModel(GLOBAL_VEHICLE[rex["carID"]]["id"])
        local price   =   GLOBAL_VEHICLE[rex["carID"]]["price"]
        dxDrawText(("%s : %d$"):format(nameCar, price), center.x + 380, center.y - 300, 500, 500, BLACK, 5 , "arial", "center", "top",false,false,false,true)
    end 
end)





