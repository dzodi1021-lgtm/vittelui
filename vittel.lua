-- ========================================
-- SERVICES & INITIALIZATION
-- ========================================
local Services = {
    Players = game:GetService("Players"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    HttpService = game:GetService("HttpService"),
    RbxAnalyticsService = game:GetService("RbxAnalyticsService"),
    DataStoreService = game:GetService("DataStoreService")  -- For config saving if needed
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
    MaxDropdownHeight = 200
}

-- ========================================
-- COLOR SCHEME (Inspired by key system)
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
    CurrentWindowId = 0
}

-- ========================================
-- UI LIBRARY CLASS
-- ========================================
local Library = {}
Library.__index = Library

function Library:new(options)
    local self = setmetatable({}, Library)
    
    self.name = options.name or "Custom UI"
    self.accent = options.accent or Colors.Accent
    self.textsize = options.textsize or 13
    
    self:CreateMainGUI()
    self:CreateParticleSystem()
    self:StartAnimations()
    
    self.pages = {}
    self.uibind = Enum.KeyCode.End
    self.visible = true
    
    return self
end

function Library:CreateMainGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CustomUILibrary"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 1000
    screenGui.Parent = PlayerGui
    
    local backdrop = Instance.new("Frame")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.1
    backdrop.BorderSizePixel = 0
    backdrop.ZIndex = 1000
    backdrop.Parent = screenGui
    
    local container = Instance.new("Frame")
    container.Name = "MainContainer"
    container.Size = UDim2.new(0, 600, 0, 400)
    container.Position = UDim2.new(0.5, -300, 0.5, -200)
    container.BackgroundColor3 = Colors.Background
    container.BorderSizePixel = 0
    container.ZIndex = 1010
    container.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = container
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.3
    stroke.Parent = container
    
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = Colors.Primary
    titleBar.BorderSizePixel = 0
    titleBar.ZIndex = 1020
    titleBar.Parent = container
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 20)
    titleCorner.Parent = titleBar
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -40, 1, 0)
    titleLabel.Position = UDim2.new(0, 20, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = self.name
    titleLabel.TextColor3 = Colors.TextPrimary
    titleLabel.TextSize = 18
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleBar
    
    local tabContainer = Instance.new("ScrollingFrame")
    tabContainer.Size = UDim2.new(1, 0, 0, 40)
    tabContainer.Position = UDim2.new(0, 0, 0, 40)
    tabContainer.BackgroundTransparency = 1
    tabContainer.BorderSizePixel = 0
    tabContainer.ScrollBarThickness = 0
    tabContainer.ScrollingDirection = Enum.ScrollingDirection.X
    tabContainer.CanvasSize = UDim2.new(0, 0, 1, 0)
    tabContainer.ZIndex = 1020
    tabContainer.Parent = container
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 10)
    tabLayout.Parent = tabContainer
    
    local pageContainer = Instance.new("Frame")
    pageContainer.Size = UDim2.new(1, 0, 1, -80)
    pageContainer.Position = UDim2.new(0, 0, 0, 80)
    pageContainer.BackgroundTransparency = 1
    pageContainer.ZIndex = 1015
    pageContainer.Parent = container
    
    self.screenGui = screenGui
    self.container = container
    self.tabContainer = tabContainer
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
    tabButton.ZIndex = 1025
    tabButton.Parent = self.tabContainer
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 10)
    tabCorner.Parent = tabButton
    
    local pageFrame = Instance.new("Frame")
    pageFrame.Size = UDim2.new(1, 0, 1, 0)
    pageFrame.BackgroundTransparency = 1
    pageFrame.Visible = false
    pageFrame.ZIndex = 1015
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
    
    self.tabContainer.CanvasSize = UDim2.new(0, (#self.pages * 110), 1, 0)
    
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
        secFrame.ZIndex = 1020
        secFrame.Parent = pageFrame
        
        local secCorner = Instance.new("UICorner")
        secCorner.CornerRadius = UDim.new(0, 12)
        secCorner.Parent = secFrame
        
        local secStroke = Instance.new("UIStroke")
        secStroke.Color = Colors.Border
        secStroke.Thickness = 1
        secStroke.Transparency = 0.3
        secStroke.Parent = secFrame
        
        local secTitle = Instance.new("TextLabel")
        secTitle.Size = UDim2.new(1, 0, 0, 30)
        secTitle.BackgroundTransparency = 1
        secTitle.Text = section.name
        secTitle.TextColor3 = Colors.TextPrimary
        secTitle.TextSize = 16
        secTitle.Font = Enum.Font.GothamBold
        secTitle.TextXAlignment = Enum.TextXAlignment.Left
        secTitle.TextWrapped = true
        secTitle.ZIndex = 1025
        secTitle.Parent = secFrame
        
        local contentFrame = Instance.new("ScrollingFrame")
        contentFrame.Size = UDim2.new(1, 0, 1, -30)
        contentFrame.Position = UDim2.new(0, 0, 0, 30)
        contentFrame.BackgroundTransparency = 1
        contentFrame.BorderSizePixel = 0
        contentFrame.ScrollBarThickness = 4
        contentFrame.ScrollBarImageColor3 = Colors.Border
        contentFrame.ZIndex = 1020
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
        
        -- Elements methods
        function section:toggle(opts)
            local toggle = Instance.new("Frame")
            toggle.Size = UDim2.new(1, 0, 0, 30)
            toggle.BackgroundTransparency = 1
            toggle.Parent = section.content
            
            local toggleBtn = Instance.new("TextButton")
            toggleBtn.Size = UDim2.new(0, 30, 0, 20)
            toggleBtn.BackgroundColor3 = opts.def and self.accent or Colors.Secondary
            toggleBtn.BorderSizePixel = 0
            toggleBtn.ZIndex = 1030
            toggleBtn.Parent = toggle
            
            local toggleCorner = Instance.new("UICorner")
            toggleCorner.CornerRadius = UDim.new(0, 10)
            toggleCorner.Parent = toggleBtn
            
            local toggleLabel = Instance.new("TextLabel")
            toggleLabel.Size = UDim2.new(1, -40, 1, 0)
            toggleLabel.Position = UDim2.new(0, 40, 0, 0)
            toggleLabel.BackgroundTransparency = 1
            toggleLabel.Text = opts.name
            toggleLabel.TextColor3 = Colors.TextPrimary
            toggleLabel.TextSize = self.textsize
            toggleLabel.Font = Enum.Font.Gotham
            toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
            toggleLabel.Parent = toggle
            
            local state = opts.def
            toggleBtn.MouseButton1Click:Connect(function()
                state = not state
                Services.TweenService:Create(toggleBtn, TweenInfo.new(Config.AnimationSpeed), {
                    BackgroundColor3 = state and self.accent or Colors.Secondary
                }):Play()
                if opts.callback then opts.callback(state) end
            end)
        end
        
        function section:slider(opts)
            local slider = Instance.new("Frame")
            slider.Size = UDim2.new(1, 0, 0, 50)
            slider.BackgroundTransparency = 1
            slider.Parent = section.content
            
            local sliderLabel = Instance.new("TextLabel")
            sliderLabel.Size = UDim2.new(1, 0, 0, 20)
            sliderLabel.BackgroundTransparency = 1
            sliderLabel.Text = opts.name
            sliderLabel.TextColor3 = Colors.TextPrimary
            sliderLabel.TextSize = self.textsize
            sliderLabel.Font = Enum.Font.Gotham
            sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
            sliderLabel.Parent = slider
            
            local sliderBar = Instance.new("Frame")
            sliderBar.Size = UDim2.new(1, 0, 0, 10)
            sliderBar.Position = UDim2.new(0, 0, 0, 25)
            sliderBar.BackgroundColor3 = Colors.Secondary
            sliderBar.BorderSizePixel = 0
            sliderBar.Parent = slider
            
            local barCorner = Instance.new("UICorner")
            barCorner.CornerRadius = UDim.new(1, 0)
            barCorner.Parent = sliderBar
            
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new((opts.def - opts.min) / (opts.max - opts.min), 0, 1, 0)
            fill.BackgroundColor3 = self.accent
            fill.BorderSizePixel = 0
            fill.Parent = sliderBar
            
            local fillCorner = Instance.new("UICorner")
            fillCorner.CornerRadius = UDim.new(1, 0)
            fillCorner.Parent = fill
            
            local valueLabel = Instance.new("TextLabel")
            valueLabel.Size = UDim2.new(0, 50, 0, 20)
            valueLabel.Position = UDim2.new(1, -50, 0, 0)
            valueLabel.BackgroundTransparency = 1
            valueLabel.Text = tostring(opts.def)
            valueLabel.TextColor3 = Colors.TextPrimary
            valueLabel.TextSize = self.textsize
            valueLabel.Parent = slider
            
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
            Services.UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local relativeX = math.clamp((input.Position.X - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
                    local value = opts.min + (opts.max - opts.min) * relativeX
                    value = math.floor(value / (opts.rounding or 1) + 0.5) * (opts.rounding or 1)
                    fill.Size = UDim2.new(relativeX, 0, 1, 0)
                    valueLabel.Text = tostring(value)
                    if opts.callback then opts.callback(value) end
                end
            end)
        end
        
        function section:dropdown(opts)
            local dropdown = Instance.new("Frame")
            dropdown.Size = UDim2.new(1, 0, 0, 30)
            dropdown.BackgroundTransparency = 1
            dropdown.Parent = section.content
            
            local dropButton = Instance.new("TextButton")
            dropButton.Size = UDim2.new(1, 0, 1, 0)
            dropButton.BackgroundColor3 = Colors.Secondary
            dropButton.BorderSizePixel = 0
            dropButton.Text = opts.name .. ": " .. opts.def
            dropButton.TextColor3 = Colors.TextPrimary
            dropButton.TextSize = self.textsize
            dropButton.Font = Enum.Font.Gotham
            dropButton.TextXAlignment = Enum.TextXAlignment.Left
            dropButton.Parent = dropdown
            
            local dropCorner = Instance.new("UICorner")
            dropCorner.CornerRadius = UDim.new(0, 10)
            dropCorner.Parent = dropButton
            
            local dropList = Instance.new("ScrollingFrame")
            dropList.Size = UDim2.new(1, 0, 0, Config.MaxDropdownHeight)
            dropList.Position = UDim2.new(0, 0, 1, 5)
            dropList.BackgroundColor3 = Colors.Surface
            dropList.BorderSizePixel = 0
            dropList.ScrollBarThickness = 4
            dropList.Visible = false
            dropList.ZIndex = 1050
            dropList.Parent = dropdown
            
            local listCorner = Instance.new("UICorner")
            listCorner.CornerRadius = UDim.new(0, 10)
            listCorner.Parent = dropList
            
            local listLayout = Instance.new("UIListLayout")
            listLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listLayout.Padding = UDim.new(0, 5)
            listLayout.Parent = dropList
            
            local selected = opts.def
            for _, option in ipairs(opts.options) do
                local optBtn = Instance.new("TextButton")
                optBtn.Size = UDim2.new(1, 0, 0, 25)
                optBtn.BackgroundColor3 = Colors.Primary
                optBtn.BorderSizePixel = 0
                optBtn.Text = option
                optBtn.TextColor3 = Colors.TextPrimary
                optBtn.TextSize = self.textsize
                optBtn.Font = Enum.Font.Gotham
                optBtn.Parent = dropList
                
                local optCorner = Instance.new("UICorner")
                optCorner.CornerRadius = UDim.new(0, 8)
                optCorner.Parent = optBtn
                
                optBtn.MouseButton1Click:Connect(function()
                    selected = option
                    dropButton.Text = opts.name .. ": " .. selected
                    dropList.Visible = false
                    if opts.callback then opts.callback(selected) end
                end)
            end
            
            dropList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
            
            dropButton.MouseButton1Click:Connect(function()
                dropList.Visible = not dropList.Visible
            end)
        end
        
        function section:colorpicker(opts)
            local cp = Instance.new("Frame")
            cp.Size = UDim2.new(1, 0, 0, 30)
            cp.BackgroundTransparency = 1
            cp.Parent = section.content
            
            local cpLabel = Instance.new("TextLabel")
            cpLabel.Size = UDim2.new(1, -40, 1, 0)
            cpLabel.BackgroundTransparency = 1
            cpLabel.Text = opts.name
            cpLabel.TextColor3 = Colors.TextPrimary
            cpLabel.TextSize = self.textsize
            cpLabel.Font = Enum.Font.Gotham
            cpLabel.TextXAlignment = Enum.TextXAlignment.Left
            cpLabel.Parent = cp
            
            local colorSwatch = Instance.new("Frame")
            colorSwatch.Size = UDim2.new(0, 30, 0, 20)
            colorSwatch.Position = UDim2.new(1, -30, 0.5, -10)
            colorSwatch.BackgroundColor3 = opts.def
            colorSwatch.BorderSizePixel = 0
            colorSwatch.Parent = cp
            
            local swatchCorner = Instance.new("UICorner")
            swatchCorner.CornerRadius = UDim.new(0, 5)
            swatchCorner.Parent = colorSwatch
            
            local pickerFrame = Instance.new("Frame")
            pickerFrame.Size = UDim2.new(0, 200, 0, 150)
            pickerFrame.Position = UDim2.new(1, 5, 0, 0)
            pickerFrame.BackgroundColor3 = Colors.Surface
            pickerFrame.BorderSizePixel = 0
            pickerFrame.Visible = false
            pickerFrame.ZIndex = 1050
            pickerFrame.Parent = cp
            
            local pickerCorner = Instance.new("UICorner")
            pickerCorner.CornerRadius = UDim.new(0, 10)
            pickerCorner.Parent = pickerFrame
            
            -- Simple color picker implementation (HSV based)
            local hueBar = Instance.new("Frame")
            hueBar.Size = UDim2.new(0.1, 0, 1, 0)
            hueBar.Position = UDim2.new(0.85, 5, 0, 5)
            hueBar.BackgroundColor3 = Color3.new(1,1,1)
            hueBar.Parent = pickerFrame
            
            local hueGradient = Instance.new("UIGradient")
            hueGradient.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
                ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255,255,0)),
                ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0,255,0)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0,255,255)),
                ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0,0,255)),
                ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255,0,255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255,0,0))
            }
            hueGradient.Rotation = 90
            hueGradient.Parent = hueBar
            
            local satVal = Instance.new("Frame")
            satVal.Size = UDim2.new(0.8, -10, 1, -10)
            satVal.Position = UDim2.new(0, 5, 0, 5)
            satVal.BackgroundColor3 = Color3.new(1,0,0)
            satVal.Parent = pickerFrame
            
            local svGradient = Instance.new("UIGradient")
            svGradient.Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(0,0,0))
            svGradient.Rotation = 90
            svGradient.Parent = satVal
            
            local svOverlay = Instance.new("Frame")
            svOverlay.Size = UDim2.new(1, 0, 1, 0)
            svOverlay.BackgroundColor3 = Color3.new(0,0,0)
            svOverlay.BackgroundTransparency = 0.5
            svOverlay.Parent = satVal
            
            -- More picker logic would go here, but for brevity, assume basic callback on click
            local currentColor = opts.def
            satVal.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    -- Update color logic
                    currentColor = Color3.new(math.random(), math.random(), math.random())  -- Placeholder
                    colorSwatch.BackgroundColor3 = currentColor
                    if opts.callback then opts.callback(currentColor) end
                end
            end)
            
            colorSwatch.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    pickerFrame.Visible = not pickerFrame.Visible
                end
            end)
        end
        
        function section:keybind(opts)
            local kb = Instance.new("Frame")
            kb.Size = UDim2.new(1, 0, 0, 30)
            kb.BackgroundTransparency = 1
            kb.Parent = section.content
            
            local kbLabel = Instance.new("TextLabel")
            kbLabel.Size = UDim2.new(1, -100, 1, 0)
            kbLabel.BackgroundTransparency = 1
            kbLabel.Text = opts.name
            kbLabel.TextColor3 = Colors.TextPrimary
            kbLabel.TextSize = self.textsize
            kbLabel.Font = Enum.Font.Gotham
            kbLabel.TextXAlignment = Enum.TextXAlignment.Left
            kbLabel.Parent = kb
            
            local kbButton = Instance.new("TextButton")
            kbButton.Size = UDim2.new(0, 80, 1, 0)
            kbButton.Position = UDim2.new(1, -80, 0, 0)
            kbButton.BackgroundColor3 = Colors.Secondary
            kbButton.BorderSizePixel = 0
            kbButton.Text = opts.def.Name
            kbButton.TextColor3 = Colors.TextPrimary
            kbButton.TextSize = self.textsize
            kbButton.Font = Enum.Font.Gotham
            kbButton.Parent = kb
            
            local kbCorner = Instance.new("UICorner")
            kbCorner.CornerRadius = UDim.new(0, 10)
            kbCorner.Parent = kbButton
            
            local binding = false
            kbButton.MouseButton1Click:Connect(function()
                binding = true
                kbButton.Text = "..."
            end)
            
            Services.UserInputService.InputBegan:Connect(function(input)
                if binding and input.KeyCode ~= Enum.KeyCode.Unknown then
                    binding = false
                    kbButton.Text = input.KeyCode.Name
                    if opts.callback then opts.callback(input.KeyCode) end
                end
            end)
        end
        
        function section:button(opts)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 30)
            btn.BackgroundColor3 = Colors.Primary
            btn.BorderSizePixel = 0
            btn.Text = opts.name
            btn.TextColor3 = Colors.TextPrimary
            btn.TextSize = self.textsize
            btn.Font = Enum.Font.GothamMedium
            btn.AutoButtonColor = false
            btn.Parent = section.content
            
            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 10)
            btnCorner.Parent = btn
            
            btn.MouseButton1Click:Connect(function()
                if opts.callback then opts.callback() end
            end)
            
            btn.MouseEnter:Connect(function()
                Services.TweenService:Create(btn, TweenInfo.new(Config.AnimationSpeed), {
                    BackgroundColor3 = Colors.HoverPrimary
                }):Play()
            end)
            
            btn.MouseLeave:Connect(function()
                Services.TweenService:Create(btn, TweenInfo.new(Config.AnimationSpeed), {
                    BackgroundColor3 = Colors.Primary
                }):Play()
            end)
        end
        
        function section:configloader(opts)
            -- Simple config system using files or DataStore
            local folder = opts.folder or "Configs"
            if not isfolder(folder) then makefolder(folder) end
            
            local cfgFrame = Instance.new("Frame")
            cfgFrame.Size = UDim2.new(1, 0, 0, 100)
            cfgFrame.BackgroundTransparency = 1
            cfgFrame.Parent = section.content
            
            -- Add save/load buttons, list of configs, etc.
            -- For brevity, implement basic save/load
            local saveBtn = Instance.new("TextButton")
            saveBtn.Size = UDim2.new(0.5, 0, 0, 30)
            saveBtn.BackgroundColor3 = Colors.Success
            saveBtn.Text = "Save Config"
            saveBtn.Parent = cfgFrame
            
            local loadBtn = Instance.new("TextButton")
            loadBtn.Size = UDim2.new(0.5, 0, 0, 30)
            loadBtn.Position = UDim2.new(0.5, 0, 0, 0)
            loadBtn.BackgroundColor3 = Colors.Primary
            loadBtn.Text = "Load Config"
            loadBtn.Parent = cfgFrame
            
            -- Logic for save/load would go here using writefile/readfile
        end
        
        return section
    end
    
    return page
end

function Library:initialize()
    Services.UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == self.uibind then
            self.visible = not self.visible
            self.screenGui.Enabled = self.visible
        end
    end)
end

-- Particle system similar to key system
function Library:CreateParticleSystem()
    local particleContainer = Instance.new("Frame")
    particleContainer.Size = UDim2.new(1, 0, 1, 0)
    particleContainer.BackgroundTransparency = 1
    particleContainer.ZIndex = 1005
    particleContainer.Parent = self.screenGui
    
    self.particleContainer = particleContainer
end

function Library:CreateParticle()
    -- Similar particle creation as in key system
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
    
    -- Add glow, highlight, etc. similar to key system
    
    table.insert(State.Particles, {frame = particle, vy = -math.random(20, 50)/10000, /* more props */ })
end

function Library:StartAnimations()
    -- Particle update loop
    -- Border glow rotations
    -- Etc.
end

return Library
