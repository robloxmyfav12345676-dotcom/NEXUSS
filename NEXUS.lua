
--[[
    ============================================================
                         N E X U S
                  SINGLE FILE HUB FRAMEWORK
    ============================================================

    Version: 3.1.0
    Type: Roblox LocalScript GUI
    Author: NEXUS

    FEATURES
    - Access screen
    - Main dashboard
    - Searchable game catalogue
    - Categories and filters
    - Game information pages
    - Favourites
    - Recently viewed
    - Script source viewer
    - Per-game OPEN workflow
    - Settings page
    - Theme selection
    - Notifications
    - Loading animations
    - Draggable window
    - Minimise / maximise / close
    - Confirmation dialogs
    - Responsive scrolling

    Install this as a LocalScript in your own Roblox experience.
    Add trusted ModuleScripts to ReplicatedStorage.NEXUSModules.
    The OPEN button requires the selected game's configured ModuleScript.
    This version uses only Roblox-supported LocalScript and ModuleScript APIs.
]]

--==============================================================
-- 01. CONFIGURATION
--==============================================================

local CONFIG = {
    Name = "NEXUS",
    Version = "3.1.0",
    AccessKey = "CHANGE-THIS-KEY",

    WindowWidth = 1050,
    WindowHeight = 650,

    StartWithAccessScreen = true,
    ShowNotifications = true,
    Animations = true,

    DefaultPage = "Dashboard",
    DefaultTheme = "Purple"
}

--==============================================================
-- 02. GAME DATABASE
--==============================================================

local GAME_DATABASE = {
    {
        Name = "Greenville",
        Category = "Roleplay",
        Description = "Greenville game script entry.",
        Creator = "Unknown",
        Version = "1.0",
        Status = "Available",
        Featured = true,
        ModuleName = "Greenville",
        Source = [[Module: ReplicatedStorage.NEXUSModules.Greenville
Add a trusted ModuleScript with this name in your own experience.]]
    },

    {
        Name = "Brookhaven",
        Category = "Roleplay",
        Description = "Brookhaven game script entry.",
        Creator = "Unknown",
        Version = "1.0",
        Status = "Available",
        Featured = false,
        ModuleName = "Brookhaven",
        Source = [[Module: ReplicatedStorage.NEXUSModules.Brookhaven
Add a trusted ModuleScript with this name in your own experience.]]
    },

    {
        Name = "Bloxburg",
        Category = "Simulation",
        Description = "Bloxburg game script entry.",
        Creator = "Unknown",
        Version = "1.0",
        Status = "Available",
        Featured = false,
        ModuleName = "Bloxburg",
        Source = [[Module: ReplicatedStorage.NEXUSModules.Bloxburg
Add a trusted ModuleScript with this name in your own experience.]]
    },

    {
        Name = "Driving Empire",
        Category = "Racing",
        Description = "Driving Empire game script entry.",
        Creator = "Unknown",
        Version = "1.0",
        Status = "Available",
        Featured = false,
        ModuleName = "DrivingEmpire",
        Source = [[Module: ReplicatedStorage.NEXUSModules.DrivingEmpire
Add a trusted ModuleScript with this name in your own experience.]]
    },

    {
        Name = "Emergency Response",
        Category = "Roleplay",
        Description = "Emergency Response game script entry.",
        Creator = "Unknown",
        Version = "1.0",
        Status = "Available",
        Featured = false,
        ModuleName = "EmergencyResponse",
        Source = [[Module: ReplicatedStorage.NEXUSModules.EmergencyResponse
Add a trusted ModuleScript with this name in your own experience.]]
    }
}

--==============================================================
-- 03. SERVICES
--==============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==============================================================
-- 04. STATE
--==============================================================

local State = {
    Authenticated = false,
    CurrentPage = "Dashboard",
    SelectedGame = nil,
    SearchQuery = "",
    SelectedCategory = "All",
    Favourites = {},
    Recent = {},
    Notifications = {},
    Minimized = false,
    Maximized = false,
    CurrentTheme = CONFIG.DefaultTheme,
    SidebarCollapsed = false
}

--==============================================================
-- 05. THEMES
--==============================================================

local THEMES = {
    Purple = {
        Background = Color3.fromRGB(12, 13, 21),
        Sidebar = Color3.fromRGB(17, 18, 29),
        Panel = Color3.fromRGB(22, 24, 38),
        Card = Color3.fromRGB(28, 30, 46),
        Hover = Color3.fromRGB(38, 40, 59),
        Accent = Color3.fromRGB(145, 95, 255),
        Accent2 = Color3.fromRGB(82, 140, 255),
        Text = Color3.fromRGB(245, 245, 255),
        Muted = Color3.fromRGB(145, 148, 170),
        Success = Color3.fromRGB(80, 210, 145),
        Danger = Color3.fromRGB(245, 85, 105)
    },

    Blue = {
        Background = Color3.fromRGB(11, 15, 23),
        Sidebar = Color3.fromRGB(15, 21, 32),
        Panel = Color3.fromRGB(20, 28, 42),
        Card = Color3.fromRGB(25, 36, 52),
        Hover = Color3.fromRGB(35, 49, 68),
        Accent = Color3.fromRGB(65, 150, 255),
        Accent2 = Color3.fromRGB(65, 210, 255),
        Text = Color3.fromRGB(245, 249, 255),
        Muted = Color3.fromRGB(145, 160, 180),
        Success = Color3.fromRGB(80, 210, 145),
        Danger = Color3.fromRGB(245, 85, 105)
    },

    Red = {
        Background = Color3.fromRGB(19, 12, 16),
        Sidebar = Color3.fromRGB(27, 16, 21),
        Panel = Color3.fromRGB(36, 21, 28),
        Card = Color3.fromRGB(46, 27, 34),
        Hover = Color3.fromRGB(60, 35, 43),
        Accent = Color3.fromRGB(245, 75, 105),
        Accent2 = Color3.fromRGB(255, 135, 100),
        Text = Color3.fromRGB(255, 245, 247),
        Muted = Color3.fromRGB(175, 145, 155),
        Success = Color3.fromRGB(80, 210, 145),
        Danger = Color3.fromRGB(255, 95, 110)
    }
}

local Theme = THEMES[State.CurrentTheme]

--==============================================================
-- 06. CLEANUP
--==============================================================

local OldGui = PlayerGui:FindFirstChild("NEXUS_V3")

if OldGui then
    OldGui:Destroy()
end

--==============================================================
-- 07. UTILITY FUNCTIONS
--==============================================================

local function Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Round(parent, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, parent)
end

local function Outline(parent, color, transparency)
    Create("UIStroke", {
        Color = color or Theme.Accent,
        Transparency = transparency or 0.65,
        Thickness = 1
    }, parent)
end

local function Animate(object, properties, duration)
    if not CONFIG.Animations then
        for property, value in pairs(properties) do
            object[property] = value
        end
        return
    end

    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )

    tween:Play()
    return tween
end

local function Label(parent, text, size, position, fontSize, color)
    return Create("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.Text,
        TextSize = fontSize or 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function Button(parent, text, size, position, accent)
    local button = Create("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = accent and Theme.Accent or Theme.Card,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0,
        AutoButtonColor = false
    }, parent)

    Round(button, 9)

    button.MouseEnter:Connect(function()
        Animate(button, {
            BackgroundColor3 = accent and Theme.Accent2 or Theme.Hover
        }, 0.12)
    end)

    button.MouseLeave:Connect(function()
        Animate(button, {
            BackgroundColor3 = accent and Theme.Accent or Theme.Card
        }, 0.12)
    end)

    return button
end

local function ClearContainer(container)
    for _, child in ipairs(container:GetChildren()) do
        if not child:IsA("UIListLayout")
        and not child:IsA("UIGridLayout")
        and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function CountGames()
    return #GAME_DATABASE
end

local function CountFavourites()
    local count = 0

    for _ in pairs(State.Favourites) do
        count += 1
    end

    return count
end

local function IsFavourite(name)
    return State.Favourites[name] == true
end

--==============================================================
-- 08. MAIN GUI
--==============================================================

local ScreenGui = Create("ScreenGui", {
    Name = "NEXUS_V3",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(
        CONFIG.WindowWidth,
        CONFIG.WindowHeight
    ),
    Position = UDim2.new(0.5, -CONFIG.WindowWidth / 2,
                         0.5, -CONFIG.WindowHeight / 2),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)

Round(Main, 15)
Outline(Main, Theme.Accent, 0.35)

--==============================================================
-- 09. TOP BAR
--==============================================================

local Topbar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Label(
    Topbar,
    "N E X U S",
    UDim2.fromOffset(180, 40),
    UDim2.fromOffset(20, 7),
    22,
    Theme.Accent
)

Label(
    Topbar,
    "HUB FRAMEWORK",
    UDim2.fromOffset(160, 20),
    UDim2.fromOffset(190, 18),
    9,
    Theme.Muted
)

local VersionLabel = Label(
    Topbar,
    "V" .. CONFIG.Version,
    UDim2.fromOffset(100, 25),
    UDim2.new(1, -205, 0, 15),
    10,
    Theme.Muted
)

local MinimizeButton = Button(
    Topbar,
    "—",
    UDim2.fromOffset(32, 30),
    UDim2.new(1, -112, 0, 12)
)

local MaximizeButton = Button(
    Topbar,
    "□",
    UDim2.fromOffset(32, 30),
    UDim2.new(1, -72, 0, 12)
)

local CloseButton = Button(
    Topbar,
    "×",
    UDim2.fromOffset(32, 30),
    UDim2.new(1, -32, 0, 12)
)

--==============================================================
-- 10. DRAGGING
--==============================================================

local Dragging = false
local DragStart = nil
local StartPosition = nil

Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

--==============================================================
-- 11. WINDOW CONTROLS
--==============================================================

local NormalSize = Main.Size

MinimizeButton.MouseButton1Click:Connect(function()
    State.Minimized = not State.Minimized

    if State.Minimized then
        Animate(Main, {
            Size = UDim2.new(0, CONFIG.WindowWidth, 0, 55)
        }, 0.2)
    else
        Animate(Main, {
            Size = NormalSize
        }, 0.2)
    end
end)

MaximizeButton.MouseButton1Click:Connect(function()
    State.Maximized = not State.Maximized

    if State.Maximized then
        Animate(Main, {
            Size = UDim2.new(0.95, 0, 0.92, 0),
            Position = UDim2.new(0.025, 0, 0.04, 0)
        }, 0.25)
    else
        Animate(Main, {
            Size = NormalSize,
            Position = UDim2.new(0.5, -CONFIG.WindowWidth / 2,
                                 0.5, -CONFIG.WindowHeight / 2)
        }, 0.25)
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

--==============================================================
-- 12. NOTIFICATION SYSTEM
--==============================================================

local NotificationHolder = Create("Frame", {
    Size = UDim2.fromOffset(310, 300),
    Position = UDim2.new(1, -325, 1, -315),
    BackgroundTransparency = 1
}, ScreenGui)

local NotificationLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom
}, NotificationHolder)

local function Notify(title, message, notificationType)
    if not CONFIG.ShowNotifications then
        return
    end

    local color = Theme.Accent

    if notificationType == "Success" then
        color = Theme.Success
    elseif notificationType == "Error" then
        color = Theme.Danger
    end

    local notification = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 75),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, NotificationHolder)

    Round(notification, 10)
    Outline(notification, color, 0.35)

    Label(
        notification,
        title,
        UDim2.new(1, -20, 0, 25),
        UDim2.fromOffset(12, 8),
        13,
        color
    )

    Label(
        notification,
        message,
        UDim2.new(1, -20, 0, 30),
        UDim2.fromOffset(12, 35),
        10,
        Theme.Muted
    )

    notification.BackgroundTransparency = 1

    Animate(notification, {
        BackgroundTransparency = 0
    }, 0.2)

    task.delay(3, function()
        if notification.Parent then
            Animate(notification, {
                BackgroundTransparency = 1
            }, 0.2)

            task.wait(0.25)
            notification:Destroy()
        end
    end)
end

--==============================================================
-- 13. SIDEBAR
--==============================================================

local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 205, 1, -55),
    Position = UDim2.fromOffset(0, 55),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Main)

local SidebarTitle = Label(
    Sidebar,
    "WORKSPACE",
    UDim2.new(1, -25, 0, 25),
    UDim2.fromOffset(18, 18),
    9,
    Theme.Muted
)

local SidebarButtons = {}

local Navigation = {
    {"Dashboard", "⌂"},
    {"Game Library", "▦"},
    {"Favourites", "☆"},
    {"Recently Viewed", "◷"},
    {"Settings", "⚙"},
    {"About", "ⓘ"}
}

local function NavigationButton(name, symbol, index)
    local button = Button(
        Sidebar,
        symbol .. "    " .. name,
        UDim2.new(1, -24, 0, 42),
        UDim2.fromOffset(12, 55 + (index - 1) * 49)
    )

    button.TextXAlignment = Enum.TextXAlignment.Left

    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 12)
    }, button)

    SidebarButtons[name] = button

    return button
end

for index, item in ipairs(Navigation) do
    NavigationButton(item[1], item[2], index)
end

local SidebarFooter = Label(
    Sidebar,
    "NEXUS HUB  •  " .. CONFIG.Version,
    UDim2.new(1, -20, 0, 30),
    UDim2.fromOffset(12, 555),
    8,
    Theme.Muted
)

--==============================================================
-- 14. CONTENT AREA
--==============================================================

local Content = Create("Frame", {
    Size = UDim2.new(1, -225, 1, -75),
    Position = UDim2.fromOffset(215, 65),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, Main)

local Pages = {}

local function CreatePage(name)
    local page = Create("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false
    }, Content)

    Pages[name] = page
    return page
end

local DashboardPage = CreatePage("Dashboard")
local LibraryPage = CreatePage("Game Library")
local FavouritesPage = CreatePage("Favourites")
local RecentPage = CreatePage("Recently Viewed")
local SettingsPage = CreatePage("Settings")
local AboutPage = CreatePage("About")
local DetailPage = CreatePage("Details")

--==============================================================
-- 15. PAGE NAVIGATION
--==============================================================

local function Navigate(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end

    State.CurrentPage = name

    for buttonName, button in pairs(SidebarButtons) do
        button.BackgroundColor3 =
            buttonName == name and Theme.Accent or Theme.Card
    end
end

for name, button in pairs(SidebarButtons) do
    button.MouseButton1Click:Connect(function()
        Navigate(name)
    end)
end

--==============================================================
-- 16. DASHBOARD PAGE
--==============================================================

Label(
    DashboardPage,
    "Welcome back.",
    UDim2.new(1, -20, 0, 45),
    UDim2.fromOffset(10, 5),
    26
)

Label(
    DashboardPage,
    "Your NEXUS workspace is ready.",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 45),
    11,
    Theme.Muted
)

local StatsHolder = Create("Frame", {
    Size = UDim2.new(1, -20, 0, 105),
    Position = UDim2.fromOffset(10, 90),
    BackgroundTransparency = 1
}, DashboardPage)

local StatsGrid = Create("UIGridLayout", {
    CellSize = UDim2.new(0.32, -5, 1, 0),
    CellPadding = UDim2.fromOffset(10, 0)
}, StatsHolder)

local StatValues = {}

local function CreateStat(title, value, index)
    local card = Create("Frame", {
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, StatsHolder)

    Round(card, 10)
    Outline(card, Theme.Accent, 0.8)

    Label(
        card,
        title,
        UDim2.new(1, -20, 0, 25),
        UDim2.fromOffset(12, 12),
        10,
        Theme.Muted
    )

    local valueLabel = Label(
        card,
        tostring(value),
        UDim2.new(1, -20, 0, 40),
        UDim2.fromOffset(12, 43),
        24,
        Theme.Text
    )

    StatValues[title] = valueLabel
end

CreateStat("GAMES", CountGames(), 1)
CreateStat("FAVOURITES", 0, 2)
CreateStat("VERSION", CONFIG.Version, 3)

local FeaturedTitle = Label(
    DashboardPage,
    "FEATURED GAMES",
    UDim2.new(1, -20, 0, 30),
    UDim2.fromOffset(10, 215),
    12,
    Theme.Accent
)

local FeaturedHolder = Create("ScrollingFrame", {
    Size = UDim2.new(1, -20, 0, 190),
    Position = UDim2.fromOffset(10, 250),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, DashboardPage)

local FeaturedGrid = Create("UIGridLayout", {
    CellSize = UDim2.fromOffset(205, 150),
    CellPadding = UDim2.fromOffset(12, 12)
}, FeaturedHolder)

FeaturedGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    FeaturedHolder.CanvasSize = UDim2.new(
        0, 0, 0, FeaturedGrid.AbsoluteContentSize.Y + 10
    )
end)

--==============================================================
-- 17. LIBRARY PAGE
--==============================================================

Label(
    LibraryPage,
    "Game Library",
    UDim2.new(1, -20, 0, 40),
    UDim2.fromOffset(10, 5),
    24
)

Label(
    LibraryPage,
    "Browse your configured game entries.",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 43),
    10,
    Theme.Muted
)

local SearchBox = Create("TextBox", {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.fromOffset(10, 75),
    BackgroundColor3 = Theme.Panel,
    PlaceholderText = "Search games...",
    PlaceholderColor3 = Theme.Muted,
    Text = "",
    TextColor3 = Theme.Text,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, LibraryPage)

Round(SearchBox, 9)

local CategoryHolder = Create("ScrollingFrame", {
    Size = UDim2.new(1, -20, 0, 38),
    Position = UDim2.fromOffset(10, 125),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, LibraryPage)

local CategoryLayout = Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 8)
}, CategoryHolder)

local GameHolder = Create("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -180),
    Position = UDim2.fromOffset(10, 172),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, LibraryPage)

local GameGrid = Create("UIGridLayout", {
    CellSize = UDim2.fromOffset(215, 145),
    CellPadding = UDim2.fromOffset(12, 12)
}, GameHolder)

GameGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    GameHolder.CanvasSize = UDim2.new(
        0, 0, 0, GameGrid.AbsoluteContentSize.Y + 15
    )
end)

local function GetCategories()
    local categories = {"All"}

    for _, gameData in ipairs(GAME_DATABASE) do
        if not table.find(categories, gameData.Category) then
            table.insert(categories, gameData.Category)
        end
    end

    return categories
end

--==============================================================
-- 18. GAME DETAILS PAGE
--==============================================================

local DetailBack = Button(
    DetailPage,
    "←  BACK TO LIBRARY",
    UDim2.fromOffset(155, 35),
    UDim2.fromOffset(10, 8)
)

local DetailTitle = Label(
    DetailPage,
    "Game Name",
    UDim2.new(1, -20, 0, 45),
    UDim2.fromOffset(10, 55),
    25
)

local DetailCategory = Label(
    DetailPage,
    "CATEGORY",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 100),
    10,
    Theme.Accent
)

local DetailDescription = Label(
    DetailPage,
    "",
    UDim2.new(1, -20, 0, 45),
    UDim2.fromOffset(10, 130),
    11,
    Theme.Muted
)

local DetailStatus = Label(
    DetailPage,
    "",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 175),
    10,
    Theme.Success
)

local DetailFavourite = Button(
    DetailPage,
    "☆  ADD TO FAVOURITES",
    UDim2.fromOffset(190, 38),
    UDim2.fromOffset(10, 210)
)

local SourceTitle = Label(
    DetailPage,
    "SCRIPT MODULE",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 260),
    10,
    Theme.Accent
)

local SourceViewer = Create("TextBox", {
    Size = UDim2.new(1, -20, 0, 190),
    Position = UDim2.fromOffset(10, 290),
    BackgroundColor3 = Theme.Panel,
    Text = "",
    TextColor3 = Theme.Text,
    TextSize = 11,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = false,
    BorderSizePixel = 0
}, DetailPage)

Round(SourceViewer, 9)

local SourceOpen = Button(
    DetailPage,
    "OPEN",
    UDim2.fromOffset(140, 38),
    UDim2.fromOffset(10, 495),
    true
)

local SourceNotice = Label(
    DetailPage,
    "Loads a trusted ModuleScript from your own experience.",
    UDim2.new(1, -170, 0, 35),
    UDim2.fromOffset(165, 495),
    9,
    Theme.Muted
)

DetailBack.MouseButton1Click:Connect(function()
    Navigate("Game Library")
end)

local function OpenGame(gameData)
    State.SelectedGame = gameData

    table.insert(State.Recent, 1, gameData.Name)

    for index = #State.Recent, 6, -1 do
        table.remove(State.Recent, index)
    end

    DetailTitle.Text = gameData.Name
    DetailCategory.Text = string.upper(gameData.Category)
    DetailDescription.Text = gameData.Description
    DetailStatus.Text = "STATUS: " .. gameData.Status
    SourceViewer.Text = gameData.Source or ("Module: " .. tostring(gameData.ModuleName or "Not configured"))

    DetailFavourite.Text = IsFavourite(gameData.Name)
        and "★  REMOVE FAVOURITE"
        or "☆  ADD TO FAVOURITES"

    Navigate("Details")
end

DetailFavourite.MouseButton1Click:Connect(function()
    local gameData = State.SelectedGame

    if not gameData then
        return
    end

    if IsFavourite(gameData.Name) then
        State.Favourites[gameData.Name] = nil
        Notify("Favourites", "Removed from favourites.", "Success")
    else
        State.Favourites[gameData.Name] = true
        Notify("Favourites", "Added to favourites.", "Success")
    end

    DetailFavourite.Text = IsFavourite(gameData.Name)
        and "★  REMOVE FAVOURITE"
        or "☆  ADD TO FAVOURITES"

    StatValues.FAVOURITES.Text = tostring(CountFavourites())
end)

SourceOpen.MouseButton1Click:Connect(function()
    local gameData = State.SelectedGame

    if not gameData then
        Notify("Nothing selected", "Choose a game first.", "Error")
        return
    end

    local moduleName = gameData.ModuleName
    if type(moduleName) ~= "string" or moduleName == "" then
        Notify("Module not configured", "Add a ModuleName for this game.", "Error")
        return
    end

    local moduleFolder = ReplicatedStorage:FindFirstChild("NEXUSModules")
    if not moduleFolder then
        Notify(
            "Modules folder missing",
            "Create ReplicatedStorage.NEXUSModules in your own experience.",
            "Error"
        )
        return
    end

    local moduleScript = moduleFolder:FindFirstChild(moduleName)
    if not moduleScript or not moduleScript:IsA("ModuleScript") then
        Notify(
            "Module missing",
            "Add a ModuleScript named " .. moduleName .. " to NEXUSModules.",
            "Error"
        )
        return
    end

    local requireOk, moduleResult = pcall(require, moduleScript)
    if not requireOk then
        Notify("Module error", tostring(moduleResult), "Error")
        return
    end

    if type(moduleResult) == "function" then
        local runOk, runError = pcall(moduleResult)
        if not runOk then
            Notify("Module error", tostring(runError), "Error")
            return
        end
    elseif type(moduleResult) == "table" and type(moduleResult.Start) == "function" then
        local runOk, runError = pcall(moduleResult.Start)
        if not runOk then
            Notify("Module error", tostring(runError), "Error")
            return
        end
    end

    Notify("Module opened", gameData.Name .. " module loaded.", "Success")
end)

--==============================================================
-- 19. GAME CARD CREATION
--==============================================================

local function CreateGameCard(parent, gameData)
    local card = Create("Frame", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0
    }, parent)

    Round(card, 11)
    Outline(card, Theme.Accent, 0.8)

    Label(
        card,
        gameData.Name,
        UDim2.new(1, -20, 0, 25),
        UDim2.fromOffset(12, 10),
        14
    )

    Label(
        card,
        gameData.Category,
        UDim2.new(1, -20, 0, 20),
        UDim2.fromOffset(12, 37),
        9,
        Theme.Accent
    )

    Label(
        card,
        gameData.Description,
        UDim2.new(1, -20, 0, 35),
        UDim2.fromOffset(12, 59),
        9,
        Theme.Muted
    )

    local view = Button(
        card,
        "OPEN  →",
        UDim2.new(1, -20, 0, 30),
        UDim2.fromOffset(10, 105),
        true
    )

    view.MouseButton1Click:Connect(function()
        OpenGame(gameData)
    end)

    return card
end

--==============================================================
-- 20. LIBRARY FILTERING
--==============================================================

local function RefreshLibrary()
    ClearContainer(GameHolder)

    local query = string.lower(SearchBox.Text)

    for _, gameData in ipairs(GAME_DATABASE) do
        local nameMatches = string.find(
            string.lower(gameData.Name),
            query,
            1,
            true
        )

        local categoryMatches =
            State.SelectedCategory == "All"
            or gameData.Category == State.SelectedCategory

        if nameMatches and categoryMatches then
            CreateGameCard(GameHolder, gameData)
        end
    end
end

for _, category in ipairs(GetCategories()) do
    local categoryButton = Button(
        CategoryHolder,
        category,
        UDim2.fromOffset(105, 32),
        UDim2.fromOffset(0, 0)
    )

    categoryButton.MouseButton1Click:Connect(function()
        State.SelectedCategory = category
        RefreshLibrary()
    end)
end

CategoryLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    CategoryHolder.CanvasSize = UDim2.new(
        0, CategoryLayout.AbsoluteContentSize.X + 10, 0, 0
    )
end)

SearchBox:GetPropertyChangedSignal("Text"):Connect(RefreshLibrary)

--==============================================================
-- 21. FEATURED GAMES
--==============================================================

for _, gameData in ipairs(GAME_DATABASE) do
    if gameData.Featured then
        CreateGameCard(FeaturedHolder, gameData)
    end
end

--==============================================================
-- 22. FAVOURITES PAGE
--==============================================================

Label(
    FavouritesPage,
    "Favourites",
    UDim2.new(1, -20, 0, 40),
    UDim2.fromOffset(10, 5),
    24
)

Label(
    FavouritesPage,
    "Your saved game entries.",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 43),
    10,
    Theme.Muted
)

local FavouriteHolder = Create("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -80),
    Position = UDim2.fromOffset(10, 75),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, FavouritesPage)

local FavouriteGrid = Create("UIGridLayout", {
    CellSize = UDim2.fromOffset(215, 145),
    CellPadding = UDim2.fromOffset(12, 12)
}, FavouriteHolder)

FavouriteGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    FavouriteHolder.CanvasSize = UDim2.new(
        0, 0, 0, FavouriteGrid.AbsoluteContentSize.Y + 10
    )
end)

local function RefreshFavourites()
    ClearContainer(FavouriteHolder)

    for _, gameData in ipairs(GAME_DATABASE) do
        if IsFavourite(gameData.Name) then
            CreateGameCard(FavouriteHolder, gameData)
        end
    end
end

--==============================================================
-- 23. RECENTLY VIEWED PAGE
--==============================================================

Label(
    RecentPage,
    "Recently Viewed",
    UDim2.new(1, -20, 0, 40),
    UDim2.fromOffset(10, 5),
    24
)

Label(
    RecentPage,
    "Your recently opened game entries.",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 43),
    10,
    Theme.Muted
)

local RecentHolder = Create("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -80),
    Position = UDim2.fromOffset(10, 75),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, RecentPage)

local RecentGrid = Create("UIGridLayout", {
    CellSize = UDim2.fromOffset(215, 145),
    CellPadding = UDim2.fromOffset(12, 12)
}, RecentHolder)

RecentGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    RecentHolder.CanvasSize = UDim2.new(
        0, 0, 0, RecentGrid.AbsoluteContentSize.Y + 10
    )
end)

local function RefreshRecent()
    ClearContainer(RecentHolder)

    for _, recentName in ipairs(State.Recent) do
        for _, gameData in ipairs(GAME_DATABASE) do
            if gameData.Name == recentName then
                CreateGameCard(RecentHolder, gameData)
            end
        end
    end
end

--==============================================================
-- 24. SETTINGS PAGE
--==============================================================

Label(
    SettingsPage,
    "Settings",
    UDim2.new(1, -20, 0, 40),
    UDim2.fromOffset(10, 5),
    24
)

Label(
    SettingsPage,
    "Customise your NEXUS interface.",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 43),
    10,
    Theme.Muted
)

local function SettingRow(title, description, y)
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 70),
        Position = UDim2.fromOffset(10, y),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, SettingsPage)

    Round(row, 10)

    Label(
        row,
        title,
        UDim2.new(1, -140, 0, 25),
        UDim2.fromOffset(12, 8),
        12
    )

    Label(
        row,
        description,
        UDim2.new(1, -140, 0, 22),
        UDim2.fromOffset(12, 35),
        9,
        Theme.Muted
    )

    return row
end

local ThemeRow = SettingRow(
    "Interface theme",
    "Change the appearance of NEXUS.",
    85
)

local ThemeButton = Button(
    ThemeRow,
    State.CurrentTheme,
    UDim2.fromOffset(105, 35),
    UDim2.new(1, -118, 0, 17)
)

local Themes = {"Purple", "Blue", "Red"}

ThemeButton.MouseButton1Click:Connect(function()
    local index = table.find(Themes, State.CurrentTheme) or 1
    index = index % #Themes + 1

    State.CurrentTheme = Themes[index]
    Theme = THEMES[State.CurrentTheme]

    ThemeButton.Text = State.CurrentTheme

    Notify(
        "Theme changed",
        "Selected " .. State.CurrentTheme .. " theme.",
        "Success"
    )
end)

local AnimationRow = SettingRow(
    "Animations",
    "Enable or disable interface transitions.",
    170
)

local AnimationButton = Button(
    AnimationRow,
    "ENABLED",
    UDim2.fromOffset(105, 35),
    UDim2.new(1, -118, 0, 17)
)

AnimationButton.MouseButton1Click:Connect(function()
    CONFIG.Animations = not CONFIG.Animations
    AnimationButton.Text = CONFIG.Animations and "ENABLED" or "DISABLED"
end)

local NotificationRow = SettingRow(
    "Notifications",
    "Show NEXUS status messages.",
    255
)

local NotificationButton = Button(
    NotificationRow,
    "ENABLED",
    UDim2.fromOffset(105, 35),
    UDim2.new(1, -118, 0, 17)
)

NotificationButton.MouseButton1Click:Connect(function()
    CONFIG.ShowNotifications = not CONFIG.ShowNotifications

    NotificationButton.Text =
        CONFIG.ShowNotifications and "ENABLED" or "DISABLED"
end)

--==============================================================
-- 25. ABOUT PAGE
--==============================================================

Label(
    AboutPage,
    "About NEXUS",
    UDim2.new(1, -20, 0, 45),
    UDim2.fromOffset(10, 5),
    26
)

local AboutPanel = Create("Frame", {
    Size = UDim2.new(1, -20, 0, 260),
    Position = UDim2.fromOffset(10, 65),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, AboutPage)

Round(AboutPanel, 12)
Outline(AboutPanel, Theme.Accent, 0.65)

Label(
    AboutPanel,
    "N E X U S",
    UDim2.new(1, -30, 0, 55),
    UDim2.fromOffset(18, 20),
    30,
    Theme.Accent
)

Label(
    AboutPanel,
    "A centralised game library and script information hub.",
    UDim2.new(1, -35, 0, 50),
    UDim2.fromOffset(18, 85),
    12,
    Theme.Text
)

Label(
    AboutPanel,
    "Version: " .. CONFIG.Version ..
    "\nGames configured: " .. CountGames() ..
    "\nInterface: NEXUS Framework" ..
    "\nBuild: Single file",
    UDim2.new(1, -35, 0, 100),
    UDim2.fromOffset(18, 145),
    10,
    Theme.Muted
)

--==============================================================
-- 26. ACCESS SCREEN
--==============================================================

local AccessOverlay = Create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ZIndex = 20,
    Visible = CONFIG.StartWithAccessScreen
}, Main)

Round(AccessOverlay, 15)

local AccessLogo = Label(
    AccessOverlay,
    "N E X U S",
    UDim2.fromOffset(400, 65),
    UDim2.new(0.5, -200, 0.5, -160),
    36,
    Theme.Accent
)

AccessLogo.TextXAlignment = Enum.TextXAlignment.Center
AccessLogo.ZIndex = 21

local AccessSubtitle = Label(
    AccessOverlay,
    "YOUR CENTRAL GAME LIBRARY",
    UDim2.fromOffset(350, 25),
    UDim2.new(0.5, -175, 0.5, -105),
    10,
    Theme.Muted
)

AccessSubtitle.TextXAlignment = Enum.TextXAlignment.Center
AccessSubtitle.ZIndex = 21

local AccessBox = Create("TextBox", {
    Size = UDim2.fromOffset(320, 45),
    Position = UDim2.new(0.5, -160, 0.5, -45),
    BackgroundColor3 = Theme.Panel,
    PlaceholderText = "Enter access key...",
    PlaceholderColor3 = Theme.Muted,
    Text = "",
    TextColor3 = Theme.Text,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
    ZIndex = 21
}, AccessOverlay)

Round(AccessBox, 9)
Outline(AccessBox, Theme.Accent, 0.5)

local AccessButton = Button(
    AccessOverlay,
    "UNLOCK NEXUS",
    UDim2.fromOffset(320, 45),
    UDim2.new(0.5, -160, 0.5, 12),
    true
)

AccessButton.ZIndex = 21

local AccessMessage = Label(
    AccessOverlay,
    "AUTHENTICATION REQUIRED",
    UDim2.fromOffset(320, 25),
    UDim2.new(0.5, -160, 0.5, 70),
    9,
    Theme.Muted
)

AccessMessage.TextXAlignment = Enum.TextXAlignment.Center
AccessMessage.ZIndex = 21

local function Authenticate()
    if AccessBox.Text == CONFIG.AccessKey then
        State.Authenticated = true

        Animate(AccessOverlay, {
            BackgroundTransparency = 1
        }, 0.25)

        task.wait(0.25)
        AccessOverlay.Visible = false

        Navigate(CONFIG.DefaultPage)

        Notify(
            "Access granted",
            "Welcome to NEXUS.",
            "Success"
        )
    else
        AccessMessage.Text = "INVALID ACCESS KEY"
        AccessMessage.TextColor3 = Theme.Danger
        AccessBox.Text = ""

        Notify(
            "Authentication failed",
            "The access key was incorrect.",
            "Error"
        )
    end
end

AccessButton.MouseButton1Click:Connect(Authenticate)

AccessBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        Authenticate()
    end
end)

--==============================================================
-- 27. REFRESH SYSTEM
--==============================================================

local function RefreshAll()
    RefreshLibrary()
    RefreshFavourites()
    RefreshRecent()

    StatValues.GAMES.Text = tostring(CountGames())
    StatValues.FAVOURITES.Text = tostring(CountFavourites())
end

--==============================================================
-- 28. INITIALISATION
--==============================================================

RefreshAll()

Navigate("Dashboard")

print("================================")
print(" NEXUS " .. CONFIG.Version)
print(" Framework initialised")
print(" Games: " .. CountGames())
print("================================")

if not CONFIG.StartWithAccessScreen then
    State.Authenticated = true
    Navigate(CONFIG.DefaultPage)
else
    State.Authenticated = false
end
