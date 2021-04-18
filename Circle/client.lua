local animka = 4;
local rad = math.rad
local sw,sh = guiGetScreenSize()
local screenWidth, screenHeight = sw,sh;
local center = Vector2(sw/2, sh/2);
local font = dxCreateFont("JosefinSans.ttf", 16)

local keyApply =  "mouse1" -- click 
local tz = {};
local prew = {};
local anims = {};
local menuItem = {};

local GLOBAL_RADIUS = 80; -- Размер кружка

-- Фото для кружков
local pictures = {
    dxCreateTexture( "img/123.png" );
}

-- Сами круги 
local cycle = {
    [1] = {pictures[1], "label 1"};
    [2] = {pictures[1], "label 2"};
    [3] = {pictures[1], "label 3"};
    [4] = {pictures[1], "label 4"};
    [5] = {pictures[1], "label 5"};
    -- [6] = {pictures[1], "label 6"};
}


function menu(pos, radius, img, text, id)
    assert(type(pos) == "userdata", "Bad argument @ 'menu' [expected number at argument 1, got "..type(pos).."]")
    assert(type(radius) == "number", "Bad argument @ 'menu' [expected function at argument 2, got "..type(radius).."]")
    assert(type(img) == "userdata", "Bad argument @ 'menu' [expected number at argument 3, got "..type(img).."]")
    assert(type(id) == "number", "Bad argument @ 'menu' [expected function at argument 5, got "..type(id).."]")

    local set = {
        id = id;
        pos = pos;
        sRadius = radius;
        textLen = dxGetTextSize(text);
        text = text or "";
        radius = radius;
        alpha = 0;
        scale = 0;
        radiusBorder = 0;
        init = false;
        clck = false;
        hovered = false;
        photo = {
            offset = 0;
            size = Vector2(70,70);
            texture = img;
        };
    }
    

    -- anim loading
    animate(0, 255, builtins[4], 300, function(Aplha)
        set.alpha = Aplha;
    end)

    animate(30, set.sRadius + 10, animka, 250, 
    function(arr) 
        set.radius = arr;
    end,
    function()
        animate(set.sRadius + 10, set.sRadius, builtins[11], 300, 
            function(arr)
                set.radius = arr;
            end)
    end)


    function set:inition()
        return self.init or false
    end 

    function set:unload()
        animate(255, 0, builtins[4], 300, function(Aplha)
            set.alpha = Aplha;
        end, function()
            tz[self.id] = nil
        end)
        animate(set.sRadius, 0, animka, 250, 
        function(arr) 
            set.radius = arr;
            
        end)
    end 

    function set:getLabel()
        return self.text
    end 
    
    function set:clicked()
        if getKeyState(keyApply) then
            if not self.clck then 
                self.clck = true
                return self.clck;
            end
        else 
            self.clck = false;
            return self.clck;
        end 
    end 

    function set:setHovered(bool)
        self.hovered = bool
        if bool then
            animate(0, 20, builtins[1], 200, function(offset)
                self.photo.offset = offset;
            end)
            animate(0, 1, builtins[1],  200, function(num)
                self.scale = num;
            end)

            animate(self.radius , self.radius + 10, builtins[1],  100, function(num)
                self.radiusBorder = num;
            end)

        else
            animate(self.radiusBorder, 0, builtins[1],  1000, function(num)
                self.radiusBorder = num;
            end)

            animate(20, 0, builtins[1], 200, function(Aplha)
                self.photo.offset = Aplha;
            end)
            
            animate(1, 0, builtins[1],  200, function(num)
                self.scale = num;
            end)
            
        end 
        return self.hovered
    end


    function set:hover()
        if isCursorShowing( ) then
            local cx, cy = getCursorPosition( )
            local cx, cy = cx*sw, cy*sh
            return (pos.x-cx)^2+(pos.y-cy)^2 <= self.radius^2, self.id, self.text
        end
        return false
    end 

    function set:getHovered()
        return self.hovered
    end 

    function set:render()
        dxDrawCircle(self.pos["x"], self.pos["y"], self.radius, _, _, tocolor(255,255, 255, self.alpha));
        dxDrawImage (self.pos["x"] - (self.photo["size"].x / 2), self.pos["y"] - (self.photo["size"].y / 2) - self.photo.offset,  self.photo["size"].x, self.photo["size"].y, self.photo.texture, 0, 0, 0, tocolor(255, 255, 255, self.alpha), true)
        dxDrawText(self.text, self.pos["x"] - (self.textLen / 1.5) , self.pos["y"] + self.photo.offset, _, _, tocolor(0,0,0,self.alpha), self.scale, font)
        drawCircle(self.pos["x"], self.pos["y"], self.radiusBorder, tocolor(255,0,255));
    end

    function set:retrID()
        return self.id
    end 
  setmetatable(set, {})
  return set
end



function resourceInit()
    outputChatBox("Circle links load")
    bindKey("f2", "down", onCircle)
end
addEventHandler("onClientResourceStart", resourceRoot, resourceInit)


function onCircle()
    -- OFF Radial menu
    if #tz > 0 then 
        for k,v in pairs(tz) do
            setTimer(function()
                v:unload()
                showCursor(false)
            end, 50 * k , 1)
        end       
        return
    end

    -- START Radial menu
    local numItem = #cycle;
    local radius = 160;
    local localAngle = 0;
    local angle = 360/numItem;
    
    for i = 1, numItem do
        localAngle = angle * i
        local angl = rad(localAngle)
        local newX = center.x + (radius * math.sin(angl))
        local newY = center.y + (radius * math.cos(angl))
        setTimer(function()
            table.insert(tz, menu(Vector2(newX,newY), GLOBAL_RADIUS, cycle[i][1], cycle[i][2], i));
        end, 50 * i, 1)
    end 
    showCursor(true)
end
    



function animate(f, t, easing, duration, onChange, onEnd)
	assert(type(f) == "number", "Bad argument @ 'animate' [expected number at argument 1, got "..type(f).."]")
	assert(type(t) == "number", "Bad argument @ 'animate' [expected number at argument 2, got "..type(t).."]")
	assert(type(easing) == "string" or (type(easing) == "number" and (easing >= 1 or easing <= #builtins)), "Bad argument @ 'animate' [Invalid easing at argument 3]")
	assert(type(duration) == "number", "Bad argument @ 'animate' [expected function at argument 4, got "..type(duration).."]")
	assert(type(onChange) == "function", "Bad argument @ 'animate' [expected function at argument 5, got "..type(onChange).."]")
	table.insert(anims, {from = f, to = t, easing = table.find(builtins, easing) and easing or builtins[easing], duration = duration, start = getTickCount( ), onChange = onChange, onEnd = onEnd})
	return #anims
end

addEventHandler("onClientRender", root, function( )
    for k,v in pairs(tz) do
        v:render()
        local hover = v:hover()
        if hover and not v:getHovered() then
            v:setHovered(true);
        elseif not hover and v:getHovered() then
            v:setHovered(false);
        elseif v:hover() and v:clicked() then
            outputChatBox(v:getLabel())
        end
    end 

	local now = getTickCount( )
	for k,v in ipairs(anims) do
		v.onChange(interpolateBetween(v.from, 0, 0, v.to, 0, 0, (now - v.start) / v.duration, v.easing))
		if now >= v.start+v.duration then
			if type(v.onEnd) == "function" then
				v.onEnd( )
			end
			table.remove(anims, k)
		end
	end
end)




