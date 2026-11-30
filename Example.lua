--[[
	MacKit · Example
	One of every element (each saved per profile automatically) and an "API" tab that shows the Window
	helpers. The Info and Settings tabs are added by the library.

	loadstring(game:HttpGet("https://raw.githubusercontent.com/XITHHUB/Mackit-for-roblox/main/Example.lua"))()
]]

local REPO = "https://raw.githubusercontent.com/XITHHUB/Mackit-for-roblox/main/"
local MacKit = loadstring(game:HttpGet(REPO .. "MacKit.lua"))()

local Window = MacKit:CreateWindow({
	Title = "MacKit Demo",
	Version = "2.0.0",
	Folder = "MacKitDemo", -- config: MacKitDemo/<PlayerName>.json
	Changelog = { "v2.0.0", "• ModedUI-style API: ids, Options, profiles, autosave", "• Search, hide & lock, Settings and Info tabs" },
	Reload = function()
		loadstring(game:HttpGet(REPO .. "Example.lua"))()
	end,
})
local Options = Window.Options

-- Main -------------------------------------------------------------------------
local Main = Window:Tab("Main", "home", { Description = "One of every element. Everything here is saved to your profile automatically." })

local Character = Main:Section("Character")
Character:Toggle("Music", { Title = "Music", Description = "Background music in the lobby", Default = true, Tooltip = "Saved per profile" })
Character:Colorpicker("Highlight", { Title = "Highlight colour", Default = Color3.fromRGB(96, 205, 255), Transparency = 0.5 })
Character:Dropdown("HighlightMode", { Title = "Highlight style", Values = { "Fill + Outline", "Fill only", "Outline only" }, Default = "Fill + Outline" })
Character:Keybind("HighlightKey", { Title = "Toggle highlight", Default = "H", Mode = "Toggle", Callback = function(on)
	Options.Music:SetValue(on)
end })

local Camera = Main:Section("Camera")
Camera:Slider("FieldOfView", { Title = "Field of view", Min = 30, Max = 120, Default = 70, Rounding = 0 })
Camera:Keybind("ZoomKey", { Title = "Hold to zoom", Default = "LeftAlt", Mode = "Hold" })
Camera:Segmented("Quality", { Title = "Quality", Values = { "Low", "Medium", "High" }, Default = "High" })
Camera:Radio("CamMode", { Title = "Camera", Values = { "Follow", "Free look", "Fixed" }, Default = "Follow" })

local Inputs = Main:Section("Inputs & lists")
local notes = Inputs:Paragraph("Notes", { Title = "Notes", Content = "Nothing written yet." })
Inputs:Input("NoteInput", { Title = "Note", Placeholder = "Type a note…", MaxLength = 120, Callback = function(t)
	notes:SetDesc(t ~= "" and t or "Nothing written yet.")
end })
Inputs:Input("ToastSeconds", { Title = "Toast duration", Description = "Seconds, 1–15", Numeric = true, Min = 1, Max = 15, Default = "5" })
local fruits = {}
for _, f in ipairs({ "Apple", "Banana", "Cherry", "Durian", "Fig", "Grape", "Guava", "Kiwi", "Lemon", "Lime", "Lychee", "Mango", "Melon", "Orange", "Papaya", "Peach" }) do
	table.insert(fruits, f)
end
Inputs:Dropdown("Fruit", { Title = "Favourite fruit", Description = "16 options, so it has a search box", Values = fruits, Default = "Mango", Keywords = "item list" })
Inputs:Dropdown("Alerts", { Title = "Alert me when", Values = { "A player joins", "A player leaves", "I respawn" }, Multi = true, Default = { "A player joins" } })
Inputs:Checkbox("ReduceMotion", { Title = "Reduce motion", Default = false })

local Toasts = Main:Section("Notifications")
local kinds, n = { "Info", "Success", "Warning", "Error" }, 0
Toasts:Button({ Title = "Send test notification", Description = "Cycles Info → Success → Warning → Error", Callback = function()
	n = n % 4 + 1
	Window:Notify(kinds[n] .. " notification", "This is a " .. kinds[n]:lower() .. " toast.", Options.ToastSeconds.Number or 5, kinds[n])
end })
Toasts:Button({ Title = "Spam 10 notifications", Description = "Never more than 3 on screen", Callback = function()
	for i = 1, 10 do Window:Notify("Spam test", "Toast #" .. i, 4, kinds[(i - 1) % 4 + 1]) end
end })
Toasts:Button({ Title = "Trigger a callback error", Description = "Caught and shown as an Error toast", Style = "Destructive", Callback = function()
	error("Intentional test error")
end })

-- API --------------------------------------------------------------------------
local Api = Window:Tab("API", "code")
local Dialogs = Api:Section("Dialogs & window")
Dialogs:Button({ Title = "Confirm dialog", Description = "Window:Confirm(title, content, onConfirm, text)", Callback = function()
	Window:Confirm("Clear the note?", "This empties the Note box on the Main tab.", function()
		Options.NoteInput:SetValue("")
		Window:Notify("Note cleared", "", 3, "Success")
	end, "Clear")
end })
Dialogs:Button({ Title = "Hide the window for 3 seconds", Description = "Window:Toggle(false) … Window:Toggle(true)", Callback = function()
	Window:Toggle(false)
	task.delay(3, function() if Window:IsReady() then Window:Toggle(true) end end)
end })
Dialogs:Button({ Title = "Next animation style", Description = "Options.UI_AnimationStyle:SetValue(style)", Callback = function()
	local styles = { "Zoom", "Fade", "Slide", "Pop", "None" }
	local o = Options.UI_AnimationStyle
	local s = styles[(table.find(styles, o.Value) or 0) % #styles + 1]
	o:SetValue(s)
	Window:Notify("Animation", s, 2, "Info")
	Window:Toggle(false)
	task.delay(0.6, function() if Window:IsReady() then Window:Toggle(true) end end)
end })
Dialogs:Button({ Title = "Switch theme", Description = "Options.UI_Theme:SetValue(...)", Callback = function()
	Options.UI_Theme:SetValue(Options.UI_Theme.Value == "Dark" and "Light" or "Dark")
end })

local Access = Api:Section("Hide & lock")
Access:Button({ Title = "Hide / show the Soon tab", Callback = function()
	local t = Window:GetTab("Soon")
	t:SetVisible(not t:IsVisible())
end })
Access:Button({ Title = "Lock / unlock the Chapter 3 tab", Callback = function()
	local t = Window:GetTab("Chapter 3")
	t:SetLocked(not t:IsLocked(), "Finish Chapter 2 first!")
end })
Access:Button({ Title = "Lock / unlock the Camera section", Callback = function()
	Camera:SetLocked(not Camera:IsLocked(), "Camera tools are VIP only.")
end })
Access:Button({ Title = "Lock / unlock “Music”", Callback = function()
	Options.Music:SetLocked(not Options.Music:IsLocked(), "Unlocks at level 10.")
end })

local Status = Api:Section("Status")
local bar = Status:Progress({ Title = "Downloading", Value = 0.62 })
Status:Progress({ Title = "Waiting for server", Indeterminate = true })
Status:Spinner({ Title = "Syncing", Caption = "2 of 5" })
Status:Buttons({
	{ Title = "Random progress", Callback = function() bar:Set(math.random()) end },
	{ Title = "Save config", Style = "Primary", Callback = function()
		Window:Notify("Config", Window.Config.Save() and "Saved." or "Already up to date.", 3, "Success")
	end },
})

-- Empty tabs -------------------------------------------------------------------
Window:Tab("Soon", "hourglass")
Window:Tab("Chapter 3", "book", { EmptyTitle = "Not Supported", EmptyText = "This chapter isn't supported yet." })

getgenv().MacKitDemo = Window
return Window
