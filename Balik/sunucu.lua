function veriKaydet(oyuncu, anahtar, deger)
    local hesap = getPlayerAccount(oyuncu)
    if hesap and not isGuestAccount(hesap) then
        return setAccountData(hesap, anahtar, deger)
    end
    return false
end

function veriGetir(oyuncu, anahtar)
    local hesap = getPlayerAccount(oyuncu)
    if hesap and not isGuestAccount(hesap) then
        return getAccountData(hesap, anahtar)
    end
    return false
end

function paraAl(oyuncu, miktar)
    return takePlayerMoney(oyuncu, miktar)
end

function paraVer(oyuncu, miktar)
    return givePlayerMoney(oyuncu, miktar)
end

function oyuncuGirisYapmisMi(oyuncu)
    local hesap = getPlayerAccount(oyuncu)
    return hesap and not isGuestAccount(hesap)
end

function binlikAyir(sayi)
    local sol, orta, sag = string.match(tostring(sayi), "^([^%d]*%d)(%d*)(.-)$")
    return sol .. (orta:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. sag
end

local function yuvarla(sayi, ondalik)
    ondalik = ondalik or 0
    return tonumber(("%." .. ondalik .. "f"):format(sayi)) or 0
end

local function balikBilgisiBul(balikAdi)
    for _, v in ipairs(baliklar) do
        if v.ad == balikAdi then
            return v
        end
    end
    return nil
end

addEvent("balik:animSenkron", true)
addEventHandler("balik:animSenkron", root,
    function(...)
        if isElement(client) then
            setPedAnimation(client, unpack(arg))
        end
    end
)

addEvent("balik:yakalandi", true)
addEventHandler("balik:yakalandi", root,
    function(balikAdi, agirlik, exp)
        if not isElement(client) or not oyuncuGirisYapmisMi(client) then return end

        local kayitliVeri = veriGetir(client, "balik_envanter")
        local envanter = {}

        if kayitliVeri and type(kayitliVeri) == "string" then
            local cozulen = fromJSON(kayitliVeri)
            if type(cozulen) == "table" then
                envanter = cozulen
            end
        end

        for _, v in ipairs(baliklar) do
            if type(envanter[v.ad]) ~= "table" then
                envanter[v.ad] = { elde = 0, toplam = 0, toplamAgirlik = 0 }
            end
        end

        if type(envanter[balikAdi]) ~= "table" then
            envanter[balikAdi] = { elde = 0, toplam = 0, toplamAgirlik = 0 }
        end

        envanter[balikAdi].elde = (envanter[balikAdi].elde or 0) + 1
        envanter[balikAdi].toplam = (envanter[balikAdi].toplam or 0) + 1
        envanter[balikAdi].toplamAgirlik = (envanter[balikAdi].toplamAgirlik or 0) + (tonumber(agirlik) or 1)

        veriKaydet(client, "balik_envanter", toJSON(envanter))

        if balikAdi == "İnci" or balikAdi == "Deniz Anası" then
            outputChatBox("#38bdf8" .. getPlayerName(client) .. " nadir bir " .. balikAdi .. " yakaladı!", root, 56, 189, 248, true)
        end

        envanterGonder(client)
    end
)

addEvent("balik:envanterIste", true)
function envanterGonder(oyuncu, zorlaJSON)
    if not isElement(oyuncu) or not oyuncuGirisYapmisMi(oyuncu) then return end

    local kayitli = zorlaJSON or veriGetir(oyuncu, "balik_envanter")
    local envanter = {}

    if kayitli and type(kayitli) == "string" then
        local cozulen = fromJSON(kayitli)
        if type(cozulen) == "table" then
            envanter = cozulen
        end
    end

    for _, v in ipairs(baliklar) do
        if type(envanter[v.ad]) ~= "table" then
            envanter[v.ad] = { elde = 0, toplam = 0, toplamAgirlik = 0 }
        end
    end

    veriKaydet(oyuncu, "balik_envanter", toJSON(envanter))
    triggerClientEvent(oyuncu, "balik:envanterAl", oyuncu, envanter)
end
addEventHandler("balik:envanterIste", root, function() envanterGonder(client) end)

addEventHandler("onPlayerLogin", root,
    function()
        envanterGonder(source)
    end
)

addEventHandler("onPlayerLogout", root,
    function()
        triggerClientEvent(source, "balik:envanterAl", source, {})
    end
)

addEvent("balik:seciliSat", true)
addEventHandler("balik:seciliSat", root,
    function(balikAdi, satilacakAdet)
        if not isElement(client) or not oyuncuGirisYapmisMi(client) then return end

        satilacakAdet = math.floor(tonumber(satilacakAdet) or 0)
        local balikBilgi = balikBilgisiBul(balikAdi)
        if not balikBilgi or satilacakAdet <= 0 then
            triggerClientEvent(client, "balik:bildirim", client, "Geçerli bir balık ve adet seçmelisin.", "turuncu")
            return
        end

        local kayitliVeri = veriGetir(client, "balik_envanter")
        if not kayitliVeri then return end

        local envanter = fromJSON(kayitliVeri)
        if type(envanter) ~= "table" or type(envanter[balikAdi]) ~= "table" then
            triggerClientEvent(client, "balik:bildirim", client, "Bu balıktan envanterinde yok.", "turuncu")
            return
        end

        local item = envanter[balikAdi]
        local mevcutAdet = item.elde or 0
        local mevcutAgirlik = item.toplamAgirlik or 0

        if mevcutAdet <= 0 or satilacakAdet > mevcutAdet then
            triggerClientEvent(client, "balik:bildirim", client, "Satmak istediğin kadar balığın yok.", "turuncu")
            return
        end

        local oran = satilacakAdet / mevcutAdet
        local satilanAgirlik = mevcutAgirlik * oran
        local kazanilanPara = math.floor((satilanAgirlik * balikBilgi.fiyat) + 0.5)

        item.elde = mevcutAdet - satilacakAdet
        item.toplamAgirlik = math.max(0, mevcutAgirlik - satilanAgirlik)

        paraVer(client, kazanilanPara)
        veriKaydet(client, "balik_envanter", toJSON(envanter))
        envanterGonder(client)

        local eskiKazanc = veriGetir(client, "balikcilik_kazanc") or 0
        veriKaydet(client, "balikcilik_kazanc", eskiKazanc + kazanilanPara)

        local mesaj = string.format("%d adet %s (%.1f kg) sattın!\n+$%s", satilacakAdet, balikBilgi.gorunenAd or balikBilgi.ad, yuvarla(satilanAgirlik, 1), binlikAyir(kazanilanPara))
        triggerClientEvent(client, "balik:bildirim", client, mesaj, "yesil")
    end
)

addEvent("balik:tumunuSat", true)
addEventHandler("balik:tumunuSat", root,
    function()
        if not isElement(client) or not oyuncuGirisYapmisMi(client) then return end

        local kayitliVeri = veriGetir(client, "balik_envanter")
        if not kayitliVeri then return end

        local envanter = fromJSON(kayitliVeri)
        if type(envanter) ~= "table" then return end

        local toplamBalik = 0
        local toplamAgirlik = 0
        local toplamFiyat = 0

        for _, v in ipairs(baliklar) do
            local item = envanter[v.ad]
            if type(item) == "table" then
                local elde = item.elde or 0
                local agirlik = item.toplamAgirlik or 0

                toplamBalik = toplamBalik + elde
                toplamAgirlik = toplamAgirlik + agirlik
                toplamFiyat = toplamFiyat + (agirlik * v.fiyat)

                item.elde = 0
                item.toplamAgirlik = 0
            end
        end

        if toplamBalik <= 0 or toplamFiyat <= 0 then
            triggerClientEvent(client, "balik:bildirim", client, "Satılacak balığın yok.", "turuncu")
            return
        end

        local odenecek = math.floor(toplamFiyat + 0.5)
        paraVer(client, odenecek)
        veriKaydet(client, "balik_envanter", toJSON(envanter))
        envanterGonder(client)

        local eskiKazanc = veriGetir(client, "balikcilik_kazanc") or 0
        veriKaydet(client, "balikcilik_kazanc", eskiKazanc + odenecek)

        local mesaj = string.format("%s kg (%s adet) balık sattın!\n+$%s", yuvarla(toplamAgirlik, 1), toplamBalik, binlikAyir(odenecek))
        triggerClientEvent(client, "balik:bildirim", client, mesaj, "yesil")
    end
)

local OLTA_FIYATI = 50

addEvent("balik:oltaAl", true)
addEventHandler("balik:oltaAl", root,
    function()
        if not isElement(client) then return end

        if getPlayerMoney(client) >= OLTA_FIYATI then
            paraAl(client, OLTA_FIYATI)
            giveWeapon(client, 7, 1, true)
            triggerClientEvent(client, "balik:bildirim", client, "Bir olta satın aldın.\nİskelede veya su kenarında E tuşu ile olta at!", "yesil")
        else
            triggerClientEvent(client, "balik:bildirim", client, "Yeterli paran yok.", "turuncu")
        end
    end
)