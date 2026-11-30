local OLTA_MODEL_ID = 338

addEventHandler("onClientResourceStart", resourceRoot,
    function()
        local txd = engineLoadTXD("model/olta.txd")
        if txd then
            engineImportTXD(txd, OLTA_MODEL_ID)
        end

        local dff = engineLoadDFF("model/olta.dff", OLTA_MODEL_ID)
        if dff then
            engineReplaceModel(dff, OLTA_MODEL_ID)
        end
    end
)

function oltaAtmaSesiCal(x, y, z)
    if x and y and z then
        local ses = playSound3D("ses/splash.mp3", x, y, z, false)
        if ses then
            setSoundMaxDistance(ses, 35)
        end
        return ses
    else
        return playSound("ses/splash.mp3", false)
    end
end