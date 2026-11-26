local songs = { "POLIZEI", "Pennywise", "Bring_It_On" }
local baseUrl = "https://raw.githubusercontent.com/Trafy05/MinecraftMusik/main/"
local chunkSize = 4 * 1024

local dfpwm = require("cc.audio.dfpwm")
local speakers = { peripheral.find("speaker") }

if #speakers == 0 then
    error("Keine Speaker gefunden!")
end

print("Gefundene Speaker: " .. #speakers)

local function playBufferOnAllSpeakers(buffer)
    for _, spk in ipairs(speakers) do
        while not spk.playAudio(buffer) do
            os.pullEvent("speaker_audio_empty")
        end
    end
end

local function playSong(songName)
    local url = baseUrl .. songName .. ".dfpwm"
    local decoder = dfpwm.make_decoder()

    local response, err = http.get(url, nil, true)
    if not response then
        print("Download fehlgeschlagen (" .. songName .. "): " .. tostring(err))
        return
    end

    print("Spiele: " .. songName)

    while true do
        local chunk = response.read(chunkSize)
        if not chunk then
            break
        end

        local buffer = decoder(chunk)
        playBufferOnAllSpeakers(buffer)
    end

    response.close()
end

for _, song in ipairs(songs) do
    playSong(song)
end

print("Fertig.")