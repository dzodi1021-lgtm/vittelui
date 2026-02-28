-- ========================================
-- SERVICES & INITIALIZATION
-- ========================================
local Services = {
    Players = game:GetService("Players"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    HttpService = game:GetService("HttpService")
}

local Player = Services.Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- ========================================
-- CONFIGURATION
-- ========================================
local Config = {
    AnimationSpeed = 0.3,
    ParticleCount = 50,
    ParticleSpeed = 50,
    MaxDropdownHeight = 200,
    MaxKeyLength = 50  -- For consistency with key system
}

-- ========================================
-- COLOR SCHEME (Inspired by key system with neon glows)
-- ========================================
local Colors = {
    Background = Color3.fromRGB(18, 18, 22),
    Surface = Color3.fromRGB(25, 25, 30),
    Primary = Color3.fromRGB(45, 45, 50),
    Secondary = Color3.fromRGB(35, 35, 40),
    Border = Color3.fromRGB(40, 40, 45),
    TextPrimary = Color3.fromRGB(220, 220, 225),
    TextSecondary = Color3.fromRGB(140, 140, 150),
    Success = Color3.fromRGB(25, 135, 84),
    Error = Color3.fromRGB(180, 50, 50),
    Warning = Color3.fromRGB(200, 120, 30),
    Accent = Color3.fromRGB(255, 0, 0),  -- Default accent
    HoverPrimary = Color3.fromRGB(55, 55, 60),
    NeonWhite = Color3.fromRGB(255, 255, 255),
    NeonGlow = Color3.fromRGB(240, 248, 255)
}

-- ========================================
-- STATE MANAGEMENT
-- ========================================
local State = {
    Particles = {},
    Animations = {},
    IsDestroyed = false,
    MousePosition = {X = 0, Y = 0},
    Windows = {},
    Configs = {}
}

-- ========================================
-- HELPER FUNCTIONS
-- ========================================
local function CreateGlow(parent, color)
    local glowFrame = Instance.new("Frame")
    glowFrame.Size = UDim2.new(1, 8, 1, 8)
    glowFrame.Position = UDim2.new(0, -4, 0, -4)
    glowFrame.BackgroundTransparency = 1
    glowFrame.ZIndex = parent.ZIndex - 1
    glowFrame.Visible = false
    glowFrame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = glowFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Colors.NeonWhite
    stroke.Thickness = 2
    stroke.Transparency = 0.3
    stroke.Parent = glowFrame

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Colors.NeonWhite),
        ColorSequenceKeypoint.new(0.5, Colors.NeonGlow),
        ColorSequenceKeypoint.new(1, Colors.NeonWhite)
    }
    gradient.Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.8),
        NumberSequenceKeypoint.new(0.2, 0.1),
        NumberSequenceKeypoint.new(0.8, 0.1),
        NumberSequenceKeypoint.new(1, 0.8)
    }
    gradient.Parent = stroke

    return glowFrame, stroke, gradient
end

local function AnimateHover(element, hoverColor, originalColor)
    local glowFrame, stroke, gradient = CreateGlow(element, hoverColor)

    local currentTween
    element.MouseEnter:Connect(function()
        glowFrame.Visible = true
        Services.TweenService:Create(element, TweenInfo.new(Config.AnimationSpeed, Enum.EasingStyle.Quad), 
            {BackgroundColor3 = hoverColor}):Play()
        Services.TweenService:Create(stroke, TweenInfo.new(Config.AnimationSpeed, Enum.EasingStyle.Quad), 
            {Transparency = 0.1}):Play()
        currentTween = Services.TweenService:Create(gradient, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), 
            {Rotation = 360})
        currentTween:Play()
    end)

    element.MouseLeave:Connect(function()
        Services.TweenService:Create(element, TweenInfo.new(Config.AnimationSpeed, Enum.EasingStyle.Quad), 
            {BackgroundColor3 = originalColor}):Play()
        Services.TweenService:Create(stroke, TweenInfo.new(Config.AnimationSpeed, Enum.EasingStyle.Quad), 
            {Transparency = 0.8}):Play()
        if currentTween then currentTween:Cancel() end
        gradient.Rotation = 0
        task.delay(Config.AnimationSpeed, function()
            if glowFrame then glowFrame.Visible = false end
        end)
    end)
end

-- ========================================
-- LIBRARY CLASS
-- ========================================
local Library = {}
Library.__index = Library

function Library:new(options)
    local self = setmetatable({}, Library)
    
    self.name = options.name or "Vittel UI"
    self.accent = options.accent or Colors.Accent
    self.textsize = options.textsize or 13
    
    self:CreateMainGUI()
    self:CreateParticleContainer()
    self:StartParticleLoop()
    
    self.pages = {}
    self.uibind = Enum.KeyCode.End
    self.visible = true
    
    Services.UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == self.uibind then
            self.visible = not self.visible
            self.screenGui.Enabled = self.visible
        end
    end)
    
    return self
end

function Library:CreateMainGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "VittelUI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 100
    screenGui.Parent = PlayerGui
    
    local backdrop = Instance.new("Frame")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.1
    backdrop.BorderSizePixel = 0
    backdrop.ZIndex = 100
    backdrop.Parent = screenGui
    
    local container = Instance.new("Frame")
    container.Name = "MainContainer"
    container.Size = UDim2.new(0, 600, 0, 400)
    container.Position = UDim2.new(0.5, -300, 0.5, -200)
    container.BackgroundColor3 = Colors.Background
    container.BorderSizePixel = 0
    container.ZIndex = 110
    container.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = container
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.3
    stroke.Parent = container
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = self.name
    title.TextColor3 = Colors.TextPrimary
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.Parent = container
    
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(1, 0, 0, 40)
    tabFrame.Position = UDim2.new(0, 0, 0, 40)
    tabFrame.BackgroundColor3 = Colors.Primary
    tabFrame.BorderSizePixel = 0
    tabFrame.Parent = container
    
    local tabList = Instance.new("UIListLayout")
    tabList.FillDirection = Enum.FillDirection.Horizontal
    tabList.Padding = UDim.new(0, 5)
    tabList.VerticalAlignment = Enum.VerticalAlignment.Center
    tabList.Parent = tabFrame
    
    local pageContainer = Instance.new("Frame")
    pageContainer.Size = UDim2.new(1, 0, 1, -80)
    pageContainer.Position = UDim2.new(0, 0, 0, 80)
    pageContainer.BackgroundTransparency = 1
    pageContainer.Parent = container
    
    self.screenGui = screenGui
    self.container = container
    self.tabFrame = tabFrame
    self.pageContainer = pageContainer
end

function Library:page(options)
    local page = {}
    page.name = options.name or "Page"
    
    local tabButton = Instance.new("TextButton")
    tabButton.Size = UDim2.new(0, 100, 1, 0)
    tabButton.BackgroundColor3 = Colors.Secondary
    tabButton.BorderSizePixel = 0
    tabButton.Text = page.name
    tabButton.TextColor3 = Colors.TextPrimary
    tabButton.TextSize = 14
    tabButton.Font = Enum.Font.GothamMedium
    tabButton.AutoButtonColor = false
    tabButton.Parent = self.tabFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = tabButton
    
    AnimateHover(tabButton, Colors.HoverPrimary, Colors.Secondary)
    
    local pageFrame = Instance.new("Frame")
    pageFrame.Size = UDim2.new(1, 0, 1, 0)
    pageFrame.BackgroundTransparency = 1
    pageFrame.Visible = false
    pageFrame.Parent = self.pageContainer
    
    tabButton.MouseButton1Click:Connect(function()
        for _, p in pairs(self.pages) do
            p.frame.Visible = false
        end
        pageFrame.Visible = true
    end)
    
    page.frame = pageFrame
    page.sections = {}
    
    table.insert(self.pages, page)
    
    if #self.pages == 1 then
        pageFrame.Visible = true
    end
    
    function page:section(options)
        local section = {}
        section.name = options.name or "Section"
        section.side = options.side or "left"
        section.size = options.size or 200
        
        local secFrame = Instance.new("Frame")
        secFrame.Size = UDim2.new(0.48, 0, 0, section.size)
        secFrame.Position = UDim2.new(section.side == "left" and 0 or 0.52, 10, 0, 10)
        secFrame.BackgroundColor3 = Colors.Surface
        secFrame.BorderSizePixel = 0
        secFrame.Parent = page.frame
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = secFrame
        
        local stroke = Instance.new("UIStroke")
        stroke.Color = Colors.Border
        stroke.Thickness = 1
        stroke.Transparency = 0.3
        stroke.Parent = secFrame
        
        local secTitle = Instance.new("TextLabel")
        secTitle.Size = UDim2.new(1, 0, 0, 30)
        secTitle.BackgroundTransparency = 1
        secTitle.Text = section.name
        secTitle.TextColor3 = Colors.TextPrimary
        secTitle.TextSize = 16
        secTitle.Font = Enum.Font.GothamBold
        secTitle.TextXAlignment = Enum.TextXAlignment.Left
        secTitle.Parent = secFrame
        
        local contentFrame = Instance.new("ScrollingFrame")
        contentFrame.Size = UDim2.new(1, -10, 1, -40)
        contentFrame.Position = UDim2.new(0, 5, 0, 35)
        contentFrame.BackgroundTransparency = 1
        contentFrame.BorderSizePixel = 0
        contentFrame.ScrollBarThickness = 4
        contentFrame.ScrollBarImageColor3 = Colors.Border
        contentFrame.Parent = secFrame
        
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 5)
        layout.Parent = contentFrame
        
        contentFrame.ChildAdded:Connect(function()
            contentFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
        end)
        
        section.content = contentFrame
        
        table.insert(page.sections, section)
        
        -- Toggle
        function section:toggle(opts)
            local toggleFrame = Instance.new("Frame")
            toggleFrame.Size = UDim2.new(1, 0, 0, 30)
            toggleFrame.BackgroundTransparency = 1
            toggleFrame.Parent = section.content
            
            local toggleLabel = Instance.new("TextLabel")
            toggleLabel.Size = UDim2.new(1, -50, 1, 0)
            toggleLabel.BackgroundTransparency = 1
            toggleLabel.Text = opts.name or "Toggle"
            toggleLabel.TextColor3 = Colors.TextPrimary
            toggleLabel.TextSize = self.textsize
            toggleLabel.Font = Enum.Font.Gotham
            toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
            toggleLabel.Parent = toggleFrame
            
            local toggleBtn = Instance.new("Frame")
            toggleBtn.Size = UDim2.new(0, 40, 0, 20)
            toggleBtn.Position = UDim2.new(1, -40, 0.5, -10)
            toggleBtn.BackgroundColor3 = Colors.Secondary
            toggleBtn.Parent = toggleFrame
            
            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(1, 0)
            btnCorner.Parent = toggleBtn
            
            local toggleCircle = Instance.new("Frame")
            toggleCircle.Size = UDim2.new(0, 18, 0, 18)
            toggleCircle.Position = UDim2.new(0, opts.def and 22 or 2, 0, 1)
            toggleCircle.BackgroundColor3 = Colors.TextPrimary
            toggleCircle.Parent = toggleBtn
            
            local circleCorner = Instance.new("UICorner")
            circleCorner.CornerRadius = UDim.new(1, 0)
            circleCorner.Parent = toggleCircle
            
            local state = opts.def or false
            toggleFrame.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    state = not state
                    Services.TweenService:Create(toggleBtn, TweenInfo.new(Config.AnimationSpeed), {
                        BackgroundColor3 = state and self.accent or Colors.Secondary
                    }):Play()
                    Services.TweenService:Create(toggleCircle, TweenInfo.new(Config.AnimationSpeed), {
                        Position = UDim2.new(0, state and 22 or 2, 0, 1)
                    }):Play()
                    if opts.callback then opts.callback(state) end
                end
            end)
        end
        
        -- Slider
        function section:slider(opts)
            local sliderFrame = Instance.new("Frame")
            sliderFrame.Size = UDim2.new(1, 0, 0, 50)
            sliderFrame.BackgroundTransparency = 1
            sliderFrame.Parent = section.content
            
            local sliderLabel = Instance.new("TextLabel")
            sliderLabel.Size = UDim2.new(1, 0, 0, 20)
            sliderLabel.BackgroundTransparency = 1
            sliderLabel.Text = opts.name or "Slider"
            sliderLabel.TextColor3 = Colors.TextPrimary
            sliderLabel.TextSize = self.textsize
            sliderLabel.Font = Enum.Font.Gotham
            sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
            sliderLabel.Parent = sliderFrame
            
            local sliderBar = Instance.new("Frame")
            sliderBar.Size = UDim2.new(1, 0, 0, 10)
            sliderBar.Position = UDim2.new(0, 0, 0, 25)
            sliderBar.BackgroundColor3 = Colors.Secondary
            sliderBar.Parent = sliderFrame
            
            local barCorner = Instance.new("UICorner")
            barCorner.CornerRadius = UDim.new(1, 0)
            barCorner.Parent = sliderBar
            
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new((opts.def - opts.min) / (opts.max - opts.min), 0, 1, 0)
            fill.BackgroundColor3 = self.accent
            fill.Parent = sliderBar
            
            local fillCorner = Instance.new("UICorner")
            fillCorner.CornerRadius = UDim.new(1, 0)
            fillCorner.Parent = fill
            
            local valueLabel = Instance.new("TextLabel")
            valueLabel.Size = UDim2.new(1, 0, 0, 20)
            valueLabel.Position = UDim2.new(0, 0, 0, 35)
            valueLabel.BackgroundTransparency = 1
            valueLabel.Text = tostring(opts.def)
            valueLabel.TextColor3 = Colors.TextPrimary
            valueLabel.TextSize = self.textsize
            valueLabel.TextXAlignment = Enum.TextXAlignment.Center
            valueLabel.Parent = sliderFrame
            
            local dragging = false
            sliderBar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                end
            end)
            sliderBar.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)
            Services.RunService.RenderStepped:Connect(function()
                if dragging then
                    local mouseX = Services.UserInputService:GetMouseLocation().X
                    local relativeX = math.clamp((mouseX - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
                    local value = opts.min + (opts.max - opts.min) * relativeX
                    if opts.rounding then value = math.round(value / opts.rounding) * opts.rounding end
                    fill.Size = UDim2.new(relativeX, 0, 1, 0)
                    valueLabel.Text = tostring(value)
                    if opts.callback then opts.callback(value) end
                end
            end)
        end
        
        -- Dropdown
        function section:dropdown(opts)
            local dropdownFrame = Instance.new("Frame")
            dropdownFrame.Size = UDim2.new(1, 0, 0, 30)
            dropdownFrame.BackgroundTransparency = 1
            dropdownFrame.Parent = section.content
            
            local dropButton = Instance.new("TextButton")
            dropButton.Size = UDim2.new(1, 0, 1, 0)
            dropButton.BackgroundColor3 = Colors.Secondary
            dropButton.Text = opts.name .. ": " .. (opts.def or opts.options[1])
            dropButton.TextColor3 = Colors.TextPrimary
            dropButton.TextSize = self.textsize
            dropButton.Font = Enum.Font.Gotham
            dropButton.TextXAlignment = Enum.TextXAlignment.Left
            dropButton.Parent = dropdownFrame
            
            local dropCorner = Instance.new("UICorner")
            dropCorner.CornerRadius = UDim.new(0, 10)
            dropCorner.Parent = dropButton
            
            AnimateHover(dropButton, Colors.HoverPrimary, Colors.Secondary)
            
            local dropList = Instance.new("ScrollingFrame")
            dropList.Size = UDim2.new(1, 0, 0, math.min(#opts.options * 30, Config.MaxDropdownHeight))
            dropList.Position = UDim2.new(0, 0, 1, 5)
            dropList.BackgroundColor3 = Colors.Surface
            dropList.BorderSizePixel = 0
            dropList.ScrollBarThickness = 4
            dropList.Visible = false
            dropList.Parent = dropdownFrame
            
            local listCorner = Instance.new("UICorner")
            listCorner.CornerRadius = UDim.new(0, 10)
            listCorner.Parent = dropList
            
            local listLayout = Instance.new("UIListLayout")
            listLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listLayout.Padding = UDim.new(0, 5)
            listLayout.Parent = dropList
            
            local selected = opts.def or opts.options[1]
            for _, option in ipairs(opts.options) do
                local optBtn = Instance.new("TextButton")
                optBtn.Size = UDim2.new(1, 0, 0, 25)
                optBtn.BackgroundColor3 = Colors.Primary
                optBtn.Text = option
                optBtn.TextColor3 = Colors.TextPrimary
                optBtn.TextSize = self.textsize
                optBtn.Font = Enum.Font.Gotham
                optBtn.Parent = dropList
                
                local optCorner = Instance.new("UICorner")
                optCorner.CornerRadius = UDim.new(0, 8)
                optCorner.Parent = optBtn
                
                AnimateHover(optBtn, Colors.HoverPrimary, Colors.Primary)
                
                optBtn.MouseButton1Click:Connect(function()
                    selected = option
                    dropButton.Text = opts.name .. ": " .. selected
                    dropList.Visible = false
                    if opts.callback then opts.callback(selected) end
                end)
            end
            
            dropButton.MouseButton1Click:Connect(function()
                dropList.Visible = not dropList.Visible
            end)
        end
        
        -- Colorpicker
        function section:colorpicker(opts)
            local cpFrame = Instance.new("Frame")
            cpFrame.Size = UDim2.new(1, 0, 0, 30)
            cpFrame.BackgroundTransparency = 1
            cpFrame.Parent = section.content
            
            local cpLabel = Instance.new("TextLabel")
            cpLabel.Size = UDim2.new(1, -40, 1, 0)
            cpLabel.BackgroundTransparency = 1
            cpLabel.Text = opts.name or "Colorpicker"
            cpLabel.TextColor3 = Colors.TextPrimary
            cpLabel.TextSize = self.textsize
            cpLabel.Font = Enum.Font.Gotham
            cpLabel.TextXAlignment = Enum.TextXAlignment.Left
            cpLabel.Parent = cpFrame
            
            local colorSwatch = Instance.new("Frame")
            colorSwatch.Size = UDim2.new(0, 30, 0, 20)
            colorSwatch.Position = UDim2.new(1, -30, 0.5, -10)
            colorSwatch.BackgroundColor3 = opts.def
            colorSwatch.Parent = cpFrame
            
            local swatchCorner = Instance.new("UICorner")
            swatchCorner.CornerRadius = UDim.new(0, 5)
            swatchCorner.Parent = colorSwatch
            
            local pickerFrame = Instance.new("Frame")
            pickerFrame.Size = UDim2.new(0, 200, 0, 170)
            pickerFrame.Position = UDim2.new(0, 0, 1, 5)
            pickerFrame.BackgroundColor3 = Colors.Surface
            pickerFrame.Visible = false
            pickerFrame.Parent = cpFrame
            
            local pickerCorner = Instance.new("UICorner")
            pickerCorner.CornerRadius = UDim.new(0, 10)
            pickerCorner.Parent = pickerFrame
            
            -- Sat/Val picker
            local svPicker = Instance.new("Frame")
            svPicker.Size = UDim2.new(0.7, 0, 0.7, 0)
            svPicker.Position = UDim2.new(0, 10, 0, 10)
            svPicker.BackgroundColor3 = opts.def
            svPicker.Parent = pickerFrame
            
            local svCorner = Instance.new("UICorner")
            svCorner.CornerRadius = UDim.new(0, 5)
            svCorner.Parent = svPicker
            
            local svGradient = Instance.new("UIGradient")
            svGradient.Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(0,0,0))
            svGradient.Rotation = 90
            svGradient.Parent = svPicker
            
            -- Hue slider
            local hueSlider = Instance.new("Frame")
            hueSlider.Size = UDim2.new(0.2, 0, 0.7, 0)
            hueSlider.Position = UDim2.new(0.75, 5, 0, 10)
            hueSlider.BackgroundColor3 = Color3.new(1,1,1)
            hueSlider.Parent = pickerFrame
            
            local hueCorner = Instance.new("UICorner")
            hueCorner.CornerRadius = UDim.new(0, 5)
            hueCorner.Parent = hueSlider
            
            local hueGradient = Instance.new("UIGradient")
            hueGradient.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
                ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255,255,0)),
                ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0,255,0)),
                ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0,255,255)),
                ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0,0,255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255,0,255))
            }
            hueGradient.Rotation = 90
            hueGradient.Parent = hueSlider
            
            -- Alpha slider if needed, skipped for simplicity
            
            local currentColor = opts.def
            local h, s, v = currentColor:ToHSV()
            
            local function updateColor()
                local baseColor = Color3.fromHSV(h, 1, 1)
                svPicker.BackgroundColor3 = baseColor
                currentColor = Color3.fromHSV(h, s, v)
                colorSwatch.BackgroundColor3 = currentColor
                if opts.callback then opts.callback(currentColor) end
            end
            
            local svDragging = false
            svPicker.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    svDragging = true
                end
            end)
            svPicker.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    svDragging = false
                end
            end)
            
            local hueDragging = false
            hueSlider.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    hueDragging = true
                end
            end)
            hueSlider.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    hueDragging = false
                end
            end)
            
            Services.RunService.RenderStepped:Connect(function()
                if svDragging then
                    local mouse = Services.UserInputService:GetMouseLocation()
                    local relX = math.clamp((mouse.X - svPicker.AbsolutePosition.X) / svPicker.AbsoluteSize.X, 0, 1)
                    local relY = math.clamp((mouse.Y - svPicker.AbsolutePosition.Y) / svPicker.AbsoluteSize.Y, 0, 1)
                    s = relX
                    v = 1 - relY
                    updateColor()
                end
                if hueDragging then
                    local mouse = Services.UserInputService:GetMouseLocation()
                    local relY = math.clamp((mouse.Y - hueSlider.AbsolutePosition.Y) / hueSlider.AbsoluteSize.Y, 0, 1)
                    h = 1 - relY
                    updateColor()
                end
            end)
            
            colorSwatch.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    pickerFrame.Visible = not pickerFrame.Visible
                end
            end)
        end
        
        -- Keybind
        function section:keybind(opts)
            local kbFrame = Instance.new("Frame")
            kbFrame.Size = UDim2.new(1, 0, 0, 30)
            kbFrame.BackgroundTransparency = 1
            kbFrame.Parent = section.content
            
            local kbLabel = Instance.new("TextLabel")
            kbLabel.Size = UDim2.new(1, -100, 1, 0)
            kbLabel.BackgroundTransparency = 1
            kbLabel.Text = opts.name or "Keybind"
            kbLabel.TextColor3 = Colors.TextPrimary
            kbLabel.TextSize = self.textsize
            kbLabel.Font = Enum.Font.Gotham
            kbLabel.TextXAlignment = Enum.TextXAlignment.Left
            kbLabel.Parent = kbFrame
            
            local kbButton = Instance.new("TextButton")
            kbButton.Size = UDim2.new(0, 80, 1, 0)
            kbButton.Position = UDim2.new(1, -80, 0, 0)
            kbButton.BackgroundColor3 = Colors.Secondary
            kbButton.Text = opts.def.Name
            kbButton.TextColor3 = Colors.TextPrimary
            kbButton.TextSize = self.textsize
            kbButton.Font = Enum.Font.Gotham
            kbButton.Parent = kbFrame
            
            local kbCorner = Instance.new("UICorner")
            kbCorner.CornerRadius = UDim.new(0, 10)
            kbCorner.Parent = kbButton
            
            AnimateHover(kbButton, Colors.HoverPrimary, Colors.Secondary)
            
            local binding = false
            local currentKey = opts.def
            kbButton.MouseButton1Click:Connect(function()
                binding = true
                kbButton.Text = "..."
            end)
            
            Services.UserInputService.InputBegan:Connect(function(input, gp)
                if not gp and binding and input.KeyCode ~= Enum.KeyCode.Unknown then
                    binding = false
                    currentKey = input.KeyCode
                    kbButton.Text = currentKey.Name
                    if opts.callback then opts.callback(currentKey) end
                end
            end)
        end
        
        -- Button
        function section:button(opts)
            local buttonFrame = Instance.new("Frame")
            buttonFrame.Size = UDim2.new(1, 0, 0, 30)
            buttonFrame.BackgroundTransparency = 1
            buttonFrame.Parent = section.content
            
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(1, 0, 1, 0)
            button.BackgroundColor3 = Colors.Primary
            button.Text = opts.name or "Button"
            button.TextColor3 = Colors.TextPrimary
            button.TextSize = self.textsize
            button.Font = Enum.Font.GothamMedium
            button.AutoButtonColor = false
            button.Parent = buttonFrame
            
            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 10)
            btnCorner.Parent = button
            
            AnimateHover(button, Colors.HoverPrimary, Colors.Primary)
            
            button.MouseButton1Click:Connect(function()
                if opts.callback then opts.callback() end
            end)
        end
        
        -- Configloader
        function section:configloader(opts)
            local folder = opts.folder or "VittelConfigs"
            if not isfolder(folder) then makefolder(folder) end
            
            local cfgFrame = Instance.new("Frame")
            cfgFrame.Size = UDim2.new(1, 0, 0, 100)
            cfgFrame.BackgroundTransparency = 1
            cfgFrame.Parent = section.content
            
            local cfgName = Instance.new("TextBox")
            cfgName.Size = UDim2.new(1, 0, 0, 30)
            cfgName.BackgroundColor3 = Colors.Secondary
            cfgName.Text = "Config Name"
            cfgName.TextColor3 = Colors.TextPrimary
            cfgName.TextSize = self.textsize
            cfgName.Font = Enum.Font.Gotham
            cfgName.Parent = cfgFrame
            
            local nameCorner = Instance.new("UICorner")
            nameCorner.CornerRadius = UDim.new(0, 10)
            nameCorner.Parent = cfgName
            
            local saveBtn = Instance.new("TextButton")
            saveBtn.Size = UDim2.new(0.5, 0, 0, 30)
            saveBtn.Position = UDim2.new(0, 0, 0, 40)
            saveBtn.BackgroundColor3 = Colors.Success
            saveBtn.Text = "Save"
            saveBtn.TextColor3 = Colors.TextPrimary
            saveBtn.TextSize = self.textsize
            saveBtn.Font = Enum.Font.GothamMedium
            saveBtn.Parent = cfgFrame
            
            local saveCorner = Instance.new("UICorner")
            saveCorner.CornerRadius = UDim.new(0, 10)
            saveCorner.Parent = saveBtn
            
            AnimateHover(saveBtn, Colors.HoverPrimary, Colors.Success)
            
            local loadBtn = Instance.new("TextButton")
            loadBtn.Size = UDim2.new(0.5, 0, 0, 30)
            loadBtn.Position = UDim2.new(0.5, 0, 0, 40)
            loadBtn.BackgroundColor3 = Colors.Primary
            loadBtn.Text = "Load"
            loadBtn.TextColor3 = Colors.TextPrimary
            loadBtn.TextSize = self.textsize
            loadBtn.Font = Enum.Font.GothamMedium
            loadBtn.Parent = cfgFrame
            
            local loadCorner = Instance.new("UICorner")
            loadCorner.CornerRadius = UDim.new(0, 10)
            loadCorner.Parent = loadBtn
            
            AnimateHover(loadBtn, Colors.HoverPrimary, Colors.Primary)
            
            -- Assume State.Configs is a table of current config values
            saveBtn.MouseButton1Click:Connect(function()
                local cfgJson = Services.HttpService:JSONEncode(State.Configs)
                writefile(folder .. "/" .. cfgName.Text .. ".json", cfgJson)
            end)
            
            loadBtn.MouseButton1Click:Connect(function()
                if isfile(folder .. "/" .. cfgName.Text .. ".json") then
                    local cfgJson = readfile(folder .. "/" .. cfgName.Text .. ".json")
                    State.Configs = Services.HttpService:JSONDecode(cfgJson)
                    -- Apply configs
                end
            end)
        end
        
        return section
    end
    
    return page
end

function Library:CreateParticleContainer()
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.ZIndex = 105
    container.Parent = self.screenGui
    
    self.particleContainer = container
end

function Library:CreateParticle()
    if State.IsDestroyed then return end
    
    local size = math.random(8, 24)
    local particle = Instance.new("Frame")
    particle.Size = UDim2.new(0, size, 0, size)
    particle.Position = UDim2.new(math.random(), 0, 1.2, 0)
    particle.BackgroundColor3 = Colors.NeonWhite
    particle.BackgroundTransparency = math.random(60, 85) / 100
    particle.BorderSizePixel = 0
    particle.Parent = self.particleContainer
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = particle
    
    local particleData = {
        frame = particle,
        vx = (math.random() - 0.5) * 0.004,
        vy = -math.random(20, 50) / 10000,
        created = tick(),
        rotation = 0,
        rotationSpeed = (math.random() - 0.5) * 2,
        pulsePhase = math.random() * math.pi * 2,
        originalTransparency = particle.BackgroundTransparency,
        lifetime = math.random(30, 60),
        originalSize = size,
        wobblePhase = math.random() * math.pi * 2,
        repelForce = {x = 0, y = 0},
        mass = size / 10
    }
    
    table.insert(State.Particles, particleData)
end

function Library:UpdateParticles()
    if State.IsDestroyed then return end
    
    local screenSize = self.screenGui.AbsoluteSize
    local mouseScreenX = State.MousePosition.X / screenSize.X
    local mouseScreenY = State.MousePosition.Y / screenSize.Y
    
    for i = #State.Particles, 1, -1 do
        local p = State.Particles[i]
        if p and p.frame then
            local currentPos = p.frame.Position
            local age = tick() - p.created
            
            if currentPos.Y.Scale < -0.3 or age > p.lifetime then
                p.frame:Destroy()
                table.remove(State.Particles, i)
            else
                local distanceToMouse = math.sqrt(
                    (currentPos.X.Scale - mouseScreenX)^2 +
                    (currentPos.Y.Scale - mouseScreenY)^2
                )
                
                local repelStrength = 0.08
                local repelRadius = 0.15
                local repelForceX = 0
                local repelForceY = 0
                
                if distanceToMouse < repelRadius and distanceToMouse > 0 then
                    local repelPower = (repelRadius - distanceToMouse) / repelRadius * repelStrength / p.mass
                    local directionX = (currentPos.X.Scale - mouseScreenX) / distanceToMouse
                    local directionY = (currentPos.Y.Scale - mouseScreenY) / distanceToMouse
                    repelForceX = directionX * repelPower
                    repelForceY = directionY * repelPower
                end
                
                p.repelForce.x = p.repelForce.x * 0.85 + repelForceX * 0.15
                p.repelForce.y = p.repelForce.y * 0.85 + repelForceY * 0.15
                
                local newX = currentPos.X.Scale + p.vx + p.repelForce.x
                local newY = currentPos.Y.Scale + p.vy + p.repelForce.y
                
                if newX <= -0.2 then newX = 1.2 elseif newX >= 1.2 then newX = -0.2 end
                
                local wobbleTime = tick() * 1.5 + p.wobblePhase
                newX = newX + math.sin(wobbleTime) * 0.002
                newY = newY + math.cos(wobbleTime * 0.7) * 0.001
                
                p.rotation = p.rotation + p.rotationSpeed
                p.frame.Rotation = p.rotation
                
                local breathe = math.sin(tick() * 2.5 + p.pulsePhase) * 0.1 + 1
                local currentSize = p.originalSize * breathe
                p.frame.Size = UDim2.new(0, currentSize, 0, currentSize)
                
                local transparencyPulse = math.sin(tick() * 3 + p.pulsePhase) * 0.1
                p.frame.BackgroundTransparency = math.max(0.5, math.min(0.95, p.originalTransparency + transparencyPulse))
                
                p.vx = p.vx * 0.995
                p.vy = p.vy * 0.998
                
                p.frame.Position = UDim2.new(newX, 0, newY, 0)
            end
        else
            table.remove(State.Particles, i)
        end
    end
end

function Library:StartParticleLoop()
    task.spawn(function()
        while not State.IsDestroyed do
            if #State.Particles < Config.ParticleCount then
                self:CreateParticle()
            end
            task.wait(math.random(400, 1200) / 1000)
        end
    end)
    
    Services.RunService.RenderStepped:Connect(function()
        self:UpdateParticles()
    end)
end

function Library:initialize()
    -- Any init code
end

return Library
