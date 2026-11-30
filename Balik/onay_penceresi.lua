local W, H = guiGetScreenSize()
local _iptal
local _onay
_onayAcik = false
local _evetButon
local _hayirButon
local _metin = ""

local genislik, yukseklik, butonGenislik, butonYukseklik = 380, 110, 125, 28
local x, y = (W - genislik) / 2, (H - yukseklik) / 2

function onayPenceresiAc(metin, onayFonksiyonu, iptalFonksiyonu)
    if _onayAcik then
        onayPenceresiKapat()
    end

    _metin = tostring(metin or "")
    _onay = onayFonksiyonu
    _iptal = iptalFonksiyonu

    _evetButon = guiCreateButton(x + 10, y + yukseklik - butonYukseklik - 8, butonGenislik, butonYukseklik, "Evet", false)
    _hayirButon = guiCreateButton(x + genislik - butonGenislik - 10, y + yukseklik - butonYukseklik - 8, butonGenislik, butonYukseklik, "Hayır", false)

    addEventHandler("onClientGUIClick", _evetButon, function()
        local fn = _onay
        onayPenceresiKapat()
        if type(fn) == "function" then fn() end
    end, false)

    addEventHandler("onClientGUIClick", _hayirButon, function()
        local fn = _iptal
        onayPenceresiKapat()
        if type(fn) == "function" then fn() end
    end, false)

    addEventHandler("onClientRender", root, onayCiz)
    _onayAcik = true
end

function onayPenceresiKapat()
    if _onayAcik then
        removeEventHandler("onClientRender", root, onayCiz)
        if isElement(_evetButon) then destroyElement(_evetButon) end
        if isElement(_hayirButon) then destroyElement(_hayirButon) end
        _evetButon = nil
        _hayirButon = nil
        _onay = nil
        _iptal = nil
        _onayAcik = false
    end
end

function onayCiz()
    dxDrawRectangle(x, y, genislik, yukseklik, tocolor(0, 0, 0, 185), false)
    dxDrawText(_metin, x + 10, y + 10, x + genislik - 10, y + yukseklik - 40, tocolor(255, 255, 255, 255), 1.05, "default-bold", "center", "center", true, true, false, false, false)
end

addEvent("balik:bildirim", true)
addEventHandler("balik:bildirim", root, function(mesaj, renkTipi)
    local r, g, b = 255, 255, 255
    if renkTipi == "yesil" then
        r, g, b = 55, 255, 120
    elseif renkTipi == "turuncu" then
        r, g, b = 255, 165, 30
    end
    outputChatBox(tostring(mesaj):gsub("\n", " - "), r, g, b)
end)