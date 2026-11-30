dukkanlar = {
    {x = 376.21, y = -2068.99, z = 7.84, rot = 180.0, int = 0, dim = 0}
}

local screenW, screenH = guiGetScreenSize()
local oltaFiyati = 50
local balikciSkinleri = {36, 258}
local dukkanAcik = false
local oltaAlButon, balikSatButon

function balikciDukkanGoster()
    if dukkanAcik then
        balikciDukkanGizle()
    else
        dukkanAcik = true
        bindKey("X", "down", balikciDukkanGizle)

        oltaAlButon = guiCreateButton(screenW * 0.4156, screenH * 0.2991, screenW * 0.0672, screenH * 0.0287, "Olta ($" .. oltaFiyati .. ")", false)
        balikSatButon = guiCreateButton(screenW * 0.4880, screenH * 0.2991, screenW * 0.0672, screenH * 0.0287, "Balıkları Sat", false)

        addEventHandler("onClientGUIClick", oltaAlButon,
            function()
                if getPedWeapon(localPlayer, 1) ~= 7 then
                    triggerServerEvent("balik:oltaAl", localPlayer)
                else
                    outputChatBox("Zaten bir oltan var.", 55, 255, 55)
                end
            end,
            false
        )

        addEventHandler("onClientGUIClick", balikSatButon, tumBaliklariSat, false)

        showCursor(true)
        addEventHandler("onClientRender", root, balikciDukkanCiz)
    end
end

function balikciDukkanGizle()
    if dukkanAcik then
        dukkanAcik = false
        if isElement(oltaAlButon) then destroyElement(oltaAlButon) end
        if isElement(balikSatButon) then destroyElement(balikSatButon) end
        unbindKey("X", "down", balikciDukkanGizle)
        showCursor(false)
        removeEventHandler("onClientRender", root, balikciDukkanCiz)
        onayPenceresiKapat()
    end
end

function balikciDukkanCiz()
    dxDrawRectangle(screenW * 0.4104, screenH * 0.2898, screenW * 0.1500, screenH * 0.0472, tocolor(0, 0, 0, 165), false)
    dxDrawText("Kapat: 'X'", (screenW * 0.4104) + 3, (screenH * 0.3463) + 3, (screenW * 0.5604) + 3, (screenH * 0.3778) + 3, tocolor(0, 0, 0, 255), 1.00, "pricedown", "center", "top", false, false, false, false, false)
    dxDrawText("Kapat: 'X'", screenW * 0.4104, screenH * 0.3463, screenW * 0.5604, screenH * 0.3778, tocolor(255, 55, 55, 255), 1.00, "pricedown", "center", "top", false, false, false, false, false)
end

function dukkanlariOlustur()
    for _, v in ipairs(dukkanlar) do
        local balikci = createPed(balikciSkinleri[math.random(#balikciSkinleri)], v.x, v.y, v.z)
        givePedWeapon(balikci, 7, 1, true)
        setElementRotation(balikci, 0, 0, v.rot)
        setElementDimension(balikci, v.dim)
        setElementInterior(balikci, v.int)

        addEventHandler("onClientClick", root,
            function(button, state, _, _, _, _, _, tiklananElement)
                if button == "left" and state == "down" and tiklananElement == balikci then
                    local px, py, pz = getElementPosition(localPlayer)
                    if getDistanceBetweenPoints3D(px, py, pz, v.x, v.y, v.z) <= 5 and not isPedInVehicle(localPlayer) then
                        balikciDukkanGoster()
                    else
                        outputChatBox("Balıkçıya biraz daha yaklaşmalısın.", 255, 165, 30)
                    end
                end
            end
        )

        addEventHandler("onClientPedDamage", balikci, cancelEvent)

        addEventHandler("onClientElementStreamIn", balikci,
            function()
                setPedAnimation(balikci, "pool", "pool_idle_stance")
            end
        )
    end
end

dukkanlariOlustur()