-- ████████████████████████████████████████████████████████████████████████████████
-- █                                                                              █
-- █  DELTA UI LIBRARY - Sistema Completo de Interfaz para Roblox                █
-- █  Versión: 2.1.0 - CORREGIDO PARA DELTA EXECUTOR                             █
-- █  Autor: Delta UI Team                                                       █
-- █  Características: Auto-adaptable, Responsive, Animaciones Fluidas           █
-- █                                                                              █
-- ████████████████████████████████████████████████████████████████████████████████

local DeltaUI = {}
DeltaUI.__index = DeltaUI
DeltaUI.Version = "2.1.0"

-- ════════════════════════════════════════════════════════════════════════════════
-- SERVICIOS Y CONFIGURACIÓN GLOBAL
-- ════════════════════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- Función para obtener el contenedor GUI correcto para executors
local function GetGuiParent()
    -- Intentar usar gethui() primero (función de executors)
    if gethui then
        local success, result = pcall(gethui)
        if success and result then
            return result
        end
    end
    
    -- Intentar CoreGui (requiere permisos de executor)
    local success, result = pcall(function()
        return CoreGui
    end)
    if success and result then
        -- Verificar si podemos realmente parentear a CoreGui
        local testSuccess = pcall(function()
            local test = Instance.new("ScreenGui")
            test.Parent = CoreGui
            test:Destroy()
        end)
        if testSuccess then
            return CoreGui
        end
    end
    
    -- Fallback a PlayerGui
    if Player and Player:FindFirstChild("PlayerGui") then
        return Player.PlayerGui
    end
    
    -- Esperar PlayerGui si no existe
    return Player:WaitForChild("PlayerGui", 10)
end

-- ════════════════════════════════════════════════════════════════════════════════
-- TEMA Y COLORES
-- ════════════════════════════════════════════════════════════════════════════════

local Theme = {
    -- Colores Principales
    Background = Color3.fromRGB(15, 15, 20),
    BackgroundSecondary = Color3.fromRGB(20, 20, 28),
    BackgroundTertiary = Color3.fromRGB(25, 25, 35),
    
    -- Colores de Acento
    Primary = Color3.fromRGB(88, 101, 242),
    PrimaryHover = Color3.fromRGB(105, 118, 255),
    PrimaryActive = Color3.fromRGB(70, 83, 200),
    
    -- Colores de Texto
    TextPrimary = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(180, 180, 190),
    TextDisabled = Color3.fromRGB(100, 100, 110),
    
    -- Colores de Estado
    Success = Color3.fromRGB(67, 181, 129),
    Warning = Color3.fromRGB(250, 166, 26),
    Error = Color3.fromRGB(237, 66, 69),
    Info = Color3.fromRGB(52, 152, 219),
    
    -- Bordes y Sombras
    Border = Color3.fromRGB(40, 40, 50),
    Shadow = Color3.fromRGB(0, 0, 0),
    
    -- Transparencias
    TransparencyDefault = 0,
    TransparencyHover = 0.1,
    TransparencyShadow = 0.7,
}

-- ════════════════════════════════════════════════════════════════════════════════
-- UTILIDADES Y FUNCIONES AUXILIARES
-- ════════════════════════════════════════════════════════════════════════════════

local Utilities = {}

-- Función mejorada para crear instancias de forma segura
function Utilities:Create(className, properties)
    local success, instance = pcall(function()
        return Instance.new(className)
    end)
    
    if not success or not instance then
        warn("Error creando instancia:", className)
        return nil
    end
    
    properties = properties or {}
    
    for property, value in pairs(properties) do
        if property ~= "Parent" then
            local propSuccess = pcall(function()
                instance[property] = value
            end)
            if not propSuccess then
                warn("Error estableciendo propiedad:", property, "en", className)
            end
        end
    end
    
    if properties.Parent then
        pcall(function()
            instance.Parent = properties.Parent
        end)
    end
    
    return instance
end

function Utilities:Tween(instance, properties, duration, style, direction)
    if not instance then return nil end
    
    duration = duration or 0.3
    style = style or Enum.EasingStyle.Quad
    direction = direction or Enum.EasingDirection.Out
    
    local tweenInfo = TweenInfo.new(duration, style, direction)
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

function Utilities:ApplyCorner(parent, radius)
    if not parent then return nil end
    radius = radius or UDim.new(0, 8)
    return self:Create("UICorner", {
        CornerRadius = radius,
        Parent = parent
    })
end

function Utilities:ApplyStroke(parent, color, thickness, transparency)
    if not parent then return nil end
    return self:Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

function Utilities:ApplyPadding(parent, all, top, bottom, left, right)
    if not parent then return nil end
    if all then
        top, bottom, left, right = all, all, all, all
    end
    return self:Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        Parent = parent
    })
end

function Utilities:ApplyShadow(parent, size, transparency)
    if not parent then return nil end
    size = size or 15
    transparency = transparency or Theme.TransparencyShadow
    
    local shadow = self:Create("ImageLabel", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        Image = "rbxassetid://5554236805",
        ImageColor3 = Theme.Shadow,
        ImageTransparency = transparency,
        Position = UDim2.new(0, -size, 0, -size),
        Size = UDim2.new(1, size * 2, 1, size * 2),
        ZIndex = parent.ZIndex - 1,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(23, 23, 277, 277),
        Parent = parent
    })
    
    return shadow
end

-- Sistema de drag mejorado para executors
function Utilities:MakeDraggable(frame, handle)
    if not frame then return end
    handle = handle or frame
    
    local dragging = false
    local dragInput
    local dragStart
    local startPos
    
    local function update(input)
        if not dragging then return end
        local delta = input.Position - dragStart
        local newPosition = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        
        -- Usar tween suave para el movimiento
        self:Tween(frame, {Position = newPosition}, 0.08)
    end
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

function Utilities:IsPhone()
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local viewportSize = camera.ViewportSize
    return viewportSize.X < 600 or viewportSize.Y < 600
end

function Utilities:IsTablet()
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local viewportSize = camera.ViewportSize
    return (viewportSize.X >= 600 and viewportSize.X < 1024) or (viewportSize.Y >= 600 and viewportSize.Y < 1024)
end

-- Función de espera segura compatible con executors
local function SafeWait(seconds)
    seconds = seconds or 0
    local startTime = tick()
    while tick() - startTime < seconds do
        RunService.Heartbeat:Wait()
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- CLASE PRINCIPAL: DELTA UI
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:New(config)
    local self = setmetatable({}, DeltaUI)
    
    config = config or {}
    self.Name = config.Name or "Delta UI"
    self.Size = config.Size or UDim2.new(0, 550, 0, 450)
    self.MinimizeButton = config.MinimizeButton ~= false
    self.AutoScale = config.AutoScale ~= false
    self.Draggable = config.Draggable ~= false
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightControl
    
    self.Categories = {}
    self.CurrentCategory = nil
    self.IsMinimized = false
    self.IsVisible = true
    
    self:CreateBase()
    self:SetupResponsive()
    self:SetupToggle()
    
    return self
end

-- ════════════════════════════════════════════════════════════════════════════════
-- CREACIÓN DE BASE Y ESTRUCTURA PRINCIPAL
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:CreateBase()
    -- Obtener el contenedor GUI correcto para executors
    local guiParent = GetGuiParent()
    
    if not guiParent then
        warn("DeltaUI: No se pudo encontrar un contenedor GUI válido")
        return
    end
    
    -- Destruir UI existente con el mismo nombre
    local existingGui = guiParent:FindFirstChild("DeltaUI_" .. self.Name)
    if existingGui then
        existingGui:Destroy()
    end
    
    -- ScreenGui Principal
    self.ScreenGui = Utilities:Create("ScreenGui", {
        Name = "DeltaUI_" .. self.Name,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999999,
        IgnoreGuiInset = true,
        Parent = guiParent
    })
    
    if not self.ScreenGui then
        warn("DeltaUI: No se pudo crear el ScreenGui")
        return
    end
    
    -- Frame Principal
    self.MainFrame = Utilities:Create("Frame", {
        Name = "MainFrame",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = self.Size,
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = self.ScreenGui
    })
    
    if not self.MainFrame then
        warn("DeltaUI: No se pudo crear el MainFrame")
        return
    end
    
    Utilities:ApplyCorner(self.MainFrame, UDim.new(0, 12))
    Utilities:ApplyStroke(self.MainFrame, Theme.Border, 2)
    Utilities:ApplyShadow(self.MainFrame, 20, 0.5)
    
    -- Barra de Título
    self.TitleBar = Utilities:Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.MainFrame
    })
    
    -- Corner solo para la parte superior
    local titleCorner = Utilities:Create("UICorner", {
        CornerRadius = UDim.new(0, 12),
        Parent = self.TitleBar
    })
    
    -- Frame para tapar las esquinas inferiores del título
    local titleBottomCover = Utilities:Create("Frame", {
        Name = "BottomCover",
        Position = UDim2.new(0, 0, 1, -12),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.TitleBar
    })
    
    -- Título
    self.TitleLabel = Utilities:Create("TextLabel", {
        Name = "Title",
        Position = UDim2.new(0, 15, 0, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = self.Name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = self.TitleBar
    })
    
    -- Indicador de versión
    local versionLabel = Utilities:Create("TextLabel", {
        Name = "Version",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -50, 0.5, 0),
        Size = UDim2.new(0, 50, 0, 20),
        BackgroundTransparency = 1,
        Text = "v" .. DeltaUI.Version,
        TextColor3 = Theme.TextDisabled,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = self.TitleBar
    })
    
    -- Botón de Minimizar/Maximizar
    if self.MinimizeButton then
        self.MinimizeBtn = self:CreateMinimizeButton()
    end
    
    -- Contenedor de Categorías (Izquierda)
    self.CategoryContainer = Utilities:Create("Frame", {
        Name = "CategoryContainer",
        Position = UDim2.new(0, 0, 0, 45),
        Size = UDim2.new(0, 150, 1, -45),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.MainFrame
    })
    
    Utilities:ApplyPadding(self.CategoryContainer, 8)
    
    -- ScrollingFrame para categorías
    self.CategoryScroll = Utilities:Create("ScrollingFrame", {
        Name = "CategoryScroll",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Primary,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = self.CategoryContainer
    })
    
    -- Lista de Categorías
    self.CategoryList = Utilities:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = self.CategoryScroll
    })
    
    -- Contenedor de Contenido (Derecha)
    self.ContentContainer = Utilities:Create("Frame", {
        Name = "ContentContainer",
        Position = UDim2.new(0, 150, 0, 45),
        Size = UDim2.new(1, -150, 1, -45),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = self.MainFrame
    })
    
    -- ScrollingFrame para Contenido
    self.ContentScroll = Utilities:Create("ScrollingFrame", {
        Name = "ContentScroll",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 6,
        ScrollBarImageColor3 = Theme.Primary,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = self.ContentContainer
    })
    
    Utilities:ApplyPadding(self.ContentScroll, 15)
    
    -- Layout para Contenido
    self.ContentLayout = Utilities:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = self.ContentScroll
    })
    
    -- Hacer la ventana arrastrable
    if self.Draggable then
        Utilities:MakeDraggable(self.MainFrame, self.TitleBar)
    end
    
    -- Animación de entrada
    self.MainFrame.Size = UDim2.new(0, 0, 0, 0)
    self.MainFrame.BackgroundTransparency = 1
    
    task.spawn(function()
        task.wait(0.1)
        Utilities:Tween(self.MainFrame, {
            Size = self.Size,
            BackgroundTransparency = 0
        }, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end)
end

-- ════════════════════════════════════════════════════════════════════════════════
-- BOTÓN DE MINIMIZAR/MAXIMIZAR
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:CreateMinimizeButton()
    local button = Utilities:Create("TextButton", {
        Name = "MinimizeButton",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 30, 0, 30),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = "−",
        TextColor3 = Theme.TextPrimary,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        Parent = self.TitleBar
    })
    
    Utilities:ApplyCorner(button, UDim.new(0, 6))
    
    button.MouseEnter:Connect(function()
        Utilities:Tween(button, {BackgroundColor3 = Theme.Primary}, 0.2)
    end)
    
    button.MouseLeave:Connect(function()
        Utilities:Tween(button, {BackgroundColor3 = Theme.BackgroundTertiary}, 0.2)
    end)
    
    button.MouseButton1Click:Connect(function()
        self:ToggleMinimize()
    end)
    
    return button
end

function DeltaUI:ToggleMinimize()
    self.IsMinimized = not self.IsMinimized
    
    if self.IsMinimized then
        -- Minimizar
        Utilities:Tween(self.MainFrame, {
            Size = UDim2.new(0, self.Size.X.Offset, 0, 45)
        }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        
        self.MinimizeBtn.Text = "+"
        
        task.spawn(function()
            task.wait(0.15)
            if self.IsMinimized then
                self.CategoryContainer.Visible = false
                self.ContentContainer.Visible = false
            end
        end)
    else
        -- Maximizar
        self.CategoryContainer.Visible = true
        self.ContentContainer.Visible = true
        
        Utilities:Tween(self.MainFrame, {
            Size = self.Size
        }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        self.MinimizeBtn.Text = "−"
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- TOGGLE DE VISIBILIDAD CON TECLA
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:SetupToggle()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == self.ToggleKey then
            self:ToggleVisibility()
        end
    end)
end

function DeltaUI:ToggleVisibility()
    self.IsVisible = not self.IsVisible
    
    if self.IsVisible then
        self.ScreenGui.Enabled = true
        self.MainFrame.Visible = true
        Utilities:Tween(self.MainFrame, {
            Size = self.Size,
            BackgroundTransparency = 0
        }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    else
        Utilities:Tween(self.MainFrame, {
            Size = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1
        }, 0.2)
        
        task.spawn(function()
            task.wait(0.25)
            if not self.IsVisible then
                self.MainFrame.Visible = false
            end
        end)
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- SISTEMA RESPONSIVE
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:SetupResponsive()
    local function updateScale()
        local camera = workspace.CurrentCamera
        if not camera then return end
        
        local viewportSize = camera.ViewportSize
        local isPhone = Utilities:IsPhone()
        local isTablet = Utilities:IsTablet()
        
        if isPhone then
            -- Móvil
            self.Size = UDim2.new(0.95, 0, 0.85, 0)
            if self.MainFrame and not self.IsMinimized then
                self.MainFrame.Size = UDim2.new(0.95, 0, 0.85, 0)
            end
            if self.CategoryContainer then
                self.CategoryContainer.Size = UDim2.new(0, 100, 1, -45)
            end
            if self.ContentContainer then
                self.ContentContainer.Position = UDim2.new(0, 100, 0, 45)
                self.ContentContainer.Size = UDim2.new(1, -100, 1, -45)
            end
            if self.TitleLabel then
                self.TitleLabel.TextSize = 14
            end
        elseif isTablet then
            -- Tablet
            self.Size = UDim2.new(0, 700, 0, 500)
            if self.MainFrame and not self.IsMinimized then
                self.MainFrame.Size = UDim2.new(0, 700, 0, 500)
            end
            if self.CategoryContainer then
                self.CategoryContainer.Size = UDim2.new(0, 130, 1, -45)
            end
            if self.ContentContainer then
                self.ContentContainer.Position = UDim2.new(0, 130, 0, 45)
                self.ContentContainer.Size = UDim2.new(1, -130, 1, -45)
            end
            if self.TitleLabel then
                self.TitleLabel.TextSize = 16
            end
        else
            -- PC
            self.Size = UDim2.new(0, 550, 0, 450)
            if self.MainFrame and not self.IsMinimized then
                self.MainFrame.Size = UDim2.new(0, 550, 0, 450)
            end
            if self.CategoryContainer then
                self.CategoryContainer.Size = UDim2.new(0, 150, 1, -45)
            end
            if self.ContentContainer then
                self.ContentContainer.Position = UDim2.new(0, 150, 0, 45)
                self.ContentContainer.Size = UDim2.new(1, -150, 1, -45)
            end
            if self.TitleLabel then
                self.TitleLabel.TextSize = 18
            end
        end
    end
    
    if self.AutoScale then
        local camera = workspace.CurrentCamera
        if camera then
            camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        end
        task.spawn(function()
            task.wait(0.5)
            updateScale()
        end)
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- CREACIÓN DE CATEGORÍAS
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddCategory(name, icon)
    local category = {
        Name = name,
        Icon = icon,
        Elements = {},
        Container = nil,
        Button = nil
    }
    
    -- Botón de Categoría
    category.Button = Utilities:Create("TextButton", {
        Name = "CategoryBtn_" .. name,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = self.CategoryScroll
    })
    
    Utilities:ApplyCorner(category.Button, UDim.new(0, 6))
    
    -- Contenedor para icono y texto
    local buttonContent = Utilities:Create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Parent = category.Button
    })
    
    Utilities:ApplyPadding(buttonContent, nil, 0, 0, 12, 12)
    
    -- Icono
    if icon then
        local iconLabel = Utilities:Create("TextLabel", {
            Name = "Icon",
            Size = UDim2.new(0, 20, 1, 0),
            BackgroundTransparency = 1,
            Text = icon,
            TextColor3 = Theme.TextSecondary,
            TextSize = 16,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = buttonContent
        })
    end
    
    -- Texto
    local textLabel = Utilities:Create("TextLabel", {
        Name = "Text",
        Position = icon and UDim2.new(0, 25, 0, 0) or UDim2.new(0, 0, 0, 0),
        Size = icon and UDim2.new(1, -25, 1, 0) or UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextSecondary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = buttonContent
    })
    
    -- Indicador de selección
    local selectionIndicator = Utilities:Create("Frame", {
        Name = "SelectionIndicator",
        Position = UDim2.new(0, 0, 0.1, 0),
        Size = UDim2.new(0, 3, 0.8, 0),
        BackgroundColor3 = Theme.Primary,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = category.Button
    })
    
    Utilities:ApplyCorner(selectionIndicator, UDim.new(0, 2))
    
    category.SelectionIndicator = selectionIndicator
    category.TextLabel = textLabel
    
    -- Contenedor de Elementos de Categoría
    category.Container = Utilities:Create("Frame", {
        Name = "Category_" .. name,
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = self.ContentScroll
    })
    
    local layout = Utilities:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = category.Container
    })
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        category.Container.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y)
    end)
    
    -- Eventos del Botón
    category.Button.MouseEnter:Connect(function()
        if self.CurrentCategory ~= category then
            Utilities:Tween(category.Button, {
                BackgroundColor3 = Theme.Primary
            }, 0.2)
            Utilities:Tween(textLabel, {
                TextColor3 = Theme.TextPrimary
            }, 0.2)
        end
    end)
    
    category.Button.MouseLeave:Connect(function()
        if self.CurrentCategory ~= category then
            Utilities:Tween(category.Button, {
                BackgroundColor3 = Theme.BackgroundTertiary
            }, 0.2)
            Utilities:Tween(textLabel, {
                TextColor3 = Theme.TextSecondary
            }, 0.2)
        end
    end)
    
    category.Button.MouseButton1Click:Connect(function()
        self:SelectCategory(category)
    end)
    
    table.insert(self.Categories, category)
    
    -- Seleccionar primera categoría automáticamente
    if #self.Categories == 1 then
        task.spawn(function()
            task.wait(0.1)
            self:SelectCategory(category)
        end)
    end
    
    return setmetatable(category, {__index = self})
end

function DeltaUI:SelectCategory(category)
    -- Deseleccionar categoría anterior
    if self.CurrentCategory then
        self.CurrentCategory.Container.Visible = false
        Utilities:Tween(self.CurrentCategory.Button, {
            BackgroundColor3 = Theme.BackgroundTertiary
        }, 0.2)
        Utilities:Tween(self.CurrentCategory.TextLabel, {
            TextColor3 = Theme.TextSecondary
        }, 0.2)
        Utilities:Tween(self.CurrentCategory.SelectionIndicator, {
            BackgroundTransparency = 1
        }, 0.2)
    end
    
    -- Seleccionar nueva categoría
    self.CurrentCategory = category
    category.Container.Visible = true
    Utilities:Tween(category.Button, {
        BackgroundColor3 = Theme.Primary
    }, 0.2)
    Utilities:Tween(category.TextLabel, {
        TextColor3 = Theme.TextPrimary
    }, 0.2)
    Utilities:Tween(category.SelectionIndicator, {
        BackgroundTransparency = 0
    }, 0.2)
    
    -- Reset scroll position
    if self.ContentScroll then
        self.ContentScroll.CanvasPosition = Vector2.new(0, 0)
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: SECCIÓN
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddSection(name)
    local sectionFrame = Utilities:Create("Frame", {
        Name = "Section_" .. name,
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundTransparency = 1,
        Parent = self.Container
    })
    
    local line = Utilities:Create("Frame", {
        Name = "Line",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = sectionFrame
    })
    
    local gradientLine = Utilities:Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1)
        }),
        Parent = line
    })
    
    local sectionLabel = Utilities:Create("TextLabel", {
        Name = "SectionLabel",
        Size = UDim2.new(1, 0, 1, -5),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Primary,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = sectionFrame
    })
    
    return sectionFrame
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: BOTÓN
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddButton(name, callback)
    local buttonFrame = Utilities:Create("Frame", {
        Name = "ButtonContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        Parent = self.Container
    })
    
    local button = Utilities:Create("TextButton", {
        Name = "Button",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Primary,
        BorderSizePixel = 0,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false,
        Parent = buttonFrame
    })
    
    Utilities:ApplyCorner(button, UDim.new(0, 8))
    
    -- Efecto de brillo
    local shine = Utilities:Create("Frame", {
        Name = "Shine",
        Size = UDim2.new(0.3, 0, 1, 0),
        Position = UDim2.new(-0.3, 0, 0, 0),
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = button
    })
    
    local shineGradient = Utilities:Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.8),
            NumberSequenceKeypoint.new(1, 1)
        }),
        Rotation = 15,
        Parent = shine
    })
    
    -- Efectos Hover
    button.MouseEnter:Connect(function()
        Utilities:Tween(button, {BackgroundColor3 = Theme.PrimaryHover}, 0.2)
        Utilities:Tween(shine, {Position = UDim2.new(1, 0, 0, 0)}, 0.5)
    end)
    
    button.MouseLeave:Connect(function()
        Utilities:Tween(button, {BackgroundColor3 = Theme.Primary}, 0.2)
        shine.Position = UDim2.new(-0.3, 0, 0, 0)
    end)
    
    -- Efecto Click
    button.MouseButton1Down:Connect(function()
        Utilities:Tween(button, {
            BackgroundColor3 = Theme.PrimaryActive,
            Size = UDim2.new(0.98, 0, 0.95, 0)
        }, 0.1)
    end)
    
    button.MouseButton1Up:Connect(function()
        Utilities:Tween(button, {
            BackgroundColor3 = Theme.PrimaryHover,
            Size = UDim2.new(1, 0, 1, 0)
        }, 0.1)
    end)
    
    button.MouseButton1Click:Connect(function()
        if callback then
            local success, err = pcall(callback)
            if not success then
                warn("DeltaUI Button Error:", err)
            end
        end
    end)
    
    return {
        Button = button,
        SetText = function(_, newText)
            button.Text = newText
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: TOGGLE (INTERRUPTOR)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddToggle(name, default, callback)
    default = default or false
    
    local toggleFrame = Utilities:Create("Frame", {
        Name = "ToggleContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(toggleFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(toggleFrame, nil, 0, 0, 12, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = toggleFrame
    })
    
    local toggleButton = Utilities:Create("TextButton", {
        Name = "ToggleButton",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 48, 0, 24),
        BackgroundColor3 = default and Theme.Success or Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = toggleFrame
    })
    
    Utilities:ApplyCorner(toggleButton, UDim.new(1, 0))
    
    local toggleCircle = Utilities:Create("Frame", {
        Name = "Circle",
        Position = default and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.new(0, 20, 0, 20),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Theme.TextPrimary,
        BorderSizePixel = 0,
        Parent = toggleButton
    })
    
    Utilities:ApplyCorner(toggleCircle, UDim.new(1, 0))
    
    -- Sombra para el círculo
    local circleShadow = Utilities:Create("ImageLabel", {
        Name = "Shadow",
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5554236805",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.7,
        ZIndex = 0,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(23, 23, 277, 277),
        Parent = toggleCircle
    })
    
    local enabled = default
    
    local function updateToggle()
        if enabled then
            Utilities:Tween(toggleButton, {BackgroundColor3 = Theme.Success}, 0.2)
            Utilities:Tween(toggleCircle, {Position = UDim2.new(1, -22, 0.5, 0)}, 0.2, Enum.EasingStyle.Back)
        else
            Utilities:Tween(toggleButton, {BackgroundColor3 = Theme.BackgroundTertiary}, 0.2)
            Utilities:Tween(toggleCircle, {Position = UDim2.new(0, 2, 0.5, 0)}, 0.2, Enum.EasingStyle.Back)
        end
    end
    
    toggleButton.MouseButton1Click:Connect(function()
        enabled = not enabled
        updateToggle()
        
        if callback then
            local success, err = pcall(callback, enabled)
            if not success then
                warn("DeltaUI Toggle Error:", err)
            end
        end
    end)
    
    return {
        Frame = toggleFrame,
        GetState = function()
            return enabled
        end,
        SetState = function(_, state)
            enabled = state
            updateToggle()
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: SLIDER (DESLIZADOR)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddSlider(name, min, max, default, callback)
    min = min or 0
    max = max or 100
    default = math.clamp(default or min, min, max)
    
    local sliderFrame = Utilities:Create("Frame", {
        Name = "SliderContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(sliderFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(sliderFrame, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(0.7, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = sliderFrame
    })
    
    local valueLabel = Utilities:Create("TextLabel", {
        Name = "ValueLabel",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0.3, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = Theme.Primary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = sliderFrame
    })
    
    local sliderBack = Utilities:Create("Frame", {
        Name = "SliderBack",
        Position = UDim2.new(0, 0, 1, -10),
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Parent = sliderFrame
    })
    
    Utilities:ApplyCorner(sliderBack, UDim.new(1, 0))
    
    local sliderFill = Utilities:Create("Frame", {
        Name = "SliderFill",
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Theme.Primary,
        BorderSizePixel = 0,
        Parent = sliderBack
    })
    
    Utilities:ApplyCorner(sliderFill, UDim.new(1, 0))
    
    local sliderButton = Utilities:Create("Frame", {
        Name = "SliderButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
        Size = UDim2.new(0, 16, 0, 16),
        BackgroundColor3 = Theme.TextPrimary,
        BorderSizePixel = 0,
        Parent = sliderBack
    })
    
    Utilities:ApplyCorner(sliderButton, UDim.new(1, 0))
    
    local dragging = false
    local currentValue = default
    
    local function updateSlider(input)
        local sliderPos = sliderBack.AbsolutePosition.X
        local sliderSize = sliderBack.AbsoluteSize.X
        
        local pos = math.clamp((input.Position.X - sliderPos) / sliderSize, 0, 1)
        currentValue = math.floor(min + (max - min) * pos + 0.5)
        
        valueLabel.Text = tostring(currentValue)
        
        Utilities:Tween(sliderFill, {Size = UDim2.new(pos, 0, 1, 0)}, 0.05)
        Utilities:Tween(sliderButton, {Position = UDim2.new(pos, 0, 0.5, 0)}, 0.05)
        
        if callback then
            local success, err = pcall(callback, currentValue)
            if not success then
                warn("DeltaUI Slider Error:", err)
            end
        end
    end
    
    sliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Utilities:Tween(sliderButton, {Size = UDim2.new(0, 20, 0, 20)}, 0.2)
        end
    end)
    
    sliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            Utilities:Tween(sliderButton, {Size = UDim2.new(0, 16, 0, 16)}, 0.2)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)
    
    sliderBack.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateSlider(input)
        end
    end)
    
    return {
        Frame = sliderFrame,
        GetValue = function()
            return currentValue
        end,
        SetValue = function(_, value)
            value = math.clamp(value, min, max)
            currentValue = value
            local pos = (value - min) / (max - min)
            valueLabel.Text = tostring(value)
            sliderFill.Size = UDim2.new(pos, 0, 1, 0)
            sliderButton.Position = UDim2.new(pos, 0, 0.5, 0)
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: TEXTBOX (CAJA DE TEXTO)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddTextbox(name, placeholder, callback)
    placeholder = placeholder or "Ingresa texto..."
    
    local textboxFrame = Utilities:Create("Frame", {
        Name = "TextboxContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(textboxFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(textboxFrame, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = textboxFrame
    })
    
    local textboxContainer = Utilities:Create("Frame", {
        Name = "TextboxContainer",
        Position = UDim2.new(0, 0, 0, 28),
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Parent = textboxFrame
    })
    
    Utilities:ApplyCorner(textboxContainer, UDim.new(0, 6))
    
    local textbox = Utilities:Create("TextBox", {
        Name = "Textbox",
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = placeholder,
        PlaceholderColor3 = Theme.TextDisabled,
        Text = "",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = textboxContainer
    })
    
    local stroke = Utilities:ApplyStroke(textboxContainer, Theme.Border, 1)
    
    textbox.Focused:Connect(function()
        Utilities:Tween(stroke, {Color = Theme.Primary}, 0.2)
        Utilities:Tween(textboxContainer, {BackgroundColor3 = Theme.Background}, 0.2)
    end)
    
    textbox.FocusLost:Connect(function(enterPressed)
        Utilities:Tween(stroke, {Color = Theme.Border}, 0.2)
        Utilities:Tween(textboxContainer, {BackgroundColor3 = Theme.BackgroundTertiary}, 0.2)
        
        if callback and enterPressed then
            local success, err = pcall(callback, textbox.Text)
            if not success then
                warn("DeltaUI Textbox Error:", err)
            end
        end
    end)
    
    return {
        Frame = textboxFrame,
        Textbox = textbox,
        GetText = function()
            return textbox.Text
        end,
        SetText = function(_, text)
            textbox.Text = text
        end,
        SetPlaceholder = function(_, text)
            textbox.PlaceholderText = text
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: DROPDOWN (MENÚ DESPLEGABLE)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddDropdown(name, options, default, callback)
    options = options or {}
    default = default or (options[1] or "Seleccionar")
    
    local dropdownFrame = Utilities:Create("Frame", {
        Name = "DropdownContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 10,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(dropdownFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(dropdownFrame, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = dropdownFrame
    })
    
    local dropdownButton = Utilities:Create("TextButton", {
        Name = "DropdownButton",
        Position = UDim2.new(0, 0, 0, 28),
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 11,
        Parent = dropdownFrame
    })
    
    Utilities:ApplyCorner(dropdownButton, UDim.new(0, 6))
    Utilities:ApplyStroke(dropdownButton, Theme.Border, 1)
    
    local selectedLabel = Utilities:Create("TextLabel", {
        Name = "SelectedLabel",
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -40, 1, 0),
        BackgroundTransparency = 1,
        Text = default,
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 12,
        Parent = dropdownButton
    })
    
    local arrow = Utilities:Create("TextLabel", {
        Name = "Arrow",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 20, 0, 20),
        BackgroundTransparency = 1,
        Text = "▼",
        TextColor3 = Theme.TextSecondary,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        ZIndex = 12,
        Parent = dropdownButton
    })
    
    local optionsFrame = Utilities:Create("Frame", {
        Name = "OptionsFrame",
        Position = UDim2.new(0, 0, 0, 60),
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 100,
        Parent = dropdownFrame
    })
    
    Utilities:ApplyCorner(optionsFrame, UDim.new(0, 6))
    Utilities:ApplyStroke(optionsFrame, Theme.Border, 1)
    
    local optionsScroll = Utilities:Create("ScrollingFrame", {
        Name = "OptionsScroll",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Primary,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 101,
        Parent = optionsFrame
    })
    
    Utilities:ApplyPadding(optionsScroll, 4)
    
    local optionsList = Utilities:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = optionsScroll
    })
    
    local isOpen = false
    local selectedValue = default
    
    local function createOption(option)
        local optionButton = Utilities:Create("TextButton", {
            Name = "Option_" .. option,
            Size = UDim2.new(1, -8, 0, 28),
            BackgroundColor3 = Theme.BackgroundSecondary,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 102,
            Parent = optionsScroll
        })
        
        Utilities:ApplyCorner(optionButton, UDim.new(0, 4))
        
        local optionLabel = Utilities:Create("TextLabel", {
            Name = "Label",
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            Text = option,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 103,
            Parent = optionButton
        })
        
        optionButton.MouseEnter:Connect(function()
            Utilities:Tween(optionButton, {BackgroundColor3 = Theme.Primary}, 0.15)
        end)
        
        optionButton.MouseLeave:Connect(function()
            Utilities:Tween(optionButton, {BackgroundColor3 = Theme.BackgroundSecondary}, 0.15)
        end)
        
        optionButton.MouseButton1Click:Connect(function()
            selectedValue = option
            selectedLabel.Text = option
            isOpen = false
            
            Utilities:Tween(optionsFrame, {Size = UDim2.new(1, 0, 0, 0)}, 0.2)
            Utilities:Tween(arrow, {Rotation = 0}, 0.2)
            Utilities:Tween(dropdownFrame, {Size = UDim2.new(1, 0, 0, 70)}, 0.2)
            
            task.spawn(function()
                task.wait(0.2)
                if not isOpen then
                    optionsFrame.Visible = false
                end
            end)
            
            if callback then
                local success, err = pcall(callback, option)
                if not success then
                    warn("DeltaUI Dropdown Error:", err)
                end
            end
        end)
        
        return optionButton
    end
    
    -- Crear opciones iniciales
    for _, option in ipairs(options) do
        createOption(option)
    end
    
    dropdownButton.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        
        if isOpen then
            optionsFrame.Visible = true
            local targetHeight = math.min(#options * 32 + 8, 150)
            Utilities:Tween(optionsFrame, {Size = UDim2.new(1, 0, 0, targetHeight)}, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Utilities:Tween(arrow, {Rotation = 180}, 0.2)
            Utilities:Tween(dropdownFrame, {Size = UDim2.new(1, 0, 0, 70 + targetHeight + 5)}, 0.2)
        else
            Utilities:Tween(optionsFrame, {Size = UDim2.new(1, 0, 0, 0)}, 0.2)
            Utilities:Tween(arrow, {Rotation = 0}, 0.2)
            Utilities:Tween(dropdownFrame, {Size = UDim2.new(1, 0, 0, 70)}, 0.2)
            
            task.spawn(function()
                task.wait(0.2)
                if not isOpen then
                    optionsFrame.Visible = false
                end
            end)
        end
    end)
    
    return {
        Frame = dropdownFrame,
        GetSelected = function()
            return selectedValue
        end,
        SetSelected = function(_, value)
            if table.find(options, value) then
                selectedValue = value
                selectedLabel.Text = value
            end
        end,
        AddOption = function(_, option)
            if not table.find(options, option) then
                table.insert(options, option)
                createOption(option)
            end
        end,
        RemoveOption = function(_, option)
            local index = table.find(options, option)
            if index then
                table.remove(options, index)
                local optionBtn = optionsScroll:FindFirstChild("Option_" .. option)
                if optionBtn then
                    optionBtn:Destroy()
                end
            end
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: LABEL (ETIQUETA)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddLabel(text)
    local labelFrame = Utilities:Create("Frame", {
        Name = "LabelContainer",
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Parent = self.Container
    })
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.TextSecondary,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = labelFrame
    })
    
    -- Ajustar tamaño basado en el texto
    task.spawn(function()
        task.wait()
        local textBounds = label.TextBounds
        if textBounds.Y > 30 then
            labelFrame.Size = UDim2.new(1, 0, 0, textBounds.Y + 5)
        end
    end)
    
    return {
        Frame = labelFrame,
        Label = label,
        SetText = function(_, newText)
            label.Text = newText
            task.spawn(function()
                task.wait()
                local textBounds = label.TextBounds
                labelFrame.Size = UDim2.new(1, 0, 0, math.max(30, textBounds.Y + 5))
            end)
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: KEYBIND (ASIGNACIÓN DE TECLAS)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddKeybind(name, defaultKey, callback)
    defaultKey = defaultKey or Enum.KeyCode.E
    
    local keybindFrame = Utilities:Create("Frame", {
        Name = "KeybindContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(keybindFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(keybindFrame, nil, 0, 0, 12, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -100, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = keybindFrame
    })
    
    local currentKey = defaultKey
    local waiting = false
    
    local keyButton = Utilities:Create("TextButton", {
        Name = "KeyButton",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 90, 0, 28),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = currentKey.Name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        Parent = keybindFrame
    })
    
    Utilities:ApplyCorner(keyButton, UDim.new(0, 6))
    Utilities:ApplyStroke(keyButton, Theme.Border, 1)
    
    keyButton.MouseButton1Click:Connect(function()
        waiting = true
        keyButton.Text = "..."
        Utilities:Tween(keyButton, {BackgroundColor3 = Theme.Primary}, 0.2)
    end)
    
    local connection
    connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if waiting then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                currentKey = input.KeyCode
                keyButton.Text = currentKey.Name
                waiting = false
                Utilities:Tween(keyButton, {BackgroundColor3 = Theme.BackgroundTertiary}, 0.2)
            end
        else
            if not gameProcessed and input.KeyCode == currentKey and callback then
                local success, err = pcall(callback)
                if not success then
                    warn("DeltaUI Keybind Error:", err)
                end
            end
        end
    end)
    
    return {
        Frame = keybindFrame,
        GetKey = function()
            return currentKey
        end,
        SetKey = function(_, key)
            currentKey = key
            keyButton.Text = key.Name
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end,
        Disconnect = function()
            if connection then
                connection:Disconnect()
            end
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: COLOR PICKER
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddColorPicker(name, defaultColor, callback)
    defaultColor = defaultColor or Color3.fromRGB(255, 255, 255)
    
    local colorFrame = Utilities:Create("Frame", {
        Name = "ColorPickerContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(colorFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(colorFrame, nil, 0, 0, 12, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -50, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = colorFrame
    })
    
    local colorDisplay = Utilities:Create("TextButton", {
        Name = "ColorDisplay",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 40, 0, 28),
        BackgroundColor3 = defaultColor,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = colorFrame
    })
    
    Utilities:ApplyCorner(colorDisplay, UDim.new(0, 6))
    Utilities:ApplyStroke(colorDisplay, Theme.Border, 2)
    
    local currentColor = defaultColor
    
    local pickerFrame = Utilities:Create("Frame", {
        Name = "PickerFrame",
        Position = UDim2.new(0, -12, 0, 50),
        Size = UDim2.new(1, 24, 0, 0),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 50,
        Parent = colorFrame
    })
    
    Utilities:ApplyCorner(pickerFrame, UDim.new(0, 8))
    Utilities:ApplyStroke(pickerFrame, Theme.Border, 1)
    Utilities:ApplyPadding(pickerFrame, 10)
    
    local function createColorSlider(colorName, colorComponent, yPos)
        local sliderLabel = Utilities:Create("TextLabel", {
            Position = UDim2.new(0, 0, 0, yPos),
            Size = UDim2.new(0, 15, 0, 20),
            BackgroundTransparency = 1,
            Text = colorName,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            ZIndex = 51,
            Parent = pickerFrame
        })
        
        local sliderBack = Utilities:Create("Frame", {
            Position = UDim2.new(0, 25, 0, yPos + 5),
            Size = UDim2.new(1, -70, 0, 10),
            BackgroundColor3 = Theme.BackgroundSecondary,
            BorderSizePixel = 0,
            ZIndex = 51,
            Parent = pickerFrame
        })
        
        Utilities:ApplyCorner(sliderBack, UDim.new(1, 0))
        
        -- Gradiente para mostrar el color
        local gradient = Utilities:Create("UIGradient", {
            Color = colorName == "R" and ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(255, 0, 0)) or
                    colorName == "G" and ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 255, 0)) or
                    ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 255)),
            Parent = sliderBack
        })
        
        local initialValue = colorName == "R" and currentColor.R or 
                            colorName == "G" and currentColor.G or 
                            currentColor.B
        
        local sliderFill = Utilities:Create("Frame", {
            Size = UDim2.new(initialValue, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ZIndex = 52,
            Parent = sliderBack
        })
        
        Utilities:ApplyCorner(sliderFill, UDim.new(1, 0))
        
        local sliderKnob = Utilities:Create("Frame", {
            Name = "Knob",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(initialValue, 0, 0.5, 0),
            Size = UDim2.new(0, 14, 0, 14),
            BackgroundColor3 = Theme.TextPrimary,
            BorderSizePixel = 0,
            ZIndex = 53,
            Parent = sliderBack
        })
        
        Utilities:ApplyCorner(sliderKnob, UDim.new(1, 0))
        
        local valueLabel = Utilities:Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -5, 0, yPos),
            Size = UDim2.new(0, 35, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(math.floor(initialValue * 255)),
            TextColor3 = Theme.TextSecondary,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 51,
            Parent = pickerFrame
        })
        
        local dragging = false
        
        local function updateColor(input)
            local pos = math.clamp((input.Position.X - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
            local value = pos * 255
            
            local r = colorName == "R" and value or currentColor.R * 255
            local g = colorName == "G" and value or currentColor.G * 255
            local b = colorName == "B" and value or currentColor.B * 255
            
            currentColor = Color3.fromRGB(r, g, b)
            colorDisplay.BackgroundColor3 = currentColor
            valueLabel.Text = tostring(math.floor(value))
            
            sliderFill.Size = UDim2.new(pos, 0, 1, 0)
            sliderKnob.Position = UDim2.new(pos, 0, 0.5, 0)
            
            if callback then
                local success, err = pcall(callback, currentColor)
                if not success then
                    warn("DeltaUI ColorPicker Error:", err)
                end
            end
        end
        
        sliderBack.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateColor(input)
            end
        end)
        
        sliderBack.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        sliderKnob.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
            end
        end)
        
        sliderKnob.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                updateColor(input)
            end
        end)
        
        return {
            SetValue = function(value)
                local pos = value / 255
                sliderFill.Size = UDim2.new(pos, 0, 1, 0)
                sliderKnob.Position = UDim2.new(pos, 0, 0.5, 0)
                valueLabel.Text = tostring(math.floor(value))
            end
        }
    end
    
    local rSlider = createColorSlider("R", "R", 0)
    local gSlider = createColorSlider("G", "G", 30)
    local bSlider = createColorSlider("B", "B", 60)
    
    local isOpen = false
    
    colorDisplay.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        
        if isOpen then
            pickerFrame.Visible = true
            Utilities:Tween(pickerFrame, {Size = UDim2.new(1, 24, 0, 100)}, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Utilities:Tween(colorFrame, {Size = UDim2.new(1, 0, 0, 160)}, 0.2)
        else
            Utilities:Tween(pickerFrame, {Size = UDim2.new(1, 24, 0, 0)}, 0.2)
            Utilities:Tween(colorFrame, {Size = UDim2.new(1, 0, 0, 42)}, 0.2)
            
            task.spawn(function()
                task.wait(0.2)
                if not isOpen then
                    pickerFrame.Visible = false
                end
            end)
        end
    end)
    
    return {
        Frame = colorFrame,
        GetColor = function()
            return currentColor
        end,
        SetColor = function(_, color)
            currentColor = color
            colorDisplay.BackgroundColor3 = color
            rSlider.SetValue(color.R * 255)
            gSlider.SetValue(color.G * 255)
            bSlider.SetValue(color.B * 255)
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- SISTEMA DE NOTIFICACIONES
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:Notify(config)
    config = config or {}
    local title = config.Title or "Notificación"
    local message = config.Message or ""
    local duration = config.Duration or 3
    local notifType = config.Type or "Info"
    
    local typeColors = {
        Success = Theme.Success,
        Warning = Theme.Warning,
        Error = Theme.Error,
        Info = Theme.Info
    }
    
    local typeIcons = {
        Success = "✓",
        Warning = "⚠",
        Error = "✕",
        Info = "ℹ"
    }
    
    if not self.ScreenGui then return end
    
    local notifContainer = self.ScreenGui:FindFirstChild("NotificationContainer")
    if not notifContainer then
        notifContainer = Utilities:Create("Frame", {
            Name = "NotificationContainer",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -20, 0, 20),
            Size = UDim2.new(0, 300, 1, -40),
            BackgroundTransparency = 1,
            Parent = self.ScreenGui
        })
        
        Utilities:Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Top,
            Parent = notifContainer
        })
    end
    
    local notification = Utilities:Create("Frame", {
        Name = "Notification",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = notifContainer
    })
    
    Utilities:ApplyCorner(notification, UDim.new(0, 8))
    Utilities:ApplyStroke(notification, typeColors[notifType] or Theme.Info, 2)
    
    local accent = Utilities:Create("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = typeColors[notifType] or Theme.Info,
        BorderSizePixel = 0,
        Parent = notification
    })
    
    local contentFrame = Utilities:Create("Frame", {
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -14, 1, 0),
        BackgroundTransparency = 1,
        Parent = notification
    })
    
    Utilities:ApplyPadding(contentFrame, 10)
    
    local icon = Utilities:Create("TextLabel", {
        Size = UDim2.new(0, 20, 0, 20),
        BackgroundTransparency = 1,
        Text = typeIcons[notifType] or "ℹ",
        TextColor3 = typeColors[notifType] or Theme.Info,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        Parent = contentFrame
    })
    
    local titleLabel = Utilities:Create("TextLabel", {
        Position = UDim2.new(0, 28, 0, 0),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = contentFrame
    })
    
    local messageLabel = Utilities:Create("TextLabel", {
        Position = UDim2.new(0, 28, 0, 22),
        Size = UDim2.new(1, -28, 1, -22),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Parent = contentFrame
    })
    
    -- Calcular altura basada en el mensaje
    local notifHeight = 60
    task.spawn(function()
        task.wait()
        local textBounds = messageLabel.TextBounds
        notifHeight = math.max(60, textBounds.Y + 45)
        
        -- Animar entrada
        Utilities:Tween(notification, {Size = UDim2.new(1, 0, 0, notifHeight)}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        -- Esperar y animar salida
        task.wait(duration)
        
        Utilities:Tween(notification, {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1
        }, 0.2)
        
        task.wait(0.25)
        if notification and notification.Parent then
            notification:Destroy()
        end
    end)
    
    return notification
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: DIVIDER (SEPARADOR)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddDivider()
    local dividerFrame = Utilities:Create("Frame", {
        Name = "DividerContainer",
        Size = UDim2.new(1, 0, 0, 15),
        BackgroundTransparency = 1,
        Parent = self.Container
    })
    
    local divider = Utilities:Create("Frame", {
        Name = "Divider",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = dividerFrame
    })
    
    local gradient = Utilities:Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.1, 0),
            NumberSequenceKeypoint.new(0.9, 0),
            NumberSequenceKeypoint.new(1, 1)
        }),
        Parent = divider
    })
    
    return dividerFrame
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: PARAGRAPH (PÁRRAFO)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddParagraph(title, content)
    local paragraphFrame = Utilities:Create("Frame", {
        Name = "ParagraphContainer",
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(paragraphFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(paragraphFrame, 12)
    
    local titleLabel = Utilities:Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = paragraphFrame
    })
    
    local contentLabel = Utilities:Create("TextLabel", {
        Name = "Content",
        Position = UDim2.new(0, 0, 0, 25),
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = content,
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Parent = paragraphFrame
    })
    
    -- Ajustar tamaño basado en el contenido
    task.spawn(function()
        task.wait()
        local textBounds = contentLabel.TextBounds
        contentLabel.Size = UDim2.new(1, 0, 0, textBounds.Y)
        paragraphFrame.Size = UDim2.new(1, 0, 0, textBounds.Y + 50)
    end)
    
    return {
        Frame = paragraphFrame,
        SetTitle = function(_, newTitle)
            titleLabel.Text = newTitle
        end,
        SetContent = function(_, newContent)
            contentLabel.Text = newContent
            task.spawn(function()
                task.wait()
                local textBounds = contentLabel.TextBounds
                contentLabel.Size = UDim2.new(1, 0, 0, textBounds.Y)
                paragraphFrame.Size = UDim2.new(1, 0, 0, textBounds.Y + 50)
            end)
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: MULTI TOGGLE (TOGGLE MÚLTIPLE)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddMultiToggle(name, options, callback)
    options = options or {}
    
    local multiFrame = Utilities:Create("Frame", {
        Name = "MultiToggleContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 50 + (#options * 35)),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(multiFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(multiFrame, 12)
    
    local titleLabel = Utilities:Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = multiFrame
    })
    
    local optionsContainer = Utilities:Create("Frame", {
        Name = "OptionsContainer",
        Position = UDim2.new(0, 0, 0, 28),
        Size = UDim2.new(1, 0, 1, -28),
        BackgroundTransparency = 1,
        Parent = multiFrame
    })
    
    local optionsList = Utilities:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
        Parent = optionsContainer
    })
    
    local selectedOptions = {}
    
    for i, option in ipairs(options) do
        local optionFrame = Utilities:Create("Frame", {
            Name = "Option_" .. option,
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = Theme.BackgroundTertiary,
            BorderSizePixel = 0,
            Parent = optionsContainer
        })
        
        Utilities:ApplyCorner(optionFrame, UDim.new(0, 6))
        Utilities:ApplyPadding(optionFrame, nil, 0, 0, 10, 10)
        
        local optionLabel = Utilities:Create("TextLabel", {
            Size = UDim2.new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Text = option,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = optionFrame
        })
        
        local checkbox = Utilities:Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, 20, 0, 20),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = optionFrame
        })
        
        Utilities:ApplyCorner(checkbox, UDim.new(0, 4))
        Utilities:ApplyStroke(checkbox, Theme.Border, 2)
        
        local checkmark = Utilities:Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "✓",
            TextColor3 = Theme.TextPrimary,
            TextSize = 14,
            Font = Enum.Font.GothamBold,
            Visible = false,
            Parent = checkbox
        })
        
        selectedOptions[option] = false
        
        checkbox.MouseButton1Click:Connect(function()
            selectedOptions[option] = not selectedOptions[option]
            checkmark.Visible = selectedOptions[option]
            
            if selectedOptions[option] then
                Utilities:Tween(checkbox, {BackgroundColor3 = Theme.Success}, 0.2)
            else
                Utilities:Tween(checkbox, {BackgroundColor3 = Theme.Background}, 0.2)
            end
            
            if callback then
                local success, err = pcall(callback, selectedOptions)
                if not success then
                    warn("DeltaUI MultiToggle Error:", err)
                end
            end
        end)
    end
    
    return {
        Frame = multiFrame,
        GetSelected = function()
            return selectedOptions
        end,
        SetSelected = function(_, selections)
            for option, state in pairs(selections) do
                if selectedOptions[option] ~= nil then
                    selectedOptions[option] = state
                    local optionFrame = optionsContainer:FindFirstChild("Option_" .. option)
                    if optionFrame then
                        local checkbox = optionFrame:FindFirstChild("TextButton")
                        if checkbox then
                            local checkmark = checkbox:FindFirstChild("TextLabel")
                            if checkmark then
                                checkmark.Visible = state
                            end
                            checkbox.BackgroundColor3 = state and Theme.Success or Theme.Background
                        end
                    end
                end
            end
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- COMPONENTE: INPUT SLIDER (SLIDER CON INPUT MANUAL)
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:AddInputSlider(name, min, max, default, callback)
    min = min or 0
    max = max or 100
    default = math.clamp(default or min, min, max)
    
    local inputSliderFrame = Utilities:Create("Frame", {
        Name = "InputSliderContainer_" .. name,
        Size = UDim2.new(1, 0, 0, 85),
        BackgroundColor3 = Theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = self.Container
    })
    
    Utilities:ApplyCorner(inputSliderFrame, UDim.new(0, 8))
    Utilities:ApplyPadding(inputSliderFrame, 12)
    
    local label = Utilities:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(0.6, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = inputSliderFrame
    })
    
    local inputBox = Utilities:Create("TextBox", {
        Name = "InputBox",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 60, 0, 24),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Text = tostring(default),
        TextColor3 = Theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = inputSliderFrame
    })
    
    Utilities:ApplyCorner(inputBox, UDim.new(0, 4))
    Utilities:ApplyStroke(inputBox, Theme.Border, 1)
    
    local sliderBack = Utilities:Create("Frame", {
        Name = "SliderBack",
        Position = UDim2.new(0, 0, 0, 35),
        Size = UDim2.new(1, 0, 0, 8),
        BackgroundColor3 = Theme.BackgroundTertiary,
        BorderSizePixel = 0,
        Parent = inputSliderFrame
    })
    
    Utilities:ApplyCorner(sliderBack, UDim.new(1, 0))
    
    local sliderFill = Utilities:Create("Frame", {
        Name = "SliderFill",
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Theme.Primary,
        BorderSizePixel = 0,
        Parent = sliderBack
    })
    
    Utilities:ApplyCorner(sliderFill, UDim.new(1, 0))
    
    local sliderButton = Utilities:Create("Frame", {
        Name = "SliderButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
        Size = UDim2.new(0, 18, 0, 18),
        BackgroundColor3 = Theme.TextPrimary,
        BorderSizePixel = 0,
        Parent = sliderBack
    })
    
    Utilities:ApplyCorner(sliderButton, UDim.new(1, 0))
    
    local minLabel = Utilities:Create("TextLabel", {
        Position = UDim2.new(0, 0, 1, 8),
        Size = UDim2.new(0, 50, 0, 15),
        BackgroundTransparency = 1,
        Text = tostring(min),
        TextColor3 = Theme.TextDisabled,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = sliderBack
    })
    
    local maxLabel = Utilities:Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 1, 8),
        Size = UDim2.new(0, 50, 0, 15),
        BackgroundTransparency = 1,
        Text = tostring(max),
        TextColor3 = Theme.TextDisabled,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = sliderBack
    })
    
    local dragging = false
    local currentValue = default
    
    local function updateSlider(value)
        value = math.clamp(value, min, max)
        currentValue = value
        local pos = (value - min) / (max - min)
        
        inputBox.Text = tostring(value)
        Utilities:Tween(sliderFill, {Size = UDim2.new(pos, 0, 1, 0)}, 0.1)
        Utilities:Tween(sliderButton, {Position = UDim2.new(pos, 0, 0.5, 0)}, 0.1)
        
        if callback then
            local success, err = pcall(callback, value)
            if not success then
                warn("DeltaUI InputSlider Error:", err)
            end
        end
    end
    
    local function updateFromInput(input)
        local pos = math.clamp((input.Position.X - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * pos + 0.5)
        updateSlider(value)
    end
    
    sliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Utilities:Tween(sliderButton, {Size = UDim2.new(0, 22, 0, 22)}, 0.2)
        end
    end)
    
    sliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            Utilities:Tween(sliderButton, {Size = UDim2.new(0, 18, 0, 18)}, 0.2)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input)
        end
    end)
    
    sliderBack.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateFromInput(input)
        end
    end)
    
    inputBox.FocusLost:Connect(function()
        local value = tonumber(inputBox.Text)
        if value then
            updateSlider(value)
        else
            inputBox.Text = tostring(currentValue)
        end
    end)
    
    return {
        Frame = inputSliderFrame,
        GetValue = function()
            return currentValue
        end,
        SetValue = function(_, value)
            updateSlider(value)
        end,
        SetCallback = function(_, newCallback)
            callback = newCallback
        end
    }
end

-- ════════════════════════════════════════════════════════════════════════════════
-- MÉTODOS ADICIONALES
-- ════════════════════════════════════════════════════════════════════════════════

function DeltaUI:SetTheme(newTheme)
    for key, value in pairs(newTheme) do
        if Theme[key] then
            Theme[key] = value
        end
    end
end

function DeltaUI:GetTheme()
    return Theme
end

function DeltaUI:Destroy()
    if self.ScreenGui then
        self.ScreenGui:Destroy()
        self.ScreenGui = nil
    end
end

function DeltaUI:Hide()
    if self.ScreenGui then
        self.ScreenGui.Enabled = false
    end
    self.IsVisible = false
end

function DeltaUI:Show()
    if self.ScreenGui then
        self.ScreenGui.Enabled = true
    end
    self.IsVisible = true
end

function DeltaUI:SetTitle(newTitle)
    self.Name = newTitle
    if self.TitleLabel then
        self.TitleLabel.Text = newTitle
    end
end

-- ════════════════════════════════════════════════════════════════════════════════
-- EJEMPLO DE USO COMPLETO
-- ════════════════════════════════════════════════════════════════════════════════

--[[

-- Crear la UI
local MyUI = DeltaUI:New({
    Name = "Delta Hub",
    Size = UDim2.new(0, 550, 0, 450),
    MinimizeButton = true,
    AutoScale = true,
    Draggable = true,
    ToggleKey = Enum.KeyCode.RightControl -- Tecla para mostrar/ocultar
})

-- Crear Categorías
local MainTab = MyUI:AddCategory("Principal", "🏠")
local CombatTab = MyUI:AddCategory("Combate", "⚔️")
local VisualsTab = MyUI:AddCategory("Visuales", "👁️")
local MiscTab = MyUI:AddCategory("Misceláneos", "⚙️")

-- Agregar Elementos a Principal
MainTab:AddSection("Información")
MainTab:AddParagraph("Bienvenido", "Esta es la librería Delta UI v2.1 - Una interfaz completa y moderna para tus scripts de Roblox. Presiona Right Control para mostrar/ocultar.")

MainTab:AddDivider()

MainTab:AddSection("Controles Básicos")
MainTab:AddButton("Notificación de Prueba", function()
    MyUI:Notify({
        Title = "¡Éxito!",
        Message = "El botón ha sido presionado correctamente.",
        Duration = 3,
        Type = "Success"
    })
end)

MainTab:AddToggle("Activar Función", false, function(state)
    print("Toggle:", state)
end)

MainTab:AddSlider("Velocidad", 0, 100, 50, function(value)
    print("Velocidad:", value)
end)

-- Agregar Elementos a Combate
CombatTab:AddSection("Aimbot")
CombatTab:AddToggle("Activar Aimbot", false, function(state)
    print("Aimbot:", state)
end)

CombatTab:AddSlider("FOV", 50, 500, 150, function(value)
    print("FOV:", value)
end)

CombatTab:AddDropdown("Parte del Cuerpo", {"Cabeza", "Torso", "Piernas"}, "Cabeza", function(option)
    print("Parte seleccionada:", option)
end)

CombatTab:AddKeybind("Aimbot Toggle", Enum.KeyCode.Q, function()
    print("Aimbot toggled con tecla!")
end)

-- Agregar Elementos a Visuales
VisualsTab:AddSection("ESP")
VisualsTab:AddToggle("Boxes", false, function(state)
    print("Boxes:", state)
end)

VisualsTab:AddToggle("Names", false, function(state)
    print("Names:", state)
end)

VisualsTab:AddColorPicker("Color ESP", Color3.fromRGB(255, 0, 0), function(color)
    print("Color:", color)
end)

VisualsTab:AddInputSlider("Distancia Máxima", 100, 5000, 1000, function(value)
    print("Distancia:", value)
end)

-- Agregar Elementos a Misceláneos
MiscTab:AddSection("Opciones")
MiscTab:AddTextbox("Nombre de Usuario", "Introduce tu nombre", function(text)
    print("Nombre:", text)
end)

MiscTab:AddMultiToggle("Características", {"Fly", "Noclip", "Speed", "Jump"}, function(selected)
    for option, state in pairs(selected) do
        print(option, "=", state)
    end
end)

MiscTab:AddButton("Destruir UI", function()
    MyUI:Destroy()
end)

-- Notificación de Bienvenida
MyUI:Notify({
    Title = "Delta UI Cargada",
    Message = "La interfaz se ha cargado correctamente. ¡Bienvenido!",
    Duration = 5,
    Type = "Success"
})

]]

-- ════════════════════════════════════════════════════════════════════════════════
-- RETORNAR LIBRERÍA
-- ════════════════════════════════════════════════════════════════════════════════

return DeltaUI
