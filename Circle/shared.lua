builtins = {"Linear", "InQuad", "OutQuad", "InOutQuad", "OutInQuad", "InElastic", "OutElastic", "InOutElastic", "OutInElastic", "InBack", "OutBack", "InOutBack", "OutInBack", "InBounce", "OutBounce", "InOutBounce", "OutInBounce", "SineCurve", "CosineCurve"}

function dxDrawDashedLine(sX, sY, eX, eY, lengthLine, lengthSpace, color, width, postGUI)
	lengthSpace = lengthSpace or lengthLine;
	color = color or tocolor(255, 255, 255, 255);
	width = width or 1;
	postGUI = postGUI or false;
	local length = getDistanceBetweenPoints2D(sX, sY, eX, eY);
	local linePartLength = lengthLine + lengthSpace;
	local lineParts = length / linePartLength;
	local xToAdd = (eX - sX) / lineParts;
	local yToAdd = (eY - sY) / lineParts;
	local lineRatio = lengthSpace / lengthLine;
	while (length > 0) do
		if (lengthLine > length) then
			dxDrawLine(sX, sY, eX, eY, color, width, postGUI);
			length = 0;
		else
			dxDrawLine(sX, sY, sX + xToAdd - xToAdd * lineRatio, sY + yToAdd - yToAdd * lineRatio, color, width, postGUI);
			sX = sX + xToAdd;
			sY = sY + yToAdd;
			length = length - linePartLength;
		end
	end
end


function drawCircle( x,y, radius, color )
    local numPoints = math.floor( math.pow( radius, 0.4 ) * 5 )   
    local step = math.pi * 2 / numPoints 
    local sx,sy
    for p = 0, numPoints do
        local ex = math.cos ( p * step ) * radius
        local ey = math.sin ( p * step ) * radius
        if sx then
            dxDrawDashedLine(x+sx, y+sy, x+ex, y+ey, 10, 5, tocolor(255, 255, 255, 255), 2, false);
        end
        sx,sy = ex,ey
    end
end


function destroyAnimation(a)
	if anims[a] then
		table.remove(anims, a)
	end
end

function table.find(t, v)
	for k, a in ipairs(t) do
		if a == v then
			return k
		end
	end
	return false
end


