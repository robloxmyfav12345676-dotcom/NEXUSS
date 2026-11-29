
--[[
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║              N E X U S                                   ║
║              UNIVERSAL SCRIPT LIBRARY                    ║
║                                                          ║
║              PREMIUM EDITION                             ║
║              VERSION 1.0.0                                ║
║                                                          ║
╚══════════════════════════════════════════════════════════╝

  SINGLE FILE GUI FRAMEWORK
  Developer controlled game catalogue
  Local session authentication
  No external dependencies
  No remote code execution
]]

--==========================================================
-- 01. CONFIGURATION
--==========================================================

local CONFIG = {
    Name = "NEXUS",
    Version = "1.0.0",
    Developer = "made by harrry144 with the help of hazza15671",

    Key = "ao0ifru87ye308u4cfheeqwiufwe9du230fdi",

    Window = {
        Width = 1000,
        Height = 650,
        MinimumWidth = 700,
        MinimumHeight = 480
    },

    Theme = {
        Background = Color3.fromRGB(12, 13, 21),
        Sidebar = Color3.fromRGB(16, 17, 28),
        Surface = Color3.fromRGB(23, 24, 39),
        SurfaceLight = Color3.fromRGB(30, 31, 49),
        Accent = Color3.fromRGB(139, 92, 246),
        Blue = Color3.fromRGB(75, 130, 255),
        Text = Color3.fromRGB(245, 245, 255),
        Muted = Color3.fromRGB(145, 148, 169),
        Success = Color3.fromRGB(70, 210, 145),
        Error = Color3.fromRGB(245, 90, 105),
        Border = Color3.fromRGB(52, 49, 76)
    }
}

local T = CONFIG.Theme

--==========================================================
-- 02. DEVELOPER GAME CONFIGURATION
--==========================================================

-- Add or remove games here.
-- Loadstring is stored as text and is never executed.

local GAMES = {
    {
        Name = "Greenville",
        Loadstring = "loadstring(game:HttpGet("https://scriptblox.com/raw/Greenville-RP-(AUDI-+-SHELBY-RELATED-+-RACES!)-Spark-Autofarm-231713"))()"
    },

    {
        Name = "Grow a garden",
        Loadstring = "loadstring(game:HttpGet("https://raw.githubusercontent.com/Wonik99/library-hub/refs/heads/main/growagarden2"))()"
    },

    {
        Name = "Da Hood",
        Loadstring = "YOUR DA HOOD LOADSTRING HERE"
    },

    {
        Name = "Adopt Me",
        Loadstring = "YOUR ADOPT ME LOADSTRING HERE"
    },

    {
        Name = "Arsenal",
        Loadstring = "YOUR ARSENAL LOADSTRING HERE"
    },

    {
        Name = "Murder Mystery 2",
        Loadstring = "YOUR MM2 LOADSTRING HERE"
    },

    {
        Name = "Tower of Hell",
        Loadstring = "YOUR TOWER OF HELL LOADSTRING HERE"
    },

    {
        Name = "Blade Ball",
        Loadstring = "YOUR BLADE BALL LOADSTRING HERE"
    }
}

--==========================================================
-- 03. SERVICES
--==========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==========================================================
-- 04. CLEANUP
--==========================================================

local Existing = PlayerGui:FindFirstChild("NEXUS")

if Existing then
    Existing:Destroy()
end

--==========================================================
-- 05. STATE
--==========================================================

local State = {
    Authenticated = false,
    CurrentPage = "Dashboard",
    SelectedGame = nil,
    Search = "",
    Category = "All",
    FavouriteGames = {},
    Notifications = true,
    Animations = true,
    CompactCards = false,
    Minimized = false
}

--==========================================================
-- 06. UTILITY FUNCTIONS
--==========================================================

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(object, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, object)
end

local function Outline(object, color, transparency)
    return Create("UIStroke", {
        Color = color or T.Border,
        Thickness = 1,
        Transparency = transparency or 0
    }, object)
end

local function Padding(object, left, right, top, bottom)
    return Create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0)
    }, object)
end

local function Animate(object, properties, duration)
    if not State.Animations then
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

local function Label(parent, text, size, position, font, color)
    return Create("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or T.Text,
        TextSize = 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local function Button(parent, text, size, position, background)
    local button = Create("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = background or T.SurfaceLight,
        Text = text,
        TextColor3 = T.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        BorderSizePixel = 0
    }, parent)

    Corner(button, 9)

    button.MouseEnter:Connect(function()
        Animate(button, {
            BackgroundColor3 = T.Accent
        })
    end)

    button.MouseLeave:Connect(function()
        Animate(button, {
            BackgroundColor3 = background or T.SurfaceLight
        })
    end)

    return button
end

--==========================================================
-- 07. MAIN SCREEN GUI
--==========================================================

local GUI = Create("ScreenGui", {
    Name = "NEXUS",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, CONFIG.Window.Width, 0, CONFIG.Window.Height),
    Position = UDim2.new(0.5, -CONFIG.Window.Width / 2,
                         0.5, -CONFIG.Window.Height / 2),
    BackgroundColor3 = T.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, GUI)

Corner(Main, 17)
Outline(Main, T.Border, 0.2)

-- Responsive scaling

local Camera = workspace.CurrentCamera

local function UpdateScale()
    if not Camera then return end

    local viewport = Camera.ViewportSize

    local scale = math.min(
        viewport.X / 1050,
        viewport.Y / 700,
        1
    )

    Main.Size = UDim2.fromOffset(
        CONFIG.Window.Width,
        CONFIG.Window.Height
    )

    local uiScale = Main:FindFirstChildOfClass("UIScale")

    if not uiScale then
        uiScale = Create("UIScale", {
            Scale = scale
        }, Main)
    else
        uiScale.Scale = scale
    end

    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
end

UpdateScale()

if Camera then
    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

--==========================================================
-- 08. BACKGROUND DESIGN
--==========================================================

local BackgroundGlow = Create("Frame", {
    Size = UDim2.new(0, 450, 0, 450),
    Position = UDim2.new(1, -350, 0, -250),
    BackgroundColor3 = T.Accent,
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0
}, Main)

Corner(BackgroundGlow, 250)

Create("UIGradient", {
    Rotation = 45,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(1, 1)
    })
}, BackgroundGlow)

--==========================================================
-- 09. NOTIFICATION SYSTEM
--==========================================================

local ToastHolder = Create("Frame", {
    Size = UDim2.new(0, 300, 1, -30),
    Position = UDim2.new(1, -315, 0, 15),
    BackgroundTransparency = 1,
    ZIndex = 100
}, GUI)

Create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Right
}, ToastHolder)

local function Notify(title, message, notificationType)
    if not State.Notifications then return end

    local color = T.Accent

    if notificationType == "Success" then
        color = T.Success
    elseif notificationType == "Error" then
        color = T.Error
    elseif notificationType == "Info" then
        color = T.Blue
    end

    local toast = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundColor3 = T.Surface,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 101
    }, ToastHolder)

    Corner(toast, 11)
    Outline(toast, color, 0.35)

    Create("Frame", {
        Size = UDim2.new(0, 3, 1, -20),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = 102
    }, toast)

    Label(
        toast,
        title,
        UDim2.new(1, -30, 0, 24),
        UDim2.fromOffset(15, 10),
        Enum.Font.GothamBold
    ).ZIndex = 102

    local description = Label(
        toast,
        message,
        UDim2.new(1, -30, 0, 30),
        UDim2.fromOffset(15, 36),
        Enum.Font.Gotham,
        T.Muted
    )

    description.TextSize = 11
    description.TextWrapped = true
    description.ZIndex = 102

    toast.Position = UDim2.new(1, 40, 0, 0)

    Animate(toast, {
        Position = UDim2.new(0, 0, 0, 0)
    }, 0.3)

    task.delay(3.5, function()
        if toast.Parent then
            Animate(toast, {
                Position = UDim2.new(1, 40, 0, 0),
                BackgroundTransparency = 1
            }, 0.25)

            task.wait(0.3)

            if toast.Parent then
                toast:Destroy()
            end
        end
    end)
end

--==========================================================
-- 10. TOP BAR
--==========================================================

local TopBar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = T.Sidebar,
    BorderSizePixel = 0,
    ZIndex = 3
}, Main)

Create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.Border,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0
}, TopBar)

local Logo = Label(
    TopBar,
    "N E X U S",
    UDim2.new(0, 180, 1, 0),
    UDim2.fromOffset(22, 0),
    Enum.Font.GothamBlack,
    T.Text
)

Logo.TextSize = 21

local Version = Label(
    TopBar,
    "PREMIUM  /  " .. CONFIG.Version,
    UDim2.new(0, 170, 1, 0),
    UDim2.new(1, -260, 0, 0),
    Enum.Font.GothamBold,
    T.Accent
)

Version.TextSize = 10
Version.TextXAlignment = Enum.TextXAlignment.Right

local Minimize = Button(
    TopBar,
    "—",
    UDim2.fromOffset(32, 32),
    UDim2.new(1, -75, 0.5, -16),
    T.Surface
)

local Close = Button(
    TopBar,
    "×",
    UDim2.fromOffset(32, 32),
    UDim2.new(1, -38, 0.5, -16),
    T.Surface
)

Close.TextSize = 20

--==========================================================
-- 11. DRAGGING
--==========================================================

local dragging = false
local dragStart
local startPosition

TopBar.InputBegan:Connect(function(input)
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

Close.MouseButton1Click:Connect(function()
    GUI:Destroy()
end)

Minimize.MouseButton1Click:Connect(function()
    State.Minimized = not State.Minimized

    Main.Size = State.Minimized
        and UDim2.fromOffset(1000, 58)
        or UDim2.fromOffset(1000, 650)

    UpdateScale()
end)

--==========================================================
-- 12. CONTENT CONTAINER
--==========================================================

local Content = Create("Frame", {
    Size = UDim2.new(1, 0, 1, -58),
    Position = UDim2.new(0, 0, 0, 58),
    BackgroundTransparency = 1
}, Main)

--==========================================================
-- 13. SIDEBAR
--==========================================================

local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 205, 1, 0),
    BackgroundColor3 = T.Sidebar,
    BorderSizePixel = 0
}, Content)

Create("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = T.Border,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0
}, Sidebar)

Label(
    Sidebar,
    "WORKSPACE",
    UDim2.new(1, -30, 0, 25),
    UDim2.fromOffset(18, 18),
    Enum.Font.GothamBold,
    T.Muted
).TextSize = 10

local SidebarButtons = {}

local function SidebarItem(name, symbol, position)
    local button = Create("TextButton", {
        Size = UDim2.new(1, -24, 0, 43),
        Position = UDim2.fromOffset(12, position),
        BackgroundColor3 = T.Surface,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0
    }, Sidebar)

    Corner(button, 9)

    local icon = Label(
        button,
        symbol,
        UDim2.fromOffset(32, 43),
        UDim2.fromOffset(8, 0),
        Enum.Font.GothamBold,
        T.Muted
    )

    icon.TextSize = 17
    icon.TextXAlignment = Enum.TextXAlignment.Center

    local text = Label(
        button,
        name,
        UDim2.new(1, -52, 1, 0),
        UDim2.fromOffset(45, 0),
        Enum.Font.GothamSemibold,
        T.Muted
    )

    text.TextSize = 12

    SidebarButtons[name] = {
        Button = button,
        Icon = icon,
        Text = text
    }

    button.MouseEnter:Connect(function()
        if State.CurrentPage ~= name then
            Animate(button, {
                BackgroundTransparency = 0.35
            })
        end
    end)

    button.MouseLeave:Connect(function()
        if State.CurrentPage ~= name then
            Animate(button, {
                BackgroundTransparency = 1
            })
        end
    end)

    return button
end

local DashboardButton = SidebarItem("Dashboard", "⌂", 62)
local LibraryButton = SidebarItem("Library", "▦", 112)
local FavouritesButton = SidebarItem("Favourites", "☆", 162)
local SettingsButton = SidebarItem("Settings", "⚙", 212)

Label(
    Sidebar,
    "INFORMATION",
    UDim2.new(1, -30, 0, 25),
    UDim2.fromOffset(18, 290),
    Enum.Font.GothamBold,
    T.Muted
).TextSize = 10

local AboutButton = SidebarItem("About NEXUS", "ⓘ", 322)

-- Sidebar footer

local Footer = Create("Frame", {
    Size = UDim2.new(1, -24, 0, 65),
    Position = UDim2.new(0, 12, 1, -82),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0
}, Sidebar)

Corner(Footer, 10)

Create("Frame", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.fromOffset(10, 15),
    BackgroundColor3 = T.Accent,
    BorderSizePixel = 0
}, Footer)

Corner(Footer:FindFirstChildOfClass("Frame"), 9)

Label(
    Footer,
    "N",
    UDim2.fromOffset(34, 34),
    UDim2.fromOffset(10, 15),
    Enum.Font.GothamBlack,
    Color3.new(1, 1, 1)
).TextXAlignment = Enum.TextXAlignment.Center

local FooterTitle = Label(
    Footer,
    "NEXUS USER",
    UDim2.new(1, -60, 0, 22),
    UDim2.fromOffset(52, 11),
    Enum.Font.GothamBold
)

FooterTitle.TextSize = 10

local FooterSubtitle = Label(
    Footer,
    "Session active",
    UDim2.new(1, -60, 0, 20),
    UDim2.fromOffset(52, 32),
    Enum.Font.Gotham,
    T.Success
)

FooterSubtitle.TextSize = 9

--==========================================================
-- 14. PAGE CONTAINER
--==========================================================

local Pages = Create("Frame", {
    Size = UDim2.new(1, -225, 1, -30),
    Position = UDim2.fromOffset(215, 15),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, Content)

local function NewPage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, Pages)

    Padding(page, 5, 8, 5, 15)

    return page
end

local DashboardPage = NewPage("Dashboard")
local LibraryPage = NewPage("Library")
local FavouritePage = NewPage("Favourites")
local SettingsPage = NewPage("Settings")
local AboutPage = NewPage("About")

--==========================================================
-- 15. PAGE NAVIGATION
--==========================================================

local function Navigate(name)
    State.CurrentPage = name
    State.SelectedGame = nil

    for _, page in ipairs(Pages:GetChildren()) do
        if page:IsA("ScrollingFrame") then
            page.Visible = page.Name == name
        end
    end

    for buttonName, data in pairs(SidebarButtons) do
        local selected = buttonName == name

        Animate(data.Button, {
            BackgroundColor3 = selected and T.Accent or T.Surface,
            BackgroundTransparency = selected and 0.05 or 1
        })

        data.Text.TextColor3 = selected and T.Text or T.Muted
        data.Icon.TextColor3 = selected and T.Text or T.Muted
    end
end

--==========================================================
-- 16. PAGE HEADER HELPER
--==========================================================

local function PageHeader(parent, title, subtitle)
    Label(
        parent,
        title,
        UDim2.new(1, -10, 0, 40),
        UDim2.fromOffset(0, 0),
        Enum.Font.GothamBold
    ).TextSize = 25

    local sub = Label(
        parent,
        subtitle,
        UDim2.new(1, -10, 0, 25),
        UDim2.fromOffset(0, 39),
        Enum.Font.Gotham,
        T.Muted
    )

    sub.TextSize = 12
end

--==========================================================
-- 17. STAT CARD HELPER
--==========================================================

local function StatCard(parent, title, value, symbol, position)
    local card = Create("Frame", {
        Size = UDim2.new(0.24, -5, 0, 105),
        Position = position,
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0
    }, parent)

    Corner(card, 12)
    Outline(card, T.Border, 0.45)

    Label(
        card,
        symbol,
        UDim2.fromOffset(35, 35),
        UDim2.fromOffset(14, 12),
        Enum.Font.GothamBold,
        T.Accent
    ).TextSize = 20

    local titleLabel = Label(
        card,
        title,
        UDim2.new(1, -20, 0, 22),
        UDim2.fromOffset(14, 52),
        Enum.Font.Gotham,
        T.Muted
    )

    titleLabel.TextSize = 10

    local valueLabel = Label(
        card,
        tostring(value),
        UDim2.new(1, -20, 0, 28),
        UDim2.fromOffset(14, 72),
        Enum.Font.GothamBold
    )

    valueLabel.TextSize = 17

    return valueLabel
end

--==========================================================
-- 18. DASHBOARD PAGE
--==========================================================

PageHeader(
    DashboardPage,
    "Welcome to NEXUS",
    "Your universal script library and workspace."
)

local Stats = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 115),
    Position = UDim2.fromOffset(0, 80),
    BackgroundTransparency = 1
}, DashboardPage)

local TotalGames = StatCard(
    Stats,
    "TOTAL GAMES",
    #GAMES,
    "▦",
    UDim2.new(0, 0, 0, 0)
)

local TotalFavourites = StatCard(
    Stats,
    "FAVOURITES",
    0,
    "☆",
    UDim2.new(0.25, 0, 0, 0)
)

local VersionCard = StatCard(
    Stats,
    "VERSION",
    CONFIG.Version,
    "◇",
    UDim2.new(0.5, 0, 0, 0)
)

local SessionCard = StatCard(
    Stats,
    "STATUS",
    "ONLINE",
    "●",
    UDim2.new(0.75, 0, 0, 0)
)

-- Featured section

Label(
    DashboardPage,
    "Featured games",
    UDim2.new(1, 0, 0, 30),
    UDim2.fromOffset(0, 215),
    Enum.Font.GothamBold
).TextSize = 17

local FeaturedContainer = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 130),
    Position = UDim2.fromOffset(0, 250),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0
}, DashboardPage)

Corner(FeaturedContainer, 12)
Outline(FeaturedContainer, T.Border, 0.4)

local FeaturedGradient = Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, T.Accent),
        ColorSequenceKeypoint.new(1, T.Blue)
    }),
    Rotation = 0
}, FeaturedContainer)

Label(
    FeaturedContainer,
    "YOUR LIBRARY, YOUR WAY",
    UDim2.new(1, -30, 0, 30),
    UDim2.fromOffset(18, 17),
    Enum.Font.GothamBlack
).TextSize = 17

Label(
    FeaturedContainer,
    "Discover and manage your game entries in one place.",
    UDim2.new(1, -30, 0, 25),
    UDim2.fromOffset(18, 49),
    Enum.Font.Gotham
).TextSize = 11

local BrowseButton = Button(
    FeaturedContainer,
    "BROWSE LIBRARY  →",
    UDim2.fromOffset(175, 33),
    UDim2.fromOffset(18, 83),
    T.Surface
)

-- Recent section

Label(
    DashboardPage,
    "Recently added",
    UDim2.new(1, 0, 0, 30),
    UDim2.fromOffset(0, 405),
    Enum.Font.GothamBold
).TextSize = 17

local Recent = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 90),
    Position = UDim2.fromOffset(0, 440),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0
}, DashboardPage)

Corner(Recent, 11)

local RecentText = Label(
    Recent,
    "Your latest game entries will appear here.",
    UDim2.new(1, -30, 1, 0),
    UDim2.fromOffset(15, 0),
    Enum.Font.Gotham,
    T.Muted
)

RecentText.TextSize = 12

--==========================================================
-- 19. LIBRARY PAGE
--==========================================================

PageHeader(
    LibraryPage,
    "Game Library",
    "Browse all developer-published game entries."
)

local SearchBox = Create("TextBox", {
    Size = UDim2.new(1, 0, 0, 42),
    Position = UDim2.fromOffset(0, 80),
    BackgroundColor3 = T.Surface,
    TextColor3 = T.Text,
    PlaceholderColor3 = T.Muted,
    PlaceholderText = "Search games...",
    Text = "",
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, LibraryPage)

Corner(SearchBox, 9)
Outline(SearchBox, T.Border, 0.4)
Padding(SearchBox, 14, 10, 0, 0)

Label(
    LibraryPage,
    "CATEGORIES",
    UDim2.fromOffset(120, 25),
    UDim2.fromOffset(0, 137),
    Enum.Font.GothamBold,
    T.Muted
).TextSize = 10

local CategoryContainer = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 37),
    Position = UDim2.fromOffset(0, 163),
    BackgroundTransparency = 1
}, LibraryPage)

local Categories = {
    "All",
    "Favourites",
    "Recent"
}

local SelectedCategory = "All"

local CategoryButtons = {}

for index, category in ipairs(Categories) do
    local button = Button(
        CategoryContainer,
        category,
        UDim2.fromOffset(category == "Favourites" and 100 or 80, 32),
        UDim2.fromOffset((index - 1) * 110, 0),
        category == "All" and T.Accent or T.Surface
    )

    CategoryButtons[category] = button
end

-- Game grid

local GameGrid = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 300),
    Position = UDim2.fromOffset(0, 215),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, LibraryPage)

local GridLayout = Create("UIGridLayout", {
    CellSize = UDim2.new(0.5, -9, 0, 125),
    CellPadding = UDim2.fromOffset(12, 12),
    SortOrder = Enum.SortOrder.LayoutOrder
}, GameGrid)

--==========================================================
-- 20. GAME DETAILS PAGE
--==========================================================

local DetailsPage = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = T.Background,
    Visible = false,
    ZIndex = 10
}, Main)

local DetailBack = Button(
    DetailsPage,
    "← BACK",
    UDim2.fromOffset(90, 34),
    UDim2.fromOffset(25, 22),
    T.Surface
)

local DetailTitle = Label(
    DetailsPage,
    "Game Name",
    UDim2.new(1, -60, 0, 55),
    UDim2.fromOffset(25, 90),
    Enum.Font.GothamBold
)

DetailTitle.TextSize = 29

Label(
    DetailsPage,
    "SCRIPT INFORMATION",
    UDim2.new(1, -60, 0, 25),
    UDim2.fromOffset(25, 150),
    Enum.Font.GothamBold,
    T.Accent
).TextSize = 10

local DetailDescription = Label(
    DetailsPage,
    "",
    UDim2.new(1, -60, 0, 65),
    UDim2.fromOffset(25, 180),
    Enum.Font.Gotham,
    T.Muted
)

DetailDescription.TextWrapped = true
DetailDescription.TextYAlignment = Enum.TextYAlignment.Top

local DetailStatus = Label(
    DetailsPage,
    "ENTRY INFORMATION",
    UDim2.new(1, -60, 0, 25),
    UDim2.fromOffset(25, 255),
    Enum.Font.GothamBold
)

DetailStatus.TextSize = 11

local PreviewBox = Create("TextBox", {
    Size = UDim2.new(1, -50, 0, 165),
    Position = UDim2.fromOffset(25, 290),
    BackgroundColor3 = T.Surface,
    TextColor3 = T.Muted,
    PlaceholderText = "",
    Text = "",
    TextSize = 11,
    Font = Enum.Font.Code,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ClearTextOnFocus = false,
    TextEditable = false,
    MultiLine = true,
    BorderSizePixel = 0,
    ZIndex = 11
}, DetailsPage)

Corner(PreviewBox, 10)
Outline(PreviewBox, T.Border, 0.3)
Padding(PreviewBox, 12, 12, 12, 12)

local InspectButton = Button(
    DetailsPage,
    "INSPECT ENTRY",
    UDim2.fromOffset(170, 42),
    UDim2.fromOffset(25, 480),
    T.Accent
)

local FavouriteButton = Button(
    DetailsPage,
    "☆ FAVOURITE",
    UDim2.fromOffset(150, 42),
    UDim2.fromOffset(210, 480),
    T.SurfaceLight
)

--==========================================================
-- 21. GAME FAVOURITES
--==========================================================

local function IsFavourite(gameData)
    return State.FavouriteGames[gameData.Name] == true
end

local function ToggleFavourite(gameData)
    State.FavouriteGames[gameData.Name] =
        not IsFavourite(gameData)

    if IsFavourite(gameData) then
        Notify("Favourites", gameData.Name .. " added.", "Success")
    else
        Notify("Favourites", gameData.Name .. " removed.", "Info")
    end

    local count = 0

    for _ in pairs(State.FavouriteGames) do
        count += 1
    end

    TotalFavourites.Text = tostring(count)
end

--==========================================================
-- 22. GAME SELECTION
--==========================================================

local function OpenDetails(gameData)
    State.SelectedGame = gameData

    DetailTitle.Text = gameData.Name
    DetailDescription.Text =
        "This is a developer-published NEXUS library entry.\n" ..
        "The stored code is available for inspection below."

    DetailStatus.Text = "STORED LUA ENTRY"

    local stored = tostring(gameData.Loadstring or "")

    if stored == "" then
        stored = "-- No entry supplied."
    end

    PreviewBox.Text = stored

    FavouriteButton.Text = IsFavourite(gameData)
        and "★ FAVOURITED"
        or "☆ FAVOURITE"

    DetailsPage.Visible = true

    State.CurrentPage = "Details"
end

DetailBack.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false

    if State.CurrentPage == "Details" then
        State.CurrentPage = "Library"
    end
end)

FavouriteButton.MouseButton1Click:Connect(function()
    if not State.SelectedGame then return end

    ToggleFavourite(State.SelectedGame)

    FavouriteButton.Text = IsFavourite(State.SelectedGame)
        and "★ FAVOURITED"
        or "☆ FAVOURITE"
end)

InspectButton.MouseButton1Click:Connect(function()
    if not State.SelectedGame then return end

    Notify(
        "Entry inspection",
        "This entry is displayed as text and has not been executed.",
        "Info"
    )
end)

--==========================================================
-- 23. GAME CARD BUILDER
--==========================================================

local GameCards = {}

local function ClearCards()
    for _, card in ipairs(GameCards) do
        if card.Parent then
            card:Destroy()
        end
    end

    table.clear(GameCards)
end

local function MakeCard(gameData, index)
    local card = Create("TextButton", {
        Name = "GameCard",
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    }, GameGrid)

    Corner(card, 12)
    Outline(card, T.Border, 0.45)

    local icon = Create("Frame", {
        Size = UDim2.fromOffset(42, 42),
        Position = UDim2.fromOffset(12, 12),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0
    }, card)

    Corner(icon, 10)

    Label(
        icon,
        string.sub(gameData.Name, 1, 1):upper(),
        UDim2.new(1, 0, 1, 0),
        UDim2.fromOffset(0, 0),
        Enum.Font.GothamBlack,
        Color3.new(1, 1, 1)
    ).TextXAlignment = Enum.TextXAlignment.Center

    local name = Label(
        card,
        gameData.Name,
        UDim2.new(1, -72, 0, 30),
        UDim2.fromOffset(64, 12),
        Enum.Font.GothamBold
    )

    name.TextSize = 13

    local category = Label(
        card,
        "GAME ENTRY",
        UDim2.new(1, -72, 0, 22),
        UDim2.fromOffset(64, 38),
        Enum.Font.Gotham,
        T.Muted
    )

    category.TextSize = 9

    local bottom = Label(
        card,
        "OPEN DETAILS  →",
        UDim2.new(1, -24, 0, 25),
        UDim2.fromOffset(12, 86),
        Enum.Font.GothamBold,
        T.Accent
    )

    bottom.TextSize = 9

    local star = Label(
        card,
        IsFavourite(gameData) and "★" or "",
        UDim2.fromOffset(25, 25),
        UDim2.new(1, -33, 0, 8),
        Enum.Font.GothamBold,
        T.Accent
    )

    star.TextXAlignment = Enum.TextXAlignment.Center

    card.MouseEnter:Connect(function()
        Animate(card, {
            BackgroundColor3 = T.SurfaceLight
        }, 0.15)

        Animate(card, {
            Size = UDim2.new(0.5, -9, 0, 129)
        }, 0.15)
    end)

    card.MouseLeave:Connect(function()
        Animate(card, {
            BackgroundColor3 = T.Surface
        }, 0.15)

        Animate(card, {
            Size = UDim2.new(0.5, -9, 0, 125)
        }, 0.15)
    end)

    card.MouseButton1Click:Connect(function()
        OpenDetails(gameData)
    end)

    GameCards[#GameCards + 1] = card
end

--==========================================================
-- 24. FILTERING
--==========================================================

local function RefreshLibrary()
    ClearCards()

    local query = string.lower(SearchBox.Text)

    local count = 0

    for index, gameData in ipairs(GAMES) do
        local name = string.lower(gameData.Name or "")
        local stored = string.lower(gameData.Loadstring or "")

        local matchesSearch =
            query == ""
            or string.find(name, query, 1, true) ~= nil
            or string.find(stored, query, 1, true) ~= nil

        local matchesCategory = true

        if SelectedCategory == "Favourites" then
            matchesCategory = IsFavourite(gameData)
        elseif SelectedCategory == "Recent" then
            matchesCategory = index > math.max(0, #GAMES - 5)
        end

        if matchesSearch and matchesCategory then
            count += 1
            MakeCard(gameData, index)
        end
    end

    if count == 0 then
        local empty = Label(
            GameGrid,
            "No games found. Try another search.",
            UDim2.new(1, -20, 0, 45),
            UDim2.fromOffset(0, 0),
            Enum.Font.Gotham,
            T.Muted
        )

        empty.TextXAlignment = Enum.TextXAlignment.Center
    end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(RefreshLibrary)

for category, button in pairs(CategoryButtons) do
    button.MouseButton1Click:Connect(function()
        SelectedCategory = category

        for name, other in pairs(CategoryButtons) do
            other.BackgroundColor3 =
                name == category and T.Accent or T.Surface
        end

        RefreshLibrary()
    end)
end

--==========================================================
-- 25. FAVOURITES PAGE
--==========================================================

PageHeader(
    FavouritePage,
    "Favourites",
    "Your saved game entries."
)

local FavouriteInfo = Label(
    FavouritePage,
    "Select a favourite game to view its details.",
    UDim2.new(1, -10, 0, 30),
    UDim2.fromOffset(0, 75),
    Enum.Font.Gotham,
    T.Muted
)

FavouriteInfo.TextSize = 11

local FavouriteList = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 350),
    Position = UDim2.fromOffset(0, 115),
    BackgroundTransparency = 1
}, FavouritePage)

local function RefreshFavourites()
    FavouriteList:ClearAllChildren()

    local layout = Create("UIListLayout", {
        Padding = UDim.new(0, 10)
    }, FavouriteList)

    local found = false

    for _, gameData in ipairs(GAMES) do
        if IsFavourite(gameData) then
            found = true

            local button = Button(
                FavouriteList,
                "★   " .. gameData.Name .. "     →",
                UDim2.new(1, 0, 0, 48),
                UDim2.new(0, 0, 0, 0),
                T.Surface
            )

            button.TextXAlignment = Enum.TextXAlignment.Left
            Padding(button, 14, 10, 0, 0)

            button.MouseButton1Click:Connect(function()
                OpenDetails(gameData)
            end)
        end
    end

    if not found then
        Label(
            FavouriteList,
            "No favourites saved yet.",
            UDim2.new(1, 0, 0, 50),
            UDim2.new(0, 0, 0, 0),
            Enum.Font.Gotham,
            T.Muted
        ).TextXAlignment = Enum.TextXAlignment.Center
    end
end

--==========================================================
-- 26. SETTINGS PAGE
--==========================================================

PageHeader(
    SettingsPage,
    "Settings",
    "Configure your NEXUS interface."
)

local function SettingRow(title, description, position, initial, callback)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 75),
        Position = position,
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0
    }, SettingsPage)

    Corner(row, 10)
    Outline(row, T.Border, 0.6)

    Label(
        row,
        title,
        UDim2.new(1, -100, 0, 25),
        UDim2.fromOffset(14, 10),
        Enum.Font.GothamBold
    )

    local descriptionLabel = Label(
        row,
        description,
        UDim2.new(1, -110, 0, 23),
        UDim2.fromOffset(14, 36),
        Enum.Font.Gotham,
        T.Muted
    )

    descriptionLabel.TextSize = 10

    local toggle = Button(
        row,
        initial and "ON" or "OFF",
        UDim2.fromOffset(55, 29),
        UDim2.new(1, -70, 0.5, -14),
        initial and T.Accent or T.SurfaceLight
    )

    local value = initial

    toggle.MouseButton1Click:Connect(function()
        value = not value

        toggle.Text = value and "ON" or "OFF"

        Animate(toggle, {
            BackgroundColor3 = value and T.Accent or T.SurfaceLight
        })

        callback(value)
    end)

    return row
end

SettingRow(
    "Notifications",
    "Show in-app notification messages.",
    UDim2.fromOffset(0, 80),
    true,
    function(value)
        State.Notifications = value
    end
)

SettingRow(
    "Animations",
    "Enable smooth transitions and animations.",
    UDim2.fromOffset(0, 165),
    true,
    function(value)
        State.Animations = value
    end
)

SettingRow(
    "Compact cards",
    "Preference reserved for future card layouts.",
    UDim2.fromOffset(0, 250),
    false,
    function(value)
        State.CompactCards = value
    end
)

local SettingsReset = Button(
    SettingsPage,
    "RESET SETTINGS",
    UDim2.fromOffset(160, 38),
    UDim2.fromOffset(0, 345),
    T.SurfaceLight
)

SettingsReset.MouseButton1Click:Connect(function()
    State.Notifications = true
    State.Animations = true
    State.CompactCards = false

    Notify("Settings", "Some preferences will reset after restarting NEXUS.", "Info")
end)

--==========================================================
-- 27. ABOUT PAGE
--==========================================================

PageHeader(
    AboutPage,
    "About NEXUS",
    "Information about this library."
)

local AboutCard = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 260),
    Position = UDim2.fromOffset(0, 80),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0
}, AboutPage)

Corner(AboutCard, 12)
Outline(AboutCard, T.Border, 0.4)

Label(
    AboutCard,
    "N E X U S",
    UDim2.new(1, -30, 0, 50),
    UDim2.fromOffset(18, 15),
    Enum.Font.GothamBlack,
    T.Accent
).TextSize = 28

local aboutText = Label(
    AboutCard,
    "Universal Script Library\n\n" ..
    "Version: " .. CONFIG.Version .. "\n" ..
    "Developer: " .. CONFIG.Developer .. "\n" ..
    "Total entries: " .. #GAMES .. "\n\n" ..
    "NEXUS provides a central interface for viewing " ..
    "developer-published game entries.\n\n" ..
    "Stored code is treated as text by this edition.",
    UDim2.new(1, -36, 0, 185),
    UDim2.fromOffset(18, 72),
    Enum.Font.Gotham,
    T.Muted
)

aboutText.TextSize = 12
aboutText.TextWrapped = true
aboutText.TextYAlignment = Enum.TextYAlignment.Top

--==========================================================
-- 28. BUTTON CONNECTIONS
--==========================================================

DashboardButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("Dashboard")
end)

LibraryButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("Library")
    RefreshLibrary()
end)

FavouritesButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("Favourites")
    RefreshFavourites()
end)

SettingsButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("Settings")
end)

AboutButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("About")
end)

BrowseButton.MouseButton1Click:Connect(function()
    DetailsPage.Visible = false
    Navigate("Library")
    RefreshLibrary()
end)

--==========================================================
-- 29. AUTHENTICATION SCREEN
--==========================================================

local Authentication = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = T.Background,
    BorderSizePixel = 0,
    ZIndex = 50
}, Main)

Corner(Authentication, 17)

local AuthGlow = Create("Frame", {
    Size = UDim2.fromOffset(450, 450),
    Position = UDim2.new(0.5, -225, 0, -250),
    BackgroundColor3 = T.Accent,
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0,
    ZIndex = 50
}, Authentication)

Corner(AuthGlow, 250)

Label(
    Authentication,
    "N E X U S",
    UDim2.new(1, 0, 0, 65),
    UDim2.fromOffset(0, 110),
    Enum.Font.GothamBlack,
    T.Text
).TextXAlignment = Enum.TextXAlignment.Center

local AuthSubtitle = Label(
    Authentication,
    "UNIVERSAL SCRIPT LIBRARY",
    UDim2.new(1, 0, 0, 25),
    UDim2.fromOffset(0, 175),
    Enum.Font.GothamBold,
    T.Accent
)

AuthSubtitle.TextXAlignment = Enum.TextXAlignment.Center
AuthSubtitle.TextSize = 10

local AuthWelcome = Label(
    Authentication,
    "Welcome back.",
    UDim2.new(1, 0, 0, 35),
    UDim2.fromOffset(0, 225),
    Enum.Font.GothamBold
)

AuthWelcome.TextXAlignment = Enum.TextXAlignment.Center
AuthWelcome.TextSize = 22

local AuthDescription = Label(
    Authentication,
    "Enter your access key to continue to NEXUS.",
    UDim2.new(1, 0, 0, 25),
    UDim2.fromOffset(0, 260),
    Enum.Font.Gotham,
    T.Muted
)

AuthDescription.TextXAlignment = Enum.TextXAlignment.Center
AuthDescription.TextSize = 11

local AuthPanel = Create("Frame", {
    Size = UDim2.fromOffset(370, 160),
    Position = UDim2.new(0.5, -185, 0, 310),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0,
    ZIndex = 51
}, Authentication)

Corner(AuthPanel, 13)
Outline(AuthPanel, T.Border, 0.4)

local KeyInput = Create("TextBox", {
    Size = UDim2.new(1, -36, 0, 43),
    Position = UDim2.fromOffset(18, 20),
    BackgroundColor3 = T.SurfaceLight,
    TextColor3 = T.Text,
    PlaceholderColor3 = T.Muted,
    PlaceholderText = "Enter access key",
    Text = "",
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
    ZIndex = 52
}, AuthPanel)

Corner(KeyInput, 8)
Padding(KeyInput, 12, 10, 0, 0)

local UnlockButton = Button(
    AuthPanel,
    "UNLOCK NEXUS",
    UDim2.new(1, -36, 0, 43),
    UDim2.fromOffset(18, 80),
    T.Accent
)

UnlockButton.ZIndex = 52

local AuthStatus = Label(
    AuthPanel,
    "AUTHENTICATION REQUIRED",
    UDim2.new(1, -36, 0, 20),
    UDim2.fromOffset(18, 128),
    Enum.Font.GothamBold,
    T.Muted
)

AuthStatus.TextSize = 9
AuthStatus.TextXAlignment = Enum.TextXAlignment.Center
AuthStatus.ZIndex = 52

--==========================================================
-- 30. AUTHENTICATION LOGIC
--==========================================================

local function Authenticate()
    if State.Authenticated then return end

    if KeyInput.Text == CONFIG.Key then
        State.Authenticated = true

        AuthStatus.Text = "ACCESS GRANTED"
        AuthStatus.TextColor3 = T.Success

        Notify(
            "Welcome to NEXUS",
            "Authentication successful.",
            "Success"
        )

        task.wait(0.3)

        Animate(Authentication, {
            BackgroundTransparency = 1
        }, 0.3)

        task.wait(0.3)

        Authentication.Visible = false

        for _, child in ipairs(Authentication:GetDescendants()) do
            if child:IsA("GuiObject") then
                child.Visible = false
            end
        end

        Navigate("Dashboard")

    else
        AuthStatus.Text = "INVALID ACCESS KEY"
        AuthStatus.TextColor3 = T.Error

        Notify(
            "Authentication failed",
            "The access key you entered is incorrect.",
            "Error"
        )

        KeyInput.Text = ""

        Animate(KeyInput, {
            BackgroundColor3 = Color3.fromRGB(75, 32, 43)
        }, 0.12)

        task.wait(0.2)

        Animate(KeyInput, {
            BackgroundColor3 = T.SurfaceLight
        }, 0.2)
    end
end

UnlockButton.MouseButton1Click:Connect(Authenticate)

KeyInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        Authenticate()
    end
end)

--==========================================================
-- 31. INITIALISE
--==========================================================

Navigate("Dashboard")

DetailsPage.Visible = false
Authentication.Visible = true

RefreshLibrary()
RefreshFavourites()

print("======================================")
print(" NEXUS PREMIUM INITIALISED")
print(" VERSION: " .. CONFIG.Version)
print(" GAME ENTRIES: " .. #GAMES)
print("======================================")

Notify(
    "NEXUS",
    "Premium interface initialised. Authentication required.",
    "Info"
)

--==========================================================
-- END OF NEXUS
--==========================================================
