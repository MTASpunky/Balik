SECILI_BALIK = nil

local miniOyunAktif = false
local W, H = guiGetScreenSize()

local cubukGen, cubukYuk = 32, 255
local oltaGen, oltaYuk = 128, 205
local ilerlemeGen, ilerlemeYuk = 20, 255
local balikGen, balikYuk = 32, 32
local kancaGen, kancaYuk = 32, 76

local ilerleme
local temelIlerlemeHizi = 0.0065 / 16
local temelDusmeHizi = 0.0025 / 16

local balikKonum
local balikHizi = 0.01
local aktifDolmaCarpani = 1.0
local aktifDusmeCarpani = 1.0

local kancaKonum
local kancaYukariHiz = 0.02 / 16
local kancaAsagiHiz = 0.01 / 16

local x, y = (W - oltaGen - cubukGen - ilerlemeGen) / 2, H * 0.30
local baslangicZaman
local balikAci = 0
running = false

local BEKLEME_IKONU = "img/balik_ikon.png"

local function agirlikliBalikSec()
    local toplamSans = 0
    for _, v in ipairs(baliklar) do
        toplamSans = toplamSans + (tonumber(v.sans) or 1)
    end

    local cekilis = math.random() * toplamSans
    local biriken = 0
    for _, v in ipairs(baliklar) do
        biriken = biriken + (tonumber(v.sans) or 1)
        if cekilis <= biriken then
            return v
        end
    end

    return baliklar[1]
end

local function aktifMiniOyunResmi()
    if BEKLEME_IKONU and fileExists(BEKLEME_IKONU) then
        return BEKLEME_IKONU
    end
    return SECILI_BALIK and SECILI_BALIK.resim or BEKLEME_IKONU
end

function cekmeSesiCal(tus, basildiMi)
    if tus == BALIK_TUSU_1 or tus == BALIK_TUSU_2 then
        if not basildiMi then return end
        local sesNo = math.random(1, 5)
        playSound("ses/cekme" .. sesNo .. ".mp3")
    end
end

function miniOyunDurum(aktif)
    if aktif then
        if not running then
            kancaKonum = math.random(1, 9) / 10
            balikKonum = math.random(3, 5) / 10
            SECILI_BALIK = agirlikliBalikSec()

            balikHizi = (SECILI_BALIK and SECILI_BALIK.balikHizi) or 0.012
            aktifDolmaCarpani = (SECILI_BALIK and SECILI_BALIK.dolmaCarpani) or 1.0
            aktifDusmeCarpani = (SECILI_BALIK and SECILI_BALIK.dusmeCarpani) or 1.0

            ilerleme = (SECILI_BALIK and SECILI_BALIK.ad == "İnci") and 0.22 or 0.35
            baslangicZaman = getTickCount()
            balikAci = math.random(0, 180)

            addEventHandler("onClientPreRender", root, miniOyunCiz)
            addEventHandler("onClientKey", localPlayer, cekmeSesiCal)

            miniOyunAktif = true
            running = true
        end
    else
        removeEventHandler("onClientPreRender", root, miniOyunCiz)
        removeEventHandler("onClientKey", localPlayer, cekmeSesiCal)
        miniOyunAktif = false
        running = false
    end
end

function miniOyunDegistir()
    miniOyunDurum(not miniOyunAktif)
end

local mavi = "#38bdf8"
local beyaz = "#ffffff"

function miniOyunCiz(dt)
    if not SECILI_BALIK then return end

    local oyunIkonu = aktifMiniOyunResmi()

    dxDrawImage(x + 25, y + 95, 64, 64, oyunIkonu, balikAci)
    dxDrawImage(x - 55, y, oltaGen, oltaYuk, "img/olta.png")

    dxDrawRectangle(x + oltaGen, y, cubukGen, cubukYuk, tocolor(14, 116, 190, 185))

    local kancaY = y + (cubukYuk * kancaKonum)
    if kancaY + kancaYuk >= y + cubukYuk then
        kancaY = y + cubukYuk - kancaYuk
    end

    kancaKonum = kancaKonum + (kancaAsagiHiz * dt)
    dxDrawRectangle(x + oltaGen + 3, kancaY, kancaGen - 6, kancaYuk, tocolor(34, 211, 102, 195))

    local balikY = y + (cubukYuk * balikKonum)
    if balikY + balikYuk >= y + cubukYuk then
        balikY = y + cubukYuk - balikYuk
    end

    local yonCarpani = math.random(-1, 1)
    if SECILI_BALIK.ad == "İnci" and math.random(1, 5) == 1 then
        balikKonum = balikKonum + (balikHizi * 1.45 * yonCarpani)
    else
        balikKonum = balikKonum + (balikHizi * yonCarpani)
    end

    dxDrawImage(x + oltaGen, balikY, balikGen, balikYuk, oyunIkonu)

    dxDrawRectangle(x + oltaGen + cubukGen, y, ilerlemeGen, ilerlemeYuk, tocolor(8, 24, 42, 195))
    dxDrawRectangle(x + oltaGen + cubukGen + 3, (y + ilerlemeYuk) - ilerlemeYuk * ilerleme, ilerlemeGen - 6, ilerlemeYuk * ilerleme, tocolor(34, 211, 102, 220))

    local cakismaVar = dikdortgenCakisiyorMu(
        x + oltaGen + 3, balikY, balikGen - 6, balikYuk,
        x + oltaGen + 3, kancaY, kancaGen - 6, kancaYuk
    )

    local aktifDolmaHizi = temelIlerlemeHizi * aktifDolmaCarpani
    local aktifDusmeHizi = temelDusmeHizi * aktifDusmeCarpani

    if cakismaVar then
        ilerleme = ilerleme + (aktifDolmaHizi * dt)
        if ilerleme > 1 then ilerleme = 1 end
    else
        ilerleme = ilerleme - (aktifDusmeHizi * dt)
    end

    if getKeyState(BALIK_TUSU_1) or getKeyState(BALIK_TUSU_2) then
        kancaKonum = kancaKonum - (kancaYukariHiz * dt)
    end

    if kancaKonum > 0.7 then kancaKonum = 0.7 end
    if kancaKonum < 0 then kancaKonum = 0 end

    if balikKonum > 1 then balikKonum = 1 end
    if balikKonum < 0 then balikKonum = 0 end

    local yaziRenkli = mavi .. "Bir şeyler vurdu! Çekmek için " .. beyaz .. "'" .. BALIK_TUSU_1 .. "'" .. mavi .. " veya " .. beyaz .. "'" .. BALIK_TUSU_2 .. "'" .. mavi .. " basılı tut!"
    local yaziDuz = "Bir şeyler vurdu! Çekmek için '" .. BALIK_TUSU_1 .. "' veya '" .. BALIK_TUSU_2 .. "' basılı tut!"

    local tx, ty, tw, th = (x + oltaGen) * 2, (y - 20) - (15 * ilerleme), cubukGen, cubukYuk
    dxDrawText(yaziDuz, tx + 1, ty + 1, tw + 1, th + 1, tocolor(0, 0, 0, 255), 1.00 + (0.5 * ilerleme), "clear", "center", "top", false, false, false, false, false)
    dxDrawText(yaziRenkli, tx, ty, tw, th, tocolor(255, 255, 255, 255), 1.00 + (0.5 * ilerleme), "clear", "center", "top", false, false, false, true, false)

    if ilerleme >= 1 then
        triggerEvent("balik:miniOyunTamamlandi", localPlayer, getTickCount() - baslangicZaman)
    elseif ilerleme <= 0 then
        triggerEvent("balik:miniOyunBasarisiz", localPlayer, getTickCount() - baslangicZaman)
    end
end

function dikdortgenCakisiyorMu(x1, y1, w1, h1, x2, y2, w2, h2)
    return (x1 < x2 + w2 and x1 + w1 > x2) and (y1 < y2 + h2 and y1 + h1 > y2)
end

addEvent("balik:miniOyunTamamlandi", true)
addEventHandler("balik:miniOyunTamamlandi", root, function()
    if SECILI_BALIK then
        local rastgeleAgirlik = math.random(5, 35) / 10
        triggerServerEvent("balik:yakalandi", localPlayer, SECILI_BALIK.ad, rastgeleAgirlik, 10)
        outputChatBox(string.format("Tebrikler! %.1f kg ağırlığında %s yakaladın!", rastgeleAgirlik, SECILI_BALIK.gorunenAd or SECILI_BALIK.ad), 55, 255, 120)
    end
    miniOyunDurum(false)
    animasyonYap(nil, nil)
end)

addEvent("balik:miniOyunBasarisiz", true)
addEventHandler("balik:miniOyunBasarisiz", root, function()
    miniOyunDurum(false)
    animasyonYap(nil, nil)
    outputChatBox("Balık kaçtı!", 255, 80, 80)
end)