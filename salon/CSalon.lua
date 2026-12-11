local DGS_RESOURCE = "dgs"
local INPUT_MODE = "no_binds_when_editing"
local LABEL_DISTANCE = 15

local ui
local preview
local selected_index
local paint
local pending
local previous_input_mode

local function CloseUI( )
	if ui then
		ui:Destroy( )
		ui = nil
	end
	if isElement( preview ) then
		destroyElement( preview )
	end
	preview, selected_index, paint, pending = nil, nil, nil, nil

	if previous_input_mode then
		if guiGetInputMode( ) == INPUT_MODE then
			guiSetInputMode( previous_input_mode )
		end
		previous_input_mode = nil
		showCursor( false )
	end
end

local function RequestClose( )
	CloseUI( )
	triggerServerEvent( SALON_EVENT.CLOSE, resourceRoot )
end

local function SetPaint( red, green, blue )
	paint = { red, green, blue }
	setVehicleColor( preview, red, green, blue )
end

local function SelectOffer( offset )
	selected_index = ( selected_index - 1 + offset ) % #SALON_CATALOG + 1
	local offer = SALON_CATALOG[ selected_index ]
	setElementModel( preview, offer.model )
	setVehicleColor( preview, unpack( paint ) )
	ui:SetOffer( offer )
end

local function Submit( number )
	if pending then
		return
	end

	if number ~= false and not NormalizeSalonPlate( number ) then
		ui:SetBusy( false, "Формат номера: " .. SALON_PLATE_EXAMPLE )
		return
	end

	local model = selected_index and SALON_CATALOG[ selected_index ].model or false
	local red, green, blue
	if paint then
		red, green, blue = unpack( paint )
	end
	if triggerServerEvent( SALON_EVENT.SUBMIT, resourceRoot, model, number, red, green, blue ) then
		pending = true
		ui:SetBusy( true, "Сохраняем…" )
	else
		ui:SetBusy( false, "Не удалось отправить запрос." )
	end
end

local function Open_handler( action, dimension, plate )
	CloseUI( )
	local dgs_resource = getResourceFromName( DGS_RESOURCE )
	if not dgs_resource or getResourceState( dgs_resource ) ~= "running" then
		outputChatBox( "[salon] Интерфейс DGS недоступен." )
		RequestClose( )
		return
	end

	if action == SALON_ACTION.BUY then
		local x, y, z = unpack( SALON_SHOWROOM.vehicle )
		preview = createVehicle( SALON_CATALOG[ 1 ].model, x, y, z, 0, 0, SALON_SHOWROOM.rotation )
		if not preview then
			outputChatBox( "[salon] Не удалось создать автомобиль для просмотра." )
			RequestClose( )
			return
		end

		setElementInterior( preview, SALON_SHOWROOM.interior )
		setElementDimension( preview, dimension )
		setElementFrozen( preview, true )
		setElementCollisionsEnabled( preview, false )
		selected_index = 1
		SetPaint( 255, 255, 255 )
	end

	ui = SalonUI.Create( action, plate, { close = RequestClose, submit = Submit, color = SetPaint, select = SelectOffer } )
	if not ui then
		outputChatBox( "[salon] Не удалось открыть окно автосалона." )
		RequestClose( )
		return
	end

	if selected_index then
		ui:SetOffer( SALON_CATALOG[ selected_index ] )
	end
	previous_input_mode = guiGetInputMode( )
	guiSetInputMode( INPUT_MODE )
	showCursor( true )
end

addEvent( SALON_EVENT.OPEN, true )
addEventHandler( SALON_EVENT.OPEN, resourceRoot, Open_handler, false )
addEvent( SALON_EVENT.RESULT, true )
addEventHandler( SALON_EVENT.RESULT, resourceRoot, function( success, message )
	pending = nil
	if success then
		CloseUI( )
		outputChatBox( "[salon] " .. message )
	elseif ui then
		ui:SetBusy( false, message )
	end
end, false )

addEventHandler( "onClientKey", root, function( key, pressed )
	if ui and key == "escape" and pressed then
		cancelEvent( )
		if not pending then
			RequestClose( )
		end
	end
end )

addEventHandler( "onClientResourceStop", root, function( stopped )
	if source == resourceRoot then
		CloseUI( )
	elseif ui and getResourceName( stopped ) == DGS_RESOURCE then
		RequestClose( )
	end
end )

addEventHandler( "onClientRender", root, function( )
	if getElementDimension( localPlayer ) ~= 0 or getElementInterior( localPlayer ) ~= 0 then
		return
	end

	local cam_x, cam_y, cam_z = getCameraMatrix( )
	for _, pickup in ipairs( SALON_PICKUP ) do
		local z = pickup.z + 1
		local distance = getDistanceBetweenPoints3D( cam_x, cam_y, cam_z, pickup.x, pickup.y, z )
		if distance < LABEL_DISTANCE and isLineOfSightClear( cam_x, cam_y, cam_z, pickup.x, pickup.y, z ) then
			local x, y = getScreenFromWorldPosition( pickup.x, pickup.y, z )
			if x then
				dxDrawText( pickup.label, x, y, x, y, tocolor( 236, 147, 106 ), 2 - distance / LABEL_DISTANCE,
					"default", "center", "top", false, false, true )
			end
		end
	end
end )
