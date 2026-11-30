local oyuncuBalikEnvanter = {}
local satisPanelAcik = false

local screenW, screenH = guiGetScreenSize()
local panelW = 410
local satirAralik = 33
local listeBaslangicOffset = 44
local altPanelYukseklik = 76
local panelH = listeBaslangicOffset + (#baliklar * satirAralik) + altPanelYukseklik
local panelX, panelY = (screenW - panelW) / 2, (screenH - panelH) / 2

local seciliIndex = 1
local seciliAdet = 1

local secimButonlari = {}
local eksiButon, artiButon, hepsiAdetButon, satButon, kapatButon

local function binlikAyirClient(sayi)
    local sol, orta, sag = string.match(tostring(sayi), "^([^%d]*%d)(%d*)(.-)$")
    return sol .. (orta:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. sag
end

addEvent("balik:envanterAl", true)
addEventHandler("balik:envanterAl", root, function(yeniEnvanter)
    if type(yeniEnvanter) == "table" then
        oyuncuBalikEnvanter = yeniEnvanter
        local balik = baliklar[seciliIndex]
        if balik then
            local kayit = oyuncuBalikEnvanter[balik.ad]
            local maxAdet = (type(kayit) == "table" and kayit.elde) or 0
            if maxAdet <= 0 then
                seciliAdet = 0
            elseif seciliAdet > maxAdet or seciliAdet <= 0 then
                seciliAdet = 1
            end
        end
    end
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    triggerServerEvent("balik:envanterIste", localPlayer)
end)

local function balikStokBilgisi(balik)
    if not balik then return 0, 0, 0 end
    local kayit = oyuncuBalikEnvanter[balik.ad]
    if type(kayit) ~= "table" then return 0, 0, 0 end
    local adet = kayit.elde or 0
    local agirlik = kayit.toplamAgirlik or 0
    local taneFiyat = balik.fiyat or 0
    return adet, agirlik, taneFiyat
end

local function seciliSatisOzeti()
    local balik = baliklar[seciliIndex]
    local stokAdet, _, taneFiyat = balikStokBilgisi(balik)
    if not balik or stokAdet <= 0 or seciliAdet <= 0 then
        return 0, 0
    end
    local adet = math.min(seciliAdet, stokAdet)
    local tahminiPara = adet * taneFiyat
    return adet, tahminiPara
end

local function adetSinirla()
    local balik = baliklar[seciliIndex]
    local stokAdet = balikStokBilgisi(balik)
    if stokAdet <= 0 then
        seciliAdet = 0
    else
        if seciliAdet < 1 then seciliAdet = 1 end
        if seciliAdet > stokAdet then seciliAdet = stokAdet end
    end
end

local function guvenliResimCiz(x, y, w, h, yol)
    if yol and fileExists(yol) then
        dxDrawImage(x, y, w, h, yol)
    else
        dxDrawRectangle(x, y, w, h, tocolor(255, 255, 255, 25), false)
    end
end

local function satisPaneliCiz()
    dxDrawRectangle(panelX, panelY, panelW, panelH, tocolor(14, 19, 27, 235), false)
    dxDrawRectangle(panelX, panelY, panelW, 34, tocolor(25, 120, 175, 245), false)
    dxDrawText("BALIK SATIŞ PANELİ", panelX + 14, panelY, panelX + panelW - 14, panelY + 34, tocolor(255, 255, 255, 255), 1.05, "default-bold", "left", "center", false, false, false, false, false)

    local listeY = panelY + listeBaslangicOffset
    for i, v in ipairs(baliklar) do
        local stokAdet, _, taneFiyat = balikStokBilgisi(v)
        local aktif = (i == seciliIndex)
        local renk = aktif and tocolor(35, 130, 185, 110) or tocolor(255, 255, 255, 12)

        dxDrawRectangle(panelX + 14, listeY, panelW - 28, 29, renk, false)
        guvenliResimCiz(panelX + 20, listeY + 4, 20, 20, v.resim)

        local solYazi = (v.gorunenAd or v.ad) .. "  (" .. stokAdet .. " adet)"
        local sagYazi = string.format("$%d / tane", taneFiyat)

        dxDrawText(solYazi, panelX + 48, listeY, panelX + 250, listeY + 29, tocolor(245, 250, 255, 255), 0.90, "default-bold", "left", "center", false, false, false, false, false)
        dxDrawText(sagYazi, panelX + 250, listeY, panelX + panelW - 76, listeY + 29, tocolor(130, 235, 175, 255), 0.88, "default", "right", "center", false, false, false, false, false)

        listeY = listeY + satirAralik
    end

    local altAlanY = panelY + panelH - altPanelYukseklik + 6
    dxDrawLine(panelX + 14, altAlanY - 4, panelX + panelW - 14, altAlanY - 4, tocolor(255, 255, 255, 35), 1, false)

    local seciliBalik = baliklar[seciliIndex]
    local stokAdet = balikStokBilgisi(seciliBalik)
    local adet, tahminiPara = seciliSatisOzeti()

    local secimMetni = string.format("Seçili: %s  |  Satılacak Adet: %d / %d", seciliBalik and (seciliBalik.gorunenAd or seciliBalik.ad) or "-", seciliAdet, stokAdet)
    dxDrawText(secimMetni, panelX + 14, altAlanY, panelX + panelW - 14, altAlanY + 18, tocolor(255, 225, 110, 255), 0.90, "default-bold", "center", "center", false, false, false, false, false)

    local kazancMetni = string.format("Satış Adedi: %d tane   |   Kazanç: $%s", adet, binlikAyirClient(tahminiPara))
    dxDrawText(kazancMetni, panelX + 14, altAlanY + 18, panelX + panelW - 14, altAlanY + 36, tocolor(120, 255, 165, 255), 0.90, "default-bold", "center", "center", false, false, false, false, false)
end

local function butonlariTemizle()
    for _, btn in ipairs(secimButonlari) do
        if isElement(btn) then destroyElement(btn) end
    end
    secimButonlari = {}

    if isElement(eksiButon) then destroyElement(eksiButon) end
    if isElement(artiButon) then destroyElement(artiButon) end
    if isElement(hepsiAdetButon) then destroyElement(hepsiAdetButon) end
    if isElement(satButon) then destroyElement(satButon) end
    if isElement(kapatButon) then destroyElement(kapatButon) end

    eksiButon, artiButon, hepsiAdetButon, satButon, kapatButon = nil, nil, nil, nil, nil
end

function balikSatisPaneliKapat()
    if not satisPanelAcik then return end
    satisPanelAcik = false
    removeEventHandler("onClientRender", root, satisPaneliCiz)
    butonlariTemizle()
    showCursor(false)
end

function balikSatisPaneliAc()
    if satisPanelAcik then
        balikSatisPaneliKapat()
        return
    end

    triggerServerEvent("balik:envanterIste", localPlayer)
    satisPanelAcik = true
    seciliIndex = 1
    adetSinirla()

    local listeY = panelY + listeBaslangicOffset
    for i = 1, #baliklar do
        local btn = guiCreateButton(panelX + panelW - 70, listeY + 3, 52, 23, (i == seciliIndex) and "Seçili" or "Seç", false)
        table.insert(secimButonlari, btn)

        addEventHandler("onClientGUIClick", btn, function()
            seciliIndex = i
            seciliAdet = 1
            adetSinirla()
            for idx, b in ipairs(secimButonlari) do
                if isElement(b) then
                    guiSetText(b, (idx == seciliIndex) and "Seçili" or "Seç")
                end
            end
        end, false)

        listeY = listeY + satirAralik
    end

    local kontrolY = panelY + panelH - 32
    eksiButon = guiCreateButton(panelX + 14, kontrolY, 34, 24, "-", false)
    artiButon = guiCreateButton(panelX + 52, kontrolY, 34, 24, "+", false)
    hepsiAdetButon = guiCreateButton(panelX + 90, kontrolY, 72, 24, "Hepsi", false)
    satButon = guiCreateButton(panelX + 168, kontrolY, 140, 24, "Seçileni Sat", false)
    kapatButon = guiCreateButton(panelX + 314, kontrolY, 82, 24, "Kapat", false)

    addEventHandler("onClientGUIClick", eksiButon, function()
        if seciliAdet > 1 then
            seciliAdet = seciliAdet - 1
        end
    end, false)

    addEventHandler("onClientGUIClick", artiButon, function()
        local stokAdet = balikStokBilgisi(baliklar[seciliIndex])
        if seciliAdet < stokAdet then
            seciliAdet = seciliAdet + 1
        end
    end, false)

    addEventHandler("onClientGUIClick", hepsiAdetButon, function()
        local stokAdet = balikStokBilgisi(baliklar[seciliIndex])
        seciliAdet = stokAdet
    end, false)

    addEventHandler("onClientGUIClick", satButon, function()
        local balik = baliklar[seciliIndex]
        local stokAdet = balikStokBilgisi(balik)
        if not balik or stokAdet <= 0 or seciliAdet <= 0 then
            outputChatBox("Bu balıktan satılacak adetin yok.", 255, 165, 30)
            return
        end

        triggerServerEvent("balik:seciliSat", localPlayer, balik.ad, math.min(seciliAdet, stokAdet))
        setTimer(function()
            adetSinirla()
        end, 150, 1)
    end, false)

    addEventHandler("onClientGUIClick", kapatButon, balikSatisPaneliKapat, false)

    showCursor(true)
    addEventHandler("onClientRender", root, satisPaneliCiz)
end

function tumBaliklariSat()
    if type(balikciDukkanGizle) == "function" then
        balikciDukkanGizle()
    end
    balikSatisPaneliAc()
end