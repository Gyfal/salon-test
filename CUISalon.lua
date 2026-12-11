local dgs = exports.dgs
local PADDING = 14
local CONTROL_HEIGHT = 28
local GAP = 8

SalonUI = { }
SalonUI.__index = SalonUI

local function BindClick( element, callback )
	addEventHandler( "onDgsMouseClickUp", element, function( button )
		if button == "left" then
			callback( )
		end
	end, false )
end

function SalonUI.Create( action, plate, callbacks )
	local is_buying = action == SALON_ACTION.BUY
	local is_selling = action == SALON_ACTION.SELL
	local screen_width, screen_height = guiGetScreenSize( )
	local width = math.min( is_buying and 520 or 410, screen_width - PADDING * 2 )
	local height = is_buying and 178 or 156
	local y = is_buying and screen_height - height - PADDING or ( screen_height - height ) / 2
	local title = is_buying and "Автосалон" or is_selling and "Продажа автомобиля" or "Замена номера"
	local window = dgs:dgsCreateWindow( ( screen_width - width ) / 2, y, width, height, title, false )
	if not isElement( window ) then
		return false
	end

	dgs:dgsWindowSetCloseButtonEnabled( window, false )
	dgs:dgsWindowSetSizable( window, false )
	dgs:dgsWindowSetMovable( window, false )

	local self = setmetatable( { window = window, controls = { } }, SalonUI )
	local function Abort( )
		self:Destroy( )
		return false
	end

	local body_width = width - PADDING * 2
	local form_width = body_width

	if is_buying then
		local picker_size = 110
		form_width = body_width - picker_size - GAP
		local picker = dgs:dgsCreateColorPicker( "HSVRing", width - PADDING - picker_size, 12, picker_size, picker_size, false, window )
		if not isElement( picker ) then
			return Abort( )
		end
		dgs:dgsColorPickerSetColor( picker, 255, 255, 255, 255 )
		table.insert( self.controls, picker )
		addEventHandler( "onDgsColorPickerChange", picker, function( )
			local red, green, blue = dgs:dgsColorPickerGetColor( picker, "RGB" )
			callbacks.color( red, green, blue )
		end, false )

		local arrow_width = 32
		local left = dgs:dgsCreateButton( PADDING, 10, arrow_width, CONTROL_HEIGHT, "<", false, window )
		local right = dgs:dgsCreateButton( PADDING + form_width - arrow_width, 10, arrow_width, CONTROL_HEIGHT, ">", false, window )
		self.offer = dgs:dgsCreateLabel( PADDING + arrow_width, 10, form_width - arrow_width * 2, CONTROL_HEIGHT, "", false, window )
		if not isElement( left ) or not isElement( right ) or not isElement( self.offer ) then
			return Abort( )
		end
		dgs:dgsSetProperty( self.offer, "alignment", { "center", "center" } )
		table.insert( self.controls, left )
		table.insert( self.controls, right )
		BindClick( left, function( ) callbacks.select( -1 ) end )
		BindClick( right, function( ) callbacks.select( 1 ) end )
	end

	if is_selling then
		dgs:dgsCreateLabel( PADDING, 12, form_width, CONTROL_HEIGHT, "Продать автомобиль " .. plate .. " без выплаты?", false, window )
	else
		local plate_y = is_buying and 46 or 14
		local image_width = 90
		local image = dgs:dgsCreateImage( PADDING, plate_y, image_width, 32, "img/number.png", false, window )
		if isElement( image ) then
			dgs:dgsSetEnabled( image, false )
		end
		local offset = image_width + GAP
		self.plate = dgs:dgsCreateEdit( PADDING + offset, plate_y, form_width - offset, CONTROL_HEIGHT, plate or "", false, window )
		if not isElement( self.plate ) then
			return Abort( )
		end
		dgs:dgsEditSetMaxLength( self.plate, SALON_PLATE_LENGTH )
		dgs:dgsEditSetPlaceHolder( self.plate, SALON_PLATE_EXAMPLE )
		table.insert( self.controls, self.plate )
	end

	local button_y = is_buying and 84 or 54
	local button_width = ( form_width - GAP ) / 2
	local submit_text = is_buying and "Купить" or is_selling and "Продать" or "Сохранить"
	self.submit = dgs:dgsCreateButton( PADDING, button_y, button_width, CONTROL_HEIGHT, submit_text, false, window )
	local cancel = dgs:dgsCreateButton( PADDING + button_width + GAP, button_y, button_width, CONTROL_HEIGHT, "Отмена", false, window )
	local status_y = button_y + CONTROL_HEIGHT + 4
	self.status = dgs:dgsCreateLabel( PADDING, status_y, body_width, 33, "", false, window )
	if not isElement( self.submit ) or not isElement( cancel ) or not isElement( self.status ) then
		return Abort( )
	end
	dgs:dgsSetProperty( self.status, "wordbreak", true )

	BindClick( self.submit, function( )
		callbacks.submit( self.plate and dgs:dgsGetText( self.plate ) or false )
	end )
	BindClick( cancel, callbacks.close )
	table.insert( self.controls, self.submit )
	table.insert( self.controls, cancel )

	return self
end

function SalonUI:SetOffer( offer )
	dgs:dgsSetText( self.offer, ( "%s  |  $%d" ):format( getVehicleNameFromModel( offer.model ), offer.price ) )
end

function SalonUI:SetBusy( busy, message )
	for _, control in ipairs( self.controls ) do
		dgs:dgsSetEnabled( control, not busy )
	end
	dgs:dgsSetText( self.status, message )
end

function SalonUI:Destroy( )
	if isElement( self.window ) then
		destroyElement( self.window )
	end
end
