SalonStorage = { }

local connection

local function Query( sql, ... )
	-- Local indexed operations finish in the same Lua turn as their gameplay effects.
	local handle = dbQuery( connection, sql, ... )
	if not handle then
		return false
	end

	local rows, affected_rows, error_message = dbPoll( handle, -1 )
	if not rows then
		outputDebugString( "[salon] SQLite: " .. tostring( error_message ), 1 )
	end
	return rows, affected_rows
end

function SalonStorage.Start( )
	connection = dbConnect( "sqlite", "salon.db", "", "", "batch=0" )
	if not connection then
		outputDebugString( "[salon] Не удалось открыть salon.db", 1 )
		return false
	end

	return Query( [[
		CREATE TABLE IF NOT EXISTS vehicles (
			owner TEXT PRIMARY KEY NOT NULL,
			plate TEXT NOT NULL UNIQUE,
			model INTEGER NOT NULL,
			red INTEGER NOT NULL,
			green INTEGER NOT NULL,
			blue INTEGER NOT NULL
		)
	]] )
end

function SalonStorage.Find( owner )
	local rows = Query( "SELECT plate, model, red, green, blue FROM vehicles WHERE owner = ?", owner )
	return rows and rows[ 1 ], not not rows
end

function SalonStorage.HasPlate( plate )
	local rows = Query( "SELECT 1 FROM vehicles WHERE plate = ?", plate )
	return rows and rows[ 1 ] ~= nil, not not rows
end

function SalonStorage.Insert( owner, plate, model, red, green, blue )
	local rows, affected_rows = Query( "INSERT OR IGNORE INTO vehicles (owner, plate, model, red, green, blue) VALUES (?, ?, ?, ?, ?, ?)",
		owner, plate, model, red, green, blue )
	return rows and affected_rows == 1
end

function SalonStorage.UpdatePlate( owner, plate )
	local rows, affected_rows = Query( "UPDATE OR IGNORE vehicles SET plate = ? WHERE owner = ?", plate, owner )
	return rows and affected_rows == 1
end

function SalonStorage.Remove( owner )
	local rows, affected_rows = Query( "DELETE FROM vehicles WHERE owner = ?", owner )
	return rows and affected_rows == 1
end
