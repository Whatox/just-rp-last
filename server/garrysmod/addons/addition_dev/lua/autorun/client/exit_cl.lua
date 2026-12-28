-- "addons\\addition_dev\\lua\\autorun\\client\\exit_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher

hook.Add('ChatText', function(plInd, plName, Text, Type)
	if (Type == 'joinleave') then return true end
	if (Type == 'namechange') then return true end
end)


--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher


surface.CreateFont('ScreenGrab.Watermark', {
    font = 'Montserrat Medium',
    size = 24,
    weight = 500,
    extended = true,
})

local capturing = false
local screenshotRequested = false
local stopScreenGrab = false
local inFrame = false
local screenshotRequestedLastFrame = false
local currentUploadToken = ''
local currentUploadUrl = ''
local rtCache = {}

local function GetCaptureRT(w, h)
    local key = w .. '_' .. h
    local rt = rtCache[key]
    if not rt then
        rt = GetRenderTarget('ScreenGrabRT_' .. key, w, h)
        rtCache[key] = rt
    end
    return rt
end

local function SendFail(reason)
    net.Start('bScreenGrabFailed')
        net.WriteString(reason)
    net.SendToServer()
end

local function UploadScreenGrab(data, token, uploadUrl)
    HTTP({
        url = uploadUrl .. '/api/upload',
        method = 'POST',
        type = 'application/json',
        headers = {
            ['Content-Type'] = 'application/json'
        },
        body = util.TableToJSON({
            token = token,
            image = data
        }),
        success = function(code, body)
            local res = util.JSONToTable(body)
            if istable(res) and res.success and res.view_url then
                net.Start('bScreenGrabSuccess')
                    net.WriteString(res.view_url)
                net.SendToServer()
            else
                SendFail((istable(res) and res.error) or ('HTTP код ' .. tostring(code)))
            end
        end,
        failed = function(err)
            SendFail('Не удалось подключиться к серверу ScreenGrab: ' .. tostring(err))
        end
    })
end

hook.Add('PreRender', 'JustRP::ScreenGrab', function()
    inFrame = true
    stopScreenGrab = false
    render.SetRenderTarget()
end)

hook.Add('PostRender', 'JustRP::ScreenGrab', function()
    inFrame = false
    if stopScreenGrab then return end
    if not screenshotRequested and not screenshotRequestedLastFrame then return end

    local sw, sh = ScrW(), ScrH()
    local screengrabRT = GetCaptureRT(sw, sh)
    local wasLastFrame = screenshotRequestedLastFrame

    if wasLastFrame then
        render.PushRenderTarget(screengrabRT)
    else
        render.CopyRenderTargetToTexture(screengrabRT)
        render.SetRenderTarget(screengrabRT)
    end

    if screenshotRequested or wasLastFrame then
        screenshotRequested = false

        if jit.version == 'LuaJIT 2.1.0-beta3' then
            if wasLastFrame then
                screenshotRequestedLastFrame = false
            else
                screenshotRequestedLastFrame = true
                render.SetRenderTarget()
                return
            end
        end

        cam.Start2D()
            surface.SetFont('ScreenGrab.Watermark')
            local text = LocalPlayer():SteamID()
            local x, y = sw * 0.5, sh * 0.05
            local w, h = surface.GetTextSize(text)

            surface.SetDrawColor(0, 0, 0, 100)
            surface.DrawRect(x - w * 0.5 - 5, y - h * 0.5 - 5, w + 10, h + 10)

            surface.SetTextPos(math.ceil(x - w * 0.5), math.ceil(y - h * 0.5))
            surface.SetTextColor(54, 76, 245)
            surface.DrawText(text)

            surface.SetDrawColor(255, 255, 255)
            surface.DrawRect(0, 0, 1, 1)
        cam.End2D()

        render.CapturePixels()
        local r, g, b = render.ReadPixel(0, 0)
        if r ~= 255 or g ~= 255 or b ~= 255 then
            if wasLastFrame then
                render.PopRenderTarget()
            end
            render.SetRenderTarget()
            SendFail('Скриншот подделан, возможно читер! (1)')
            return
        end

        capturing = true
        local frame1 = FrameNumber()

        local data = render.Capture({
            format = 'jpeg',
            quality = 90,
            x = 0,
            y = 0,
            w = sw,
            h = sh
        })
        local frame2 = FrameNumber()
        capturing = false

        if frame1 ~= frame2 then
            if wasLastFrame then
                render.PopRenderTarget()
            end
            render.SetRenderTarget()
            SendFail('Скриншот подделан, возможно читер! (2)')
            return
        end

        if not data then
            if wasLastFrame then
                render.PopRenderTarget()
            end
            render.SetRenderTarget()
            SendFail('Скриншот не отправлен, возможно читер!')
            return
        end

        local token = currentUploadToken
        local uploadUrl = currentUploadUrl
        currentUploadToken = ''
        currentUploadUrl = ''
        UploadScreenGrab(util.Base64Encode(data), token, uploadUrl)
    end

    if wasLastFrame then
        render.PopRenderTarget()
        render.CopyRenderTargetToTexture(screengrabRT)
    end
    render.SetRenderTarget()
end)

hook.Add('PreDrawViewModel', 'JustRP::ScreenGrab', function()
    if capturing then
        net.Start('bScreenGrabWarning')
        net.SendToServer()
    end
end)

net.Receive('bScreenGrabStart', function()
    local token = net.ReadString()
    local url = net.ReadString()
    if token == '' or not string.StartWith(url, 'https://') then return end

    currentUploadToken = token
    currentUploadUrl = url
    screenshotRequested = true
end)

net.Receive('bScreenGrabSuccess', function()
    gui.OpenURL(net.ReadString())
end)

hook.Add('ShutDown', 'JustRP::ScreenGrabStop', function()
    stopScreenGrab = true
    render.SetRenderTarget()
end)

hook.Add('DrawOverlay', 'JustRP::ScreenGrab', function()
    if not inFrame then
        stopScreenGrab = true
        render.SetRenderTarget()
    end
end)
