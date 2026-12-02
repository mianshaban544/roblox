-- Tenshi Finder - Modern Startup Loader
-- Displays startup status while the public client is downloaded and launched.
-- Premium/owner authorization logic is intentionally left unchanged.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

task.spawn(function()
    local playerGui

    local function waitForGame()
        if not game:IsLoaded() then
            game.Loaded:Wait()
        end

        local player = Players.LocalPlayer
        while not player do
            task.wait(0.2)
            player = Players.LocalPlayer
        end

        playerGui = player:WaitForChild("PlayerGui")
    end

    local gui, statusLabel, percentLabel, fill, spinner
    local function createLoader()
        local old = playerGui:FindFirstChild("TENSHI_STARTUP")
        if old then old:Destroy() end

        gui = Instance.new("ScreenGui")
        gui.Name = "TENSHI_STARTUP"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 32000
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = playerGui

        local overlay = Instance.new("Frame")
        overlay.Name = "Overlay"
        overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.fromRGB(5, 7, 14)
        overlay.BackgroundTransparency = 0.12
        overlay.BorderSizePixel = 0
        overlay.Parent = gui

        local card = Instance.new("Frame")
        card.Name = "LoaderCard"
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Position = UDim2.fromScale(0.5, 0.5)
        card.Size = UDim2.new(0, 390, 0, 230)
        card.BackgroundColor3 = Color3.fromRGB(15, 19, 32)
        card.BorderSizePixel = 0
        card.Parent = overlay

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 18)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(67, 83, 125)
        stroke.Transparency = 0.55
        stroke.Thickness = 1
        stroke.Parent = card

        local accent = Instance.new("Frame")
        accent.Size = UDim2.new(1, 0, 0, 3)
        accent.BackgroundColor3 = Color3.fromRGB(104, 93, 255)
        accent.BorderSizePixel = 0
        accent.Parent = card

        local accentCorner = Instance.new("UICorner")
        accentCorner.CornerRadius = UDim.new(0, 18)
        accentCorner.Parent = accent

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(26, 25)
        title.Size = UDim2.new(1, -52, 0, 32)
        title.Font = Enum.Font.GothamBold
        title.Text = "TENSHI  FINDER"
        title.TextColor3 = Color3.fromRGB(242, 245, 255)
        title.TextSize = 21
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = card

        local subtitle = Instance.new("TextLabel")
        subtitle.BackgroundTransparency = 1
        subtitle.Position = UDim2.fromOffset(27, 59)
        subtitle.Size = UDim2.new(1, -54, 0, 20)
        subtitle.Font = Enum.Font.Gotham
        subtitle.Text = "Preparing your experience"
        subtitle.TextColor3 = Color3.fromRGB(137, 149, 179)
        subtitle.TextSize = 12
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.Parent = card

        spinner = Instance.new("Frame")
        spinner.Name = "Spinner"
        spinner.BackgroundTransparency = 1
        spinner.Position = UDim2.fromOffset(28, 105)
        spinner.Size = UDim2.fromOffset(22, 22)
        spinner.Parent = card

        local ring = Instance.new("UIStroke")
        ring.Color = Color3.fromRGB(105, 104, 255)
        ring.Thickness = 3
        ring.Parent = spinner

        local ringCorner = Instance.new("UICorner")
        ringCorner.CornerRadius = UDim.new(1, 0)
        ringCorner.Parent = spinner

        statusLabel = Instance.new("TextLabel")
        statusLabel.BackgroundTransparency = 1
        statusLabel.Position = UDim2.fromOffset(61, 103)
        statusLabel.Size = UDim2.new(1, -90, 0, 25)
        statusLabel.Font = Enum.Font.GothamMedium
        statusLabel.Text = "Waiting for game..."
        statusLabel.TextColor3 = Color3.fromRGB(220, 226, 244)
        statusLabel.TextSize = 13
        statusLabel.TextXAlignment = Enum.TextXAlignment.Left
        statusLabel.Parent = card

        local track = Instance.new("Frame")
        track.Position = UDim2.fromOffset(28, 151)
        track.Size = UDim2.new(1, -56, 0, 7)
        track.BackgroundColor3 = Color3.fromRGB(34, 41, 61)
        track.BorderSizePixel = 0
        track.Parent = card

        local trackCorner = Instance.new("UICorner")
        trackCorner.CornerRadius = UDim.new(1, 0)
        trackCorner.Parent = track

        fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0.04, 1)
        fill.BackgroundColor3 = Color3.fromRGB(111, 103, 255)
        fill.BorderSizePixel = 0
        fill.Parent = track

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fill

        percentLabel = Instance.new("TextLabel")
        percentLabel.BackgroundTransparency = 1
        percentLabel.Position = UDim2.fromOffset(28, 169)
        percentLabel.Size = UDim2.new(1, -56, 0, 20)
        percentLabel.Font = Enum.Font.Gotham
        percentLabel.Text = "4%"
        percentLabel.TextColor3 = Color3.fromRGB(137, 149, 179)
        percentLabel.TextSize = 11
        percentLabel.TextXAlignment = Enum.TextXAlignment.Right
        percentLabel.Parent = card
    end

    local function setProgress(value, message)
        value = math.clamp(value, 0, 100)
        if statusLabel and statusLabel.Parent then
            statusLabel.Text = message
        end
        if percentLabel and percentLabel.Parent then
            percentLabel.Text = tostring(value) .. "%"
        end
        if fill and fill.Parent then
            TweenService:Create(
                fill,
                TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {Size = UDim2.fromScale(value / 100, 1)}
            ):Play()
        end
    end

    local function showError(message)
        if spinner and spinner.Parent then spinner:Destroy() end
        setProgress(100, "Unable to start Tenshi Finder")
        if statusLabel then
            statusLabel.TextColor3 = Color3.fromRGB(255, 125, 135)
        end

        local detail = Instance.new("TextLabel")
        detail.BackgroundTransparency = 1
        detail.Position = UDim2.fromOffset(28, 194)
        detail.Size = UDim2.new(1, -56, 0, 26)
        detail.Font = Enum.Font.Gotham
        detail.Text = tostring(message):sub(1, 110)
        detail.TextColor3 = Color3.fromRGB(255, 155, 162)
        detail.TextSize = 10
        detail.TextWrapped = true
        detail.Parent = gui:FindFirstChild("Overlay"):FindFirstChild("LoaderCard")

        task.delay(8, function()
            if gui and gui.Parent then gui:Destroy() end
        end)
    end

    local ok, failure = pcall(function()
        waitForGame()
        createLoader()

        task.spawn(function()
            while spinner and spinner.Parent do
                spinner.Rotation = (spinner.Rotation + 8) % 360
                task.wait(0.025)
            end
        end)

        setProgress(12, "Connecting to Tenshi servers...")
        task.wait(0.15)

        setProgress(30, "Downloading public client...")
        local url = "https://91.90.80.54:8443/public.lua?nyx=" .. tostring(os.time())
        local requestOk, source = pcall(function()
            return game:HttpGet(url)
        end)
        assert(requestOk and type(source) == "string" and #source > 0,
            "Download failed. Check your connection and try again.")

        setProgress(72, "Preparing client...")
        local run, compileError = loadstring(source)
        assert(run, "Client compilation failed: " .. tostring(compileError))

        setProgress(90, "Launching Tenshi Finder...")
        task.wait(0.2)
        run()

        setProgress(100, "Tenshi Finder started")
        task.wait(0.8)
        if gui and gui.Parent then gui:Destroy() end
    end)

    if not ok then
        warn("[Tenshi Startup] " .. tostring(failure))
        if playerGui then
            if not gui or not gui.Parent then
                pcall(createLoader)
            end
            if gui and gui.Parent then
                showError(failure)
            end
        end
    end
end)
