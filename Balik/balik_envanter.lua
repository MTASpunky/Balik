local screenW, screenH = guiGetScreenSize()
local envanterAcik = false
local envanterVeri = {}

local genislik = 370
local satirYukseklik = 28
local satirAralik = 32
local yukseklik = 42 + (#baliklar * satirAralik) + 38
local panelX, panelY = (screenW - genislik) / 2, (screenH - yukseklik) / 2

local function veriGuncelle(yeniVeri)
    if type(yeniVeri) == "table" then
        envanterVeri = yeniVeri
    end
end

addEventHandler("balik:envanterAl", root, veriGuncelle)

addEventHandler("onClientResourceStart", resourceRoot, function()
    triggerServerEvent("balik:envanterIste", localPlayer)
end)

local function guvenliBalikResmiCiz(x, y, w, h, yol)
    if yol and fileExists(yol) then
        dxDrawImage(x, y, w, h, yol)
    else
        dxDrawRectangle(x, y, w, h, tocolor(255, 255, 255, 25), false)
    end
end

local function envanterCiz()
    dxDrawRectangle(panelX, panelY, genislik, yukseklik, tocolor(15, 20, 28, 230), false)
    dxDrawRectangle(panelX, panelY, genislik, 32, tocolor(25, 120, 175, 240), false)

    dxDrawText("BALIK ENVANTERİ", panelX + 12, panelY, panelX + genislik - 12, panelY + 32, tocolor(255, 255, 255, 255), 1.05, "default-bold", "left", "center", false, false, false, false, false)
    dxDrawText("F3: Kapat", panelX + 12, panelY, panelX + genislik - 12, panelY + 32, tocolor(220, 245, 255, 220), 0.90, "default", "right", "center", false, false, false, false, false)

    local satirY = panelY + 40
    local toplamAdet = 0
    local toplamDeger = 0

    for _, v in ipairs(baliklar) do
        local kayit = (type(envanterVeri[v.ad]) == "table") and envanterVeri[v.ad] or { elde = 0, toplamAgirlik = 0 }
        local adet = kayit.elde or 0
        local deger = adet * (v.fiyat or 0)

        toplamAdet = toplamAdet + adet
        toplamDeger = toplamDeger + deger

        dxDrawRectangle(panelX + 10, satirY, genislik - 20, satirYukseklik, tocolor(255, 255, 255, 14), false)
        guvenliBalikResmiCiz(panelX + 15, satirY + 4, 20, 20, v.resim)

        local adMetni = (v.gorunenAd or v.ad) .. " (" .. adet .. " adet)"
        local sagMetni = string.format("$%d / tane  |  $%d", v.fiyat or 0, deger)

        dxDrawText(adMetni, panelX + 42, satirY, panelX + 210, satirY + satirYukseklik, tocolor(240, 245, 250, 255), 0.90, "default-bold", "left", "center", false, false, false, false, false)
        dxDrawText(sagMetni, panelX + 210, satirY, panelX + genislik - 16, satirY + satirYukseklik, tocolor(120, 255, 165, 255), 0.88, "default", "right", "center", false, false, false, false, false)

        satirY = satirY + satirAralik
    end

    local altY = panelY + yukseklik - 32
    dxDrawLine(panelX + 10, altY - 2, panelX + genislik - 10, altY - 2, tocolor(255, 255, 255, 40), 1, false)
    local ozetMetin = string.format("Toplam: %d adet  |  Tahmini Kazanç: ~$%d", toplamAdet, toplamDeger)
    dxDrawText(ozetMetin, panelX + 12, altY, panelX + genislik - 12, altY + 28, tocolor(255, 215, 90, 255), 0.94, "default-bold", "center", "center", false, false, false, false, false)
end

function balikEnvanterDurum(durum)
    if durum then
        if envanterAcik then return end
        triggerServerEvent("balik:envanterIste", localPlayer)
        addEventHandler("onClientRender", root, envanterCiz)
        envanterAcik = true
    else
        if not envanterAcik then return end
        removeEventHandler("onClientRender", root, envanterCiz)
        envanterAcik = false
    end
end

bindKey("f3", "down", function()
    if running then return end
    balikEnvanterDurum(not envanterAcik)
end)