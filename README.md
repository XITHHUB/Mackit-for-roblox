# MacKit

A Roblox UI library that looks and feels like macOS Sonoma's System Settings, with a ModedUI/Fluent-style API.
Every element is saved automatically, and it comes with profiles, autosave, search, hide & lock, overlays,
notifications, and built-in Settings and Info tabs. It's one file with no dependencies.

```lua
local MacKit = loadstring(game:HttpGet("https://raw.githubusercontent.com/XITHHUB/Mackit-for-roblox/main/MacKit.lua"))()

local Window = MacKit:CreateWindow({
	Title = "My Hub",
	Folder = "MyHub", -- configs are saved to MyHub/<PlayerName>.json
})

local Main = Window:Tab("Main", "home")
local Combat = Main:Section("Combat")

Combat:Toggle("AutoParry", {
	Title = "Auto parry",
	Description = "Parries automatically.",
	Default = false,
	Callback = function(enabled)
		print("Auto parry:", enabled)
	end,
})
```

Run the full example (one of every element plus the Window API):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/XITHHUB/Mackit-for-roblox/main/Example.lua"))()
```

## Files

| File | What it is |
| --- | --- |
| `MacKit.lua` | The library |
| `Example.lua` | Example hub: a Main tab with every element type, an API tab, and two empty tabs |

## Look

- **Window**: Sonoma-style window with 10 px corners, a soft shadow, and traffic lights. The red light unloads (it asks first), yellow hides the window to the pill, and green maximizes.
- **Sidebar**:
  - Search field at the top.
  - Account card with your avatar, display name and @username.
  - Tabs with coloured icon tiles; Info and Settings sit in their own group.
  - App name and version at the bottom.
- **Toolbar**: back/forward buttons plus the page title. Its divider only appears once you scroll.
- **Content**: inset grouped cards with Sonoma-style section headers (normal case).
  - Elements: switches, sliders, borderless pop-ups (`⌃⌄`), segmented controls, keycaps and a colour well.
  - Optional header card per tab (`Description`).
- **Themes**: Light and Dark (macOS colours), any accent colour, and a smooth fade when switching.
- **Font**: Builder Sans, the closest Roblox font to SF Pro. It falls back to Gotham.
- **Motion**: Quint/Out tweens of 0.18–0.25 s, with a 0.97 scale on press. Open and close animations: Zoom, Fade, Slide, Pop or None.
- **Mobile**: phones and tablets work out of the box (see [Mobile](#mobile)).

## CreateWindow options

Every option is optional.

| Option | Default | Description |
| --- | --- | --- |
| `Title` | `"MacKit"` | Window title (sidebar footer, watermark, pill, dialogs) |
| `SubTitle` | `"v" .. Version` | Text next to the title |
| `Version` | `"1.0.0"` | Your hub's version, shown in the Info tab |
| `Folder` | `"MacKit"` | Config folder in the executor workspace (letters, digits, `-`, `_`). It also identifies the window: running the script again replaces the old window |
| `Logo` | — | Asset id, `rbxassetid://…` or an image link, shown next to the title and on the pill |
| `BackgroundUrl` | — | Default window background (see [Background images](#background-images)) |
| `ImageConverter` | `https://wsrv.nl/?url=%s&output=png` | Turns WebP/GIF/AVIF/BMP into PNG (`false` = never) |
| `MaxGifFrames` / `GifWidth` | `300` / `480` | GIF limits: frames kept (extra frames are merged, keeping the speed) and frame width |
| `Theme` | `"Dark"` | `"Light"` or `"Dark"` |
| `Accent` | `#0A84FF` | Accent `Color3` |
| `MenuKey` | `"RightControl"` | Show/hide key (name or `Enum.KeyCode`) |
| `Size` | `Vector2.new(600, 440)` | Window size (`Vector2` or `UDim2.fromOffset`) |
| `TabWidth` | `176` | Sidebar width |
| `AutoSave` | `true` | Autosave setting for new config files |
| `AutoSaveDelay` | `1` | Seconds without changes before a write (0.5–10) |
| `MaxNotifications` | `3` | Toasts on screen at once |
| `InfoTab` / `SettingsTab` | `true` | Add the built-in tabs |
| `ShowWatermark` / `ShowKeybindList` | `true` | Overlay defaults |
| `PlayerCard` | `true` | Account card in the sidebar |
| `AnimationStyle` | `"Zoom"` | `"Zoom"`, `"Fade"`, `"Slide"`, `"Pop"` or `"None"` |
| `ThemeFade` | `true` | Fade theme/accent changes instead of snapping |
| `ToggleButton` | `true` | Show the floating pill while the window is hidden |
| `Compact` | auto | Force the touch layout on or off |
| `EmptyTab` | `{ Title = "Coming Soon", Text = "Nothing here yet. Check back later!", Image = "frown" }` | Card for tabs with no sections or elements (`false` turns it off) |
| `WelcomeToast` | `true` | "Loaded in 0.02s" toast |
| `Changelog` | — | Lines shown in the Info tab |
| `Reload` | — | Function that Settings → Reload UI runs |

## Tabs

```lua
local Main = Window:Tab(title, icon, {
	Description = "Optional header card text",
	Color = Color3.fromHex("#BF5AF2"),       -- icon tile colour (default: next colour in the macOS palette)
	EmptyTitle = "Not Supported",            -- empty-tab card
	EmptyText = "This chapter isn't supported yet.",
	EmptyImage = "frown",
})
```

`icon` is a [Lucide](https://lucide.dev/icons) name (`"home"`, `"code"`, `"user"`, `"settings"`, …), an asset id or an
`rbxassetid://` URL. Common icons are built in; any other Lucide name is downloaded once and cached in `<Folder>/cache`.

## Elements

Value elements take `(id, config)`. The id is the save key, and `Window.Options[id]` is the element.
Callbacks run once with the loaded value when the element is created, then once per real change. Every
callback runs inside `pcall`, and an error shows up as an Error toast instead of breaking the UI.

```lua
local Section = Tab:Section("Title") -- elements can also go straight on a tab

Section:Toggle(id, { Title, Description, Default = false, Color = "Green", Callback = function(value) end })
Section:Checkbox(id, { Title, Default = false, Callback = function(value) end })
Section:Slider(id, { Title, Min = 0, Max = 100, Default = 50, Rounding = 0, Suffix = "%", Callback = function(number) end })
Section:Input(id, { Title, Default = "", Placeholder, MaxLength, Finished, Callback = function(text) end })
Section:Input(id, { Title, Numeric = true, Min = 1, Max = 15, Decimals = 0, Default = "5", Callback = function(number) end })
Section:Dropdown(id, { Title, Values = { "A", "B" }, Default = "A", AllowNull, Callback = function(value) end })
Section:Dropdown(id, { Title, Values = { "A", "B" }, Multi = true, Default = { "A" }, Callback = function(set, list) end })
Section:Segmented(id, { Title, Values = { "Low", "High" }, Default = "High", Callback = function(value) end })
Section:Radio(id, { Title, Values = { "Follow", "Fixed" }, Default = "Follow", Callback = function(value) end })
Section:Colorpicker(id, { Title, Default = Color3.new(1, 1, 1), Transparency = 0, Callback = function(color, transparency) end })
Section:Keybind(id, { Title, Default = "E", Mode = "Toggle", Callback = function(state) end, ChangedCallback = function(key, mode) end })
Section:Paragraph(id, { Title, Content }) -- saved; :Set(title, content), :SetTitle(text), :SetDesc(text)
Section:Paragraph({ Title, Content })     -- not saved
Section:Button({ Title, Description, Style = "Primary" | "Destructive", Callback = function() end })
Section:Buttons({ { Title, Style = "Primary" | "Secondary" | "Destructive" | "Link", Callback }, ... }, { Align = "Left" })
Section:Label("Text") / Section:Label({ Text, Icon })
Section:Separator()
Section:Progress({ Title, Value = 0.5 })   -- :Set(0..1), :SetIndeterminate()
Section:Spinner({ Title, Caption })        -- :Start(), :Stop(), :SetText(title, caption)
```

`AddToggle`, `AddSlider`, … are aliases, so Fluent-style scripts work too.

Extra fields on every element:

| Field | What it does |
| --- | --- |
| `Tooltip` | Hover text (desktop) |
| `Keywords` | Extra words for the search bar |
| `Save = false` | Don't save this element (e.g. a player list) |

Element methods: `:SetValue(v)`, `.Value`, `:OnChanged(fn)`, `:Hide()`, `:Show()`, `:SetVisible(bool)`, `:IsVisible()`,
`:Lock(reason)`, `:Unlock()`, `:SetLocked(bool, reason)`, `:IsLocked()`.

- **Keybinds**: `Mode` is `"Toggle"`, `"Hold"` (the callback gets `true` on press and `false` on release) or `"Always"`. Right-click the row to cycle the mode, and press Backspace while rebinding to clear the key.
- **Dropdowns**: `:Refresh(values)` replaces the options and keeps every selection that still exists. A dropdown with more than 10 options gets a search box.
- **Inputs**: numeric inputs reject letters and clamp values to `Min`/`Max`. `Finished = true` calls back only on Enter or when the box loses focus.

## Window API

```lua
Window:Tab(title, icon, options)
Window:GetTab(title)                             -- the tab object, or nil
Window:SelectTab(title)                          -- also accepts a tab object
Window:HideTab(title) / Window:ShowTab(title)
Window:LockTab(title, reason) / Window:UnlockTab(title)
Window:Notify(title, content, duration, type)    -- type: "Info" | "Success" | "Warning" | "Error"
Window:Notify({ Title, Content, Duration, Type, Actions = { { Title, Callback } } })
Window:Confirm(title, content, onConfirm, confirmText)
Window:Dialog({ Title, Content, Buttons = { { Title = "OK", Style, Callback = function() end } } })
Window:Connect(signal, callback)                 -- disconnected on unload; errors become toasts
Window:OnUnload(callback)                        -- undo what your script changed
Window:RefreshDropdown(id, values)
Window:RefreshKeybinds()
Window:SetTheme("Light" | "Dark")
Window:SetAccent(Color3)
Window:SetLogo(assetIdOrLink)                    -- "" removes it
Window:SetBackground(url)                        -- "" removes it; see Background images
Window:Toggle(open)                              -- true = open, false = hide, nil = flip
Window:IsReady()                                 -- false while building and after unload
Window:Finalize()                                -- optional: adds Info/Settings now instead of after your script finishes
Window:Unload()
Window:Reload()

Window.Options                                   -- every element by id
Window.Config.Save()                             -- true when the file was written
Window.Config.Load() / .Reset() / .Delete()
Window.Config.Switch(name) / .Create(name) / .Duplicate(name) / .Rename(name)
Window.Config.Profiles() / .Current() / .Path() / .HasFileAccess
Window.Config.Export() / .Import(json)
```

The Info and Settings tabs, the saved window position and the welcome toast are added right after your
script finishes building. The built-in settings are elements too:

```lua
Window.Options.UI_Theme:SetValue("Light")
Window.Options.UI_AnimationStyle:SetValue("Pop")
Window.Options.UI_Accent:SetValue(Color3.fromHex("#BF5AF2"))
```

Built-in ids: `UI_Theme`, `UI_Accent`, `UI_Scale`, `UI_MenuKey`, `UI_PlayerCard`, `UI_Watermark`, `UI_KeybindList`,
`UI_Mute`, `UI_AnimationStyle`, `UI_ThemeFade`.

## Hide and lock

Tabs, sections and elements share the same methods.

```lua
local Chapter2 = Window:Tab("Chapter 2", "book")
Chapter2:Lock("Finish Chapter 1 first!")          -- the tab shows a lock screen with the reason
Window:HideTab("Chapter 3")                        -- gone from the sidebar until ShowTab

local Farm = Main:Section("Farm")
Farm:Lock("Coming in the next update")             -- dims the section and shows a 🔒 badge with the reason

Window.Options.AutoParry:Lock("Unlocks at level 10")
Window.Options.AutoParry:Hide()
```

- **Hidden things**: they keep their values and keybinds, and the search bar skips them. Hiding the selected tab switches to the first visible one.
- **Locked things**: they stay visible but dimmed, and can't be clicked. Clicking shows the reason in a toast; hovering shows it as a tooltip.
- **Locked keybinds**: they don't fire, and the keybind list shows them as `LOCK`.
- **Locks and hidden states**: they aren't saved, so set them from your script each time it runs.

## Background images

```lua
Window:SetBackground("https://i.imgur.com/abc123.gif")
```

Or paste a link in **Settings → Background → Image link**. It is saved per profile.

| Link | What happens |
| --- | --- |
| PNG, JPG | Downloaded and shown as-is |
| GIF | Decoded in Luau (no converter): every frame, played at the GIF's own speed. The first frame shows at once; a big GIF (~300 frames) takes ~40 s the first time without dropping the game's frame rate, then loads from the cache in ~1 s. Pauses while the window is hidden |
| WebP, AVIF, BMP, anything else | Converted to PNG by `ImageConverter` |
| Discord (`cdn.discordapp.com` / `media.discordapp.net`) | Works while the link is valid: Discord links expire after about a day, but an image that already loaded keeps working from the cache |
| `imgur.com/<id>`, GitHub `blob` pages, Dropbox | Turned into direct image links |
| Asset id / `rbxassetid://…` | Used directly (no download) |

The format is detected from the file itself, so links without an extension work too. If a host blocks the
download, MacKit asks the converter to fetch it instead. Everything is cached in `<Folder>/cache`, so a link is
only downloaded once. While a background shows, the sidebar and cards become slightly see-through.

> WebP, AVIF and BMP links are sent to the converter service (wsrv.nl by default). Set `ImageConverter = false` to
> keep links on your PC; PNG, JPG and GIF links still work, the other formats then don't.

Useful from scripts: `MacKit.LoadImage(url, folder)` returns `{ frames = { contentId… }, delays = { seconds… }, kind }`,
`MacKit.DecodeGif(bytes, options)` decodes a GIF into BMP frames, and `MacKit.ClearImageCache(folder)` empties the cache.

## Settings tab

| Section | What's in it |
| --- | --- |
| **Interface** | Theme, accent colour, UI scale (0.75–1.25), menu key, account card, watermark, keybind list, mute notifications (errors still show) |
| **Background** | Image link, show/hide, image visibility, animate GIFs, clear image cache, remove background |
| **Animations** | Open/close style, smooth theme fade |
| **Config** | Profile picker, create/duplicate/rename, autosave on/off and delay, export (clipboard) / import JSON, save now, reset profile, delete profile |
| **Server & UI** | Rejoin, Copy JobId, Reload UI, Unload |

## Config file

`<Folder>/<PlayerName>.json` holds every profile:

```json
{
  "ConfigVersion": 1,
  "Player": "PlayerName",
  "AutoSave": true,
  "AutoSaveDelay": 1,
  "LastProfile": "Default",
  "Profiles": {
    "Default": {
      "Values": {
        "AutoParry": true,
        "FieldOfView": 90,
        "Fruit": "Mango",
        "Alerts": ["A player joins"],
        "Highlight": { "R": 96, "G": 205, "B": 255, "A": 0.5 },
        "ZoomKey": { "Key": "LeftAlt", "Mode": "Hold" }
      },
      "Window": { "X": 0, "Y": 0, "W": 600, "H": 440 },
      "Overlays": {},
      "SavedAt": 1790000000
    }
  }
}
```

The file is written only when something changed, so dragging a slider causes one write, not hundreds. A damaged
file is backed up to `.bak` and defaults are loaded. Values for elements your script didn't create this run are
kept, so a feature that's temporarily removed doesn't lose its setting.

## Mobile

On a touch-only device (`MacKit.IsMobile` is `true`) MacKit switches to its compact layout automatically.
Pass `Compact = true / false` to force it either way.

- **Sized for the screen.** The sidebar becomes a top tab bar, rows are 44 px tall, and switches, sliders and
  checkboxes are larger. The window fills the screen up to 640 × 560 and refits when the phone rotates.
- **Safe area.** The UI stays clear of Roblox's top bar, notches and the home indicator. Toasts, the watermark
  and the reopen button all sit inside the safe area.
- **No stuck hover states.** Hover effects are skipped on touch, and buttons return to their resting colour when you
  lift your finger. Tooltips appear when you press and hold (scrolling cancels them).
- **Keybinds you can tap.** Phones have no keys, so tapping a keybind's keycap runs it: Toggle flips it, and
  Hold stays active while your finger is down. The keycap is outlined while the bind is on. Tap the mode label
  (Toggle / Hold / Always) to change the mode; on desktop, click it or right-click the row. The keybind list overlay
  starts hidden on phones.
- **Popups stay on screen.** Dropdowns and the colour picker open upwards when there's no room below and are pushed
  back inside the screen edges. Long lists show fewer rows on short screens, and the dropdown search box doesn't
  pop up the on-screen keyboard by itself.
- **Hiding and reopening.** Tap the yellow light to hide the window, then the floating button to bring it back
  (drag the button anywhere). There's no resize corner on phones, and the green light fills the screen.

## Performance

MacKit 2.1 is built to stay light however many elements a hub has:

- **Input is O(1) per event.** The window holds one `InputBegan`, one `InputChanged` and one `InputEnded`
  connection in total. Keybinds live in an index keyed by key name, so a key press looks up only the binds on that
  key; sliders, the colour picker, the resize grip and every draggable share a single active-drag slot. (2.0 added two
  global connections per slider, keybind and drag handle, and each one ran on every mouse move.)
- **Tab switching only touches two tabs** (the outgoing and incoming), and `GetTab` is a hash lookup.
- **Dropdown and segmented values are checked with O(1) set lookups**, not list scans.
- **The keybind overlay redraws at most once per frame** and reuses its rows instead of destroying and rebuilding them.
- **Search is debounced** (one rebuild per pause in typing) and each element's lowercase search text is cached.
- **Theme bindings are pruned automatically**, so popups, search rows and tooltips don't pile up in memory.
- **Less churn:** one shared tooltip label, `TweenInfo` objects cached and reused, one looping tween for indeterminate
  progress bars, no tween per mouse move while dragging a slider, and spinners that stop updating while off-screen.
- **Less disk cache:** the `<Folder>/cache` folder is created only if a non-built-in icon is actually requested.

Measured in a live client (8 tabs, 365 elements, 24 keybinds):

| | 2.0 | 2.1 |
| --- | --- | --- |
| Build the window | 142 ms | 75 ms |
| 200 × `RefreshKeybinds()` | 908 ms | 6 ms |
| Global input connections | 115 | 3 |

## Executor support

| Function | Used for | Without it |
| --- | --- | --- |
| `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder` | Config file, icon cache | Settings only live in memory (a warning toast says so) |
| `getcustomasset` | Background and logo images from links | Asset ids still work; links don't |
| `listfiles`, `delfile` | Clear image cache | The button removes nothing |
| `setclipboard` | Export, Copy JobId | Shown in a toast or printed to the console |
| `gethui` / `protectgui` | Protecting the GUI | Falls back to CoreGui, then PlayerGui |
| `getgenv` | Replacing the old window when re-run | `_G` |
| `identifyexecutor` | Info tab | Shows "Unknown" |

## Credits

- Icons: [Lucide](https://lucide.dev) (ISC). The Roblox asset ids come from [Fluent](https://github.com/dawid-scripts/Fluent)'s icon list (MIT), which MacKit downloads at runtime for icons it doesn't have built in.
- API shape: modelled on [ModedUI](https://github.com/XITHHUB/ModedUI) / Fluent, so scripts written for them are easy to port.
