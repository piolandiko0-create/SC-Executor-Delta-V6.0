--[[
    SC EXECUTOR DELTA - FAKE KICK (LOCAL SIMULATION)
    Version: 1.1
    Purpose: Local visual demo only.

    This script does NOT kick, disconnect, exploit, or otherwise affect
    selected players. It only displays a local simulation on the executor user's screen.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    warn("SC Executor Delta: LocalPlayer is unavailable.")
    return
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local old = PlayerGui:FindFirstChild("SCExecutorDelta")
if old then old:Destroy() end

local selected = {}
local rows = {}
local accent = Color3.fromRGB(168, 85, 247)
local panelColor = Color3.fromRGB(20, 13, 34)
local cardColor = Color3.fromRGB(37, 25, 55)
local textColor = Color3.fromRGB(245, 243, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "SCExecutorDelta"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function round(parent, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(390, 480),
    BackgroundColor3 = panelColor,
    BorderSizePixel = 0
}, gui)
round(main, 14)
make("UIStroke", { Color = accent, Thickness = 2 }, main)

make("TextLabel", {
    Position = UDim2.fromOffset(14, 10),
    Size = UDim2.new(1, -28, 0, 34),
    BackgroundTransparency = 1,
    Text = "SC EXECUTOR DELTA",
    TextColor3 = Color3.fromRGB(216, 180, 254),
    TextSize = 21,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

make("TextLabel", {
    Position = UDim2.fromOffset(15, 43),
    Size = UDim2.new(1, -30, 0, 20),
    BackgroundTransparency = 1,
    Text = "PLAYER SELECTOR  |  LOCAL FAKE KICK DEMO",
    TextColor3 = Color3.fromRGB(190, 170, 215),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local search = make("TextBox", {
    Position = UDim2.fromOffset(15, 73),
    Size = UDim2.new(1, -30, 0, 34),
    BackgroundColor3 = cardColor,
    Text = "",
    PlaceholderText = "Search player name...",
    PlaceholderColor3 = Color3.fromRGB(170, 150, 190),
    TextColor3 = textColor,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, main)
round(search, 7)

local list = make("ScrollingFrame", {
    Position = UDim2.fromOffset(15, 117),
    Size = UDim2.new(1, -30, 0, 190),
    BackgroundColor3 = Color3.fromRGB(27, 19, 41),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = accent,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, main)
round(list, 8)

local layout = make("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.Name
}, list)
make("UIPadding", {
    PaddingTop = UDim.new(0, 6),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 6)
}, list)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
end)

local countLabel = make("TextLabel", {
    Position = UDim2.fromOffset(16, 313),
    Size = UDim2.new(1, -32, 0, 20),
    BackgroundTransparency = 1,
    Text = "Selected: 0",
    TextColor3 = Color3.fromRGB(216, 180, 254),
    TextSize = 12,
    Font = Enum.Font.GothamSemibold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local function updateCount()
    local count = 0
    for player, isSelected in pairs(selected) do
        if isSelected and player.Parent == Players then count += 1 end
    end
    countLabel.Text = "Selected: " .. tostring(count)
end

local function clearRows()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    table.clear(rows)
end

local function refresh()
    clearRows()
    local query = string.lower(search.Text)
    local currentPlayers = Players:GetPlayers()
    table.sort(currentPlayers, function(a, b)
        return string.lower(a.Name) < string.lower(b.Name)
    end)

    for _, player in ipairs(currentPlayers) do
        if player ~= LocalPlayer and string.find(string.lower(player.Name), query, 1, true) then
            local isSelected = selected[player] == true
            local button = make("TextButton", {
                Name = player.Name,
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = isSelected and Color3.fromRGB(91, 43, 132) or cardColor,
                BorderSizePixel = 0,
                Text = (isSelected and "✓   " or "+   ") .. player.Name,
                TextColor3 = textColor,
                TextSize = 12,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left
            }, list)
            round(button, 6)
            make("UIPadding", { PaddingLeft = UDim.new(0, 10) }, button)
            button.MouseButton1Click:Connect(function()
                selected[player] = not selected[player]
                refresh()
            end)
            table.insert(rows, button)
        end
    end
    updateCount()
end

search:GetPropertyChangedSignal("Text"):Connect(refresh)

local selectAll = make("TextButton", {
    Position = UDim2.fromOffset(15, 342),
    Size = UDim2.new(0.5, -8, 0, 32),
    BackgroundColor3 = Color3.fromRGB(105, 48, 155),
    BorderSizePixel = 0,
    Text = "SELECT ALL",
    TextColor3 = textColor,
    TextSize = 11,
    Font = Enum.Font.GothamBold
}, main)
round(selectAll, 7)

local clear = make("TextButton", {
    Position = UDim2.new(0.5, 1, 0, 342),
    Size = UDim2.new(0.5, -16, 0, 32),
    BackgroundColor3 = Color3.fromRGB(57, 39, 75),
    BorderSizePixel = 0,
    Text = "CLEAR",
    TextColor3 = textColor,
    TextSize = 11,
    Font = Enum.Font.GothamBold
}, main)
round(clear, 7)

selectAll.MouseButton1Click:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then selected[player] = true end
    end
    refresh()
end)

clear.MouseButton1Click:Connect(function()
    table.clear(selected)
    refresh()
end)

local message = make("TextBox", {
    Position = UDim2.fromOffset(15, 383),
    Size = UDim2.new(1, -30, 0, 34),
    BackgroundColor3 = cardColor,
    Text = "",
    PlaceholderText = "Custom simulation message...",
    PlaceholderColor3 = Color3.fromRGB(170, 150, 190),
    TextColor3 = textColor,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, main)
round(message, 7)

local simulate = make("TextButton", {
    Position = UDim2.fromOffset(15, 426),
    Size = UDim2.new(1, -30, 0, 38),
    BackgroundColor3 = Color3.fromRGB(132, 55, 195),
    BorderSizePixel = 0,
    Text = "SHOW DISCONNECT PREVIEW",
    TextColor3 = textColor,
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, main)
round(simulate, 8)

simulate.MouseButton1Click:Connect(function()
    local targetNames = {}
    for player, isSelected in pairs(selected) do
        if isSelected and player.Parent == Players then
            table.insert(targetNames, player.Name)
        end
    end
    table.sort(targetNames)

    if #targetNames == 0 then
        simulate.Text = "SELECT A PLAYER FIRST"
        task.delay(1.5, function()
            if simulate.Parent then simulate.Text = "SHOW DISCONNECT PREVIEW" end
        end)
        return
    end

    -- Roblox-style disconnect lookalike. This is only a local visual preview.
    local overlay = make("Frame", {
        Name = "LocalDisconnectPreview",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.42,
        ZIndex = 20
    }, gui)

    local popup = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.88, 0, 0, 220),
        BackgroundColor3 = Color3.fromRGB(57, 59, 62),
        BorderSizePixel = 0,
        ZIndex = 21
    }, overlay)
    make("UISizeConstraint", { MinSize = Vector2.new(280, 220), MaxSize = Vector2.new(540, 220) }, popup)

    make("TextLabel", {
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.new(1, -32, 0, 32),
        BackgroundTransparency = 1,
        Text = "Disconnected",
        TextColor3 = Color3.fromRGB(245, 245, 245),
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        ZIndex = 22
    }, popup)

    make("Frame", {
        Position = UDim2.fromOffset(18, 58),
        Size = UDim2.new(1, -36, 0, 1),
        BackgroundColor3 = Color3.fromRGB(190, 190, 190),
        BorderSizePixel = 0,
        ZIndex = 22
    }, popup)

    local shownMessage = message.Text ~= "" and message.Text or "has been banned from this experience."
    local targetText = table.concat(targetNames, ", ")
    make("TextLabel", {
        Position = UDim2.fromOffset(18, 78),
        Size = UDim2.new(1, -36, 0, 74),
        BackgroundTransparency = 1,
        Text = targetText .. " " .. shownMessage .. "\n(Error Code: 267)",
        TextColor3 = Color3.fromRGB(220, 220, 220),
        TextSize = 16,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        ZIndex = 22
    }, popup)

    local leave = make("TextButton", {
        Position = UDim2.new(0, 18, 1, -56),
        Size = UDim2.new(1, -36, 0, 38),
        BackgroundColor3 = Color3.fromRGB(245, 245, 245),
        BorderSizePixel = 0,
        Text = "Leave",
        TextColor3 = Color3.fromRGB(35, 35, 35),
        TextSize = 16,
        Font = Enum.Font.GothamMedium,
        ZIndex = 22
    }, popup)
    round(leave, 7)
    leave.MouseButton1Click:Connect(function()
        overlay:Destroy()
    end)

end)

Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(function(player)
    selected[player] = nil
    refresh()
end)

refresh()
print("SC Executor Delta loaded: local Fake Kick preview only.")
