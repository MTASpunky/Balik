local oltaAtildi = false
local beklemeZamanlayici = nil

-- İskele ve kıyı kenar noktaları (iskele yolu ve deniz feneri yolu hariç)
local ISKELE_KENAR_NOKTALARI = {
    -- Santa Maria ana iskele kenar ve uçları
    { ad = "İskele Merkez",      x = 376.21, y = -2068.99, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Kuzey Kenar 1", x = 372.00, y = -2066.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Kuzey Kenar 2", x = 376.21, y = -2066.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Kuzey Kenar 3", x = 381.00, y = -2066.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Güney Kenar 1", x = 372.00, y = -2071.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Güney Kenar 2", x = 376.21, y = -2071.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Güney Kenar 3", x = 381.00, y = -2071.50, z = 7.84, yaricap = 5.0 },
    { ad = "İskele Uç Kuzey",    x = 362.00, y = -2066.50, z = 7.84, yaricap = 6.0 },
    { ad = "İskele Uç Orta",     x = 362.00, y = -2069.00, z = 7.84, yaricap = 6.0 },
    { ad = "İskele Uç Güney",    x = 362.00, y = -2071.50, z = 7.84, yaricap = 6.0 },

    -- Sol taraftaki (batı) iskele ve kıyı kenarı noktaları
    { ad = "Sol İskele Uç",      x = 152.00, y = -2018.00, z = 4.00, yaricap = 8.0 },
    { ad = "Sol İskele Orta",    x = 165.00, y = -2015.00, z = 4.00, yaricap = 8.0 },
    { ad = "Sol İskele Kıyı",    x = 180.00, y = -2010.00, z = 4.50, yaricap = 9.0 },

    -- Deniz feneri kapısı ve çevresi (yolu hariç)
    { ad = "Deniz Feneri Kapı",   x = 154.42, y = -1946.61, z = 5.38, yaricap = 6.5 },
    { ad = "Deniz Feneri Kenar 1", x = 163.04, y = -1961.30, z = 3.77, yaricap = 6.0 },
    { ad = "Deniz Feneri Kenar 2", x = 157.50, y = -1961.30, z = 3.77, yaricap = 6.0 },
    { ad = "Deniz Feneri Kenar 3", x = 160.00, y = -1966.50, z = 3.77, yaricap = 6.0 },

    -- Sağ/güney taraftaki diğer deniz feneri ve kıyı/kayalık noktaları
    { ad = "Deniz Feneri Uç",    x = 965.00, y = -2705.00, z = 12.00, yaricap = 12.0 },
    { ad = "Deniz Feneri Sağ",   x = 955.00, y = -2715.00, z = 10.00, yaricap = 12.0 },
    { ad = "Deniz Feneri Sol",   x = 950.00, y = -2688.00, z = 10.00, yaricap = 12.0 }
}

-- Sadece dar kıyı kenarları için özel alanlar (yolları kapsamaz)
local OZEL_KIYI_ALANLARI = {
    { ad = "Sol İskele Bölgesi", x = 166.00, y = -2014.00, z = 4.20, yaricap = 22.0 }
}

-- Sadece ana iskeleye giden düz kara yolu
local function iskeleYolundaMi(x, y, z)
    return (x >= 366.0 and x <= 388.0) and (y > -2064.5 and y <= -1815.0) and (z >= 2.0 and z <= 14.0)
end

-- Deniz fenerine giden kara yolu / iç bölgesi
local function denizFeneriYolundaMi(x, y, z)
    return (x >= 165.0 and x <= 235.0) and (y >= -1995.0 and y <= -1925.0) and (z >= 0.0 and z <= 12.0)
end

local function iskeleKenarindaMi(x, y, z)
    for _, n in ipairs(ISKELE_KENAR_NOKTALARI) do
        if getDistanceBetweenPoints2D(x, y, n.x, n.y) <= (n.yaricap or 5.0) and math.abs(z - n.z) <= 6.0 then
            return true
        end
    end
    for _, a in ipairs(OZEL_KIYI_ALANLARI) do
        if getDistanceBetweenPoints2D(x, y, a.x, a.y) <= (a.yaricap or 22.0) and math.abs(z - a.z) <= 8.0 then
            return true
        end
    end
    return false
end

local function gemiVeyaTekneIcindeMi(oyuncu)
    local arac = getPedOccupiedVehicle(oyuncu)
    if arac and isElement(arac) then
        return getVehicleType(arac) == "Boat"
    end
    return false
end

local function yonSuKontrolu(px, py, pz, dirX, dirY, mesafe, ozelKonum)
    local hx = px + (dirX * mesafe)
    local hy = py + (dirY * mesafe)

    local basX, basY, basZ = px + (dirX * 0.5), py + (dirY * 0.5), pz + 0.9
    local bitX, bitY, bitZ = hx, hy, pz - 22.0

    local engelVar = processLineOfSight(basX, basY, basZ, bitX, bitY, bitZ, true, true, false, true, false, false, false, false, localPlayer)
    if engelVar and not ozelKonum then
        return false, "engel_veya_kara"
    end

    local suVarmi, sx, sy, sz = testLineAgainstWater(basX, basY, basZ, bitX, bitY, bitZ)
    if not suVarmi or not sx then
        return false, "su_yok"
    end

    if not ozelKonum then
        local suUstuEngel = processLineOfSight(sx, sy, sz + 5.5, sx, sy, sz + 0.05, true, false, false, true, false, false, false, false, localPlayer)
        if suUstuEngel then
            return false, "su_ustu_kara_veya_yol"
        end
    end

    if not ozelKonum then
        local suAltiZeminVar, _, _, zeminZ = processLineOfSight(sx, sy, sz - 0.1, sx, sy, sz - 3.5, true, false, false, false, false, false, false, false, localPlayer)
        if suAltiZeminVar and zeminZ and (sz - zeminZ) < 0.65 then
            return false, "sig_veya_yol_alti"
        end
    end

    local yatayMesafe = getDistanceBetweenPoints2D(px, py, sx, sy)
    if yatayMesafe > 20.0 or math.abs(pz - sz) > 18.0 then
        return false, "mesafe_veya_yukseklik"
    end

    return true, "uygun", sx, sy, sz
end

local function suyaAtisUygunMu(px, py, pz, ileriX, ileriY)
    local iskeleKenari = iskeleKenarindaMi(px, py, pz)
    local teknede = gemiVeyaTekneIcindeMi(localPlayer)
    local ozelKonum = iskeleKenari or teknede or isElementInWater(localPlayer)

    if iskeleYolundaMi(px, py, pz) and not iskeleKenari then
        return false, "iskele_yolu"
    end

    if denizFeneriYolundaMi(px, py, pz) and not iskeleKenari then
        return false, "fener_yolu"
    end

    if isElementInWater(localPlayer) or teknede then
        local _, _, _, sz = testLineAgainstWater(px, py, pz + 2.0, px, py, pz - 15.0)
        return true, "uygun", px + (ileriX * 3.0), py + (ileriY * 3.0), sz or pz
    end

    local uzaklik = iskeleKenari and 16.0 or 10.0
    local acilar = { 0, -0.25, 0.25, -0.5, 0.5 }

    local sonSebep = "su_yok"
    for _, aci in ipairs(acilar) do
        local cosA = math.cos(aci)
        local sinA = math.sin(aci)
        local dx = (ileriX * cosA) - (ileriY * sinA)
        local dy = (ileriX * sinA) + (ileriY * cosA)

        local uygun, sebep, sx, sy, sz = yonSuKontrolu(px, py, pz, dx, dy, uzaklik, ozelKonum)
        if uygun then
            return true, "uygun", sx, sy, sz
        end
        sonSebep = sebep
    end

    return false, sonSebep
end

local function oltayiEldeTut()
    if getPedWeapon(localPlayer, 1) == 7 then
        setPedWeaponSlot(localPlayer, 1)
    end
end

function animasyonYap(blok, anim)
    triggerServerEvent("balik:animSenkron", localPlayer, blok, anim, -1, true, false, false, false)
    if blok and anim then
        setTimer(oltayiEldeTut, 100, 1)
    end
end

function oltayiIptalEt()
    oltaAtildi = false
    if isTimer(beklemeZamanlayici) then
        killTimer(beklemeZamanlayici)
    end
    beklemeZamanlayici = nil
    animasyonYap(nil, nil)
    oltayiEldeTut()
end

function oltaAt()
    if oltaAtildi or running then return end

    local arac = getPedOccupiedVehicle(localPlayer)
    if arac and not gemiVeyaTekneIcindeMi(localPlayer) then
        outputChatBox("Olta atmak için iskele ve iskele tarzı yerlerin kenarına gelin veya gemiyle denizin ortasına gidin!", 255, 165, 30)
        return
    end

    if getPedWeapon(localPlayer) ~= 7 then
        outputChatBox("Önce eline oltanı almalısın!", 255, 165, 30)
        return
    end

    local px, py, pz = getElementPosition(localPlayer)
    local m = getElementMatrix(localPlayer)
    local ileriX, ileriY = m[2][1], m[2][2]

    local uygun, sebep, sx, sy, sz = suyaAtisUygunMu(px, py, pz, ileriX, ileriY)
    if not uygun then
        outputChatBox("Olta atmak için iskele ve iskele tarzı yerlerin kenarına gelin veya gemiyle denizin ortasına gidin!", 255, 165, 30)
        return
    end

    oltaAtildi = true

    if type(oltaAtmaSesiCal) == "function" and sx and sy and sz then
        oltaAtmaSesiCal(sx, sy, sz)
    end

    animasyonYap("SWORD", "sword_IDLE")
    oltayiEldeTut()
    outputChatBox("Oltayı attın, balık bekleniyor... (İptal: Backspace)", 55, 220, 255)

    local beklemeSuresi = math.random(4000, 8000)
    beklemeZamanlayici = setTimer(function()
        if not oltaAtildi then return end
        oltaAtildi = false
        beklemeZamanlayici = nil
        oltayiEldeTut()
        if type(miniOyunDurum) == "function" then
            miniOyunDurum(true)
        end
    end, beklemeSuresi, 1)
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    bindKey("e", "down", oltaAt)
end)

bindKey("backspace", "down", function()
    if oltaAtildi then
        oltayiIptalEt()
        outputChatBox("Oltayı geri çektin.", 255, 165, 30)
    end
end)