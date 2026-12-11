local PICKUP_MODEL = 1318
local SERVICE_RADIUS = 4
local FIRST_SHOWROOM_DIMENSION = 30000
local LAST_SHOWROOM_DIMENSION = 65535
local VEHICLE_SPAWN_OFFSET = 5
local PICKUP_EXIT_OFFSET = 2

local ready_players = { }
local sessions = { }
local vehicles = { }
local offers = { }
local storage_ready

for _, offer in ipairs( SALON_CATALOG ) do
	offers[ offer.model ] = offer
end

local function SendResult( player, success, message )
	triggerClientEvent( player, SALON_EVENT.RESULT, resourceRoot, success, message )
end

local function IsInShowroom( player, session )
	return getElementDimension( player ) == session.dimension
		and getElementInterior( player ) == SALON_SHOWROOM.interior
end

local function ReleaseCamera( player )
	if getCameraTarget( player ) then
		return
	end

	local matrix = { getCameraMatrix( player ) }
	for index, coordinate in ipairs( SALON_SHOWROOM.camera ) do
		local current = matrix[ index ]
		if type( current ) ~= "number" or math.abs( current - coordinate ) > 0.001 then
			return
		end
	end
	setCameraTarget( player, player )
end

local function CloseSession( player, skip_return )
	local session = sessions[ player ]
	sessions[ player ] = nil

	if not session then
		return false
	end
	local origin = session.return_to
	if origin then
		if not skip_return and not isPedDead( player ) then
			if IsInShowroom( player, session ) then
				setElementInterior( player, origin.interior )
				setElementDimension( player, origin.dimension )
				setElementPosition( player, origin.x, origin.y, origin.z )
			end
			setElementFrozen( player, origin.frozen )
		end
		ReleaseCamera( player )
	end
	return true
end

local function AllocateDimension( )
	local used = { }
	for _, player in ipairs( getElementsByType( "player" ) ) do
		used[ getElementDimension( player ) ] = true
	end
	for dimension = FIRST_SHOWROOM_DIMENSION, LAST_SHOWROOM_DIMENSION do
		if not used[ dimension ] then
			return dimension
		end
	end
end

local function DestroyOwnedVehicle( player )
	local vehicle = vehicles[ player ]
	if isElement( vehicle ) then
		destroyElement( vehicle )
	end
	vehicles[ player ] = nil
end

local function SpawnOwnedVehicle( player, record )
	DestroyOwnedVehicle( player )

	local x, y, z = getElementPosition( player )
	local _, _, heading = getElementRotation( player )
	local angle = math.rad( heading )
	local vehicle = createVehicle( record.model, x + math.cos( angle ) * VEHICLE_SPAWN_OFFSET,
		y + math.sin( angle ) * VEHICLE_SPAWN_OFFSET, z + 1, 0, 0, heading )
	if not vehicle then
		outputDebugString( "[salon] Не удалось создать купленный автомобиль", 2 )
		return false
	end

	setElementDimension( vehicle, getElementDimension( player ) )
	setElementInterior( vehicle, getElementInterior( player ) )
	setVehicleColor( vehicle, record.red, record.green, record.blue )
	vehicles[ player ] = vehicle
	return true
end

local function IsNearPickup( player, pickup )
	if getElementInterior( player ) ~= 0 or getElementDimension( player ) ~= 0 then
		return false
	end
	local x, y, z = getElementPosition( player )
	return getDistanceBetweenPoints3D( x, y, z, pickup.x, pickup.y, pickup.z ) <= SERVICE_RADIUS
end

local function OpenSession( player, pickup )
	if not storage_ready or not ready_players[ player ] or sessions[ player ] or isPedInVehicle( player ) or isPedDead( player )
		or not IsNearPickup( player, pickup ) then
		return
	end

	local owned, ok = SalonStorage.Find( getPlayerSerial( player ) )
	if not ok then
		outputChatBox( "База автосалона недоступна.", player )
		return
	end
	if pickup.action ~= SALON_ACTION.BUY and not owned then
		outputChatBox( "У вас нет автомобиля.", player )
		return
	end

	local dimension
	local session = { pickup = pickup }
	if pickup.action == SALON_ACTION.BUY then
		if owned then
			outputChatBox( "У вас уже есть автомобиль.", player )
			return
		end
		dimension = AllocateDimension( )
		if not dimension then
			outputChatBox( "Сейчас все места в автосалоне заняты.", player )
			return
		end
		session.return_to = {
			x = pickup.x - PICKUP_EXIT_OFFSET,
			y = pickup.y - PICKUP_EXIT_OFFSET,
			z = pickup.z,
			interior = getElementInterior( player ),
			dimension = getElementDimension( player ),
			frozen = isElementFrozen( player ),
		}
		session.dimension = dimension
		setElementInterior( player, SALON_SHOWROOM.interior )
		setElementDimension( player, dimension )
		setElementPosition( player, unpack( SALON_SHOWROOM.player ) )
		setElementFrozen( player, true )
		setCameraMatrix( player, unpack( SALON_SHOWROOM.camera ) )
	end

	sessions[ player ] = session
	triggerClientEvent( player, SALON_EVENT.OPEN, resourceRoot, pickup.action, dimension or false, owned and owned.plate or false )
end

local function IsColorChannel( value )
	return type( value ) == "number" and value >= 0 and value <= 255 and value % 1 == 0
end

local function BuyVehicle( player, owner, offer, plate, red, green, blue )
	if not offer or not IsColorChannel( red ) or not IsColorChannel( green ) or not IsColorChannel( blue ) then
		return false, "Некорректная модель или цвет автомобиля."
	end
	if getPlayerMoney( player ) < offer.price then
		return false, "У вас недостаточно денег."
	end

	if not takePlayerMoney( player, offer.price ) then
		return false, "Не удалось списать стоимость автомобиля."
	end
	if not SalonStorage.Insert( owner, plate, offer.model, red, green, blue ) then
		givePlayerMoney( player, offer.price )
		return false, "Не удалось сохранить автомобиль."
	end

	CloseSession( player )
	local spawned = SpawnOwnedVehicle( player, { model = offer.model, red = red, green = green, blue = blue } )
	return true, spawned and "Автомобиль куплен." or "Автомобиль куплен и появится при следующем возрождении."
end

local function Submit_handler( model, number, red, green, blue )
	local player = client
	local session = player and sessions[ player ]
	if not session then
		return
	end

	local action = session.pickup.action
	if isPedDead( player ) or isPedInVehicle( player )
		or ( action == SALON_ACTION.BUY and not IsInShowroom( player, session ) )
		or ( action ~= SALON_ACTION.BUY and not IsNearPickup( player, session.pickup ) ) then
		CloseSession( player )
		SendResult( player, true, "Сеанс автосалона завершён. Подойдите к пикапу снова." )
		return
	end

	local owner = getPlayerSerial( player )
	local owned, ok = SalonStorage.Find( owner )
	if not ok then
		SendResult( player, false, "База автосалона недоступна." )
		return
	end
	if ( action == SALON_ACTION.BUY and owned ) or ( action ~= SALON_ACTION.BUY and not owned ) then
		SendResult( player, false, owned and "У вас уже есть автомобиль." or "У вас нет автомобиля." )
		return
	end

	local success, message
	if action == SALON_ACTION.SELL then
		success = SalonStorage.Remove( owner )
		if success then
			DestroyOwnedVehicle( player )
		end
		message = success and "Автомобиль продан." or "Не удалось продать автомобиль."
	else
		local plate = NormalizeSalonPlate( number )
		if not plate then
			SendResult( player, false, "Формат номера: " .. SALON_PLATE_EXAMPLE )
			return
		end

		if not owned or owned.plate ~= plate then
			local occupied, loaded = SalonStorage.HasPlate( plate )
			if not loaded or occupied then
				SendResult( player, false, occupied and "Этот номер уже занят." or "Не удалось проверить номер." )
				return
			end
		end

		if action == SALON_ACTION.BUY then
			success, message = BuyVehicle( player, owner, offers[ model ], plate, red, green, blue )
		else
			success = SalonStorage.UpdatePlate( owner, plate )
			message = success and "Номер автомобиля изменён." or "Не удалось сохранить номер."
		end
	end

	if success then
		CloseSession( player )
	end
	SendResult( player, success, message )
end

addEvent( SALON_EVENT.SUBMIT, true )
addEventHandler( SALON_EVENT.SUBMIT, resourceRoot, Submit_handler, false )
addEvent( SALON_EVENT.CLOSE, true )
addEventHandler( SALON_EVENT.CLOSE, resourceRoot, function( )
	if client then
		CloseSession( client )
	end
end, false )

addEventHandler( "onResourceStart", resourceRoot, function( )
	storage_ready = SalonStorage.Start( )
	if not storage_ready then
		cancelEvent( )
		return
	end

	for _, location in ipairs( SALON_PICKUP ) do
		local pickup = createPickup( location.x, location.y, location.z, 3, PICKUP_MODEL, 0 )
		addEventHandler( "onPickupHit", pickup, function( player )
			cancelEvent( )
			OpenSession( player, location )
		end, false )
	end
end, false )

local function RestoreOwnedVehicle( player )
	local record = SalonStorage.Find( getPlayerSerial( player ) )
	if record then
		SpawnOwnedVehicle( player, record )
	end
end

addEventHandler( "onPlayerResourceStart", root, function( loaded_resource )
	if loaded_resource ~= getThisResource( ) then
		return
	end

	ready_players[ source ] = true
	if storage_ready and getCameraTarget( source ) and not isPedDead( source ) and not isElement( vehicles[ source ] ) then
		RestoreOwnedVehicle( source )
	end
end )

local function FinishInterruptedSession( player, skip_return )
	if CloseSession( player, skip_return ) then
		SendResult( player, true, "Сеанс автосалона завершён." )
	end
end

local function OnPlayerWorldChange( )
	local session = sessions[ source ]
	if session and session.return_to and not IsInShowroom( source, session ) then
		FinishInterruptedSession( source )
	end
end
addEventHandler( "onElementDimensionChange", root, OnPlayerWorldChange )
addEventHandler( "onElementInteriorChange", root, OnPlayerWorldChange )

addEventHandler( "onPlayerSpawn", root, function( )
	FinishInterruptedSession( source, true )
	if storage_ready then
		RestoreOwnedVehicle( source )
	end
end )

addEventHandler( "onPlayerWasted", root, function( )
	FinishInterruptedSession( source, true )
end )

addEventHandler( "onPlayerQuit", root, function( )
	ready_players[ source ] = nil
	sessions[ source ] = nil
	DestroyOwnedVehicle( source )
end )

addEventHandler( "onResourceStop", resourceRoot, function( )
	for player in pairs( sessions ) do
		CloseSession( player )
	end
end, false )
