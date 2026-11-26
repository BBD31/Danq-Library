--[[
 ______   _______  _        _______         _       _________ ______   _______  _______  _______
(  __  \ (  ___  )( (    /|(  ___  )       ( \      \__   __/(  ___ \ (  ____ )(  ___  )(  ____ )|\     /|
| (  \  )| (   ) ||  \  ( || (   ) |       | (         ) (   | (   ) )| (    )|| (   ) || (    )|( \   / )
| |   ) || (___) ||   \ | || |   | | _____ | |         | |   | (__/ / | (____)|| (___) || (____)| \ (_) /
| |   | ||  ___  || (\ \) || |   | |(_____)| |         | |   |  __ (  |     __)|  ___  ||     __)  \   /
| |   ) || (   ) || | \   || | /\| |       | |         | |   | (  \ \ | (\ (   | (   ) || (\ (      ) (
| (__/  )| )   ( || )  \  || (_\ \ |       | (____/\___) (___| )___) )| ) \ \__| )   ( || ) \ \__   | |
(______/ |/     \||/    )_)(____\/_)       (_______/\_______/|/ \___/ |/   \__/|/     \||/   \__/   \_/

Library written in Lua(u) for GUI development
Released in 28.12.25 by BBD31 (GitHub) or qwayrr
------------------------------
1 update 26.11.25: add divider, element:Set(state)/element:Get(), changable tabs side and fixed text
------------------------------
]] --

local Library = {}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

Library.IsBinding = false

Library.Themes = {
	Dark = {
		MainBg = Color3.fromRGB(25, 25, 30),
		TopBar = Color3.fromRGB(45, 85, 135),
		TabBar = Color3.fromRGB(30, 30, 35),
		TabInactive = Color3.fromRGB(40, 75, 120),
		TabActive = Color3.fromRGB(55, 95, 145),
		ElementBg = Color3.fromRGB(35, 35, 42),
		Border = Color3.fromRGB(50, 50, 60),
		Accent = Color3.fromRGB(45, 85, 135),
		AccentHover = Color3.fromRGB(55, 105, 165),
		Text = Color3.fromRGB(240, 240, 240),
		TextDim = Color3.fromRGB(180, 180, 180),
		ToggleOn = Color3.fromRGB(106, 178, 255),
		ToggleOff = Color3.fromRGB(41, 76, 112)
	},
	Light = {
		MainBg = Color3.fromRGB(240, 240, 245),
		TopBar = Color3.fromRGB(100, 140, 200),
		TabBar = Color3.fromRGB(220, 220, 230),
		TabInactive = Color3.fromRGB(153, 153, 170),
		TabActive = Color3.fromRGB(100, 140, 200),
		ElementBg = Color3.fromRGB(250, 250, 255),
		Border = Color3.fromRGB(200, 200, 210),
		Accent = Color3.fromRGB(100, 140, 200),
		AccentHover = Color3.fromRGB(120, 160, 220),
		Text = Color3.fromRGB(20, 20, 20),
		TextDim = Color3.fromRGB(100, 100, 100),
		ToggleOn = Color3.fromRGB(76, 166, 255),
		ToggleOff = Color3.fromRGB(66, 66, 66)
	},
	Purple = {
		MainBg = Color3.fromRGB(25, 20, 30),
		TopBar = Color3.fromRGB(100, 60, 140),
		TabBar = Color3.fromRGB(30, 25, 35),
		TabInactive = Color3.fromRGB(80, 50, 110),
		TabActive = Color3.fromRGB(110, 70, 150),
		ElementBg = Color3.fromRGB(35, 30, 42),
		Border = Color3.fromRGB(60, 50, 70),
		Accent = Color3.fromRGB(100, 60, 140),
		AccentHover = Color3.fromRGB(120, 80, 160),
		Text = Color3.fromRGB(240, 240, 240),
		TextDim = Color3.fromRGB(180, 180, 180),
		ToggleOn = Color3.fromRGB(191, 127, 255),
		ToggleOff = Color3.fromRGB(64, 43, 86)
	}
}

Library.CurrentTheme = Library.Themes.Dark
Library.ThemedObjects = {}

local function CreateInstance(ClassName, Properties)
	local Object = Instance.new(ClassName)

	for Property, Value in pairs(Properties) do
		Object[Property] = Value

		if typeof(Value) == "Color3" then
			for ThemeKey, ThemeColor in pairs(Library.CurrentTheme) do
				if Value == ThemeColor then
					table.insert(
						Library.ThemedObjects,
						{
							Instance = Object,
							Property = Property,
							ThemeKey = ThemeKey
						}
					)
					break
				end
			end
		end
	end

	return Object
end

function Library:SetTheme(ThemeName)
	local Theme = Library.Themes[ThemeName]
	if not Theme then
		return
	end

	Library.CurrentTheme = Theme

	for _, ThemeObject in ipairs(Library.ThemedObjects) do
		if ThemeObject.Instance and ThemeObject.Instance.Parent and ThemeObject.Property then
			TweenService:Create(
				ThemeObject.Instance,
				TweenInfo.new(0.3, Enum.EasingStyle.Quad),
				{[ThemeObject.Property] = Theme[ThemeObject.ThemeKey]}
			):Play()
		end
	end
end

function Library:Window(Config)
	local Title = Config.Title
	local Size = Config.Size or UDim2.new(0, 300, 0, 200)
	local ToggleKey = Config.ToggleGuiVisiblity or Enum.KeyCode.RightShift
	local Theme = Library.CurrentTheme
	local ToggleConnection
	local IsLeft = string.lower(Config.TabPosition or "Top") == "left"
	local SidebarWidth = Config.TabWidth or 110
	local TabHolderSize, ContentSize, ContentPos

	local function ComputeLayout()
		TabHolderSize = IsLeft and UDim2.new(0, SidebarWidth, 1, -28) or UDim2.new(1, 0, 0, 26)
		ContentSize = IsLeft and UDim2.new(1, -SidebarWidth, 1, -28) or UDim2.new(1, 0, 1, -54)
		ContentPos = IsLeft and UDim2.new(0, SidebarWidth, 0, 28) or UDim2.new(0, 0, 0, 54)
	end

	ComputeLayout()

	local Gui =
		CreateInstance(
			"ScreenGui",
			{
				Name = "Danq Library",
				Parent = game.CoreGui or LocalPlayer:FindFirstChild("PlayerGui"),
				ResetOnSpawn = false,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			}
		)

	local Main =
		CreateInstance(
			"Frame",
			{
				Name = "Main",
				Parent = Gui,
				Active = true,
				BackgroundColor3 = Theme.MainBg,
				BorderSizePixel = 1,
				BorderColor3 = Theme.TopBar,
				Position = UDim2.new(0.3, 0, 0.3, 0),
				Size = Size,
				ClipsDescendants = false,
				BackgroundTransparency = 0,
				Visible = true
			}
		)

	local SavedSize = Size
	local Minimized = false

	function Library:ToggleGui()
		if Main.Visible then
			local T =
				TweenService:Create(
					Main,
					TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
					{
						Size = UDim2.new(0, 0, 0, 0)
					}
				)
			T:Play()
			T.Completed:Wait()
			Main.Visible = false
		else
			Main.Visible = true
			Main.Size = UDim2.new(0, 0, 0, 0)
			TweenService:Create(
				Main,
				TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{
					Size = SavedSize
				}
			):Play()
		end
	end

	local function BindToggleKey()
		if ToggleConnection then
			ToggleConnection:Disconnect()
		end

		ToggleConnection =
			UserInputService.InputBegan:Connect(
				function(Input, Gp)
					if Gp or Library.IsBinding then
						return
					end
					if Input.KeyCode == ToggleKey then
						Library:ToggleGui()
					end
				end
			)
	end

	BindToggleKey()

	function Library:SetToggleKey(NewKey)
		ToggleKey = NewKey
		BindToggleKey()
	end

	Gui.Destroying:Connect(
		function()
			if ToggleConnection then
				ToggleConnection:Disconnect()
			end
		end
	)

	TweenService:Create(
		Main,
		TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Size = Size
		}
	):Play()

	CreateInstance("UICorner", {Parent = Main, CornerRadius = UDim.new(0, 2)})

	local BGEnabled = Config.CustomBackGround == true
	local BGImageId = Config.BackGroundId or ""

	local BGImage =
		CreateInstance(
			"ImageLabel",
			{
				Name = "CustomBackground",
				Parent = Main,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ScaleType = Enum.ScaleType.Crop,
				ImageTransparency = Config.BackGroundTransparency or 0.3,
				Image = "",
				Visible = false,
				ZIndex = 0
			}
		)
	CreateInstance("UICorner", {Parent = BGImage, CornerRadius = UDim.new(0, 2)})

	local TopBar =
		CreateInstance(
			"Frame",
			{
				Name = "TopBar",
				Parent = Main,
				BackgroundColor3 = Theme.TopBar,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 28)
			}
		)
	CreateInstance("UICorner", {Parent = TopBar, CornerRadius = UDim.new(0, 2)})

	local MinimizeBtn =
		CreateInstance(
			"TextButton",
			{
				Name = "MinimizeBtn",
				Parent = TopBar,
				Text = "-",
				BackgroundTransparency = 0,
				Font = Enum.Font.Code,
				TextSize = 16,
				TextColor3 = Color3.fromRGB(220, 220, 220),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -52, 0, 6),
				Size = UDim2.new(0, 22, 0, 16)
			}
		)
	CreateInstance("UICorner", {Parent = MinimizeBtn, CornerRadius = UDim.new(0, 2)})

	local CloseBtn =
		CreateInstance(
			"TextButton",
			{
				Name = "CloseBtn",
				Parent = TopBar,
				Text = "×",
				BackgroundTransparency = 0,
				Font = Enum.Font.Code,
				TextSize = 18,
				TextColor3 = Color3.fromRGB(220, 220, 220),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -26, 0, 6),
				Size = UDim2.new(0, 22, 0, 16)
			}
		)
	CreateInstance("UICorner", {Parent = CloseBtn, CornerRadius = UDim.new(0, 2)})

	local TabHolder =
		CreateInstance(
			"Frame",
			{
				Name = "TabHolder",
				Parent = Main,
				BackgroundColor3 = Theme.TabBar,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, 28),
				Size = TabHolderSize
			}
		)

	local ScrollTab =
		CreateInstance(
			"ScrollingFrame",
			{
				Name = "ScrollTab",
				Parent = TabHolder,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				ScrollBarThickness = 0,
				Size = UDim2.new(1, 0, 1, 0),
				AutomaticCanvasSize = IsLeft and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
			}
		)

	local TabList =
		CreateInstance(
			"UIListLayout",
			{
				Parent = ScrollTab,
				FillDirection = IsLeft and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder
			}
		)

	local TabPadding =
		CreateInstance(
			"UIPadding",
			{
				Parent = ScrollTab,
				PaddingLeft = UDim.new(0, IsLeft and 4 or 6),
				PaddingRight = UDim.new(0, IsLeft and 4 or 0),
				PaddingTop = UDim.new(0, IsLeft and 6 or 3)
			}
		)

	local ContentContainer =
		CreateInstance(
			"Frame",
			{
				Name = "ContentContainer",
				Parent = Main,
				BackgroundTransparency = 1,
				Position = ContentPos,
				Size = ContentSize
			}
		)

	local ResizeCorner =
		CreateInstance(
			"Frame",
			{
				Name = "ResizeCorner",
				Parent = Main,
				BackgroundColor3 = Theme.TopBar,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -10, 1, -10),
				Size = UDim2.new(0, 10, 0, 10),
				ZIndex = 10
			}
		)
	CreateInstance("UICorner", {Parent = ResizeCorner, CornerRadius = UDim.new(0, 2)})

	local Arrow =
		CreateInstance(
			"TextLabel",
			{
				Parent = TopBar,
				Text = "▼",
				Font = Enum.Font.Code,
				TextSize = 14,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 8, 0, 0),
				Size = UDim2.new(0, 14, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center
			}
		)

	CreateInstance(
		"TextLabel",
		{
			Parent = TopBar,
			Text = Title,
			Font = Enum.Font.Code,
			TextSize = 14,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 25, 0, 0),
			Size = UDim2.new(1, -77, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center
		}
	)

	MinimizeBtn.MouseButton1Click:Connect(
		function()
			Minimized = not Minimized

			TweenService:Create(
				MinimizeBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Back),
				{
					Rotation = Minimized and 180 or 0
				}
			):Play()

			TweenService:Create(
				Arrow,
				TweenInfo.new(0.25, Enum.EasingStyle.Back),
				{
					Rotation = Minimized and -90 or 0
				}
			):Play()

			if Minimized then
				SavedSize = Main.Size

				TweenService:Create(
					TabHolder,
					TweenInfo.new(0.3, Enum.EasingStyle.Quad),
					{
						Size = IsLeft and UDim2.new(0, SidebarWidth, 0, 0) or UDim2.new(1, 0, 0, 0)
					}
				):Play()

				TweenService:Create(
					ContentContainer,
					TweenInfo.new(0.3, Enum.EasingStyle.Quad),
					{
						Size = IsLeft and UDim2.new(1, -SidebarWidth, 0, 0) or UDim2.new(1, 0, 0, 0)
					}
				):Play()

				TweenService:Create(
					Main,
					TweenInfo.new(0.3, Enum.EasingStyle.Quad),
					{
						Size = UDim2.new(Main.Size.X.Scale, Main.Size.X.Offset, 0, 28)
					}
				):Play()

				task.wait(0.3)
				TabHolder.Visible = false
				ContentContainer.Visible = false
				ResizeCorner.Visible = false
				MinimizeBtn.Text = "+"
			else
				TabHolder.Visible = true
				ContentContainer.Visible = true
				ResizeCorner.Visible = true
				MinimizeBtn.Text = "-"

				TweenService:Create(
					Main,
					TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						Size = SavedSize
					}
				):Play()

				task.wait(0.1)

				TweenService:Create(
					TabHolder,
					TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						Size = TabHolderSize
					}
				):Play()

				TweenService:Create(
					ContentContainer,
					TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						Size = ContentSize
					}
				):Play()
			end
		end
	)

	CloseBtn.MouseButton1Click:Connect(
		function()
			TweenService:Create(
				CloseBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Back),
				{
					Rotation = 90
				}
			):Play()

			TweenService:Create(
				Main,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				{
					Size = UDim2.new(0, 0, 0, 0)
				}
			):Play()

			task.wait(0.3)
			Gui:Destroy()
		end
	)

	MinimizeBtn.MouseEnter:Connect(
		function()
			TweenService:Create(
				MinimizeBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad),
				{
					BackgroundColor3 = Library.CurrentTheme.AccentHover,
					Size = UDim2.new(0, 24, 0, 18)
				}
			):Play()
		end
	)

	MinimizeBtn.MouseLeave:Connect(
		function()
			TweenService:Create(
				MinimizeBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad),
				{
					BackgroundColor3 = Library.CurrentTheme.Accent,
					Size = UDim2.new(0, 22, 0, 16)
				}
			):Play()
		end
	)

	CloseBtn.MouseEnter:Connect(
		function()
			TweenService:Create(
				CloseBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad),
				{
					BackgroundColor3 = Library.CurrentTheme.AccentHover,
					Size = UDim2.new(0, 24, 0, 18)
				}
			):Play()
		end
	)

	CloseBtn.MouseLeave:Connect(
		function()
			TweenService:Create(
				CloseBtn,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad),
				{
					BackgroundColor3 = Library.CurrentTheme.Accent,
					Size = UDim2.new(0, 22, 0, 16)
				}
			):Play()
		end
	)

	local Dragging = false
	local DragStart = nil
	local StartPos = nil

	local Resizing = false
	local ResizeStart = nil
	local ResizeStartSize = nil

	TopBar.InputBegan:Connect(
		function(Input)
			if Resizing then
				return
			end
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = true
				DragStart = Input.Position
				StartPos = Main.Position
			end
		end
	)

	TopBar.InputEnded:Connect(
		function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = false
			end
		end
	)

	local ResizeDetector =
		CreateInstance(
			"TextButton",
			{
				Parent = ResizeCorner,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 10, 1, 10),
				Position = UDim2.new(0, -5, 0, -5),
				Text = "",
				ZIndex = 11
			}
		)

	ResizeDetector.InputBegan:Connect(
		function(Input)
			if Dragging then
				return
			end
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Resizing = true
				ResizeStart = Input.Position
				ResizeStartSize = Main.Size
			end
		end
	)

	ResizeDetector.InputEnded:Connect(
		function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Resizing = false
			end
		end
	)

	local WindowChanged =
		UserInputService.InputChanged:Connect(
			function(Input)
				if
					Input.UserInputType ~= Enum.UserInputType.MouseMovement and
					Input.UserInputType ~= Enum.UserInputType.Touch
				then
					return
				end

				if Dragging then
					local Delta = Input.Position - DragStart
					Main.Position =
					UDim2.new(
						StartPos.X.Scale,
						StartPos.X.Offset + Delta.X,
						StartPos.Y.Scale,
						StartPos.Y.Offset + Delta.Y
					)
				end

				if Resizing then
					local Delta = Input.Position - ResizeStart
					local NewWidth = math.max(250, ResizeStartSize.X.Offset + Delta.X)
					local NewHeight = math.max(150, ResizeStartSize.Y.Offset + Delta.Y)
					Main.Size = UDim2.new(0, NewWidth, 0, NewHeight)
					if not Minimized then
						SavedSize = Main.Size
					end
				end
			end
		)

	Gui.Destroying:Connect(
		function()
			WindowChanged:Disconnect()
		end
	)

	local Tabs = {}
	local ActiveTab

	local function SwitchTab(Tab)
		if ActiveTab == Tab then
			return
		end

		if ActiveTab then
			local Previous = ActiveTab

			TweenService:Create(
				Previous.Button,
				TweenInfo.new(0.3, Enum.EasingStyle.Quad),
				{
					BackgroundColor3 = Library.CurrentTheme.TabInactive
				}
			):Play()

			Previous.Content.Visible = false
		end

		ActiveTab = Tab
		Tab.Content.Visible = true

		TweenService:Create(
			Tab.Button,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad),
			{
				BackgroundColor3 = Library.CurrentTheme.TabActive
			}
		):Play()
	end

	Library.NotifyFrame =
		CreateInstance(
			"Frame",
			{
				Parent = Gui,
				Name = "NotifyFrame",
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 220, 0, 0),
				Position = UDim2.new(1, -240, 0, 50)
			}
		)

	CreateInstance(
		"UIListLayout",
		{
			Parent = Library.NotifyFrame,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6)
		}
	)

	function Library:Notify(Info)
		local NotifyTitle = Info.Title or ""
		local Text = Info.Text or ""
		local Duration = Info.Duration or 3

		local Notify =
			CreateInstance(
				"Frame",
				{
					Parent = Library.NotifyFrame,
					BackgroundColor3 = Theme.ElementBg,
					BorderColor3 = Theme.Border,
					BorderSizePixel = 1,
					Size = UDim2.new(0, 220, 0, 50),
					ClipsDescendants = true
				}
			)
		CreateInstance("UICorner", {Parent = Notify, CornerRadius = UDim.new(0, 2)})

		local NotifyClose =
			CreateInstance(
				"TextButton",
				{
					Parent = Notify,
					Text = "×",
					Font = Enum.Font.Code,
					TextSize = 16,
					TextColor3 = Theme.TextDim,
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -20, 0, 4),
					Size = UDim2.new(0, 16, 0, 16)
				}
			)

		NotifyClose.MouseButton1Click:Connect(
			function()
				TweenService:Create(
					Notify,
					TweenInfo.new(0.2, Enum.EasingStyle.Back),
					{
						Size = UDim2.new(0, 0, 0, 0)
					}
				):Play()
				task.wait(0.2)
				Notify:Destroy()
			end
		)

		local NotifyTitleLabel =
			CreateInstance(
				"TextLabel",
				{
					Parent = Notify,
					Text = NotifyTitle:upper(),
					Font = Enum.Font.Code,
					TextSize = 14,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 0,
					Position = UDim2.new(0, 8, 0, 4),
					Size = UDim2.new(1, -32, 0, 18),
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundColor3 = Theme.ElementBg
				}
			)
		CreateInstance("UICorner", {Parent = NotifyTitleLabel, CornerRadius = UDim.new(0, 2)})

		local NotifyText =
			CreateInstance(
				"TextLabel",
				{
					Parent = Notify,
					Text = Text,
					Font = Enum.Font.Code,
					TextSize = 13.5,
					TextColor3 = Theme.TextDim,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 8, 0, 22),
					Size = UDim2.new(1, -16, 0, 18),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left
				}
			)
		CreateInstance("UICorner", {Parent = NotifyText, CornerRadius = UDim.new(0, 2)})

		local TextHeight = NotifyText.TextBounds.Y
		local TotalHeight = math.max(50, TextHeight + 28)
		Notify.Size = UDim2.new(0, 220, 0, TotalHeight)

		task.delay(
			Duration,
			function()
				if Notify.Parent then
					TweenService:Create(
						Notify,
						TweenInfo.new(0.2, Enum.EasingStyle.Back),
						{
							Size = UDim2.new(0, 0, 0, 0)
						}
					):Play()
					task.wait(0.2)
					Notify:Destroy()
				end
			end
		)
	end

	local function ApplyTabPosition(Position)
		local Target = string.lower(tostring(Position))
		if Target ~= "left" and Target ~= "top" then
			return
		end

		IsLeft = Target == "left"
		ComputeLayout()

		ScrollTab.CanvasPosition = Vector2.new(0, 0)
		ScrollTab.CanvasSize = UDim2.new(0, 0, 0, 0)
		ScrollTab.AutomaticCanvasSize = IsLeft and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
		TabList.FillDirection = IsLeft and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		TabPadding.PaddingLeft = UDim.new(0, IsLeft and 4 or 6)
		TabPadding.PaddingRight = UDim.new(0, IsLeft and 4 or 0)
		TabPadding.PaddingTop = UDim.new(0, IsLeft and 6 or 3)

		for _, T in ipairs(Tabs) do
			T.Resize()
		end

		if Minimized then
			ContentContainer.Position = ContentPos
			return
		end

		local Info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		TweenService:Create(TabHolder, Info, {Size = TabHolderSize}):Play()
		TweenService:Create(ContentContainer, Info, {Size = ContentSize, Position = ContentPos}):Play()
	end

	function Library:ChangeTabsPosition(Position)
		ApplyTabPosition(Position)
	end

	local function ResolveImage(Id)
		if Id == nil then
			return ""
		end
		if type(Id) == "number" then
			return "rbxassetid://" .. Id
		end

		Id = tostring(Id)

		if Id == "" then
			return ""
		end
		if tonumber(Id) then
			return "rbxassetid://" .. Id
		end
		if Id:find("^rbxassetid://") or Id:find("^rbxasset://") or Id:find("^http") then
			return Id
		end
		if getcustomasset and isfile then
			local Ok, Result =
				pcall(
					function()
						if isfile(Id) then
							return getcustomasset(Id)
						end
					end
				)
			if Ok and Result then
				return Result
			end
		end

		return Id
	end

	local function ApplyBackground()
		local Image = ResolveImage(BGImageId)
		local Show = BGEnabled and Image ~= ""

		BGImage.Image = Image
		BGImage.Visible = Show
		TabHolder.BackgroundTransparency = Show and 0.4 or 0
	end

	ApplyBackground()

	local WindowObject = {}

	function WindowObject:CustomBG(State)
		if State == nil then
			return BGEnabled
		end
		BGEnabled = State and true or false
		ApplyBackground()
	end

	function WindowObject:BGId(Id)
		if Id == nil then
			return BGImageId
		end
		BGImageId = Id
		ApplyBackground()
	end

	function WindowObject:ChangeTabsPosition(Position)
		ApplyTabPosition(Position)
	end

	function WindowObject:AddTab(TabData)
		local TabName = TabData.Title

		local TabButton =
			CreateInstance(
				"TextButton",
				{
					Parent = ScrollTab,
					Text = TabName,
					Font = Enum.Font.Code,
					TextSize = 13,
					TextColor3 = Theme.Text,
					BackgroundColor3 = Theme.TabInactive,
					Size = UDim2.new(0, 80, 0, 20),
					BorderSizePixel = 0,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextScaled = false,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.None,
					RichText = false
				}
			)

		local ButtonPadding = CreateInstance("UIPadding", {Parent = TabButton})

		local function ResizeTab()
			if IsLeft then
				TabButton.Size = UDim2.new(1, 0, 0, 26)
				TabButton.TextXAlignment = Enum.TextXAlignment.Left
				ButtonPadding.PaddingLeft = UDim.new(0, 8)
				return
			end
			TabButton.TextXAlignment = Enum.TextXAlignment.Center
			ButtonPadding.PaddingLeft = UDim.new(0, 0)
			local TextBounds =
				TextService:GetTextSize(TabButton.Text, TabButton.TextSize, TabButton.Font, Vector2.new(1000, 100))
			TabButton.Size = UDim2.new(0, math.max(TextBounds.X + 20, 60), 0, 26)
		end

		ResizeTab()
		TabButton:GetPropertyChangedSignal("Text"):Connect(ResizeTab)

		CreateInstance("UICorner", {Parent = TabButton, CornerRadius = UDim.new(0, 2)})

		TabButton.MouseEnter:Connect(
			function()
				if ActiveTab and ActiveTab.Button ~= TabButton then
					TweenService:Create(
						TabButton,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BackgroundColor3 = Library.CurrentTheme.AccentHover
						}
					):Play()
				end
			end
		)

		TabButton.MouseLeave:Connect(
			function()
				if ActiveTab and ActiveTab.Button ~= TabButton then
					TweenService:Create(
						TabButton,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BackgroundColor3 = Library.CurrentTheme.TabInactive
						}
					):Play()
				end
			end
		)

		local Content =
			CreateInstance(
				"ScrollingFrame",
				{
					Parent = ContentContainer,
					Visible = false,
					Active = true,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					ScrollBarThickness = 0,
					ScrollBarImageColor3 = Theme.TopBar,
					Size = UDim2.new(1, 0, 1, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ClipsDescendants = true
				}
			)

		CreateInstance(
			"UIListLayout",
			{
				Parent = Content,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder
			}
		)

		CreateInstance(
			"UIPadding",
			{
				Parent = Content,
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10)
			}
		)

		local TabHeader =
			CreateInstance(
				"TextLabel",
				{
					Name = "TabHeader",
					Parent = Content,
					Text = TabName,
					Font = Enum.Font.Code,
					TextSize = 15,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 22),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					LayoutOrder = -2
				}
			)

		CreateInstance(
			"Frame",
			{
				Name = "TabHeaderLine",
				Parent = Content,
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = -1
			}
		)

		TabButton:GetPropertyChangedSignal("Text"):Connect(
			function()
				TabHeader.Text = TabButton.Text
			end
		)

		local TabObject = {
			Button = TabButton,
			Content = Content,
			Resize = ResizeTab
		}

		function TabObject:AddLabel(Info)
			local Label =
				CreateInstance(
					"TextLabel",
					{
						Parent = Content,
						Text = Info.Title,
						Font = Enum.Font.Code,
						TextColor3 = Info.TextColor or Theme.TextDim,
						TextSize = 13,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 22),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center
					}
				)

			local Object = {
				Container = Label
			}

			function Object:Set(Text)
				Label.Text = tostring(Text)
			end

			function Object:Get()
				return Label.Text
			end

			return Object
		end

		function TabObject:AddButton(Info)
			local Button =
				CreateInstance(
					"TextButton",
					{
						Parent = Content,
						Text = Info.Title,
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.Accent,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 24)
					}
				)
			CreateInstance("UICorner", {Parent = Button, CornerRadius = UDim.new(0, 2)})

			Button.MouseButton1Click:Connect(
				function()
					TweenService:Create(
						Button,
						TweenInfo.new(0.1, Enum.EasingStyle.Quad),
						{
							Size = UDim2.new(1, 0, 0, 22)
						}
					):Play()
					task.delay(
						0.1,
						function()
							TweenService:Create(
								Button,
								TweenInfo.new(0.1, Enum.EasingStyle.Back),
								{
									Size = UDim2.new(1, 0, 0, 24)
								}
							):Play()
						end
					)

					if Info.Callback then
						task.spawn(Info.Callback)
					end
				end
			)

			Button.MouseEnter:Connect(
				function()
					TweenService:Create(
						Button,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BackgroundColor3 = Library.CurrentTheme.AccentHover
						}
					):Play()
				end
			)

			Button.MouseLeave:Connect(
				function()
					TweenService:Create(
						Button,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BackgroundColor3 = Library.CurrentTheme.Accent
						}
					):Play()
				end
			)

			local Object = {
				Container = Button
			}

			function Object:Set(Text)
				Button.Text = tostring(Text)
			end

			function Object:Get()
				return Button.Text
			end

			return Object
		end

		function TabObject:AddToggle(Info)
			local ToggleState = Info.Default or false

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Size = UDim2.new(1, 0, 0, 24)
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 2)})

			local ToggleButton =
				CreateInstance(
					"TextButton",
					{
						Parent = Container,
						Text = "",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0)
					}
				)

			CreateInstance(
				"TextLabel",
				{
					Parent = ToggleButton,
					Text = Info.Title,
					Font = Enum.Font.Code,
					TextSize = 13,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 28, 0, 0),
					Size = UDim2.new(1, -40, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Left
				}
			)

			local StatusIndicator =
				CreateInstance(
					"Frame",
					{
						Parent = ToggleButton,
						BackgroundColor3 = ToggleState and Theme.ToggleOn or Theme.ToggleOff,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 6, 0.2, 0),
						Size = UDim2.new(0, 15, 0, 15)
					}
				)
			CreateInstance("UICorner", {Parent = StatusIndicator, CornerRadius = UDim.new(0, 2)})

			local function Fire()
				if Info.Callback then
					task.spawn(Info.Callback, ToggleState)
				end
			end

			local function Animate()
				TweenService:Create(
					StatusIndicator,
					TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						BackgroundColor3 = ToggleState and Library.CurrentTheme.ToggleOn or
							Library.CurrentTheme.ToggleOff,
						Size = ToggleState and UDim2.new(0, 17, 0, 17) or UDim2.new(0, 15, 0, 15)
					}
				):Play()
				task.delay(
					0.15,
					function()
						TweenService:Create(
							StatusIndicator,
							TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{
								Size = UDim2.new(0, 15, 0, 15)
							}
						):Play()
					end
				)
			end

			ToggleButton.MouseButton1Click:Connect(
				function()
					ToggleState = not ToggleState
					Fire()
					Animate()
				end
			)

			task.defer(Fire)

			local Object = {
				Container = Container
			}

			function Object:Set(State)
				State = State and true or false
				if State == ToggleState then
					return
				end
				ToggleState = State
				Fire()
				Animate()
			end

			function Object:Get()
				return ToggleState
			end

			return Object
		end

		function TabObject:AddDropdown(Info)
			local Multi = Info.Multi or false
			local MaxVisible = Info.MaxVisible or 5
			local Options = Info.Options or {}
			local GuiRoot = Gui
			local SelectedSet = {}
			local SelectedSingle = nil
			local Opened = false
			local RenderConn = nil
			local Blocker = nil

			local function Resolve(Value)
				if type(Value) == "number" and Options[Value] then
					return Value
				elseif type(Value) == "string" then
					for Idx, Name in ipairs(Options) do
						if Name == Value then
							return Idx
						end
					end
				end
				return nil
			end

			if Multi then
				if Info.Default then
					local Defaults = type(Info.Default) == "table" and Info.Default or {Info.Default}
					for _, V in ipairs(Defaults) do
						local Idx = Resolve(V)
						if Idx then
							SelectedSet[Idx] = true
						end
					end
				end
			else
				if Info.Default then
					SelectedSingle = Resolve(Info.Default)
				else
					SelectedSingle = 1
				end
			end

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderColor3 = Theme.Border,
						BorderSizePixel = 1,
						Size = UDim2.new(1, 0, 0, 24),
						ClipsDescendants = false,
						ZIndex = 1
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 6)})

			local Header =
				CreateInstance(
					"TextButton",
					{
						Parent = Container,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -22, 1, 0),
						Text = "",
						TextColor3 = Theme.Text,
						Font = Enum.Font.Code,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						AutoButtonColor = false,
						ZIndex = 2
					}
				)
			CreateInstance("UIPadding", {Parent = Header, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 4)})

			local DropArrow =
				CreateInstance(
					"TextLabel",
					{
						Parent = Container,
						Text = "▼",
						TextColor3 = Theme.TextDim,
						Font = Enum.Font.Code,
						TextSize = 12,
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -5, 0.5, 0),
						Size = UDim2.new(0, 20, 0, 20),
						ZIndex = 2
					}
				)

			local function GetValue()
				if Multi then
					local List = {}
					for Idx, Name in ipairs(Options) do
						if SelectedSet[Idx] then
							table.insert(List, Name)
						end
					end
					return List
				end
				return Options[SelectedSingle]
			end

			local function BuildHeader()
				if Multi then
					local List = GetValue()
					if #List == 0 then
						return (Info.Title or "") .. ": None"
					end
					return (Info.Title or "") .. ": " .. table.concat(List, ", ")
				end
				return (Info.Title or "") .. ": " .. (Options[SelectedSingle] or "None")
			end

			Header.Text = BuildHeader()

			local Dropdown =
				CreateInstance(
					"Frame",
					{
						Parent = GuiRoot,
						BackgroundColor3 = Theme.ElementBg,
						BorderColor3 = Theme.TopBar,
						BorderSizePixel = 1,
						Visible = false,
						ClipsDescendants = true,
						ZIndex = 100,
						BackgroundTransparency = 1,
						Size = UDim2.new(0, 0, 0, 0)
					}
				)
			CreateInstance("UICorner", {Parent = Dropdown, CornerRadius = UDim.new(0, 6)})

			local Scroll =
				CreateInstance(
					"ScrollingFrame",
					{
						Parent = Dropdown,
						Active = true,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 6,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 101
					}
				)

			CreateInstance(
				"UIListLayout",
				{
					Parent = Scroll,
					Padding = UDim.new(0, 2),
					SortOrder = Enum.SortOrder.LayoutOrder
				}
			)

			local OptionButtons = {}

			local function IsSelected(I)
				if Multi then
					return SelectedSet[I] == true
				end
				return SelectedSingle == I
			end

			local function RefreshHighlights()
				for I, Btn in ipairs(OptionButtons) do
					TweenService:Create(
						Btn,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BackgroundColor3 = IsSelected(I) and Library.CurrentTheme.Accent or
								Library.CurrentTheme.ElementBg
						}
					):Play()
				end
			end

			local function Fire()
				if Info.Callback then
					task.spawn(Info.Callback, GetValue())
				end
			end

			local function Reposition()
				local AbsPos = Container.AbsolutePosition
				local AbsSize = Container.AbsoluteSize
				local ListHeight = math.min(#Options, MaxVisible) * 22
				local Viewport =
					workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

				if AbsPos.Y + AbsSize.Y + ListHeight + 4 > Viewport.Y then
					Dropdown.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y - ListHeight - 4)
				else
					Dropdown.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + AbsSize.Y + 2)
				end
			end

			local function CloseDropdown()
				if not Opened then
					return
				end
				Opened = false

				TweenService:Create(
					DropArrow,
					TweenInfo.new(0.3, Enum.EasingStyle.Back),
					{
						Rotation = 0
					}
				):Play()

				TweenService:Create(
					Dropdown,
					TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{
						Size = UDim2.new(0, Dropdown.AbsoluteSize.X, 0, 0),
						BackgroundTransparency = 1
					}
				):Play()

				Content.ScrollingEnabled = true

				if RenderConn then
					RenderConn:Disconnect()
					RenderConn = nil
				end
				if Blocker then
					Blocker:Destroy()
					Blocker = nil
				end

				task.delay(
					0.2,
					function()
						if not Opened then
							Dropdown.Visible = false
						end
					end
				)
			end

			local function OpenDropdown()
				if Opened then
					return
				end
				Opened = true
				Dropdown.Visible = true

				TweenService:Create(
					DropArrow,
					TweenInfo.new(0.3, Enum.EasingStyle.Back),
					{
						Rotation = 180
					}
				):Play()

				Content.ScrollingEnabled = false

				local AbsSize = Container.AbsoluteSize
				local ListHeight = math.min(#Options, MaxVisible) * 22

				Reposition()
				Dropdown.Size = UDim2.new(0, AbsSize.X, 0, 0)
				Scroll.CanvasSize = UDim2.new(0, 0, 0, #Options * 22)

				TweenService:Create(
					Dropdown,
					TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						Size = UDim2.new(0, AbsSize.X, 0, ListHeight),
						BackgroundTransparency = 0
					}
				):Play()

				RefreshHighlights()

				RenderConn = RunService.RenderStepped:Connect(Reposition)

				Blocker =
					CreateInstance(
						"TextButton",
						{
							Parent = GuiRoot,
							Size = UDim2.new(1, 0, 1, 0),
							Position = UDim2.new(0, 0, 0, 0),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							ZIndex = 50,
							AutoButtonColor = false,
							Text = ""
						}
					)

				Blocker.MouseButton1Click:Connect(CloseDropdown)
			end

			Header.MouseButton1Click:Connect(
				function()
					if Opened then
						CloseDropdown()
					else
						OpenDropdown()
					end
				end
			)

			for I, Opt in ipairs(Options) do
				local Btn =
					CreateInstance(
						"TextButton",
						{
							Parent = Scroll,
							Text = Opt,
							Font = Enum.Font.Code,
							TextSize = 13,
							TextColor3 = Theme.Text,
							BackgroundColor3 = IsSelected(I) and Theme.Accent or Theme.ElementBg,
							BorderSizePixel = 0,
							Size = UDim2.new(1, -8, 0, 22),
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 102,
							AutoButtonColor = false
						}
					)
				CreateInstance("UIPadding", {Parent = Btn, PaddingLeft = UDim.new(0, 8)})

				table.insert(OptionButtons, Btn)

				Btn.MouseEnter:Connect(
					function()
						if not IsSelected(I) then
							TweenService:Create(
								Btn,
								TweenInfo.new(0.2, Enum.EasingStyle.Quad),
								{
									BackgroundColor3 = Library.CurrentTheme.AccentHover
								}
							):Play()
						end
					end
				)

				Btn.MouseLeave:Connect(RefreshHighlights)

				Btn.MouseButton1Click:Connect(
					function()
						TweenService:Create(
							Btn,
							TweenInfo.new(0.1, Enum.EasingStyle.Quad),
							{
								Size = UDim2.new(1, -10, 0, 20)
							}
						):Play()
						task.delay(
							0.1,
							function()
								TweenService:Create(
									Btn,
									TweenInfo.new(0.1, Enum.EasingStyle.Back),
									{
										Size = UDim2.new(1, -8, 0, 22)
									}
								):Play()
							end
						)

						if Multi then
							if SelectedSet[I] then
								SelectedSet[I] = nil
							else
								SelectedSet[I] = true
							end
						else
							SelectedSingle = I
						end

						Header.Text = BuildHeader()
						RefreshHighlights()
						Fire()

						if not Multi then
							CloseDropdown()
						end
					end
				)
			end

			Container.MouseEnter:Connect(
				function()
					TweenService:Create(
						Container,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderColor3 = Library.CurrentTheme.Accent
						}
					):Play()
				end
			)

			Container.MouseLeave:Connect(
				function()
					TweenService:Create(
						Container,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderColor3 = Library.CurrentTheme.Border
						}
					):Play()
				end
			)

			local Object = {
				Container = Container
			}

			function Object:Set(Value)
				if Multi then
					SelectedSet = {}
					local List = type(Value) == "table" and Value or {Value}
					for _, V in ipairs(List) do
						local Idx = Resolve(V)
						if Idx then
							SelectedSet[Idx] = true
						end
					end
				else
					local Idx = Resolve(Value)
					if not Idx then
						return
					end
					SelectedSingle = Idx
				end

				Header.Text = BuildHeader()
				RefreshHighlights()
				Fire()
			end

			function Object:Get()
				return GetValue()
			end

			return Object
		end

		function TabObject:AddSlider(Info)
			local Min = Info.Min
			local Max = Info.Max
			local Default = math.clamp(Info.Default or Min, Min, Max)
			local Suffix = Info.Suffix or ""
			local CurrentValue = Default

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Size = UDim2.new(1, 0, 0, 50)
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 2)})

			CreateInstance(
				"TextLabel",
				{
					Parent = Container,
					Text = Info.Title,
					Font = Enum.Font.Code,
					TextSize = 13,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 8, 0, 2),
					Size = UDim2.new(0.6, 0, 0, 16),
					TextXAlignment = Enum.TextXAlignment.Left
				}
			)

			local ValueBox =
				CreateInstance(
					"TextBox",
					{
						Parent = Container,
						Text = tostring(Default) .. Suffix,
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.MainBg,
						BackgroundTransparency = 0,
						Position = UDim2.new(0.65, 0, 0, 2),
						Size = UDim2.new(0.35, -8, 0, 16),
						TextXAlignment = Enum.TextXAlignment.Center
					}
				)
			CreateInstance("UICorner", {Parent = ValueBox, CornerRadius = UDim.new(0, 2)})

			local SliderBack =
				CreateInstance(
					"Frame",
					{
						Parent = Container,
						BackgroundColor3 = Theme.MainBg,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 8, 0, 22),
						Size = UDim2.new(1, -16, 0, 12)
					}
				)
			CreateInstance("UICorner", {Parent = SliderBack, CornerRadius = UDim.new(0, 2)})

			local SliderFill =
				CreateInstance(
					"Frame",
					{
						Parent = SliderBack,
						BackgroundColor3 = Theme.Accent,
						BorderSizePixel = 0,
						Size = UDim2.new((Default - Min) / (Max - Min), 0, 1, 0)
					}
				)
			CreateInstance("UICorner", {Parent = SliderFill, CornerRadius = UDim.new(0, 2)})

			local SliderButton =
				CreateInstance(
					"TextButton",
					{
						Parent = SliderBack,
						Text = "",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0)
					}
				)

			local SliderDragging = false

			local function UpdateSlider(Value)
				CurrentValue = math.clamp(Value, Min, Max)
				TweenService:Create(
					SliderFill,
					TweenInfo.new(0.15, Enum.EasingStyle.Quad),
					{
						Size = UDim2.new((CurrentValue - Min) / (Max - Min), 0, 1, 0)
					}
				):Play()
				ValueBox.Text = tostring(CurrentValue) .. Suffix
				if Info.Callback then
					task.spawn(Info.Callback, CurrentValue)
				end
			end

			local function FromPosition(X)
				local RelativePos = math.clamp((X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X, 0, 1)
				return math.floor(Min + (Max - Min) * RelativePos)
			end

			SliderButton.InputBegan:Connect(
				function(Input)
					if
						Input.UserInputType == Enum.UserInputType.MouseButton1 or
						Input.UserInputType == Enum.UserInputType.Touch
					then
						SliderDragging = true
						TweenService:Create(
							SliderFill,
							TweenInfo.new(0.2, Enum.EasingStyle.Quad),
							{
								BackgroundColor3 = Library.CurrentTheme.AccentHover
							}
						):Play()
						UpdateSlider(FromPosition(Input.Position.X))
					end
				end
			)

			SliderButton.InputEnded:Connect(
				function(Input)
					if
						Input.UserInputType == Enum.UserInputType.MouseButton1 or
						Input.UserInputType == Enum.UserInputType.Touch
					then
						SliderDragging = false
						TweenService:Create(
							SliderFill,
							TweenInfo.new(0.2, Enum.EasingStyle.Quad),
							{
								BackgroundColor3 = Library.CurrentTheme.Accent
							}
						):Play()
					end
				end
			)

			local SliderConn =
				UserInputService.InputChanged:Connect(
					function(Input)
						if
							SliderDragging and
							(Input.UserInputType == Enum.UserInputType.MouseMovement or
								Input.UserInputType == Enum.UserInputType.Touch)
						then
							UpdateSlider(FromPosition(Input.Position.X))
						end
					end
				)

			Gui.Destroying:Connect(
				function()
					SliderConn:Disconnect()
				end
			)

			ValueBox.Focused:Connect(
				function()
					ValueBox.Text = ""
					TweenService:Create(
						ValueBox,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderSizePixel = 1,
							BorderColor3 = Library.CurrentTheme.Accent
						}
					):Play()
				end
			)

			ValueBox.FocusLost:Connect(
				function()
					local Number = tonumber(ValueBox.Text)
					if Number then
						UpdateSlider(Number)
					else
						UpdateSlider(CurrentValue)
					end
					TweenService:Create(
						ValueBox,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderSizePixel = 0
						}
					):Play()
				end
			)

			local Object = {
				Container = Container
			}

			function Object:Set(Value)
				if type(Value) ~= "number" then
					return
				end
				UpdateSlider(Value)
			end

			function Object:Get()
				return CurrentValue
			end

			return Object
		end

		function TabObject:AddInput(Info)
			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Size = UDim2.new(1, 0, 0, 24)
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 2)})

			CreateInstance(
				"TextLabel",
				{
					Parent = Container,
					Text = Info.Title,
					Font = Enum.Font.Code,
					TextSize = 13,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 8, 0, 0),
					Size = UDim2.new(0.4, -8, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 2
				}
			)

			local Input =
				CreateInstance(
					"TextBox",
					{
						Parent = Container,
						Text = Info.Text or "",
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.MainBg,
						BackgroundTransparency = 0,
						PlaceholderText = Info.PlaceholderText or "",
						PlaceholderColor3 = Theme.TextDim,
						ClearTextOnFocus = Info.ClearTextOnFocus or false,
						Position = UDim2.new(0.4, 8, 0, 3),
						Size = UDim2.new(0.6, -8, 1, -6),
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 2,
						BorderSizePixel = 0
					}
				)

			CreateInstance("UIPadding", {Parent = Input, PaddingLeft = UDim.new(0, 4)})
			CreateInstance("UICorner", {Parent = Input, CornerRadius = UDim.new(0, 6)})

			Input.Focused:Connect(
				function()
					TweenService:Create(
						Input,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderSizePixel = 1,
							BorderColor3 = Library.CurrentTheme.Accent
						}
					):Play()
				end
			)

			Input.FocusLost:Connect(
				function()
					TweenService:Create(
						Input,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad),
						{
							BorderSizePixel = 0
						}
					):Play()
					if Info.Callback then
						task.spawn(Info.Callback, Input.Text)
					end
				end
			)

			local Object = {
				Container = Container
			}

			function Object:Set(Text)
				Input.Text = tostring(Text)
				if Info.Callback then
					task.spawn(Info.Callback, Input.Text)
				end
			end

			function Object:Get()
				return Input.Text
			end

			return Object
		end

		function TabObject:AddKeybind(Info)
			local CurrentKey = Info.Default or Enum.KeyCode.E
			local Mode = Info.Mode or "Once"
			local Callback = Info.Callback
			local Listening = false
			local ToggleState = false
			local Holding = false
			local Conns = {}

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Size = UDim2.new(1, 0, 0, 24)
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 2)})

			local Label =
				CreateInstance(
					"TextLabel",
					{
						Parent = Container,
						Text = Info.Title,
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 8, 0, 0),
						Size = UDim2.new(1, -90, 1, 0),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 2
					}
				)

			local KeyButton =
				CreateInstance(
					"TextButton",
					{
						Parent = Container,
						Text = CurrentKey.Name,
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.MainBg,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -4, 0, 3),
						Size = UDim2.new(0, 60, 1, -6),
						BorderSizePixel = 0,
						AutoButtonColor = false,
						ZIndex = 2
					}
				)
			CreateInstance("UICorner", {Parent = KeyButton, CornerRadius = UDim.new(0, 2)})

			local function Resize()
				local Width =
					TextService:GetTextSize(CurrentKey.Name, 13, Enum.Font.Code, Vector2.new(1000, 100)).X + 16
				Width = math.max(Width, 36)
				KeyButton.Size = UDim2.new(0, Width, 1, -6)
				Label.Size = UDim2.new(1, -(Width + 20), 1, 0)
			end

			Resize()

			local function Fire(...)
				if Callback then
					task.spawn(Callback, ...)
				end
			end

			local function SetColor(Color, Time)
				TweenService:Create(
					KeyButton,
					TweenInfo.new(Time or 0.1, Enum.EasingStyle.Quad),
					{
						BackgroundColor3 = Color
					}
				):Play()
			end

			local function StopListening()
				Listening = false
				KeyButton.Text = CurrentKey.Name
				Resize()
				SetColor(Library.CurrentTheme.MainBg)
				task.defer(
					function()
						Library.IsBinding = false
					end
				)
			end

			KeyButton.MouseButton1Click:Connect(
				function()
					if Listening or Library.IsBinding then
						return
					end
					Listening = true
					Library.IsBinding = true
					KeyButton.Text = "..."
					SetColor(Library.CurrentTheme.AccentHover)
				end
			)

			KeyButton.MouseEnter:Connect(
				function()
					if not Listening then
						SetColor(Library.CurrentTheme.AccentHover)
					end
				end
			)

			KeyButton.MouseLeave:Connect(
				function()
					if not Listening then
						SetColor(Library.CurrentTheme.MainBg)
					end
				end
			)

			table.insert(
				Conns,
				UserInputService.InputBegan:Connect(
					function(Input, Gp)
						if Listening then
							if Input.UserInputType ~= Enum.UserInputType.Keyboard then
								return
							end
							if Input.KeyCode == Enum.KeyCode.Unknown then
								return
							end
							if Input.KeyCode ~= Enum.KeyCode.Escape then
								CurrentKey = Input.KeyCode
							end
							StopListening()
							return
						end

						if Gp or Library.IsBinding or Input.KeyCode ~= CurrentKey then
							return
						end

						if Mode == "Toggle" then
							ToggleState = not ToggleState
							Fire(ToggleState, CurrentKey)
						elseif Mode == "Hold" then
							if not Holding then
								Holding = true
								Fire(true, CurrentKey)
							end
						else
							Fire(true, CurrentKey)
						end
					end
				)
			)

			table.insert(
				Conns,
				UserInputService.InputEnded:Connect(
					function(Input)
						if Mode == "Hold" and Holding and Input.KeyCode == CurrentKey then
							Holding = false
							Fire(false, CurrentKey)
						end
					end
				)
			)

			Gui.Destroying:Connect(
				function()
					for _, C in ipairs(Conns) do
						C:Disconnect()
					end
				end
			)

			local Object = {
				Container = Container
			}

			function Object:Set(Key)
				if typeof(Key) ~= "EnumItem" or Key.EnumType ~= Enum.KeyCode then
					return
				end
				CurrentKey = Key
				KeyButton.Text = CurrentKey.Name
				Resize()
			end

			function Object:Get()
				return CurrentKey
			end

			return Object
		end

		function TabObject:AddDivider(Info)
			Info = Info or {}
			local Title = Info.Title or ""

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, Title ~= "" and 16 or 10)
					}
				)

			CreateInstance(
				"Frame",
				{
					Parent = Container,
					BackgroundColor3 = Info.Color or Theme.Accent,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 1)
				}
			)

			local Label =
				CreateInstance(
					"TextLabel",
					{
						Parent = Container,
						Text = Title,
						Font = Enum.Font.Code,
						TextSize = 12,
						TextColor3 = Theme.TextDim,
						BackgroundColor3 = Theme.MainBg,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.new(0, 0, 0, 14),
						AutomaticSize = Enum.AutomaticSize.X,
						Visible = Title ~= ""
					}
				)
			CreateInstance(
				"UIPadding",
				{
					Parent = Label,
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6)
				}
			)

			local Object = {
				Container = Container
			}

			function Object:Set(Text)
				Text = tostring(Text or "")
				Label.Text = Text
				Label.Visible = Text ~= ""
				Container.Size = UDim2.new(1, 0, 0, Text ~= "" and 16 or 10)
			end

			function Object:Get()
				return Label.Text
			end

			return Object
		end

		function TabObject:AddColorPicker(Info)
			local CurrentColor = Info.Default or Color3.fromRGB(255, 255, 255)
			local H, S, V = Color3.toHSV(CurrentColor)
			local Expanded = false
			local OriginalColor = CurrentColor
			local OriginalH, OriginalS, OriginalV = H, S, V

			local Container =
				CreateInstance(
					"Frame",
					{
						Parent = Content,
						BackgroundColor3 = Theme.ElementBg,
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Size = UDim2.new(1, 0, 0, 24),
						ClipsDescendants = true,
						ZIndex = 1
					}
				)
			CreateInstance("UICorner", {Parent = Container, CornerRadius = UDim.new(0, 2)})

			local Header =
				CreateInstance(
					"TextButton",
					{
						Parent = Container,
						Text = "",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 24),
						ZIndex = 2
					}
				)

			CreateInstance(
				"TextLabel",
				{
					Parent = Header,
					Text = Info.Title,
					Font = Enum.Font.Code,
					TextSize = 13,
					TextColor3 = Theme.Text,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 8, 0, 0),
					Size = UDim2.new(1, -50, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 2
				}
			)

			local ColorDisplay =
				CreateInstance(
					"Frame",
					{
						Parent = Header,
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Position = UDim2.new(1, -40, 0, 4),
						Size = UDim2.new(0, 34, 0, 16),
						ZIndex = 2
					}
				)
			CreateInstance("UICorner", {Parent = ColorDisplay, CornerRadius = UDim.new(0, 4)})

			local PickerFrame =
				CreateInstance(
					"Frame",
					{
						Parent = Container,
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 8, 0, 30),
						Size = UDim2.new(1, -16, 0, 140),
						ZIndex = 2
					}
				)

			local SV =
				CreateInstance(
					"Frame",
					{
						Parent = PickerFrame,
						Size = UDim2.new(0, 100, 0, 100),
						BackgroundColor3 = Color3.fromHSV(H, 1, 1),
						BorderColor3 = Theme.Border,
						ZIndex = 3,
						ClipsDescendants = true
					}
				)
			CreateInstance("UICorner", {Parent = SV, CornerRadius = UDim.new(0, 4)})

			local Sat =
				CreateInstance(
					"Frame",
					{
						Parent = SV,
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 0
					}
				)
			CreateInstance("UICorner", {Parent = Sat, CornerRadius = UDim.new(0, 4)})

			local G1 = Instance.new("UIGradient", Sat)
			G1.Transparency =
				NumberSequence.new(
					{
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}
				)

			local Val =
				CreateInstance(
					"Frame",
					{
						Parent = SV,
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundColor3 = Color3.new(0, 0, 0),
						BorderSizePixel = 0
					}
				)
			CreateInstance("UICorner", {Parent = Val, CornerRadius = UDim.new(0, 4)})

			local G2 = Instance.new("UIGradient", Val)
			G2.Transparency =
				NumberSequence.new(
					{
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0)
					}
				)
			G2.Rotation = 90

			local SVDot =
				CreateInstance(
					"Frame",
					{
						Parent = SV,
						Size = UDim2.new(0, 8, 0, 8),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderColor3 = Color3.new(0, 0, 0),
						ZIndex = 10
					}
				)
			CreateInstance("UICorner", {Parent = SVDot, CornerRadius = UDim.new(0, 4)})

			local Hue =
				CreateInstance(
					"Frame",
					{
						Parent = PickerFrame,
						Position = UDim2.new(0, 108, 0, 0),
						Size = UDim2.new(0, 8, 0, 100),
						BorderColor3 = Theme.Border,
						ZIndex = 3
					}
				)
			CreateInstance("UICorner", {Parent = Hue, CornerRadius = UDim.new(0, 4)})

			local HueGradient = Instance.new("UIGradient", Hue)
			HueGradient.Color =
				ColorSequence.new(
					{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
						ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
					}
				)
			HueGradient.Rotation = 90

			local HueDot =
				CreateInstance(
					"Frame",
					{
						Parent = Hue,
						Size = UDim2.new(1, 0, 0, 3),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderColor3 = Color3.new(0, 0, 0),
						ZIndex = 10
					}
				)
			CreateInstance("UICorner", {Parent = HueDot, CornerRadius = UDim.new(0, 4)})

			local Fields =
				CreateInstance(
					"Frame",
					{
						Parent = PickerFrame,
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 125, 0, 0),
						Size = UDim2.new(1, -125, 0, 100),
						ZIndex = 4
					}
				)

			local function CreateField(LabelText, Position, Size, LabelWidth)
				local Holder =
					CreateInstance(
						"Frame",
						{
							Parent = Fields,
							BackgroundTransparency = 1,
							Position = Position,
							Size = Size,
							ZIndex = 5
						}
					)

				CreateInstance(
					"TextLabel",
					{
						Parent = Holder,
						Text = LabelText,
						Font = Enum.Font.Code,
						TextSize = 12,
						TextColor3 = Theme.TextDim,
						BackgroundTransparency = 1,
						Size = UDim2.new(0, LabelWidth, 1, 0),
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 5
					}
				)

				local Box =
					CreateInstance(
						"TextBox",
						{
							Parent = Holder,
							Text = "",
							Font = Enum.Font.Code,
							TextSize = 12,
							TextColor3 = Theme.Text,
							BackgroundColor3 = Theme.MainBg,
							ClearTextOnFocus = false,
							BorderSizePixel = 0,
							Position = UDim2.new(0, LabelWidth, 0, 0),
							Size = UDim2.new(1, -LabelWidth, 1, 0),
							ZIndex = 5
						}
					)
				CreateInstance("UICorner", {Parent = Box, CornerRadius = UDim.new(0, 2)})

				return Box
			end

			local HalfSize = UDim2.new(0.5, -3, 0, 20)
			local HBox = CreateField("H", UDim2.new(0, 0, 0, 0), HalfSize, 14)
			local SBox = CreateField("S", UDim2.new(0, 0, 0, 23), HalfSize, 14)
			local VBox = CreateField("V", UDim2.new(0, 0, 0, 46), HalfSize, 14)
			local RBox = CreateField("R", UDim2.new(0.5, 3, 0, 0), HalfSize, 14)
			local GBox = CreateField("G", UDim2.new(0.5, 3, 0, 23), HalfSize, 14)
			local BBox = CreateField("B", UDim2.new(0.5, 3, 0, 46), HalfSize, 14)
			local HexBox = CreateField("HEX", UDim2.new(0, 0, 0, 69), UDim2.new(1, -28, 0, 20), 28)

			local Preview =
				CreateInstance(
					"Frame",
					{
						Parent = Fields,
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 1,
						BorderColor3 = Theme.Border,
						Position = UDim2.new(1, -22, 0, 69),
						Size = UDim2.new(0, 22, 0, 20),
						ZIndex = 5
					}
				)
			CreateInstance("UICorner", {Parent = Preview, CornerRadius = UDim.new(0, 2)})

			local ApplyBtn =
				CreateInstance(
					"TextButton",
					{
						Parent = PickerFrame,
						Text = "Apply",
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.Accent,
						Size = UDim2.new(0.5, -4, 0, 22),
						Position = UDim2.new(0, 0, 1, -2),
						AnchorPoint = Vector2.new(0, 1),
						BorderSizePixel = 0,
						ZIndex = 5
					}
				)
			CreateInstance("UICorner", {Parent = ApplyBtn, CornerRadius = UDim.new(0, 2)})

			local CancelBtn =
				CreateInstance(
					"TextButton",
					{
						Parent = PickerFrame,
						Text = "Cancel",
						Font = Enum.Font.Code,
						TextSize = 13,
						TextColor3 = Theme.Text,
						BackgroundColor3 = Theme.Accent,
						Size = UDim2.new(0.5, -4, 0, 22),
						Position = UDim2.new(1, 0, 1, -2),
						AnchorPoint = Vector2.new(1, 1),
						BorderSizePixel = 0,
						ZIndex = 5
					}
				)
			CreateInstance("UICorner", {Parent = CancelBtn, CornerRadius = UDim.new(0, 2)})

			local function GetRGB()
				return math.floor(CurrentColor.R * 255 + 0.5), math.floor(CurrentColor.G * 255 + 0.5), math.floor(
					CurrentColor.B * 255 + 0.5
				)
			end

			local function Update()
				CurrentColor = Color3.fromHSV(H, S, V)
				ColorDisplay.BackgroundColor3 = CurrentColor
				Preview.BackgroundColor3 = CurrentColor
				SV.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
				SVDot.Position = UDim2.new(S, -4, 1 - V, -4)
				HueDot.Position = UDim2.new(0, 0, 0, H * 100 - 1)
				local R, G, B = GetRGB()
				HBox.Text = tostring(math.floor(H * 360 + 0.5))
				SBox.Text = tostring(math.floor(S * 100 + 0.5))
				VBox.Text = tostring(math.floor(V * 100 + 0.5))
				RBox.Text = tostring(R)
				GBox.Text = tostring(G)
				BBox.Text = tostring(B)
				HexBox.Text = string.format("#%02X%02X%02X", R, G, B)
			end

			local function ParseHex(Text)
				Text = Text:gsub("[#%s]", "")
				if #Text == 3 then
					Text = Text:sub(1, 1):rep(2) .. Text:sub(2, 2):rep(2) .. Text:sub(3, 3):rep(2)
				end
				if #Text ~= 6 or not Text:match("^%x+$") then
					return nil
				end
				return Color3.fromRGB(
					tonumber(Text:sub(1, 2), 16),
					tonumber(Text:sub(3, 4), 16),
					tonumber(Text:sub(5, 6), 16)
				)
			end

			HBox.FocusLost:Connect(
				function()
					local N = tonumber(HBox.Text)
					if N then
						H = math.clamp(N, 0, 360) / 360
					end
					Update()
				end
			)

			SBox.FocusLost:Connect(
				function()
					local N = tonumber(SBox.Text)
					if N then
						S = math.clamp(N, 0, 100) / 100
					end
					Update()
				end
			)

			VBox.FocusLost:Connect(
				function()
					local N = tonumber(VBox.Text)
					if N then
						V = math.clamp(N, 0, 100) / 100
					end
					Update()
				end
			)

			local function BindRGB(Box, Index)
				Box.FocusLost:Connect(
					function()
						local N = tonumber(Box.Text)
						if N then
							local Values = {GetRGB()}
							Values[Index] = math.clamp(math.floor(N + 0.5), 0, 255)
							H, S, V = Color3.toHSV(Color3.fromRGB(Values[1], Values[2], Values[3]))
						end
						Update()
					end
				)
			end

			BindRGB(RBox, 1)
			BindRGB(GBox, 2)
			BindRGB(BBox, 3)

			HexBox.FocusLost:Connect(
				function()
					local Parsed = ParseHex(HexBox.Text)
					if Parsed then
						H, S, V = Color3.toHSV(Parsed)
					end
					Update()
				end
			)

			local function Fire()
				if Info.Callback then
					task.spawn(Info.Callback, CurrentColor)
				end
			end

			local DraggingSV = false
			local DraggingH = false

			SV.InputBegan:Connect(
				function(I)
					if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
						DraggingSV = true
					end
				end
			)

			Hue.InputBegan:Connect(
				function(I)
					if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
						DraggingH = true
					end
				end
			)

			local EndedConn =
				UserInputService.InputEnded:Connect(
					function(I)
						if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
							DraggingSV = false
							DraggingH = false
						end
					end
				)

			local ChangedConn =
				UserInputService.InputChanged:Connect(
					function(I)
						if
							I.UserInputType ~= Enum.UserInputType.MouseMovement and
							I.UserInputType ~= Enum.UserInputType.Touch
						then
							return
						end
						if DraggingSV then
							S = math.clamp((I.Position.X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
							V = 1 - math.clamp((I.Position.Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
							Update()
						elseif DraggingH then
							H = math.clamp((I.Position.Y - Hue.AbsolutePosition.Y) / Hue.AbsoluteSize.Y, 0, 1)
							Update()
						end
					end
				)

			Gui.Destroying:Connect(
				function()
					EndedConn:Disconnect()
					ChangedConn:Disconnect()
				end
			)

			ApplyBtn.MouseButton1Click:Connect(
				function()
					OriginalColor = CurrentColor
					OriginalH, OriginalS, OriginalV = H, S, V
					Expanded = false
					Container.Size = UDim2.new(1, 0, 0, 24)
					Container.ClipsDescendants = true
					Fire()
				end
			)

			CancelBtn.MouseButton1Click:Connect(
				function()
					CurrentColor = OriginalColor
					H, S, V = OriginalH, OriginalS, OriginalV
					Update()
					Expanded = false
					Container.Size = UDim2.new(1, 0, 0, 24)
					Container.ClipsDescendants = true
					Fire()
				end
			)

			Header.MouseButton1Click:Connect(
				function()
					Expanded = not Expanded
					TweenService:Create(
						Container,
						TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{
							Size = Expanded and UDim2.new(1, 0, 0, 170) or UDim2.new(1, 0, 0, 24)
						}
					):Play()
					Container.ClipsDescendants = not Expanded
					if not Expanded then
						OriginalColor = CurrentColor
						OriginalH, OriginalS, OriginalV = H, S, V
					end
				end
			)

			Update()

			local Object = {
				Container = Container
			}

			function Object:Set(Color)
				if typeof(Color) ~= "Color3" then
					return
				end
				H, S, V = Color3.toHSV(Color)
				OriginalH, OriginalS, OriginalV = H, S, V
				Update()
				OriginalColor = CurrentColor
				Fire()
			end

			function Object:Get()
				return CurrentColor
			end

			return Object
		end

		TabButton.MouseButton1Click:Connect(
			function()
				SwitchTab(TabObject)
			end
		)

		if not ActiveTab then
			SwitchTab(TabObject)
		end

		table.insert(Tabs, TabObject)
		return TabObject
	end

	return WindowObject
end

return Library
