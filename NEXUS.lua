
--[[
    NEXUS UNIVERSAL SCRIPT LIBRARY
    Version: 1.0.0
    Single-file GUI framework
]]

--==================================================
-- 1. CONFIGURATION
--==================================================

local CONFIG = {
    NAME = "NEXUS",
    VERSION = "1.0.0",
    ACCESS_KEY = "CHANGE-ME-123",
    ACCENT = Color3.fromRGB(139, 92, 246),
    BLUE = Color3.fromRGB(59, 130, 246),
    BACKGROUND = Color3.fromRGB(12, 12, 20),
    CARD = Color3.fromRGB(23, 23, 37),
    TEXT = Color3.fromRGB(245, 245, 255),
    MUTED = Color3.fromRGB(145, 145, 165)
}

--==================================================
-- 2. DEVELOPER GAME LIBRARY
--==================================================

local GAMES = {
    {
        Name = "Example Game",
        ID = "0000000000",
        Description = "Your game description goes here.",
        Category = "Popular",
        Version = "1.0",
        run = function()
            -- Insert your own authorised script here.
            print("Example Game selected")
        end
    },

    {
        Name = "Example Game 2",
        ID = "0000000001",
        Description = "Another game in your NEXUS library.",
        Category = "Utility",
        Version = "1.0",
        run = function()
            print("Example Game 2 selected")
        end
    },

    -- Add more games here.
}

--==================================================
-- 3. SERVICES
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- 4. CLEANUP
--==================================================

local Previous = PlayerGui:FindFirstChild("NEXUS_GUI")

if Previous then
    Previous:Destroy()
end

--==================================================
-- 5. UI HELPERS
--==================================================

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 12)
    }, parent)
end

local function Stroke(parent, color, transparency)
    return Create("UIStroke", {
        Color = color or CONFIG.ACCENT,
        Transparency = transparency or 0.5,
        Thickness = 1
    }, parent)
end

local function Tween(object, properties, duration)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quart),
        properties
    )

    animation:Play()
    return animation
end

--==================================================
-- 6. MAIN SCREEN
--==================================================

local GUI = Create("ScreenGui", {
    Name = "NEXUS_GUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Size = UDim2.new(0, 850, 0, 540),
    Position = UDim2.new(0.5, -425, 0.5, -270),
    BackgroundColor3 = CONFIG.BACKGROUND,
    BorderSizePixel = 0
}, GUI)

Corner(Main, 16)
Stroke(Main, CONFIG.ACCENT, 0.35)

local MainGradient = Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 15, 32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 14, 26))
    }),
    Rotation = 35
}, Main)

--==================================================
-- 7. NOTIFICATIONS
--==================================================

local NotificationHolder = Create("Frame", {
    Size = UDim2.new(0, 300, 0, 200),
    Position = UDim2.new(1, -315, 0, 20),
    BackgroundTransparency = 1
}, GUI)

local NotificationLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, NotificationHolder)

local function Notify(title, message, isError)
    local notification = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 72),
        BackgroundColor3 = CONFIG.CARD,
        BorderSizePixel = 0
    }, NotificationHolder)

    Corner(notification, 10)
    Stroke(notification, isError and Color3.fromRGB(255, 85, 85)
        or CONFIG.ACCENT, 0.3)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 25),
        Position = UDim2.new(0, 12, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = CONFIG.TEXT,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, notification)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 25),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = CONFIG.MUTED,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, notification)

    notification.BackgroundTransparency = 1

    Tween(notification, {
        BackgroundTransparency = 0
    }, 0.2)

    task.delay(3, function()
        if notification.Parent then
            Tween(notification, {
                BackgroundTransparency = 1
            }, 0.2)

            task.wait(0.25)
            notification:Destroy()
        end
    end)
end

--==================================================
-- 8. AUTHENTICATION SCREEN
--==================================================

local Auth = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = CONFIG.BACKGROUND,
    BorderSizePixel = 0,
    ZIndex = 10
}, Main)

Corner(Auth, 16)

local AuthLogo = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 65),
    Position = UDim2.new(0, 0, 0, 105),
    BackgroundTransparency = 1,
    Text = "N E X U S",
    TextColor3 = CONFIG.TEXT,
    TextSize = 36,
    Font = Enum.Font.GothamBlack,
    ZIndex = 11
}, Auth)

local Subtitle = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 0, 165),
    BackgroundTransparency = 1,
    Text = "UNIVERSAL SCRIPT LIBRARY",
    TextColor3 = CONFIG.ACCENT,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    ZIndex = 11
}, Auth)

local Welcome = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 0, 220),
    BackgroundTransparency = 1,
    Text = "Welcome to NEXUS",
    TextColor3 = CONFIG.TEXT,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    ZIndex = 11
}, Auth)

local KeyInput = Create("TextBox", {
    Size = UDim2.new(0, 330, 0, 48),
    Position = UDim2.new(0.5, -165, 0, 270),
    BackgroundColor3 = CONFIG.CARD,
    TextColor3 = CONFIG.TEXT,
    PlaceholderText = "Enter your access key",
    PlaceholderColor3 = CONFIG.MUTED,
    Text = "",
    TextSize = 14,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    ZIndex = 11
}, Auth)

Corner(KeyInput, 9)
Stroke(KeyInput, CONFIG.ACCENT, 0.4)

local Unlock = Create("TextButton", {
    Size = UDim2.new(0, 330, 0, 46),
    Position = UDim2.new(0.5, -165, 0, 333),
    BackgroundColor3 = CONFIG.ACCENT,
    Text = "UNLOCK NEXUS",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 11
}, Auth)

Corner(Unlock, 9)

local Authenticated = false

--==================================================
-- 9. DASHBOARD
--==================================================

local Dashboard = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = false
}, Main)

-- Sidebar

local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 190, 1, 0),
    BackgroundColor3 = Color3.fromRGB(16, 15, 27),
    BorderSizePixel = 0
}, Dashboard)

Corner(Sidebar, 15)

Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 75),
    BackgroundTransparency = 1,
    Text = "NEXUS",
    TextColor3 = CONFIG.TEXT,
    TextSize = 24,
    Font = Enum.Font.GothamBlack
}, Sidebar)

local function SidebarButton(text, position)
    local button = Create("TextButton", {
        Size = UDim2.new(1, -20, 0, 42),
        Position = UDim2.new(0, 10, 0, position),
        BackgroundColor3 = CONFIG.CARD,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = CONFIG.MUTED,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false
    }, Sidebar)

    Corner(button, 8)

    button.MouseEnter:Connect(function()
        Tween(button, {
            BackgroundTransparency = 0,
            TextColor3 = CONFIG.TEXT
        })
    end)

    button.MouseLeave:Connect(function()
        Tween(button, {
            BackgroundTransparency = 1,
            TextColor3 = CONFIG.MUTED
        })
    end)

    return button
end

local HomeButton = SidebarButton("  Dashboard", 100)
local LibraryButton = SidebarButton("  Game Library", 150)

Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.new(0, 10, 1, -45),
    BackgroundTransparency = 1,
    Text = "NEXUS v" .. CONFIG.VERSION,
    TextColor3 = CONFIG.MUTED,
    TextSize = 10,
    Font = Enum.Font.Gotham
}, Sidebar)

-- Main content

local Content = Create("Frame", {
    Size = UDim2.new(1, -210, 1, -30),
    Position = UDim2.new(0, 200, 0, 15),
    BackgroundTransparency = 1
}, Dashboard)

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundTransparency = 1,
    Text = "Dashboard",
    TextColor3 = CONFIG.TEXT,
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local Search = Create("TextBox", {
    Size = UDim2.new(1, -5, 0, 42),
    Position = UDim2.new(0, 0, 0, 55),
    BackgroundColor3 = CONFIG.CARD,
    TextColor3 = CONFIG.TEXT,
    PlaceholderText = "Search games...",
    PlaceholderColor3 = CONFIG.MUTED,
    Text = "",
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Content)

Corner(Search, 9)
Stroke(Search, CONFIG.ACCENT, 0.75)

--==================================================
-- 10. GAME DETAILS PAGE
--==================================================

local GameDetails = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = CONFIG.BACKGROUND,
    Visible = false,
    ZIndex = 5
}, Main)

Corner(GameDetails, 15)

local BackButton = Create("TextButton", {
    Size = UDim2.new(0, 90, 0, 35),
    Position = UDim2.new(0, 20, 0, 20),
    BackgroundColor3 = CONFIG.CARD,
    Text = "< BACK",
    TextColor3 = CONFIG.TEXT,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    ZIndex = 6
}, GameDetails)

Corner(BackButton, 8)

local DetailName = Create("TextLabel", {
    Size = UDim2.new(1, -50, 0, 60),
    Position = UDim2.new(0, 25, 0, 100),
    BackgroundTransparency = 1,
    Text = "Game Name",
    TextColor3 = CONFIG.TEXT,
    TextSize = 27,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6
}, GameDetails)

local DetailDescription = Create("TextLabel", {
    Size = UDim2.new(1, -50, 0, 90),
    Position = UDim2.new(0, 25, 0, 170),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = CONFIG.MUTED,
    TextSize = 14,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 6
}, GameDetails)

local LoadButton = Create("TextButton", {
    Size = UDim2.new(0, 220, 0, 48),
    Position = UDim2.new(0, 25, 0, 290),
    BackgroundColor3 = CONFIG.ACCENT,
    Text = "LOAD SCRIPT",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    ZIndex = 6
}, GameDetails)

Corner(LoadButton, 9)

local SelectedGame = nil

--==================================================
-- 11. GAME CARD LIBRARY
--==================================================

local GameList = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -115),
    Position = UDim2.new(0, 0, 0, 110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = CONFIG.ACCENT,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Content)

local Grid = Create("UIGridLayout", {
    CellSize = UDim2.new(0, 195, 0, 145),
    CellPadding = UDim2.new(0, 12, 0, 12),
    SortOrder = Enum.SortOrder.LayoutOrder
}, GameList)

local Cards = {}

local function OpenGame(gameData)
    SelectedGame = gameData

    DetailName.Text = gameData.Name
    DetailDescription.Text =
        gameData.Description ..
        "\n\nGame ID: " .. gameData.ID ..
        "\nCategory: " .. gameData.Category ..
        "\nVersion: " .. gameData.Version

    Dashboard.Visible = false
    GameDetails.Visible = true
end

local function CreateGameCard(gameData, index)
    local Card = Create("TextButton", {
        BackgroundColor3 = CONFIG.CARD,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    }, GameList)

    Corner(Card, 12)
    Stroke(Card, CONFIG.ACCENT, 0.8)

    local Name = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 35),
        Position = UDim2.new(0, 10, 0, 15),
        BackgroundTransparency = 1,
        Text = gameData.Name,
        TextColor3 = CONFIG.TEXT,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Card)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 45),
        Position = UDim2.new(0, 10, 0, 53),
        BackgroundTransparency = 1,
        Text = gameData.Description,
        TextColor3 = CONFIG.MUTED,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, Card)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 1, -27),
        BackgroundTransparency = 1,
        Text = "VIEW SCRIPT  →",
        TextColor3 = CONFIG.ACCENT,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Card)

    Card.MouseEnter:Connect(function()
        Tween(Card, {
            BackgroundColor3 = Color3.fromRGB(36, 30, 55)
        })
    end)

    Card.MouseLeave:Connect(function()
        Tween(Card, {
            BackgroundColor3 = CONFIG.CARD
        })
    end)

    Card.MouseButton1Click:Connect(function()
        OpenGame(gameData)
    end)

    Cards[#Cards + 1] = {
        Frame = Card,
        Data = gameData
    }
end

for index, gameData in ipairs(GAMES) do
    CreateGameCard(gameData, index)
end

--==================================================
-- 12. SEARCH SYSTEM
--==================================================

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(Search.Text)

    for _, card in ipairs(Cards) do
        local name = string.lower(card.Data.Name)
        local description = string.lower(card.Data.Description)

        card.Frame.Visible =
            string.find(name, query, 1, true) ~= nil
            or string.find(description, query, 1, true) ~= nil
    end
end)

--==================================================
-- 13. NAVIGATION
--==================================================

HomeButton.MouseButton1Click:Connect(function()
    PageTitle.Text = "Dashboard"
    Search.Visible = true
    GameList.Visible = true
    GameDetails.Visible = false
    Dashboard.Visible = true
end)

LibraryButton.MouseButton1Click:Connect(function()
    PageTitle.Text = "Game Library"
    Search.Visible = true
    GameList.Visible = true
    GameDetails.Visible = false
    Dashboard.Visible = true
end)

BackButton.MouseButton1Click:Connect(function()
    GameDetails.Visible = false
    Dashboard.Visible = true
end)

--==================================================
-- 14. SCRIPT LOADER
--==================================================

LoadButton.MouseButton1Click:Connect(function()
    if not SelectedGame then
        return
    end

    Notify("NEXUS", "Loading " .. SelectedGame.Name .. "...")

    local success, err = pcall(function()
        SelectedGame.run()
    end)

    if success then
        Notify("NEXUS", "Script loaded successfully.")
    else
        Notify("Loading Error", tostring(err), true)
    end
end)

--==================================================
-- 15. AUTHENTICATION
--==================================================

local function Authenticate()
    if Authenticated then
        return
    end

    if KeyInput.Text == CONFIG.ACCESS_KEY then
        Authenticated = true

        Notify("Authentication", "Welcome to NEXUS.")

        Tween(Auth, {
            BackgroundTransparency = 1
        }, 0.25)

        task.wait(0.25)

        Auth.Visible = false
        Dashboard.Visible = true

    else
        Notify(
            "Access Denied",
            "The access key is incorrect.",
            true
        )

        KeyInput.Text = ""

        Tween(KeyInput, {
            BackgroundColor3 = Color3.fromRGB(65, 25, 35)
        }, 0.12)

        task.wait(0.2)

        Tween(KeyInput, {
            BackgroundColor3 = CONFIG.CARD
        }, 0.2)
    end
end

Unlock.MouseButton1Click:Connect(Authenticate)

KeyInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        Authenticate()
    end
end)

--==================================================
-- 16. DRAGGABLE WINDOW
--==================================================

local dragging = false
local dragStart
local startPosition

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

--==================================================
-- 17. INITIALISE
--==================================================

Dashboard.Visible = false
Auth.Visible = true

Notify("NEXUS", "Welcome. Please authenticate.")

print("NEXUS v" .. CONFIG.VERSION .. " initialised.")
