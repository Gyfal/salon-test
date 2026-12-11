SALON_ACTION = {
	BUY = "buy",
	SELL = "sell",
	PLATE = "plate",
}

SALON_EVENT = {
	OPEN = "salon:open",
	SUBMIT = "salon:submit",
	CLOSE = "salon:close",
	RESULT = "salon:result",
}

SALON_PICKUP = {
	{ action = SALON_ACTION.BUY, x = -700, y = 971, z = 12.5, label = "Вход в автосалон" },
	{ action = SALON_ACTION.SELL, x = -700, y = 966, z = 12.5, label = "Продать автомобиль" },
	{ action = SALON_ACTION.PLATE, x = -700, y = 961, z = 12.5, label = "Изменить номер авто" },
}

SALON_CATALOG = {
	{ model = 401, price = 2000 },
	{ model = 402, price = 3000 },
	{ model = 404, price = 4000 },
	{ model = 405, price = 5000 },
	{ model = 410, price = 6000 },
	{ model = 411, price = 7000 },
	{ model = 412, price = 8000 },
	{ model = 413, price = 9000 },
	{ model = 415, price = 10000 },
	{ model = 419, price = 11000 },
	{ model = 426, price = 13000 },
}

SALON_SHOWROOM = {
	interior = 1,
	vehicle = { 1388.7, -16.29, 1001.5 },
	rotation = -45,
	camera = { 1400, -18, 1004, 1388.7, -16.29, 1001.5 },
	player = { 1400, -18, 1023 },
}

SALON_PLATE_EXAMPLE = "А000АА777"
SALON_PLATE_LENGTH = utf8.len( SALON_PLATE_EXAMPLE )

function NormalizeSalonPlate( value )
	if type( value ) ~= "string" or #value > SALON_PLATE_LENGTH * 4 then
		return false
	end

	if not pregFind( value, [[\A[a-zA-Zа-яА-Я][0-9]{3}[a-zA-Zа-яА-Я]{2}[0-9]{3}\z]], "u" ) then
		return false
	end
	return utf8.upper( value )
end
