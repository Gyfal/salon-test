posCar = {1388.7, -16.29, 1001.5 }

GLOBAL_PICKUP = {
    [1] = {-700, 971, 12.5, "Вход в автосалон" };
    [2] = {-700, 966, 12.5, "Продать автомобиль" };
    [3] = {-700, 961, 12.5, "Изменить номер авто" };
}

GLOBAL_CAMER = {
    1400, -18, 1003
}

GLOBAL_VEHICLE = {
    {id = 401; price = 2000} ;
    {id = 402; price = 3000} ;
    {id = 404; price = 4000} ;
    {id = 405; price = 5000} ;
    {id = 410; price = 6000} ;
    {id = 411; price = 7000} ;
    {id = 412; price = 8000} ;
    {id = 413; price = 9000} ;
    {id = 415; price = 10000} ;
    {id = 419; price = 11000} ;
    {id = 426; price = 13000} ;
}

--[[
    {id = 400; price = 1000} ;
    {id = 401; price = 2000} ;
    {id = 402; price = 3000} ;
    {id = 404; price = 4000} ;
    {id = 405; price = 5000} ;
    {id = 410; price = 6000} ;
    {id = 411; price = 7000} ;
    {id = 412; price = 8000} ;
    {id = 413; price = 9000} ;
    {id = 415; price = 10000} ;
    {id = 419; price = 11000} ;
    {id = 422; price = 12000} ;
    {id = 426; price = 13000} ;



    [400] = {id = 400; price = 1000} ;
    [401] = {id = 401; price = 2000} ;
    [402] = {id = 402; price = 3000} ;
    [404] = {id = 404; price = 4000} ;
    [405] = {id = 405; price = 5000} ;
    [410] = {id = 410; price = 6000} ;
    [411] = {id = 411; price = 7000} ;
    [412] = {id = 412; price = 8000} ;
    [413] = {id = 413; price = 9000} ;
    [415] = {id = 415; price = 10000} ;
    [419] = {id = 419; price = 11000} ;
    [422] = {id = 422; price = 12000} ;
    [426] = {id = 426; price = 13000} ;
]]


function isAlready (tbl)
    if tbl and isElement( tbl ) then
        if getElementType( tbl ) == "dgs-dxwindow" then return true end
        return false
    end
    return false
end

