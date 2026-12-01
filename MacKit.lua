--[[
	MacKit 2 — macOS Sonoma-style UI library for Roblox with a ModedUI-style API.
	Built from Frame, TextLabel, TextButton, TextBox, ImageLabel, CanvasGroup, UICorner, UIStroke,
	UIGradient, UIPadding, UIListLayout, UIScale and TweenService. Full docs: README.md.

	local MacKit = loadstring(game:HttpGet("https://raw.githubusercontent.com/XITHHUB/Mackit-for-roblox/main/MacKit.lua"))()
	local Window = MacKit:CreateWindow({ Title = "My Hub", Folder = "MyHub" }) -- MyHub/<PlayerName>.json
	local Main = Window:Tab("Main", "home", { Description = "Shown in a header card", Color = Color3.fromHex("#0A84FF") })
	local Combat = Main:Section("Combat")
	Combat:Toggle("AutoParry", { Title = "Auto parry", Default = false, Callback = function(v) end })

	Elements (on a Section, or straight on a Tab). Value elements take (id, config); the id is the save
	key and Window.Options[id] is the element. Callbacks run once with the loaded value, then once per
	real change, always inside pcall (errors become Error toasts).
	  Toggle(id, { Title, Description, Default, Color = "Green"?, Callback(bool) })
	  Checkbox(id, { Title, Default, Callback(bool) })
	  Slider(id, { Title, Description, Min, Max, Default, Rounding, Suffix, Callback(number) })
	  Input(id, { Title, Default, Placeholder, MaxLength, Finished, Numeric, Min, Max, Decimals, Callback })
	  Dropdown(id, { Title, Values, Default, Multi, AllowNull, Callback(value) | Callback(set, list) })
	  Segmented(id, { Title, Values, Default, Callback(value) })
	  Radio(id, { Title, Values, Default, Callback(value) })
	  Colorpicker(id, { Title, Default, Transparency, Callback(color, transparency) })
	  Keybind(id, { Title, Default = "E", Mode = "Toggle"|"Hold"|"Always", Callback, ChangedCallback })
	  Paragraph(id?, { Title, Content })   Button({ Title, Description, Style, Callback })
	  Buttons({ {Title, Style, Callback}, ... })   Label(text|{Text, Icon})   Separator()
	  Progress({ Title, Value | Indeterminate })   Spinner({ Title, Caption })
	Every element: Tooltip, Keywords, Save = false. Methods: SetValue, OnChanged, Hide/Show/SetVisible/
	IsVisible, Lock(reason)/Unlock/SetLocked/IsLocked. Tabs and sections have the same hide/lock methods.

	Window: Tab, GetTab, SelectTab, HideTab, ShowTab, LockTab, UnlockTab, Notify(title, content,
	duration, type), Confirm, Dialog, Connect, OnUnload, RefreshDropdown, RefreshKeybinds, SetLogo,
	SetTheme, SetAccent, Toggle(open), IsReady, Finalize, Unload, Reload, Options, Config.
	Config: Save, Load, Reset, Delete, Switch, Create, Duplicate, Rename, Profiles, Current, Path,
	HasFileAccess, Export, Import.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local MacKit = { Version = "2.2.0" }

--════════════════════════════════════════════════════════════════════════════
-- Basics
--════════════════════════════════════════════════════════════════════════════
local function hex(s)
	return Color3.fromHex(s)
end

local THEMES = {
	Light = {
		Window = hex("F5F5F7"), Sidebar = hex("E9E9ED"), Surface = hex("FFFFFF"),
		Stroke = hex("000000"), StrokeT = 0.9, Text = hex("1D1D1F"), Sec = hex("6E6E73"),
		Control = hex("E5E5EA"), ControlHover = hex("DADADF"), ControlDown = hex("D1D1D6"),
		Popup = hex("FFFFFF"), PopupHover = hex("F2F2F4"), Field = hex("FFFFFF"), SegOn = hex("FFFFFF"),
		Menu = hex("FAFAFC"), Box = hex("000000"), BoxT = 0.75, Keycap = hex("F5F5F7"),
		Hover = hex("000000"), HoverT = 0.95, ScrimT = 0.82, Tooltip = hex("28282A"), Danger = hex("D70015"),
	},
	Dark = {
		Window = hex("1E1E1E"), Sidebar = hex("2A2A2C"), Surface = hex("2C2C2E"),
		Stroke = hex("FFFFFF"), StrokeT = 0.9, Text = hex("F5F5F7"), Sec = hex("98989D"),
		Control = hex("3A3A3C"), ControlHover = hex("48484A"), ControlDown = hex("545456"),
		Popup = hex("3A3A3C"), PopupHover = hex("444446"), Field = hex("1C1C1E"), SegOn = hex("636366"),
		Menu = hex("2C2C2E"), Box = hex("FFFFFF"), BoxT = 0.72, Keycap = hex("3A3A3C"),
		Hover = hex("FFFFFF"), HoverT = 0.94, ScrimT = 0.6, Tooltip = hex("3A3A3C"), Danger = hex("FF6961"),
	},
}
MacKit.Themes = THEMES
local GREEN, ORANGE, RED, RED_FILL = hex("30D158"), hex("FF9F0A"), hex("FF453A"), hex("D92C20")
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

-- Lucide icons (asset ids from Fluent's icon set). Others load on demand, cached in <Folder>/cache.
local ICONS = {
	home = 10723407389, settings = 10734950309, info = 10723415903, user = 10747373176, code = 10709810463,
	search = 10734943674, lock = 10723434711, frown = 10723394681, hourglass = 10723407498, book = 10709781824,
	coins = 10709811110, map = 10734886202, eye = 10723346959, ["sliders-horizontal"] = 10734963191,
	["gamepad-2"] = 10723395215, keyboard = 10723416765, bell = 10709775704, check = 10709790644, x = 10747384394,
	["alert-triangle"] = 10709753149, ["alert-circle"] = 10709752996, ["check-circle"] = 10709790387,
	["x-circle"] = 10747383819, palette = 10734910430, save = 10734941499, folder = 10723387563,
	["refresh-cw"] = 10734933222, ["log-out"] = 10723434906, copy = 10709812159, list = 10723433811,
	star = 10734966248, shield = 10734951847, wrench = 10747383470, bug = 10709782845, package = 10734909540,
	sprout = 10734965572, trees = 10747363016, crosshair = 10709818534, bot = 10709782230, users = 10747373426,
	timer = 10734984606, ["dollar-sign"] = 10723343958, anchor = 10709761530, navigation = 10734906744,
	compass = 10709811445,
}
local ICON_SOURCE = "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/src/Icons.lua"
local fullIcons

local FILES = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	and type(makefolder) == "function" and type(isfolder) == "function"

local function loadFullIcons(folder)
	if fullIcons ~= nil then
		return fullIcons
	end
	fullIcons = false
	pcall(function()
		local path = folder and (folder .. "/cache/lucide.lua")
		local src = path and FILES and isfile(path) and readfile(path) or nil
		if not src then
			src = game:HttpGet(ICON_SOURCE)
			if path and FILES then
				pcall(function()
					if not isfolder(folder .. "/cache") then makefolder(folder .. "/cache") end
					writefile(path, src)
				end)
			end
		end
		local t = loadstring(src)()
		fullIcons = type(t) == "table" and t.assets or false
	end)
	return fullIcons
end

function MacKit.Icon(name, folder)
	if name == nil or name == "" then
		return nil
	end
	if type(name) == "number" or tostring(name):match("^%d+$") then
		return "rbxassetid://" .. tostring(name)
	end
	if tostring(name):find("rbxasset") then
		return name
	end
	if ICONS[name] then
		return "rbxassetid://" .. ICONS[name]
	end
	local full = loadFullIcons(folder)
	return full and full["lucide-" .. name] or nil
end

--════════════════════════════════════════════════════════════════════════════
-- Images from links (backgrounds, logos)
-- Roblox only shows PNG/JPG, so other formats go through a converter (wsrv.nl by default:
-- it downloads the link itself and returns a PNG). GIFs are split into frames and animated.
-- Everything is cached in <Folder>/cache, so a link is only downloaded once.
--════════════════════════════════════════════════════════════════════════════
local DEFAULT_CONVERTER = "https://wsrv.nl/?url=%s&output=png"
local imageJobs = {} -- url -> waiting callbacks, so two requests for one link download once

local function httpGet(url)
	local ok, body, code = pcall(function()
		local req = request or http_request or (syn and syn.request)
		if req then
			local r = req({ Url = url, Method = "GET" })
			return r.Body, r.StatusCode
		end
		return game:HttpGet(url), 200
	end)
	if not ok or type(body) ~= "string" or (tonumber(code) or 200) >= 400 then
		return nil
	end
	return body
end

local function sniff(bytes)
	if type(bytes) ~= "string" or #bytes < 12 then
		return nil
	end
	local h = bytes:sub(1, 12)
	if h:sub(1, 4) == "\137PNG" then return "png" end
	if h:sub(1, 2) == "\255\216" then return "jpg" end
	if h:sub(1, 3) == "GIF" then return "gif" end
	if h:sub(1, 4) == "RIFF" and h:sub(9, 12) == "WEBP" then return "webp" end
	if h:sub(5, 8) == "ftyp" then return "avif" end
	if h:sub(1, 2) == "BM" then return "bmp" end
	if h:match("^%s*<") then return "html" end
	return "other"
end

local function hashOf(s)
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + s:byte(i)) % 4294967296
	end
	return string.format("%08x", h)
end

-- turns share/page links into direct image links
local function normalizeImageUrl(url)
	url = tostring(url or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local user, repo, rest = url:match("^https?://github%.com/([^/]+)/([^/]+)/blob/(.+)$")
	if user then
		return ("https://raw.githubusercontent.com/%s/%s/%s"):format(user, repo, rest)
	end
	local imgur = url:match("^https?://imgur%.com/([%w]+)$") or url:match("^https?://www%.imgur%.com/([%w]+)$")
	if imgur then
		return "https://i.imgur.com/" .. imgur .. ".png" -- imgur serves the real format whatever the extension
	end
	if url:find("dropbox%.com") then
		url = url:gsub("([?&])dl=0", "%1raw=1")
		if not url:find("raw=1") and not url:find("dl=1") then
			url = url .. (url:find("?", 1, true) and "&" or "?") .. "raw=1"
		end
	end
	return url
end

-- frame delays (seconds) of a GIF, read from its blocks; one entry per frame
local function gifDelays(b)
	if #b < 13 then
		return {}
	end
	local pos = 14
	local flags = b:byte(11)
	if bit32.band(flags, 0x80) ~= 0 then
		pos += 3 * 2 ^ (bit32.band(flags, 7) + 1)
	end
	local delays, pending = {}, nil
	local function skipBlocks()
		while true do
			local size = b:byte(pos)
			if not size then
				return false
			end
			pos += 1
			if size == 0 then
				return true
			end
			pos += size
		end
	end
	while pos <= #b do
		local c = b:byte(pos)
		if c == 0x21 then -- extension
			if b:byte(pos + 1) == 0xF9 and b:byte(pos + 5) then -- graphic control: delay in 1/100 s
				pending = (b:byte(pos + 4) + b:byte(pos + 5) * 256) / 100
			end
			pos += 2
			if not skipBlocks() then break end
		elseif c == 0x2C then -- image
			local f = b:byte(pos + 9) or 0
			pos += 10
			if bit32.band(f, 0x80) ~= 0 then
				pos += 3 * 2 ^ (bit32.band(f, 7) + 1)
			end
			pos += 1 -- LZW code size
			if not skipBlocks() then break end
			table.insert(delays, (pending and pending >= 0.02) and pending or 0.1)
			pending = nil
		else
			break -- 0x3B trailer, or something unexpected
		end
	end
	return delays
end

-- GIF LZW: decodes one frame's image data into palette indices (a buffer of npix bytes)
local function lzwDecode(data, minCode, npix, tick)
	local out = buffer.create(npix)
	local src = buffer.fromstring(data)
	local srcLen = #data
	local clear = bit32.lshift(1, minCode)
	local eoi = clear + 1
	local codeSize = minCode + 1
	local codeMask = bit32.lshift(1, codeSize) - 1
	local nextCode = eoi + 1
	local prefix, suffix, first, length = table.create(4096, -1), table.create(4096, 0), table.create(4096, 0), table.create(4096, 0)
	for i = 0, clear - 1 do
		prefix[i], suffix[i], first[i], length[i] = -1, i, i, 1
	end
	local prev = -1
	local bitPos, totalBits = 0, srcLen * 8
	local outPos = 0
	local n = 0
	while bitPos + codeSize <= totalBits and outPos < npix do
		n += 1
		if n % 4096 == 0 then
			tick()
		end
		local byte = bit32.rshift(bitPos, 3)
		local raw = buffer.readu8(src, byte)
		if byte + 1 < srcLen then raw += buffer.readu8(src, byte + 1) * 256 end
		if byte + 2 < srcLen then raw += buffer.readu8(src, byte + 2) * 65536 end
		local code = bit32.band(bit32.rshift(raw, bitPos % 8), codeMask)
		bitPos += codeSize
		if code == clear then
			codeSize = minCode + 1
			codeMask = bit32.lshift(1, codeSize) - 1
			nextCode = eoi + 1
			prev = -1
		elseif code == eoi then
			break
		else
			if prev ~= -1 then
				if code > nextCode then
					break -- corrupt stream
				end
				-- new entry = prev string + first char of this one (KwKwK case: code == nextCode)
				if nextCode < 4096 then
					local firstChar = code < nextCode and first[code] or first[prev]
					prefix[nextCode], suffix[nextCode] = prev, firstChar
					first[nextCode], length[nextCode] = first[prev], length[prev] + 1
					nextCode += 1
					if nextCode == codeMask + 1 and codeSize < 12 then
						codeSize += 1
						codeMask = bit32.lshift(1, codeSize) - 1
					end
				end
			elseif code >= clear then
				break -- first code after a clear must be a literal
			end
			-- write the string for `code`, back to front
			local len = length[code]
			local p = outPos + len - 1
			local c = code
			while c ~= -1 do
				if p < npix then
					buffer.writeu8(out, p, suffix[c])
				end
				p -= 1
				c = prefix[c]
			end
			outPos += len
			prev = code
		end
	end
	return out
end

--[[ MacKit.DecodeGif(bytes, options) decodes a GIF in Luau and hands every frame to options.OnFrame as a
	24-bit BMP string (Roblox shows BMP through getcustomasset) plus its delay in seconds. Handles global /
	local colour tables, transparency, interlacing, frame offsets and all disposal methods.
	options: MaxWidth (480; frames are scaled down to this), MaxFrames (300; extra frames are merged into
	the previous one's delay), OnFrame(bmp, delay), OnProgress(done, total). Yields between frames. ]]
function MacKit.DecodeGif(raw, options)
	options = options or {}
	assert(type(buffer) == "table", "this executor has no buffer library")
	local b = buffer.fromstring(raw)
	local len = #raw
	assert(len > 13 and raw:sub(1, 3) == "GIF", "not a GIF")
	local W, H = buffer.readu16(b, 6), buffer.readu16(b, 8)
	assert(W > 0 and H > 0 and W <= 4096 and H <= 4096, "bad GIF size")
	local flags = buffer.readu8(b, 10)
	local pos = 13
	local gct = nil -- byte offset of the global colour table
	if bit32.band(flags, 0x80) ~= 0 then
		gct = pos
		pos += 3 * bit32.lshift(1, bit32.band(flags, 7) + 1)
	end
	local total = #gifDelays(raw)
	local keepEvery = math.max(1, math.ceil(total / (options.MaxFrames or 300)))

	-- output size (scaled down, never up) and the nearest-neighbour column map
	local outW = math.min(W, options.MaxWidth or 480)
	local outH = math.max(1, math.floor(H * outW / W + 0.5))
	local colMap = table.create(outW, 0)
	for x = 0, outW - 1 do
		colMap[x] = math.floor(x * W / outW) * 3
	end
	local rowSize = math.ceil(outW * 3 / 4) * 4
	local bmpSize = 54 + rowSize * outH
	local function bmpFrom(canvas)
		local out = buffer.create(bmpSize)
		buffer.writestring(out, 0, "BM")
		buffer.writeu32(out, 2, bmpSize)
		buffer.writeu32(out, 10, 54)
		buffer.writeu32(out, 14, 40)
		buffer.writei32(out, 18, outW)
		buffer.writei32(out, 22, outH) -- positive height = rows stored bottom-up
		buffer.writeu16(out, 26, 1)
		buffer.writeu16(out, 28, 24)
		buffer.writeu32(out, 34, rowSize * outH)
		for oy = 0, outH - 1 do
			if oy % 16 == 0 then
				tick()
			end
			local srcRow = math.floor(oy * H / outH) * W * 3
			local dst = 54 + (outH - 1 - oy) * rowSize
			for ox = 0, outW - 1 do
				local s = srcRow + colMap[ox]
				buffer.writeu8(out, dst, buffer.readu8(canvas, s + 2)) -- B
				buffer.writeu8(out, dst + 1, buffer.readu8(canvas, s + 1)) -- G
				buffer.writeu8(out, dst + 2, buffer.readu8(canvas, s)) -- R
				dst += 3
			end
		end
		return buffer.tostring(out)
	end

	local canvas = buffer.create(W * H * 3) -- RGB, starts black
	-- work in ~8 ms slices so the game keeps its frame rate while a big GIF decodes
	local sliceStart = os.clock()
	local function tick()
		if os.clock() - sliceStart > 0.008 then
			task.wait()
			sliceStart = os.clock()
		end
	end
	local disposal, transparent, delay = 0, nil, 0.1
	local frameNo, pendingDelay = 0, 0
	local palR, palG, palB = table.create(256, 0), table.create(256, 0), table.create(256, 0)
	while pos < len do
		local c = buffer.readu8(b, pos)
		if c == 0x21 then -- extension
			if buffer.readu8(b, pos + 1) == 0xF9 and pos + 6 < len then -- graphic control
				local packed = buffer.readu8(b, pos + 3)
				disposal = bit32.band(bit32.rshift(packed, 2), 7)
				local d = buffer.readu16(b, pos + 4) / 100
				delay = d >= 0.02 and d or 0.1 -- browsers treat 0–0.01 s as 0.1 s
				transparent = bit32.band(packed, 1) ~= 0 and buffer.readu8(b, pos + 6) or nil
			end
			pos += 2
			while pos < len do
				local s = buffer.readu8(b, pos)
				pos += 1
				if s == 0 then break end
				pos += s
			end
		elseif c == 0x2C then -- image
			local fx, fy = buffer.readu16(b, pos + 1), buffer.readu16(b, pos + 3)
			local fw, fh = buffer.readu16(b, pos + 5), buffer.readu16(b, pos + 7)
			local f = buffer.readu8(b, pos + 9)
			pos += 10
			local ct, ctSize = gct, gct and bit32.lshift(1, bit32.band(flags, 7) + 1) or 0
			if bit32.band(f, 0x80) ~= 0 then
				ct = pos
				ctSize = bit32.lshift(1, bit32.band(f, 7) + 1)
				pos += 3 * ctSize
			end
			for i = 0, 255 do
				if ct and i < ctSize then
					palR[i], palG[i], palB[i] = buffer.readu8(b, ct + i * 3), buffer.readu8(b, ct + i * 3 + 1), buffer.readu8(b, ct + i * 3 + 2)
				else
					palR[i], palG[i], palB[i] = 0, 0, 0
				end
			end
			local interlaced = bit32.band(f, 0x40) ~= 0
			local minCode = buffer.readu8(b, pos)
			pos += 1
			local chunks = {}
			while pos < len do
				local s = buffer.readu8(b, pos)
				pos += 1
				if s == 0 then break end
				table.insert(chunks, buffer.readstring(b, pos, math.min(s, len - pos)))
				pos += s
			end
			local saved = nil
			if disposal == 3 then -- "restore to previous": remember the canvas before drawing
				saved = buffer.create(W * H * 3)
				buffer.copy(saved, 0, canvas, 0)
			end
			local npix = fw * fh
			if npix > 0 then
				local idx = lzwDecode(table.concat(chunks), minCode, npix, tick)
				-- interlaced rows come in 4 passes: 0,8,16… then 4,12… then 2,6… then 1,3…
				local rowOf = table.create(fh, 0)
				if interlaced then
					local r = 0
					for _, pass in ipairs({ { 0, 8 }, { 4, 8 }, { 2, 4 }, { 1, 2 } }) do
						for y = pass[1], fh - 1, pass[2] do
							rowOf[r] = y
							r += 1
						end
					end
				else
					for y = 0, fh - 1 do rowOf[y] = y end
				end
				local i = 0
				for r = 0, fh - 1 do
					if r % 16 == 0 then
						tick()
					end
					local cy = fy + rowOf[r]
					if cy < H then
						local base = (cy * W + fx) * 3
						for x = 0, fw - 1 do
							local v = buffer.readu8(idx, i + x)
							if v ~= transparent and fx + x < W then
								local o = base + x * 3
								buffer.writeu8(canvas, o, palR[v])
								buffer.writeu8(canvas, o + 1, palG[v])
								buffer.writeu8(canvas, o + 2, palB[v])
							end
						end
					end
					i += fw
				end
			end
			frameNo += 1
			pendingDelay += delay
			if (frameNo - 1) % keepEvery == keepEvery - 1 or frameNo == total then
				options.OnFrame(bmpFrom(canvas), pendingDelay)
				pendingDelay = 0
			end
			if options.OnProgress then
				options.OnProgress(frameNo, total)
			end
			-- disposal of this frame before the next one is drawn
			if disposal == 2 then
				for y = fy, math.min(fy + fh, H) - 1 do
					buffer.fill(canvas, (y * W + fx) * 3, 0, math.max(0, math.min(fw, W - fx)) * 3)
				end
			elseif disposal == 3 and saved then
				canvas = saved
			end
			disposal, transparent, delay = 0, nil, 0.1
			tick()
		else
			break -- 0x3B trailer or junk
		end
	end
	return frameNo
end

--[[ MacKit.LoadImage(url, folder?, options?, onProgress?) -> { frames = { contentId… }, delays = { s… }, kind } | nil, err
	options: ImageConverter (format string with %s, or false), MaxGifFrames (300), GifWidth (480) ]]
function MacKit.LoadImage(url, folder, options, onProgress)
	options = options or {}
	if url == nil or url == "" then
		return nil, "No link given."
	end
	if type(url) == "number" or tostring(url):match("^%d+$") then
		return { frames = { "rbxassetid://" .. tostring(url) }, delays = { 0 }, kind = "asset" }
	end
	if tostring(url):find("^rbxasset") then
		return { frames = { url }, delays = { 0 }, kind = "asset" }
	end
	if not FILES or type(getcustomasset) ~= "function" then
		return nil, "This executor can't show images from links (needs writefile + getcustomasset). Use an rbxassetid instead."
	end
	url = normalizeImageUrl(url)
	folder = (folder or "MacKit") .. "/cache"
	pcall(function()
		local root = folder:match("^(.-)/cache$")
		if root and not isfolder(root) then makefolder(root) end
		if not isfolder(folder) then makefolder(folder) end
	end)
	local key = hashOf("v2|" .. url) -- v2: GIFs keep up to 150 frames (older caches kept 48)
	local metaPath = folder .. "/img_" .. key .. ".json"
	local progress = function(msg)
		if onProgress then pcall(onProgress, msg) end
	end

	-- cached?
	local okMeta, meta = pcall(function()
		return isfile(metaPath) and HttpService:JSONDecode(readfile(metaPath)) or nil
	end)
	if okMeta and type(meta) == "table" and type(meta.files) == "table" and #meta.files > 0 then
		local frames, okAll = {}, true
		for _, p in ipairs(meta.files) do
			if not isfile(p) then okAll = false break end
			local okA, id = pcall(getcustomasset, p)
			if not okA then okAll = false break end
			table.insert(frames, id)
		end
		if okAll then
			return { frames = frames, delays = meta.delays or { 0 }, kind = meta.kind or "png", cached = true }
		end
	end

	-- one download per link at a time
	if imageJobs[url] then
		local waiting = coroutine.running()
		table.insert(imageJobs[url], waiting)
		return coroutine.yield()
	end
	imageJobs[url] = {}
	local function finish(res, err)
		local waiting = imageJobs[url]
		imageJobs[url] = nil
		for _, co in ipairs(waiting or {}) do
			task.spawn(co, res, err)
		end
		return res, err
	end

	local converter = options.ImageConverter
	if converter == nil then converter = DEFAULT_CONVERTER end
	local function convert(extra)
		if not converter then return nil end
		local out = httpGet(converter:format(HttpService:UrlEncode(url)) .. (extra or ""))
		local k = sniff(out)
		return (k == "png" or k == "jpg") and out or nil
	end

	progress("Downloading…")
	local raw = httpGet(url)
	local kind = sniff(raw)
	if not raw or not kind or kind == "html" then
		-- some hosts refuse plain downloads; the converter fetches it its own way
		progress("Trying the converter…")
		local png = convert()
		if png then
			raw, kind = png, "png"
		elseif kind == "html" then
			return finish(nil, "That link is a web page, not an image. Use the direct image link (right-click the image → Copy image address).")
		else
			return finish(nil, "Couldn't download that link. Check it opens in a browser (Discord links expire after about a day).")
		end
	end

	local files, delays = {}, {}
	if kind == "png" or kind == "jpg" then
		local p = folder .. "/img_" .. key .. "." .. kind
		writefile(p, raw)
		files, delays = { p }, { 0 }
	elseif kind == "gif" then
		-- 1) decode it here, in Luau: fast, every frame, nothing sent anywhere
		local okDecode, why = pcall(MacKit.DecodeGif, raw, {
			MaxWidth = options.GifWidth or 480,
			MaxFrames = options.MaxGifFrames or 300,
			OnProgress = function(done, total) progress(string.format("Decoding GIF frame %d / %d…", done, total)) end,
			OnFrame = function(bmp, delay)
				local p = string.format("%s/img_%s_%03d.bmp", folder, key, #files + 1)
				writefile(p, bmp)
				table.insert(files, p)
				table.insert(delays, delay)
				if #files == 1 and options.OnFirstFrame then
					pcall(options.OnFirstFrame, getcustomasset(p)) -- show it while the rest decode
				end
			end,
		})
		if not okDecode or #files == 0 then
			warn("[MacKit] couldn't decode the GIF here (" .. tostring(why) .. "), using the converter")
			files, delays = {}, {}
			-- 2) fallback: let the converter render each frame (slow: it decodes up to every frame)
			local all = gifDelays(raw)
			local n = #all
			local step = math.max(1, math.ceil(n / (options.MaxGifFrames or 150)))
			if n <= 1 then
				local png = convert()
				if not png then return finish(nil, "Couldn't convert the GIF (converter unreachable).") end
				local p = folder .. "/img_" .. key .. ".png"
				writefile(p, png)
				files, delays = { p }, { 0 }
			else
				local picks = {}
				for i = 0, n - 1, step do
					local d = 0
					for j = i + 1, math.min(i + step, n) do
						d += all[j]
					end
					table.insert(picks, { page = i, delay = d })
				end
				-- 6 at a time: more makes the free converter throttle (16 at a time was slower than 8)
				local results, nextIndex, done, running = {}, 1, 0, 0
				local width = options.GifWidth or 480
				for _ = 1, math.min(6, #picks) do
					running += 1
					task.spawn(function()
						while nextIndex <= #picks do
							local k = nextIndex
							nextIndex += 1
							results[k] = convert(string.format("&page=%d&w=%d&we", picks[k].page, width)) or false
							done += 1
							progress(string.format("Converting GIF frames %d / %d…", done, #picks))
						end
						running -= 1
					end)
				end
				while running > 0 do
					task.wait()
				end
				for k, pick in ipairs(picks) do
					local png = results[k]
					if png then
						local p = string.format("%s/img_%s_%03d.png", folder, key, #files + 1)
						writefile(p, png)
						table.insert(files, p)
						table.insert(delays, pick.delay)
					elseif #delays > 0 then
						delays[#delays] += pick.delay -- a frame failed: hold the previous one longer
					end
				end
				if #files == 0 then
					return finish(nil, "Couldn't convert the GIF (converter unreachable).")
				end
			end
		end
	else -- webp, avif, bmp, anything else: let the converter turn it into a PNG
		progress("Converting " .. kind:upper() .. "…")
		local png = convert()
		if not png then
			return finish(nil, converter and "Couldn't convert that image (converter unreachable or unsupported file)." or "That format needs the image converter, which is turned off.")
		end
		local p = folder .. "/img_" .. key .. ".png"
		writefile(p, png)
		files, delays = { p }, { 0 }
	end

	pcall(writefile, metaPath, HttpService:JSONEncode({ url = url, kind = kind, files = files, delays = delays }))
	local frames = {}
	for _, p in ipairs(files) do
		table.insert(frames, getcustomasset(p))
	end
	return finish({ frames = frames, delays = delays, kind = kind })
end

-- removes every cached image; returns how many files were deleted
function MacKit.ClearImageCache(folder)
	local n = 0
	pcall(function()
		for _, p in ipairs(listfiles((folder or "MacKit") .. "/cache")) do
			if tostring(p):match("img_[%x]+") then
				delfile(p)
				n += 1
			end
		end
	end)
	return n
end

local FONT_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
local fontCache = {}
local function font(weight)
	weight = weight or Enum.FontWeight.Regular
	if not fontCache[weight] then
		local ok, f = pcall(Font.new, FONT_FAMILY, weight)
		fontCache[weight] = ok and f or Font.fromEnum(Enum.Font.Gotham)
	end
	return fontCache[weight]
end
local W_REG, W_MED, W_SEMI, W_BOLD = Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold

local Q_OUT = Enum.EasingStyle.Quint
local D_OUT = Enum.EasingDirection.Out
-- TweenInfo objects are immutable: build each (style, direction, time) once and reuse it
local tweenInfos = {}
local function tinfo(t, style, dir)
	local byStyle = tweenInfos[style]
	if not byStyle then byStyle = {} tweenInfos[style] = byStyle end
	local byDir = byStyle[dir]
	if not byDir then byDir = {} byStyle[dir] = byDir end
	local ti = byDir[t]
	if not ti then ti = TweenInfo.new(t, style, dir) byDir[t] = ti end
	return ti
end
local function tween(inst, props, t, style, dir)
	local tw = TweenService:Create(inst, tinfo(t or 0.2, style or Q_OUT, dir or D_OUT), props)
	tw:Play()
	return tw
end

local function new(class, props)
	local inst = Instance.new(class)
	if props then
		local parent = props.Parent
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
		if parent then
			inst.Parent = parent -- parent last: property writes on an unparented instance are cheap
		end
	end
	return inst
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r), Parent = p })
end

local function padding(p, t, r, b, l)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or t),
		PaddingBottom = UDim.new(0, b or t), PaddingLeft = UDim.new(0, l or r or t), Parent = p,
	})
end

local function list(p, gap, dir, halign, valign)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap or 0), FillDirection = dir or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top, Parent = p,
	})
end

local function mix(c, toward, k)
	return Color3.new(c.R * k + toward.R * (1 - k), c.G * k + toward.G * (1 - k), c.B * k + toward.B * (1 - k))
end

local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Touch-only device (phone, or tablet without a mouse). Roblox fires MouseEnter on a tap but often
-- never the matching MouseLeave, so hover effects would stick on: on touch they aren't connected at all.
local TOUCH = UIS.TouchEnabled and not UIS.MouseEnabled
MacKit.IsMobile = TOUCH
local function onEnter(inst, fn)
	if not TOUCH then inst.MouseEnter:Connect(fn) end
end
local function onLeave(inst, fn)
	if not TOUCH then inst.MouseLeave:Connect(fn) end
end

local function mount(gui)
	local spots = {}
	pcall(function()
		local h = gethui and gethui()
		if typeof(h) == "Instance" and not h:IsA("LayerCollector") then
			table.insert(spots, h)
		end
	end)
	pcall(function()
		table.insert(spots, game:GetService("CoreGui"))
	end)
	table.insert(spots, LP:WaitForChild("PlayerGui"))
	for _, p in ipairs(spots) do
		if pcall(function() gui.Parent = p end) and gui.Parent == p then
			return p
		end
	end
end

local KEY_NAMES = {
	LeftShift = "⇧ Shift", RightShift = "⇧ Shift", LeftControl = "Ctrl", RightControl = "Right Ctrl",
	LeftAlt = "Alt", RightAlt = "Right Alt", Return = "Return", Backspace = "⌫", Space = "Space",
	Tab = "Tab", Escape = "Esc", MouseButton1 = "Left Click", MouseButton2 = "Right Click", MouseButton3 = "Middle Click",
}
local function keyName(k)
	if not k or k == "" then
		return "None"
	end
	return KEY_NAMES[k] or k
end
local function keyString(k)
	if typeof(k) == "EnumItem" then
		return k.Name
	end
	return type(k) == "string" and k or nil
end

local function round(v, decimals)
	local m = 10 ^ (decimals or 0)
	return math.floor(v * m + 0.5) / m
end

local function encodeColor(c, a)
	return { R = math.floor(c.R * 255 + 0.5), G = math.floor(c.G * 255 + 0.5), B = math.floor(c.B * 255 + 0.5), A = a }
end
local function decodeColor(t)
	if type(t) == "table" and tonumber(t.R) and tonumber(t.G) and tonumber(t.B) then
		return Color3.fromRGB(t.R, t.G, t.B), tonumber(t.A)
	end
end

-- chevron and check mark drawn from bars (no image assets needed)
local function chevron(parent, cx, cy, up, color, z)
	for side = -1, 1, 2 do
		new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx + side * 1.4, cy),
			Size = UDim2.fromOffset(4.2, 1.5), Rotation = (up and 45 or -45) * side,
			BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z, Parent = parent,
		})
	end
end

local function checkmark(parent, size, color, z)
	local k = size / 16
	local a = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6.1 * k, 9.2 * k), Size = UDim2.fromOffset(5 * k, 1.9 * k),
		Rotation = 45, BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z, Parent = parent,
	})
	local b = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9.9 * k, 7.6 * k), Size = UDim2.fromOffset(9.4 * k, 1.9 * k),
		Rotation = -50, BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z, Parent = parent,
	})
	corner(a, 1)
	corner(b, 1)
	return { a, b }
end

local SHADOW = "rbxassetid://6014261993"
local function shadow(parent, transparency, z, grow)
	grow = grow or 34
	return new("ImageLabel", {
		Name = "Shadow", BackgroundTransparency = 1, Image = SHADOW, ImageColor3 = BLACK,
		ImageTransparency = transparency, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450),
		Position = UDim2.fromOffset(-grow, -grow + 8), Size = UDim2.new(1, grow * 2, 1, grow * 2), ZIndex = z or 0, Parent = parent,
	})
end

--════════════════════════════════════════════════════════════════════════════
-- Classes
--════════════════════════════════════════════════════════════════════════════
local Window = {}
Window.__index = Window
local Tab = {}
local Section = {}
Section.__index = Section
local Element = {}
Element.__index = Element

-- hide / lock, shared by tabs, sections and elements
local Lockable = {}
function Lockable:SetVisible(v)
	self._hidden = not v
	self:_applyVisible()
end
function Lockable:Hide() self:SetVisible(false) end
function Lockable:Show() self:SetVisible(true) end
function Lockable:IsVisible() return not self._hidden end
function Lockable:SetLocked(v, why)
	self._locked = v == true
	self._why = why or self._why
	self:_applyLock()
end
function Lockable:Lock(why) self:SetLocked(true, why) end
function Lockable:Unlock() self:SetLocked(false) end
function Lockable:IsLocked() return self._locked == true end
for k, f in pairs(Lockable) do
	Tab[k], Section[k], Element[k] = f, f, f
end

local ELEMENTS = {
	Toggle = true, Checkbox = true, Slider = true, Input = true, Dropdown = true, Segmented = true, Radio = true,
	Colorpicker = true, Keybind = true, Paragraph = true, Button = true, Buttons = true, Label = true,
	Separator = true, Progress = true, Spinner = true,
}
-- Tab:Toggle(...) / Tab:AddToggle(...) forward to the tab's current section; built once, plain lookups
for k in pairs(ELEMENTS) do
	local function fwd(self, ...)
		return Section[k](self:_section(), ...)
	end
	Tab[k], Tab["Add" .. k] = fwd, fwd
end
Tab.__index = Tab

--════════════════════════════════════════════════════════════════════════════
-- Config (one JSON file per player, many profiles)
--════════════════════════════════════════════════════════════════════════════
local CONFIG_VERSION = 1

local function makeConfig(W, opts)
	local C = { HasFileAccess = FILES }
	local path = W.Folder .. "/" .. LP.Name .. ".json"
	local data = {
		ConfigVersion = CONFIG_VERSION, Player = LP.Name, AutoLoad = true,
		AutoSave = opts.AutoSave ~= false, AutoSaveDelay = math.clamp(tonumber(opts.AutoSaveDelay) or 1, 0.5, 10),
		LastProfile = "Default", Profiles = {},
	}
	local lastBody
	if FILES then
		pcall(function()
			if not isfolder(W.Folder) then makefolder(W.Folder) end
		end)
		local okRead, raw = pcall(function() return isfile(path) and readfile(path) or nil end)
		if okRead and raw then
			local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok and type(dec) == "table" and type(dec.Profiles) == "table" then
				for k, v in pairs(dec) do data[k] = v end
				data.AutoSaveDelay = math.clamp(tonumber(data.AutoSaveDelay) or 1, 0.5, 10)
			else
				pcall(writefile, path .. ".bak", raw)
				W._corrupt = true
			end
		end
	end
	local function blank()
		return { Values = {}, Overlays = {}, SavedAt = 0 }
	end
	if type(data.Profiles[data.LastProfile]) ~= "table" then
		data.LastProfile = next(data.Profiles) or "Default"
		data.Profiles[data.LastProfile] = data.Profiles[data.LastProfile] or blank()
	end
	for _, p in pairs(data.Profiles) do
		p.Values = type(p.Values) == "table" and p.Values or {}
		p.Overlays = type(p.Overlays) == "table" and p.Overlays or {}
	end
	local function prof()
		return data.Profiles[data.LastProfile]
	end
	C._data = data
	function C._peek(id)
		return prof().Values[id]
	end
	function C._profile()
		return prof()
	end
	function C.Path() return path end
	function C.Current() return data.LastProfile end
	function C.Profiles()
		local out = {}
		for name in pairs(data.Profiles) do table.insert(out, name) end
		table.sort(out)
		return out
	end
	local function collect()
		local vals = {}
		for id, opt in pairs(W.Options) do
			if opt._save then
				local ok, v = pcall(opt._encode, opt)
				if ok and v ~= nil then vals[id] = v end
			end
		end
		for id, v in pairs(prof().Values) do -- keep values of elements this run didn't create
			if vals[id] == nil and not W.Options[id] then vals[id] = v end
		end
		prof().Values = vals
		prof().Window = W:_windowRect()
		prof().Overlays = W:_overlayRects()
	end
	C._collect = collect
	function C.Save()
		if not FILES then
			return false
		end
		collect()
		local keep = prof().SavedAt
		prof().SavedAt = 0
		local body = HttpService:JSONEncode(data)
		if body == lastBody then
			prof().SavedAt = keep
			return false
		end
		lastBody = body
		prof().SavedAt = os.time()
		local ok = pcall(function() writefile(path, HttpService:JSONEncode(data)) end)
		return ok
	end
	-- apply the current profile to every element
	function C.Load()
		local p = prof()
		for id, opt in pairs(W.Options) do
			if opt._save then
				local v = p.Values[id]
				if v ~= nil then
					pcall(opt._load, opt, v)
				else
					pcall(opt._reset, opt)
				end
			end
		end
		W:_applyRect(p.Window)
		W:_applyOverlayRects(p.Overlays)
		return true
	end
	function C.Reset()
		for _, opt in pairs(W.Options) do
			if opt._save then pcall(opt._reset, opt) end
		end
		W:_dirty()
		return true
	end
	function C.Switch(name)
		if type(data.Profiles[name]) ~= "table" or name == data.LastProfile then
			return false
		end
		collect()
		data.LastProfile = name
		C.Load()
		C.Save()
		return true
	end
	local function validName(name)
		name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" or #name > 40 then
			return nil, "Name must be 1–40 characters."
		end
		if data.Profiles[name] then
			return nil, "A profile called " .. name .. " already exists."
		end
		return name
	end
	function C.Create(name)
		local n, err = validName(name)
		if not n then return false, err end
		collect()
		data.Profiles[n] = blank()
		data.LastProfile = n
		C.Load()
		C.Save()
		return true
	end
	function C.Duplicate(name)
		local n, err = validName(name)
		if not n then return false, err end
		collect()
		data.Profiles[n] = HttpService:JSONDecode(HttpService:JSONEncode(prof()))
		data.LastProfile = n
		C.Save()
		return true
	end
	function C.Rename(name)
		local n, err = validName(name)
		if not n then return false, err end
		data.Profiles[n] = prof()
		data.Profiles[data.LastProfile] = nil
		data.LastProfile = n
		C.Save()
		return true
	end
	function C.Delete()
		local names = C.Profiles()
		if #names <= 1 then
			C.Reset()
			return true
		end
		data.Profiles[data.LastProfile] = nil
		data.LastProfile = C.Profiles()[1]
		C.Load()
		C.Save()
		return true
	end
	function C.Export()
		collect()
		return HttpService:JSONEncode(prof())
	end
	function C.Import(json)
		local ok, dec = pcall(HttpService.JSONDecode, HttpService, json or "")
		if not ok or type(dec) ~= "table" or type(dec.Values) ~= "table" then
			return false, "That isn't a MacKit profile (expected JSON with a Values table)."
		end
		prof().Values = dec.Values
		C.Load()
		C.Save()
		return true
	end
	function C._setAutoSave(on, delay)
		if on ~= nil then data.AutoSave = on end
		if delay then data.AutoSaveDelay = math.clamp(delay, 0.5, 10) end
	end
	return C
end

--════════════════════════════════════════════════════════════════════════════
-- Window
--════════════════════════════════════════════════════════════════════════════
function MacKit:CreateWindow(opts)
	opts = opts or {}
	local started = os.clock()
	local folder = tostring(opts.Folder or "MacKit"):gsub("[^%w%-_]", "")
	if folder == "" then folder = "MacKit" end
	local env = (getgenv and getgenv()) or _G
	env.MacKitWindows = env.MacKitWindows or {}
	local old = env.MacKitWindows[folder]
	if old and old.Unload then
		pcall(old.Unload, old)
	end

	local self = setmetatable({}, Window)
	env.MacKitWindows[folder] = self
	self.Opts, self.Folder = opts, folder
	self.Options = {}
	self.Flags = self.Options
	self._paint, self._refresh, self._conns, self._tabs, self._unload = {}, {}, {}, {}, {}
	self._elements, self._keybinds, self._toasts, self._overlays = {}, {}, {}, {}
	self._paintN, self._userTabs, self._tabByName, self._keys = 0, 0, {}, {}
	self.Title = opts.Title or "MacKit"
	self.Version = opts.Version or "1.0.0"
	self.SubTitle = opts.SubTitle or ("v" .. self.Version)
	self.Config = makeConfig(self, opts)
	local peek = self.Config._peek

	-- appearance from the saved profile, so the first frame already looks right
	local savedTheme = peek("UI_Theme")
	self.ThemeName = THEMES[savedTheme or ""] and savedTheme or (THEMES[opts.Theme or ""] and opts.Theme) or "Dark"
	self.AccentColor = decodeColor(peek("UI_Accent")) or opts.Accent or hex("0A84FF")
	self.UserScale = math.clamp(tonumber(peek("UI_Scale")) or 1, 0.75, 1.25)
	self.AnimStyle = peek("UI_AnimationStyle") or opts.AnimationStyle or "Zoom"
	self.ThemeFade = opts.ThemeFade ~= false
	self.Touch = TOUCH
	if opts.Compact == nil then
		self.Compact = TOUCH
	else
		self.Compact = opts.Compact == true
	end
	self.ROW = self.Compact and 44 or 36
	self.BODY = self.Compact and 15 or 13
	self.MenuKey = keyString(opts.MenuKey) or "RightControl"
	local savedMenu = peek("UI_MenuKey")
	if type(savedMenu) == "table" and type(savedMenu.Key) == "string" then
		self.MenuKey = savedMenu.Key
	end
	self:_computeTheme()

	local gui = new("ScreenGui", {
		Name = "MK_" .. HttpService:GenerateGUID(false):sub(1, 8),
		ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function()
		if protectgui then protectgui(gui) elseif syn and syn.protect_gui then syn.protect_gui(gui) end
	end)
	if TOUCH then
		-- phones: lay out inside the safe area, below Roblox's top bar and clear of notches / home bar
		pcall(function() gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets end)
	end
	mount(gui)
	self.Gui = gui

	local size = opts.Size or Vector2.new(600, 440)
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	end
	self.ReqSize = size
	self:_fitSize()
	size = self.BaseSize

	local holder = new("Frame", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y), BackgroundTransparency = 1, Parent = gui,
	})
	self.Holder = holder
	self.Scale = new("UIScale", { Scale = self:_scale(), Parent = holder })
	self.Shadow = shadow(holder, 0.45, 0)
	local main = new("Frame", { Name = "Main", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 1, Parent = holder })
	corner(main, 10) -- Sonoma window radius
	self:_bind(main, "BackgroundColor3", "Window")
	self:_stroke(main)
	self.Main = main
	-- background image (Window:SetBackground / Settings → Background), behind everything in the window
	self.BgImage = new("ImageLabel", {
		Name = "Background", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 0.4, Visible = false, ZIndex = 0, Parent = main,
	})
	corner(self.BgImage, 10)

	local side = self.Compact and 0 or (opts.TabWidth or 176)
	self.SideWidth = side
	if not self.Compact then
		self:_buildSidebar(main, side)
	end

	local content = new("Frame", {
		Name = "Content", Position = UDim2.fromOffset(side, 0), Size = UDim2.new(1, -side, 1, 0),
		BackgroundTransparency = 1, Parent = main,
	})
	self.Content = content
	self:_buildTitleBar(content)
	local top = self.TitleBar.Size.Y.Offset
	if self.Compact then
		local bar = new("ScrollingFrame", {
			Name = "TabBar", Position = UDim2.fromOffset(12, top + 8), Size = UDim2.new(1, -24, 0, 40),
			BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
			AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(), Parent = content,
		})
		corner(bar, 10)
		self:_bind(bar, "BackgroundColor3", "Control")
		padding(bar, 3)
		list(bar, 0, Enum.FillDirection.Horizontal).VerticalAlignment = Enum.VerticalAlignment.Center
		self.TabBar = bar
		top += 56
	end
	self.Pages = new("Frame", {
		Name = "Pages", Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top),
		BackgroundTransparency = 1, ClipsDescendants = true, Parent = content,
	})
	self:_buildSearchPage()

	self.Overlay = new("Frame", { Name = "Overlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50, Parent = holder })
	if not self.Compact then
		self:_buildResizeGrip() -- compact windows are sized to the screen, so no drag-to-resize corner
	end
	-- rotating a phone / resizing the Roblox window: refit size, scale and position (once per frame)
	table.insert(self._conns, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self._refitQueued then return end
		self._refitQueued = true
		task.defer(function()
			self._refitQueued = false
			if not self._dead then self:_refit() end
		end)
	end))

	self.Toasts = new("Frame", {
		Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.new(0, 320, 1, -32), BackgroundTransparency = 1, ZIndex = 300, Parent = gui,
	})
	new("UIScale", { Scale = self.Compact and 1.15 or 1, Parent = self.Toasts })
	list(self.Toasts, 8, nil, Enum.HorizontalAlignment.Right)

	self:_buildPill()
	self:_buildWatermark()
	self:_buildKeybindList()

	-- One connection per input signal for the whole window. Keybinds are indexed by key name
	-- (self._keys[name] = { [element] = true }), so a key press is an O(1) lookup however many
	-- keybinds exist; drags register a single active handler in self._drag.
	local KC_F, KC_LCTRL, KC_RCTRL = Enum.KeyCode.F, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl
	local keys = self._keys
	local function dispatch(name, down)
		local bucket = keys[name]
		if bucket then
			for el in pairs(bucket) do
				el:_key(down)
			end
		end
	end
	table.insert(self._conns, UIS.InputBegan:Connect(function(input, gp)
		local listen = self._listen
		if listen then
			listen(input)
			return
		end
		local kc = input.KeyCode
		if kc == KC_F and self.SearchBox and (UIS:IsKeyDown(KC_LCTRL) or UIS:IsKeyDown(KC_RCTRL)) then
			if not self.Visible then self:Toggle(true) end
			task.defer(function() self.SearchBox:CaptureFocus() end)
			return
		end
		if gp then
			return
		end
		local kn = kc.Name
		if kn == self.MenuKey then
			self:Toggle()
		end
		dispatch(kn, true)
		if kc == Enum.KeyCode.Unknown then
			dispatch(input.UserInputType.Name, true)
		end
	end))
	table.insert(self._conns, UIS.InputChanged:Connect(function(input)
		local d = self._drag
		if d and isMove(input) then
			d[1](input)
		end
	end))
	table.insert(self._conns, UIS.InputEnded:Connect(function(input)
		local d = self._drag
		if d and isClick(input) then
			self._drag = nil
			if d[2] then d[2](input) end
		end
		local kc = input.KeyCode
		dispatch(kc.Name, false)
		if kc == Enum.KeyCode.Unknown then
			dispatch(input.UserInputType.Name, false)
		end
	end))

	-- one timer for autosave + overlay refresh
	self._saveAt = nil
	local frames, lastSecond = 0, os.clock()
	table.insert(self._conns, RunService.Heartbeat:Connect(function()
		frames += 1
		local now = os.clock()
		if self._saveAt and now >= self._saveAt then
			self._saveAt = nil
			task.spawn(self.Config.Save)
		end
		if now - lastSecond >= 1 then
			self._fps = math.floor(frames / (now - lastSecond) + 0.5)
			frames, lastSecond = 0, now
			self:_tickSecond()
		end
	end))

	self.Visible = true
	self._started = started
	self:_openAnim()
	if self._corrupt then
		task.defer(function()
			self:Notify("Config", "Your config file was damaged. It was backed up to .bak and defaults were loaded.", 8, "Warning")
		end)
	elseif not FILES then
		task.defer(function()
			self:Notify("Config", "This executor has no file access: settings only live in memory.", 6, "Warning")
		end)
	end
	task.defer(function()
		if not self._finalized and not self._dead then
			self:Finalize()
		end
	end)
	return self
end

function Window:_scale()
	return self.FitScale * (self.UserScale or 1)
end

-- the space the UI may use: the ScreenGui's size (on touch that is already the safe area)
function Window:_area()
	local s = self.Gui and self.Gui.AbsoluteSize
	if not s or s.X < 50 or s.Y < 50 then
		s = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	end
	return s
end

-- compact windows fill the screen up to 640 x 560; others keep their size and scale down to fit
function Window:_fitSize()
	local vp = self:_area()
	local margin = self.Compact and 16 or 24
	local size = self.ReqSize
	if self.Compact then
		size = Vector2.new(math.max(280, math.min(640, vp.X - margin)), math.max(240, math.min(560, vp.Y - margin)))
	end
	self.BaseSize = size
	self.FitScale = math.clamp(math.min((vp.X - margin) / size.X, (vp.Y - margin) / size.Y), 0.4, 1)
end

function Window:_refit()
	self:_fitSize()
	if self.Compact and not self._max then
		self.Holder.Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y)
	end
	if self.Visible then
		self.Scale.Scale = self:_scale()
	end
	-- keep the window (and the pill) reachable after the screen shrank
	local vp = self:_area()
	local p = self.Holder.Position
	local hx = math.max(0, vp.X / 2 - 60)
	local hy = math.max(0, vp.Y / 2 - 40)
	self.Holder.Position = UDim2.new(0.5, math.clamp(p.X.Offset, -hx, hx), 0.5, math.clamp(p.Y.Offset, -hy, hy))
	local pill = self.Pill
	if pill then
		local pp = pill.Position
		local ax = vp.X * pp.X.Scale + pp.X.Offset
		local ay = vp.Y * pp.Y.Scale + pp.Y.Offset
		if ax < 0 or ax > vp.X or ay < 0 or ay > vp.Y - 44 then
			pill.Position = UDim2.new(0.5, 0, 0, TOUCH and 8 or 52)
		end
	end
end

function Window:_computeTheme()
	local t = {}
	for k, v in pairs(THEMES[self.ThemeName]) do
		t[k] = v
	end
	local a = self.AccentColor
	t.Accent = a
	t.AccentFill = mix(a, BLACK, 0.85) -- text-bearing fills: white text stays ≥ 4.5:1 with the default blue
	t.Link = self.ThemeName == "Dark" and mix(a, WHITE, 0.78) or t.AccentFill
	t.AccentHover = mix(t.AccentFill, WHITE, 0.9)
	t.AccentDown = mix(t.AccentFill, BLACK, 0.85)
	-- with a background image showing, the sidebar and cards let it through a little
	local glass = self._bgOn and self._bgShow ~= false
	t.SidebarT = glass and 0.3 or 0
	t.CardT = glass and 0.15 or 0
	self.T = t
end

-- Theme bindings: _paint[inst] = { [prop] = key }. Insert is O(1); bindings of destroyed instances
-- (popups, search rows, tooltips) are pruned in bulk every 256 new bindings, so the table never
-- grows without bound and the cost stays amortized O(1) per bind.
local function prunePaint(paint)
	for inst in pairs(paint) do
		if inst.Parent == nil then
			paint[inst] = nil
		end
	end
end

function Window:_bind(inst, prop, key)
	local props = self._paint[inst]
	if not props then
		props = {}
		self._paint[inst] = props
		self._paintN += 1
		if self._paintN >= 256 then
			self._paintN = 0
			prunePaint(self._paint)
		end
	end
	props[prop] = key
	inst[prop] = type(key) == "function" and key(self.T) or self.T[key]
	return inst
end

-- one active drag at a time, driven by the window's single InputChanged / InputEnded connections
function Window:_beginDrag(move, finish)
	self._drag = { move, finish }
end

function Window:_stroke(inst, key)
	local s = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = inst })
	self:_bind(s, "Color", key or "Stroke")
	self:_bind(s, "Transparency", "StrokeT")
	return s
end

function Window:_text(parent, text, size, weight, colorKey, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Text = text or "", TextSize = size or self.BODY,
		FontFace = font(weight), TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center, Parent = parent,
	})
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	self:_bind(l, "TextColor3", colorKey or "Text")
	return l
end

function Window:_icon(parent, name, size, colorKey, props)
	local img = new("ImageLabel", {
		BackgroundTransparency = 1, Image = MacKit.Icon(name, self.Folder) or "", Size = UDim2.fromOffset(size, size), Parent = parent,
	})
	for k, v in pairs(props or {}) do
		img[k] = v
	end
	if colorKey then
		self:_bind(img, "ImageColor3", colorKey)
	end
	return img
end

function Window:_onTheme(fn)
	table.insert(self._refresh, fn)
	pcall(fn)
end

function Window:SetTheme(name)
	if not THEMES[name] or name == self.ThemeName then
		return
	end
	self.ThemeName = name
	self:_applyTheme()
end

function Window:SetAccent(color)
	if typeof(color) ~= "Color3" then
		return
	end
	self.AccentColor = color
	self:_applyTheme()
end

function Window:_applyTheme()
	self:_computeTheme()
	local fade = self.ThemeFade and self.Visible
	local T = self.T
	local paint = self._paint
	for inst, props in pairs(paint) do
		if inst.Parent == nil then
			paint[inst] = nil -- destroyed: drop it (clearing an existing key during pairs is safe)
		else
			local tw
			for prop, key in pairs(props) do
				local v = type(key) == "function" and key(T) or T[key]
				if fade and typeof(v) == "Color3" then
					tw = tw or {}
					tw[prop] = v
				else
					inst[prop] = v
				end
			end
			if tw then
				tween(inst, tw, 0.25, Enum.EasingStyle.Quad) -- one tween per instance, not per property
			end
		end
	end
	self._paintN = 0
	for _, fn in ipairs(self._refresh) do
		pcall(fn)
	end
end

function Window:_press(btn)
	local sc = new("UIScale", { Parent = btn })
	btn.InputBegan:Connect(function(i)
		if isClick(i) then tween(sc, { Scale = 0.97 }, 0.18) end
	end)
	btn.InputEnded:Connect(function(i)
		if isClick(i) then tween(sc, { Scale = 1 }, 0.18) end
	end)
end

-- generic drag; onEnd runs when released
function Window:_draggable(handle, target, onEnd)
	handle.InputBegan:Connect(function(input)
		if not isClick(input) then
			return
		end
		local start, origin = input.Position, target.Position
		local ox, oy, sx, sy = origin.X.Offset, origin.Y.Offset, origin.X.Scale, origin.Y.Scale
		self:_beginDrag(function(i)
			local d = i.Position - start
			target.Position = UDim2.new(sx, ox + d.X, sy, oy + d.Y)
		end, onEnd)
	end)
end

function Window:_dirty()
	if self.Config._data.AutoSave and not self._dead then
		self._saveAt = os.clock() + self.Config._data.AutoSaveDelay
	end
end

function Window:_safe(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(fn, table.unpack(args, 1, args.n))
		if not ok then
			warn("[MacKit] callback error: " .. tostring(err))
			if not self._dead then
				self:Notify("Callback error", tostring(err), 6, "Error")
			end
		end
	end)
end

--════════════════════════════════════════════════════════════════════════════
-- Window parts
--════════════════════════════════════════════════════════════════════════════
function Window:_trafficLights(parent, pos)
	local row = new("Frame", { Name = "Lights", Position = pos, Size = UDim2.fromOffset(56, 14), BackgroundTransparency = 1, ZIndex = 5, Parent = parent })
	local glyphs = {}
	local defs = {
		{ "Close", hex("FF5F57"), "×", hex("4D0000"), function()
			self:Confirm("Unload " .. self.Title .. "?", "The window closes and everything it runs is stopped. Use – to hide it instead.", function()
				self:Unload()
			end, "Unload")
		end },
		{ "Minimize", hex("FEBC2E"), "–", hex("5A3A00"), function() self:Toggle(false) end },
		{ "Maximize", hex("28C840"), "+", hex("004D0F"), function() self:_maximize() end },
	}
	for i, d in ipairs(defs) do
		local hit = self.Compact and 28 or 16
		local b = new("TextButton", {
			Name = d[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Size = UDim2.fromOffset(hit, hit), Position = UDim2.fromOffset((i - 1) * 20 + 6, 7),
			AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = row,
		})
		local dot = new("Frame", {
			Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = d[2], ZIndex = 5, Parent = b,
		})
		corner(dot, 6)
		new("UIStroke", { Color = BLACK, Transparency = 0.88, Thickness = 0.5, Parent = dot })
		table.insert(glyphs, new("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = d[3], TextColor3 = d[4],
			TextSize = 11, FontFace = font(W_BOLD), TextTransparency = 1, ZIndex = 6, Parent = dot,
		}))
		b.MouseButton1Click:Connect(d[5])
	end
	local function show(on)
		for _, g in ipairs(glyphs) do
			tween(g, { TextTransparency = on and 0 or 1 }, 0.15)
		end
	end
	onEnter(row, function() show(true) end)
	onLeave(row, function() show(false) end)
	if TOUCH then
		show(true) -- no hover on touch: always show what each light does
	end
end

-- macOS Sonoma System Settings layout: traffic lights, search, account card, tabs, app footer
function Window:_buildSidebar(main, side)
	local sb = new("Frame", { Name = "Sidebar", Size = UDim2.new(0, side, 1, 0), BorderSizePixel = 0, Parent = main })
	self:_bind(sb, "BackgroundColor3", "Sidebar")
	self:_bind(sb, "BackgroundTransparency", "SidebarT")
	-- Main is a plain Frame (sharp text), which clips square: round the sidebar's own left corners and
	-- square its right edge with a filler strip so it matches the window's 10 px corners
	corner(sb, 10)
	local fill = new("Frame", { Name = "SquareEdge", Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 10, 1, 0), BorderSizePixel = 0, Parent = sb })
	self:_bind(fill, "BackgroundColor3", "Sidebar")
	self:_bind(fill, "BackgroundTransparency", "SidebarT")
	local div = new("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BorderSizePixel = 0, Parent = sb })
	self:_bind(div, "BackgroundColor3", "Stroke")
	self:_bind(div, "BackgroundTransparency", "StrokeT")
	local dragZone = new("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Parent = sb })
	self:_draggable(dragZone, self.Holder, function() self:_dirty() end)
	self:_trafficLights(sb, UDim2.fromOffset(14, 19))
	self.Sidebar = sb

	-- search field
	local search = new("Frame", { Name = "Search", Size = UDim2.new(1, -20, 0, 28), Parent = sb })
	corner(search, 7)
	self:_bind(search, "BackgroundColor3", "Control")
	self:_icon(search, "search", 14, "Sec", { Position = UDim2.new(0, 8, 0.5, -7) })
	local box = new("TextBox", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -34, 1, 0),
		Text = "", PlaceholderText = "Search", ClearTextOnFocus = false, TextSize = 13,
		FontFace = font(W_REG), TextXAlignment = Enum.TextXAlignment.Left, Parent = search,
	})
	self:_bind(box, "TextColor3", "Text")
	self:_bind(box, "PlaceholderColor3", "Sec")
	box:GetPropertyChangedSignal("Text"):Connect(function()
		self:_search(box.Text)
	end)
	self.SearchFrame, self.SearchBox = search, box

	-- account card (like the Apple Account row)
	local card = new("TextButton", {
		Name = "PlayerCard", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, -16, 0, 48), Parent = sb,
	})
	corner(card, 8)
	self:_bind(card, "BackgroundColor3", "Hover")
	onEnter(card, function() tween(card, { BackgroundTransparency = self.T.HoverT }, 0.15) end)
	onLeave(card, function() tween(card, { BackgroundTransparency = 1 }, 0.15) end)
	local avatar = new("ImageLabel", { Position = UDim2.new(0, 6, 0.5, -18), Size = UDim2.fromOffset(36, 36), Parent = card })
	corner(avatar, 18)
	self:_bind(avatar, "BackgroundColor3", "Control")
	task.spawn(function()
		local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		if ok and avatar.Parent then avatar.Image = img end
	end)
	self:_text(card, LP.DisplayName, 13, W_SEMI, "Text", { Position = UDim2.fromOffset(50, 7), Size = UDim2.new(1, -56, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
	self:_text(card, "@" .. LP.Name, 11, W_REG, "Sec", { Position = UDim2.fromOffset(50, 25), Size = UDim2.new(1, -56, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
	self.PlayerCard = card
	self.PlayerCardOn = self.Config._peek("UI_PlayerCard")
	if self.PlayerCardOn == nil then
		self.PlayerCardOn = self.Opts.PlayerCard ~= false
	end

	local tabList = new("ScrollingFrame", {
		Name = "Tabs", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sb,
	})
	padding(tabList, 2, 10, 8, 10)
	list(tabList, 1)
	self.TabList = tabList

	-- footer: app logo, title and version
	local foot = new("Frame", { Name = "Footer", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = sb })
	local fdiv = new("Frame", { Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, 0), BorderSizePixel = 0, Parent = foot })
	self:_bind(fdiv, "BackgroundColor3", "Stroke")
	self:_bind(fdiv, "BackgroundTransparency", "StrokeT")
	local frow = new("Frame", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1, Parent = foot })
	list(frow, 6, Enum.FillDirection.Horizontal).VerticalAlignment = Enum.VerticalAlignment.Center
	self.LogoImage = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), Visible = false, LayoutOrder = 1, Parent = frow })
	corner(self.LogoImage, 4)
	self.TitleLabel = self:_text(frow, self.Title, 12, W_SEMI, "Text", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 2 })
	self.SubTitleLabel = self:_text(frow, self.SubTitle, 11, W_REG, "Sec", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 3 })
	self:_layoutSidebar()
end

function Window:_layoutSidebar()
	if not self.Sidebar then
		return
	end
	local y = 52
	self.SearchFrame.Position = UDim2.fromOffset(10, y)
	y += 36
	self.PlayerCard.Visible = self.PlayerCardOn
	if self.PlayerCardOn then
		self.PlayerCard.Position = UDim2.fromOffset(8, y)
		y += 54
	end
	self.TabList.Position = UDim2.fromOffset(0, y)
	self.TabList.Size = UDim2.new(1, 0, 1, -y - 36)
end

-- a chevron pointing left or right, drawn from two bars
local function sideChevron(parent, left, colorKey, W)
	local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 12), BackgroundTransparency = 1, Parent = parent })
	for side = -1, 1, 2 do
		local bar = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 6 + side * 2.2), Size = UDim2.fromOffset(6.5, 1.8),
			Rotation = (left and 45 or -45) * side, BorderSizePixel = 0, Parent = holder,
		})
		corner(bar, 1)
		W:_bind(bar, "BackgroundColor3", colorKey)
	end
	return holder
end

-- unified toolbar: back / forward + pane title (compact: lights, title, search)
function Window:_buildTitleBar(content)
	local titleBar = new("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, self.Compact and 48 or 52), BackgroundTransparency = 1, Parent = content })
	local tdiv = new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(1, 0, 1, -1), AnchorPoint = Vector2.new(1, 0), BorderSizePixel = 0, Parent = titleBar })
	self:_bind(tdiv, "BackgroundColor3", "Stroke")
	self:_bind(tdiv, "BackgroundTransparency", "StrokeT")
	self.ToolbarDivider = tdiv
	if self.Compact then
		local center = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = titleBar })
		list(center, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center).VerticalAlignment = Enum.VerticalAlignment.Center
		self.LogoImage = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18), Visible = false, LayoutOrder = 1, Parent = center })
		corner(self.LogoImage, 4)
		self.TitleLabel = self:_text(center, self.Title, 16, W_SEMI, "Text", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), LayoutOrder = 2 })
		self.SubTitleLabel = self:_text(center, self.SubTitle, 11, W_MED, "Sec", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), LayoutOrder = 3 })
		self:_trafficLights(titleBar, UDim2.new(0, 14, 0.5, -7))
		local search = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(150, 32), Parent = titleBar })
		corner(search, 8)
		self:_bind(search, "BackgroundColor3", "Control")
		self:_icon(search, "search", 14, "Sec", { Position = UDim2.new(0, 8, 0.5, -7) })
		local box = new("TextBox", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -34, 1, 0), Text = "",
			PlaceholderText = "Search", ClearTextOnFocus = false, TextSize = 14, FontFace = font(W_REG),
			TextXAlignment = Enum.TextXAlignment.Left, Parent = search,
		})
		self:_bind(box, "TextColor3", "Text")
		self:_bind(box, "PlaceholderColor3", "Sec")
		box:GetPropertyChangedSignal("Text"):Connect(function() self:_search(box.Text) end)
		self.SearchBox = box
	else
		local nav = new("Frame", { Position = UDim2.new(0, 12, 0.5, -14), Size = UDim2.fromOffset(60, 28), BackgroundTransparency = 1, Parent = titleBar })
		list(nav, 2, Enum.FillDirection.Horizontal)
		self.NavButtons = {}
		for i, dir in ipairs({ -1, 1 }) do
			local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(28, 28), LayoutOrder = i, Parent = nav })
			corner(b, 6)
			self:_bind(b, "BackgroundColor3", "Hover")
			onEnter(b, function() if b.Active then tween(b, { BackgroundTransparency = self.T.HoverT }, 0.12) end end)
			onLeave(b, function() tween(b, { BackgroundTransparency = 1 }, 0.12) end)
			self:_press(b)
			b.MouseButton1Click:Connect(function() self:_navigate(dir) end)
			self.NavButtons[dir] = { button = b, glyph = sideChevron(b, dir < 0, "Text", self) }
		end
		self.PaneTitle = self:_text(titleBar, "", 15, W_BOLD, "Text", {
			Position = UDim2.fromOffset(80, 0), Size = UDim2.new(1, -96, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
	if self.Opts.Logo then
		self:SetLogo(self.Opts.Logo)
	end
	self:_draggable(titleBar, self.Holder, function() self:_dirty() end)
	self.TitleBar = titleBar
end

-- back / forward through visited tabs
function Window:_navigate(dir)
	local h = self._history
	if not h then
		return
	end
	local i = h.index + dir
	local tab = h.list[i]
	if tab and not tab._hidden then
		h.index = i
		self._navigating = true
		if self.SearchBox and self.SearchBox.Text ~= "" then
			self.SearchBox.Text = ""
		end
		self:SelectTab(tab)
		self._navigating = false
	end
end

function Window:_updateNav()
	if not self.NavButtons then
		return
	end
	local h = self._history
	for dir, nb in pairs(self.NavButtons) do
		local can = h and h.list[h.index + dir] ~= nil
		nb.button.Active = can
		for _, bar in ipairs(nb.glyph:GetChildren()) do
			bar.BackgroundTransparency = can and 0 or 0.7
		end
	end
end

-- the toolbar divider only shows once the page is scrolled (like macOS)
function Window:_updateDivider()
	local page = self._searching and self.SearchPage or (self.Selected and self.Selected.Page)
	local scrolled = page and page.CanvasPosition.Y > 2
	self.ToolbarDivider.Visible = self.Compact or scrolled == true
end

-- id: asset id, rbxassetid://, Lucide name, or an image link (downloaded like backgrounds)
function Window:SetLogo(id)
	local function apply(img)
		self.LogoImage.Image = img or ""
		self.LogoImage.Visible = img ~= nil
		if self.PillIcon then
			self.PillIcon.Image = img or ""
			self.PillLetter.Visible = img == nil
		end
	end
	if type(id) == "string" and id:match("^https?://") then
		apply(nil)
		task.spawn(function()
			local res = MacKit.LoadImage(id, self.Folder, self.Opts)
			if res and not self._dead then apply(res.frames[1]) end
		end)
		return
	end
	apply(MacKit.Icon(id, self.Folder))
end

--[[ Window:SetBackground(url): PNG, JPG, WebP, GIF (animated), AVIF, BMP; direct links, Discord, Imgur,
	GitHub and Dropbox links, or an asset id. "" removes it. Loads in the background; returns at once. ]]
function Window:SetBackground(url)
	self._bgToken = (self._bgToken or 0) + 1
	local token = self._bgToken
	self._bgUrl = url
	self:_bgStopAnim()
	if not url or url == "" then
		self._bgOn = false
		self.BgImage.Visible = false
		self.BgImage.Image = ""
		self:_applyTheme()
		self:_bgStatus("No background.")
		return
	end
	self:_bgStatus("Loading…")
	task.spawn(function()
		local loadOpts = setmetatable({
			-- a GIF decoding for the first time shows its first frame straight away
			OnFirstFrame = function(id)
				if token == self._bgToken and not self._dead then
					self.BgImage.Image = id
					self._bgOn = true
					self.BgImage.Visible = self._bgShow ~= false
					self:_applyTheme()
				end
			end,
		}, { __index = self.Opts })
		local res, err = MacKit.LoadImage(url, self.Folder, loadOpts, function(msg)
			if token == self._bgToken then self:_bgStatus(msg) end
		end)
		if token ~= self._bgToken or self._dead then
			return
		end
		if not res then
			self:_bgStatus("⚠ " .. tostring(err))
			self:Notify("Background", tostring(err), 6, "Warning")
			return
		end
		self.BgImage.Image = res.frames[1]
		self._bgOn = true
		self.BgImage.Visible = self._bgShow ~= false
		self:_applyTheme()
		local what = #res.frames > 1 and string.format("Animated GIF, %d frames", #res.frames) or (res.kind or "image"):upper()
		self:_bgStatus(what .. (res.cached and " · from cache" or " · downloaded"))
		if #res.frames > 1 then
			self:_bgPlay(res, token)
		end
	end)
end

--[[ GIF playback. Swapping one ImageLabel's Image makes Roblox reload the texture, which stutters.
	Instead every frame gets its own ImageLabel (all loaded once, up front) and only the current one is
	drawn: the others sit at ImageTransparency 1, which keeps their textures in memory. Frames advance on
	Heartbeat by elapsed time, so the GIF's real timing is kept even when the frame rate dips. ]]
function Window:_bgPlay(res, token)
	local base = self.BgImage
	local alpha = base.ImageTransparency
	local labels = {}
	for i, id in ipairs(res.frames) do
		local l = new("ImageLabel", {
			Name = "Frame" .. i, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
			Image = id, ImageTransparency = i == 1 and alpha or 1, ZIndex = 0, Parent = base,
		})
		corner(l, 10)
		labels[i] = l
	end
	self:_bgStatus(string.format("Loading %d frames…", #labels))
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(labels) end)
	if token ~= self._bgToken or self._dead then
		return
	end
	base.Image = "" -- the frame labels draw the picture now
	self:_bgStatus(string.format("Animated GIF, %d frames%s", #labels, res.cached and " · from cache" or " · downloaded"))
	local anim = { labels = labels, cur = 1 }
	self._bgAnimState = anim
	local acc = 0
	anim.conn = RunService.Heartbeat:Connect(function(dt)
		if token ~= self._bgToken or self._dead then
			anim.conn:Disconnect()
			return
		end
		if not (self.Visible and self._bgAnimate ~= false) then
			return -- paused while hidden or switched off; keeps the current frame
		end
		acc += dt
		local d = math.max(res.delays[anim.cur] or 0.1, 0.02)
		if acc < d then
			return
		end
		acc = acc >= d * 4 and 0 or acc - d -- after a long hitch, don't race to catch up
		labels[anim.cur].ImageTransparency = 1
		anim.cur = anim.cur % #labels + 1
		labels[anim.cur].ImageTransparency = self._bgAlpha or base.ImageTransparency
	end)
	table.insert(self._conns, anim.conn)
end

function Window:_bgStopAnim()
	local anim = self._bgAnimState
	self._bgAnimState = nil
	if anim and anim.conn then
		anim.conn:Disconnect()
	end
	for _, c in ipairs(self.BgImage:GetChildren()) do
		if c:IsA("ImageLabel") then
			c:Destroy()
		end
	end
end

-- image visibility slider: the base image and the current GIF frame
function Window:_bgSetTransparency(alpha)
	self._bgAlpha = alpha
	self.BgImage.ImageTransparency = alpha
	local anim = self._bgAnimState
	if anim then
		anim.labels[anim.cur].ImageTransparency = alpha
	end
end

function Window:_bgStatus(text)
	self._bgStatusText = text
	if self._bgStatusEl then
		pcall(function() self._bgStatusEl:SetDesc(text) end)
	end
end

function Window:_buildResizeGrip()
	local grip = new("TextButton", {
		Name = "Resize", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(18, 18), ZIndex = 40, Parent = self.Holder,
	})
	for i = 1, 2 do
		local bar = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9 + i * 1.5, 9 + i * 1.5),
			Size = UDim2.fromOffset(i * 5, 1.5), Rotation = -45, BorderSizePixel = 0, ZIndex = 41, Parent = grip,
		})
		self:_bind(bar, "BackgroundColor3", "Sec")
	end
	grip.InputBegan:Connect(function(input)
		if not isClick(input) then
			return
		end
		local start, origin = input.Position, self.Holder.Size
		self:_beginDrag(function(i)
			local d = (i.Position - start) / self.Scale.Scale
			-- the window is centre-anchored: grow both ways so the grip stays under the pointer
			self.Holder.Size = UDim2.fromOffset(math.max(480, origin.X.Offset + d.X * 2), math.max(320, origin.Y.Offset + d.Y * 2))
		end, function() self:_dirty() end)
	end)
end

function Window:_maximize()
	self._max = not self._max
	local vp = self:_area()
	local m = self.Compact and 16 or 80
	local target = self._max and (Vector2.new(vp.X - m, vp.Y - m) / self.Scale.Scale) or self.BaseSize
	tween(self.Holder, { Size = UDim2.fromOffset(target.X, target.Y), Position = UDim2.fromScale(0.5, 0.5) }, 0.25)
	self:_dirty()
end

function Window:_windowRect()
	local p, s = self.Holder.Position, self.Holder.Size
	return { X = p.X.Offset, Y = p.Y.Offset, W = s.X.Offset, H = s.Y.Offset }
end

function Window:_applyRect(r)
	if type(r) ~= "table" or self.Compact then
		return
	end
	local vp = self:_area()
	local w = math.clamp(tonumber(r.W) or self.BaseSize.X, 480, vp.X)
	local h = math.clamp(tonumber(r.H) or self.BaseSize.Y, 320, vp.Y)
	local x = math.clamp(tonumber(r.X) or 0, -vp.X / 2 + 60, vp.X / 2 - 60)
	local y = math.clamp(tonumber(r.Y) or 0, -vp.Y / 2 + 40, vp.Y / 2 - 40)
	self.Holder.Size = UDim2.fromOffset(w, h)
	self.Holder.Position = UDim2.new(0.5, x, 0.5, y)
end

-- minimized pill: floating button that reopens the window (draggable, saved)
function Window:_buildPill()
	local pill = new("TextButton", {
		Name = "Pill", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, TOUCH and 8 or 52), Size = UDim2.fromOffset(44, 44), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.08, Visible = false, ZIndex = 80, Parent = self.Gui,
	})
	corner(pill, 22)
	self:_bind(pill, "BackgroundColor3", "Window")
	self:_stroke(pill)
	padding(pill, 6, 16, 6, 6)
	list(pill, 8, Enum.FillDirection.Horizontal).VerticalAlignment = Enum.VerticalAlignment.Center
	local icon = new("Frame", { Size = UDim2.fromOffset(32, 32), ZIndex = 81, Parent = pill })
	corner(icon, 9)
	self:_bind(icon, "BackgroundColor3", "AccentFill")
	self.PillLetter = new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = (self.Title:sub(1, 1)):upper(),
		TextColor3 = WHITE, TextSize = 16, FontFace = font(W_BOLD), ZIndex = 82, Parent = icon,
	})
	self.PillIcon = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 82, Parent = icon })
	corner(self.PillIcon, 9)
	self:_text(pill, self.Title, 13, W_SEMI, "Text", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 32), ZIndex = 81 })
	self:_press(pill)
	local moved, start = false, nil
	pill.InputBegan:Connect(function(i)
		if isClick(i) then moved, start = false, i.Position end
	end)
	pill.InputChanged:Connect(function(i)
		if start and isMove(i) and (i.Position - start).Magnitude > 4 then moved = true end
	end)
	self:_draggable(pill, pill, function() self:_dirty() end)
	pill.MouseButton1Click:Connect(function()
		if not moved then self:Toggle(true) end
	end)
	self.Pill = pill
	self._overlays.Pill = pill
end

--════════════════════════════════════════════════════════════════════════════
-- Open / close
--════════════════════════════════════════════════════════════════════════════
-- The window is a plain Frame so text and icons stay sharp at any size: a CanvasGroup renders into a
-- texture with a size limit and looks blurry when the window is big or maximized. For the short
-- open/close fade only, the content is moved into a temporary CanvasGroup and moved back afterwards.
function Window:_fadeBegin()
	self._fadeToken = (self._fadeToken or 0) + 1
	if not self._fader then
		local f = new("CanvasGroup", { Name = "Fader", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = self.Main })
		corner(f, 10)
		for _, c in ipairs(self.Main:GetChildren()) do
			if c ~= f and c:IsA("GuiObject") then
				c.Parent = f
			end
		end
		self._fader = f
	end
	return self._fader, self._fadeToken
end

function Window:_fadeEnd(token)
	local f = self._fader
	if not f or token ~= self._fadeToken then
		return -- a newer animation owns the fader
	end
	for _, c in ipairs(f:GetChildren()) do
		if c:IsA("GuiObject") then
			c.Parent = self.Main
		end
	end
	f:Destroy()
	self._fader = nil
end

-- fades the window frame itself (background + border) along with the content
function Window:_fadeTo(alpha, t)
	local f, token = self:_fadeBegin()
	local stroke = self.Main:FindFirstChildOfClass("UIStroke")
	tween(self.Main, { BackgroundTransparency = alpha }, t)
	if stroke then
		tween(stroke, { Transparency = alpha >= 1 and 1 or self.T.StrokeT }, t)
	end
	return tween(f, { GroupTransparency = alpha }, t), token
end

function Window:_openAnim()
	local s = self:_scale()
	local style = self.AnimStyle
	self.Holder.Visible = true
	self.Pill.Visible = false
	local pos = self.Holder.Position
	if style == "None" then
		self.Scale.Scale, self.Main.BackgroundTransparency, self.Shadow.ImageTransparency = s, 0, 0.45
		return
	end
	local f = self:_fadeBegin()
	f.GroupTransparency = 1
	self.Main.BackgroundTransparency = 1
	self.Shadow.ImageTransparency = 1
	local tw, token = self:_fadeTo(0, 0.22)
	tw.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then
			self:_fadeEnd(token)
		end
	end)
	tween(self.Shadow, { ImageTransparency = 0.45 }, 0.25)
	if style == "Zoom" then
		self.Scale.Scale = s * 0.96
		tween(self.Scale, { Scale = s }, 0.25)
	elseif style == "Pop" then
		self.Scale.Scale = s * 0.85
		tween(self.Scale, { Scale = s }, 0.3, Enum.EasingStyle.Back)
	elseif style == "Slide" then
		self.Scale.Scale = s
		self.Holder.Position = pos + UDim2.fromOffset(0, 28)
		tween(self.Holder, { Position = pos }, 0.25)
	else -- Fade
		self.Scale.Scale = s
	end
end

function Window:_closeAnim()
	local s = self:_scale()
	local style = self.AnimStyle
	if style ~= "None" then
		local pos = self.Holder.Position
		tween(self.Shadow, { ImageTransparency = 1 }, 0.18)
		local tw, token = self:_fadeTo(1, 0.18)
		if style == "Zoom" or style == "Pop" then
			tween(self.Scale, { Scale = s * (style == "Pop" and 0.85 or 0.96) }, 0.18)
		elseif style == "Slide" then
			tween(self.Holder, { Position = pos + UDim2.fromOffset(0, 28) }, 0.18)
		end
		tw.Completed:Wait()
		if style == "Slide" then
			self.Holder.Position = pos
		end
		if not self.Visible then
			-- hidden now: put the content back in the sharp Frame, still invisible, for the next open
			self:_fadeEnd(token)
		end
	end
	if not self.Visible then
		self.Holder.Visible = false
		self.Pill.Visible = self.Opts.ToggleButton ~= false and not self._dead
	end
end

function Window:Toggle(open)
	if self._dead then
		return
	end
	if open == nil then
		open = not self.Visible
	end
	if open == self.Visible then
		return
	end
	self.Visible = open
	if open then
		self:_openAnim()
	else
		self:_closePopups()
		task.spawn(self._closeAnim, self)
	end
end
Window.Minimize = function(self) self:Toggle(false) end
Window.Restore = function(self) self:Toggle(true) end

function Window:IsReady()
	return self._ready == true and not self._dead
end

function Window:OnUnload(fn)
	table.insert(self._unload, fn)
end

function Window:Connect(signal, fn)
	local c = signal:Connect(function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[MacKit] " .. tostring(err))
			self:Notify("Callback error", tostring(err), 6, "Error")
		end
	end)
	table.insert(self._conns, c)
	return c
end

function Window:Unload()
	if self._dead then
		return
	end
	self._ready = false
	pcall(self.Config.Save)
	for _, fn in ipairs(self._unload) do
		pcall(fn)
	end
	self._dead = true
	for _, c in ipairs(self._conns) do
		pcall(function() c:Disconnect() end)
	end
	pcall(function() self.Gui:Destroy() end)
	local env = (getgenv and getgenv()) or _G
	if env.MacKitWindows and env.MacKitWindows[self.Folder] == self then
		env.MacKitWindows[self.Folder] = nil
	end
end
Window.Destroy = Window.Unload

function Window:Reload()
	local fn = self.Opts.Reload
	self:Unload()
	if type(fn) == "function" then
		task.defer(fn)
	end
end

--════════════════════════════════════════════════════════════════════════════
-- Popups, tooltips, lock overlays
--════════════════════════════════════════════════════════════════════════════
function Window:_closePopups()
	if self._popup then
		local p = self._popup
		self._popup = nil
		p:Destroy()
	end
end

function Window:_below(anchor, gap)
	local s = self.Scale.Scale
	local rel = (anchor.AbsolutePosition - self.Holder.AbsolutePosition) / s
	return UDim2.fromOffset(rel.X, rel.Y + anchor.AbsoluteSize.Y / s + (gap or 4))
end

-- Put a popup below `anchor`; once its size is known, flip it above when it would run off the bottom
-- of the screen (phones are short) and nudge it back inside the left / right edges.
function Window:_placePopup(shell, anchor, dx)
	shell.Position = self:_below(anchor, 4) + UDim2.fromOffset(dx or 0, 0)
	task.defer(function()
		if not shell.Parent or self._dead then
			return
		end
		local gui, s = self.Gui, self.Scale.Scale
		local area, origin = gui.AbsoluteSize, gui.AbsolutePosition
		local pos, size = shell.AbsolutePosition - origin, shell.AbsoluteSize
		local pop = shell:FindFirstChildOfClass("UIScale") -- mid open-animation: measure the final size
		if pop and pop.Scale > 0 then
			size = size / pop.Scale
		end
		local ox, oy = shell.Position.X.Offset, shell.Position.Y.Offset
		if pos.Y + size.Y > area.Y - 8 then
			local a = anchor.AbsolutePosition.Y - origin.Y
			local up = a - 4 - size.Y -- top edge if opened upwards
			local targetY = up >= 8 and up or math.max(8, area.Y - 8 - size.Y)
			oy += (targetY - pos.Y) / s
		end
		if pos.X + size.X > area.X - 8 then
			ox -= (pos.X + size.X - area.X + 8) / s
		elseif pos.X < 8 then
			ox += (8 - pos.X) / s
		end
		shell.Position = UDim2.fromOffset(ox, oy)
	end)
end

-- how many list rows of height `rowH` fit in a popup on this screen (3–9)
function Window:_popupRows(rowH)
	local usable = self:_area().Y * 0.6 / self.Scale.Scale
	return math.clamp(math.floor(usable / rowH), 3, 9)
end

function Window:_popupFrame(width)
	self:_closePopups()
	local layer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50, Parent = self.Overlay })
	local catcher = new("TextButton", {
		Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromOffset(6000, 6000),
		Position = UDim2.fromOffset(-3000, -3000), ZIndex = 50, Parent = layer,
	})
	catcher.MouseButton1Click:Connect(function() self:_closePopups() end)
	local panel = new("Frame", { Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 51, Parent = layer })
	shadow(panel, 0.6, 50, 20)
	local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 51, Parent = panel })
	corner(inner, 8)
	self:_bind(inner, "BackgroundColor3", "Menu")
	self:_stroke(inner)
	self._popup = layer
	local sc = new("UIScale", { Scale = 0.97, Parent = panel })
	tween(sc, { Scale = 1 }, 0.18)
	return inner, panel
end

function Window:_tooltip(target, textOrFn)
	if not textOrFn then
		return
	end
	-- every tooltip shares one label per window; showing one just moves and retexts it.
	-- Mouse: hover 0.4 s. Touch: press and hold 0.45 s (released, it hides).
	local function hide()
		self._tipToken = (self._tipToken or 0) + 1
		if self._tip then
			self._tip.Visible = false
		end
	end
	local function arm(delay)
		self._tipToken = (self._tipToken or 0) + 1
		local my = self._tipToken
		task.delay(delay, function()
			if my ~= self._tipToken or self._dead or not target.Parent then
				return
			end
			local text = type(textOrFn) == "function" and textOrFn() or textOrFn
			if not text or text == "" then
				return
			end
			local tip = self._tip
			if not tip then
				tip = new("TextLabel", {
					TextSize = 12, FontFace = font(W_MED), TextColor3 = hex("F5F5F7"), TextWrapped = true,
					BackgroundTransparency = 0.06, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 60, Visible = false, Parent = self.Overlay,
				})
				corner(tip, 6)
				padding(tip, 5, 9)
				self._tip = tip
			end
			tip.Text = text
			tip.BackgroundColor3 = self.T.Tooltip
			tip.Size = UDim2.fromOffset(math.min(260, #text * 6.5 + 18), 0)
			tip.Position = self:_below(target, 6)
			tip.TextTransparency = 1
			tip.Visible = true
			tween(tip, { TextTransparency = 0 }, 0.15)
		end)
	end
	if TOUCH then
		target.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch then arm(0.45) end
		end)
		target.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch then hide() end
		end)
		target.InputChanged:Connect(function(i) -- finger moved: it's a scroll, not a long press
			if i.UserInputType == Enum.UserInputType.Touch and i.Delta.Magnitude > 2 then hide() end
		end)
	else
		target.MouseEnter:Connect(function() arm(0.4) end)
		target.MouseLeave:Connect(hide)
	end
end

-- dims `target`, blocks input, explains why on click / hover
function Window:_lockOverlay(obj, target, on, why, radius)
	if obj._lockFrame then
		obj._lockFrame:Destroy()
		obj._lockFrame = nil
	end
	if not on then
		return
	end
	local big = radius ~= nil -- sections: centred badge with the reason; rows: small lock at the right
	local f = new("TextButton", {
		Name = "Lock", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = 30,
		BackgroundTransparency = big and 0.45 or 0.35, Parent = target,
	})
	if radius then
		corner(f, radius)
	end
	self:_bind(f, "BackgroundColor3", "Surface")
	if big then
		local badge = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X, ZIndex = 31, Parent = f,
		})
		corner(badge, 15)
		self:_bind(badge, "BackgroundColor3", "Menu")
		self:_stroke(badge)
		padding(badge, 0, 12)
		list(badge, 6, Enum.FillDirection.Horizontal).VerticalAlignment = Enum.VerticalAlignment.Center
		self:_icon(badge, "lock", 14, "Sec", { ZIndex = 32 })
		self:_text(badge, why or "Locked", 12, W_MED, "Text", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), ZIndex = 32 })
	else
		self:_icon(f, "lock", 14, "Sec", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), ZIndex = 31 })
	end
	f.MouseButton1Click:Connect(function()
		self:Notify("Locked", why or "This is locked.", 3, "Warning")
	end)
	self:_tooltip(f, why or "Locked")
	obj._lockFrame = f
end

--════════════════════════════════════════════════════════════════════════════
-- Notifications and dialogs
--════════════════════════════════════════════════════════════════════════════
local KIND = {
	Info = { "info", function(T) return T.AccentFill end },
	Success = { "check-circle", function() return hex("248A3D") end },
	Warning = { "alert-triangle", function() return hex("C93400") end },
	Error = { "x-circle", function() return RED_FILL end },
}

function Window:_nextToast()
	self._toastN = (self._toastN or 0) + 1
	return self._toastN
end

function Window:Notify(title, content, duration, kind)
	if self._dead then
		return
	end
	local o = type(title) == "table" and title or { Title = title, Content = content, Duration = duration, Type = kind }
	local k = KIND[o.Type or "Info"] and (o.Type or "Info") or "Info"
	if self._muted and k ~= "Error" then
		return
	end
	local max = self.Opts.MaxNotifications or 3
	while #self._toasts >= max do
		local oldest = table.remove(self._toasts, 1)
		task.spawn(oldest.dismiss)
	end
	local wrap = new("Frame", { Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_nextToast(), Parent = self.Toasts })
	local card = new("CanvasGroup", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1,
		Position = UDim2.fromOffset(40, 0), Parent = wrap,
	})
	corner(card, 14)
	self:_bind(card, "BackgroundColor3", "Menu")
	self:_stroke(card)
	padding(card, 12)
	local chip = new("Frame", { Size = UDim2.fromOffset(32, 32), BackgroundColor3 = KIND[k][2](self.T), Parent = card })
	corner(chip, 8)
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = MacKit.Icon(KIND[k][1], self.Folder) or "", ImageColor3 = WHITE,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18), Parent = chip,
	})
	local body = new("Frame", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card })
	list(body, 2)
	local head = new("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 1, Parent = body })
	self:_text(head, o.Title or "Notice", 13, W_BOLD, "Text", { Size = UDim2.new(1, -34, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	self:_text(head, "now", 11, W_MED, "Sec", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 30, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
	if o.Content and o.Content ~= "" then
		self:_text(body, tostring(o.Content), 13, W_REG, "Sec", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
		})
	end
	local entry = {}
	local gone = false
	function entry.dismiss()
		if gone then return end
		gone = true
		local i = table.find(self._toasts, entry)
		if i then table.remove(self._toasts, i) end
		tween(card, { Position = UDim2.fromOffset(40, 0) }, 0.2)
		tween(card, { GroupTransparency = 1 }, 0.2).Completed:Wait()
		wrap:Destroy()
	end
	if o.Actions and #o.Actions > 0 then
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 3, Parent = body })
		padding(row, 8, 0, 0, 0)
		list(row, 6, Enum.FillDirection.Horizontal)
		for i, a in ipairs(o.Actions) do
			local b = self:_button(row, a.Title or a.Name, i == #o.Actions and "Primary" or "Secondary", function()
				task.spawn(entry.dismiss)
				self:_safe(a.Callback)
			end)
			b.AutomaticSize = Enum.AutomaticSize.None
			b.Size = UDim2.new(1 / #o.Actions, -3, 0, 26)
		end
	end
	local click = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), ZIndex = 5, Parent = card })
	click.MouseButton1Click:Connect(function() task.spawn(entry.dismiss) end)
	table.insert(self._toasts, entry)
	tween(card, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, 0.25)
	task.delay(o.Duration or 5, entry.dismiss)
	return entry
end

function Window:Dialog(o)
	if self._dead then
		return
	end
	if not self.Visible then
		self:Toggle(true)
	end
	local scrim = new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK,
		BackgroundTransparency = 1, ZIndex = 200, Parent = self.Gui,
	})
	tween(scrim, { BackgroundTransparency = self.T.ScrimT }, 0.2)
	local card = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(self.Compact and 300 or 270, 0),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 201, Parent = scrim,
	})
	corner(card, 12)
	self:_bind(card, "BackgroundColor3", "Menu")
	self:_stroke(card)
	padding(card, 18, 16, 16, 16)
	list(card, 8, nil, Enum.HorizontalAlignment.Center)
	local sc = new("UIScale", { Scale = 0.96 * self:_scale(), Parent = card })
	tween(sc, { Scale = self:_scale() }, 0.22)
	local icon = new("Frame", { Size = UDim2.fromOffset(48, 48), ZIndex = 202, LayoutOrder = 1, Parent = card })
	corner(icon, 12)
	self:_bind(icon, "BackgroundColor3", "AccentFill")
	new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = (self.Title:sub(1, 1)):upper(),
		TextColor3 = WHITE, TextSize = 22, FontFace = font(W_BOLD), ZIndex = 203, Parent = icon,
	})
	self:_text(card, o.Title or "Are you sure?", 13, W_BOLD, "Text", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 202, LayoutOrder = 2,
	})
	if o.Content then
		self:_text(card, o.Content, self.Compact and 13 or 11, W_MED, "Sec", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 202, LayoutOrder = 3,
		})
	end
	local buttons = o.Buttons or { { Title = "OK" } }
	local vertical = #buttons > 2
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, vertical and (#buttons * 34 + 8) or (self.Compact and 52 or 36)),
		BackgroundTransparency = 1, ZIndex = 202, LayoutOrder = 4, Parent = card,
	})
	padding(row, 8, 0, 0, 0)
	list(row, vertical and 6 or 8, vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal)
	local closed = false
	local function close()
		if closed then return end
		closed = true
		tween(sc, { Scale = 0.96 * self:_scale() }, 0.15)
		tween(scrim, { BackgroundTransparency = 1 }, 0.15).Completed:Wait()
		scrim:Destroy()
	end
	for i, b in ipairs(buttons) do
		local style = b.Style or (i == #buttons and #buttons > 1 and "Primary" or "Secondary")
		local btn = self:_button(row, b.Title or b.Name or "OK", style, function()
			task.spawn(close)
			self:_safe(b.Callback)
		end)
		btn.AutomaticSize = Enum.AutomaticSize.None
		if vertical then
			btn.Size = UDim2.new(1, 0, 0, 28)
		else
			btn.Size = UDim2.new(1 / #buttons, -4 * (#buttons - 1) / #buttons, 1, 0)
		end
		btn.LayoutOrder = i
		for _, d in ipairs(btn:GetDescendants()) do
			if d:IsA("GuiObject") then d.ZIndex = 203 end
		end
		btn.ZIndex = 203
	end
	return { Close = close }
end

function Window:Confirm(title, content, onConfirm, confirmText)
	return self:Dialog({
		Title = title, Content = content,
		Buttons = {
			{ Title = "Cancel" },
			{ Title = confirmText or "Confirm", Style = "Destructive", Callback = onConfirm },
		},
	})
end

--════════════════════════════════════════════════════════════════════════════
-- Push buttons
--════════════════════════════════════════════════════════════════════════════
local STYLE = {
	Primary = { bg = "AccentFill", hover = "AccentHover", down = "AccentDown", fg = function() return WHITE end, stroke = false },
	Secondary = { bg = "Control", hover = "ControlHover", down = "ControlDown", fg = "Text", stroke = true },
	Destructive = { bg = function() return RED_FILL end, hover = function() return hex("E0463B") end, down = function() return hex("B8241A") end, fg = function() return WHITE end, stroke = false },
}

function Window:_button(parent, text, style, cb)
	local h = self.Compact and 44 or 28
	if style == "Link" then
		local b = new("TextButton", {
			Text = text, AutoButtonColor = false, BackgroundTransparency = 1, TextSize = self.BODY, RichText = true,
			FontFace = font(W_MED), Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, Parent = parent,
		})
		self:_bind(b, "TextColor3", "Link")
		onEnter(b, function() b.Text = "<u>" .. text .. "</u>" end)
		onLeave(b, function() b.Text = text end)
		self:_press(b)
		b.MouseButton1Click:Connect(function() self:_safe(cb) end)
		return b
	end
	local s = STYLE[style] or STYLE.Secondary
	local b = new("TextButton", {
		Text = text, AutoButtonColor = false, TextSize = self.BODY, FontFace = font(W_MED),
		Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, Parent = parent,
	})
	corner(b, self.Compact and 10 or 6)
	padding(b, 0, 14)
	local state = "bg"
	local function col(T)
		local k = s[state]
		return type(k) == "function" and k(T) or T[k]
	end
	self:_bind(b, "BackgroundColor3", col)
	self:_bind(b, "TextColor3", function(T) return type(s.fg) == "function" and s.fg(T) or T[s.fg] end)
	if s.stroke then
		self:_stroke(b)
	end
	local function paint() tween(b, { BackgroundColor3 = col(self.T) }, 0.18) end
	onEnter(b, function() state = "hover" paint() end)
	onLeave(b, function() state = "bg" paint() end)
	b.MouseButton1Down:Connect(function() state = "down" paint() end)
	-- touch has no hover: a released (or slid-off) finger goes straight back to the resting colour
	b.MouseButton1Up:Connect(function() state = TOUCH and "bg" or "hover" paint() end)
	if TOUCH then
		b.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch and state ~= "bg" then state = "bg" paint() end
		end)
	end
	self:_press(b)
	b.MouseButton1Click:Connect(function() self:_safe(cb) end)
	return b
end

--════════════════════════════════════════════════════════════════════════════
-- Tabs
--════════════════════════════════════════════════════════════════════════════
-- icon tile colours (macOS System Settings style), used in order unless a tab sets Color
local TILE_COLORS = {
	hex("0A84FF"), hex("BF5AF2"), hex("FF9F0A"), hex("30D158"), hex("FF375F"),
	hex("40C8E0"), hex("5E5CE6"), hex("FF453A"), hex("AC8E68"),
}
local TILE_GRAY = hex("8E8E93")

function Window:Tab(title, icon, options)
	options = options or {}
	local system = options._system
	local tab = setmetatable({
		Window = self, Name = title, Title = title, _order = 0, _count = 0, _sections = {}, _system = system,
		_emptyTitle = options.EmptyTitle, _emptyText = options.EmptyText, _emptyImage = options.EmptyImage,
	}, Tab)
	local page = new("ScrollingFrame", {
		Name = title, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
		Visible = false, Parent = self.Pages,
	})
	self:_bind(page, "ScrollBarImageColor3", "Sec")
	padding(page, 6, 20, 20, 20)
	list(page, 8)
	tab.Page = page
	page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if self.Selected == tab then self:_updateDivider() end
	end)

	-- tile colour: options.Color, grey for Info/Settings, else the next palette colour
	tab.TileColor = options.Color or (system and TILE_GRAY) or TILE_COLORS[self._userTabs % #TILE_COLORS + 1]
	if not system then
		self._userTabs += 1
	end

	-- optional hero card at the top of the page (icon tile, title, description)
	if options.Description and options.Description ~= "" then
		local hero = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0, Parent = page })
		corner(hero, 10)
		self:_bind(hero, "BackgroundColor3", "Surface")
		self:_bind(hero, "BackgroundTransparency", "CardT")
		self:_stroke(hero)
		padding(hero, 14)
		local tile = new("Frame", { Size = UDim2.fromOffset(40, 40), BackgroundColor3 = tab.TileColor, Parent = hero })
		corner(tile, 10)
		self:_icon(tile, icon or "star", 24, nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = WHITE })
		local txt = new("Frame", { Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -52, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = hero })
		list(txt, 2)
		self:_text(txt, title, 15, W_BOLD, "Text", { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
		self:_text(txt, options.Description, 12, W_REG, "Sec", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2 })
	end

	-- empty card
	local empty = new("Frame", { Size = UDim2.new(1, 0, 0, 220), BackgroundTransparency = 1, LayoutOrder = 1, Parent = page })
	local ecol = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = empty })
	list(ecol, 8, nil, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	tab._emptyIcon = self:_icon(ecol, "frown", 40, "Sec", { LayoutOrder = 1 })
	tab._emptyTitleL = self:_text(ecol, "", 15, W_BOLD, "Text", { Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2 })
	tab._emptyTextL = self:_text(ecol, "", self.BODY, W_REG, "Sec", { Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, LayoutOrder = 3 })
	tab.EmptyCard = empty

	-- lock screen
	local lockScreen = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 20, Parent = self.Pages })
	list(lockScreen, 8, nil, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	self:_icon(lockScreen, "lock", 40, "Sec", { LayoutOrder = 1 })
	self:_text(lockScreen, "Locked", 15, W_BOLD, "Text", { Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2 })
	tab._lockText = self:_text(lockScreen, "", self.BODY, W_REG, "Sec", { Size = UDim2.new(1, -40, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, LayoutOrder = 3 })
	tab.LockScreen = lockScreen

	local order = system and (9000 + #self._tabs) or #self._tabs + 1
	local btn
	if self.Compact then
		btn = new("TextButton", {
			Text = title, AutoButtonColor = false, TextSize = 14, FontFace = font(W_SEMI), BackgroundTransparency = 1,
			Size = UDim2.fromOffset(math.max(84, #title * 9 + 28), 34), LayoutOrder = order, Parent = self.TabBar,
		})
		corner(btn, 8)
		self:_bind(btn, "TextColor3", "Text")
	else
		-- system tabs (Info, Settings) sit in their own group below a gap
		if system and not self._systemGap then
			self._systemGap = new("Frame", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, LayoutOrder = 8999, Parent = self.TabList })
		end
		btn = new("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30),
			LayoutOrder = order, Parent = self.TabList,
		})
		corner(btn, 7)
		local x = 8
		local img = icon and MacKit.Icon(icon, self.Folder)
		if img then
			local tile = new("Frame", { Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 5, 0.5, -10), BackgroundColor3 = tab.TileColor, Parent = btn })
			corner(tile, 5)
			tab.Icon = new("ImageLabel", {
				BackgroundTransparency = 1, Image = img, ImageColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), Parent = tile,
			})
			tab.Tile = tile
			x = 33
		end
		tab.Label = self:_text(btn, title, 13, W_REG, "Text", { Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 24, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		tab.LockIcon = self:_icon(btn, "lock", 12, nil, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Visible = false })
	end
	self:_press(btn)
	tab.Button = btn
	btn.MouseButton1Click:Connect(function()
		if self.SearchBox and self.SearchBox.Text ~= "" then
			self.SearchBox.Text = ""
		end
		self:SelectTab(tab)
	end)
	table.insert(self._tabs, tab)
	if self._tabByName[title] == nil then
		self._tabByName[title] = tab -- first tab with a name wins, as the old linear search did
	end
	self:_onTheme(function() tab:_paintButton() end)
	tab:_refreshEmpty()
	if not self.Selected and not system then
		self:SelectTab(tab)
	end
	return tab
end

function Tab:_paintButton()
	local W = self.Window
	local on = W.Selected == self and not W._searching
	local btn = self.Button
	if W.Compact then
		btn.BackgroundColor3 = W.T.SegOn
		btn.BackgroundTransparency = on and 0 or 1
	else
		btn.BackgroundColor3 = W.T.AccentFill
		btn.BackgroundTransparency = on and 0 or 1
		self.Label.TextColor3 = on and WHITE or W.T.Text
		if self.LockIcon then self.LockIcon.ImageColor3 = on and WHITE or W.T.Sec end
	end
end

function Tab:_refreshEmpty()
	local W = self.Window
	local cfg = W.Opts.EmptyTab
	local on = self._count == 0 and cfg ~= false
	self.EmptyCard.Visible = on
	if on then
		cfg = type(cfg) == "table" and cfg or {}
		self._emptyTitleL.Text = self._emptyTitle or cfg.Title or "Coming Soon"
		self._emptyTextL.Text = self._emptyText or cfg.Text or "Nothing here yet. Check back later!"
		local img = MacKit.Icon(self._emptyImage or cfg.Image or "frown", W.Folder)
		self._emptyIcon.Image = img or ""
	end
end

function Tab:SetEmpty(title, text, image)
	self._emptyTitle, self._emptyText, self._emptyImage = title, text, image
	self:_refreshEmpty()
end

function Tab:_touched()
	self._count += 1
	if self._count == 1 then
		self:_refreshEmpty()
	end
end

function Tab:_applyVisible()
	local W = self.Window
	self.Button.Visible = not self._hidden
	if self._hidden and W.Selected == self then
		for _, t in ipairs(W._tabs) do
			if not t._hidden then
				W:SelectTab(t)
				break
			end
		end
	end
end

function Tab:_applyLock()
	if self.LockIcon then
		self.LockIcon.Visible = self._locked
	end
	self._lockText.Text = self._why or "This tab is locked."
	if self.Window.Selected == self then
		self.Window:SelectTab(self)
	end
	self.Window:RefreshKeybinds()
end

function Tab:Select()
	self.Window:SelectTab(self)
end

function Window:GetTab(title)
	return self._tabByName[title]
end

function Window:SelectTab(tab)
	if type(tab) == "string" then
		tab = self:GetTab(tab)
	end
	if not tab then
		return
	end
	self:_closePopups()
	local prev = self.Selected
	local changed = prev ~= tab
	self.Selected = tab
	-- only the outgoing and incoming tabs change: O(1) however many tabs exist
	if prev and changed then
		prev.Page.Visible = false
		prev.LockScreen.Visible = false
		prev:_paintButton()
	end
	local searching = self._searching
	tab.Page.Visible = not tab._locked and not searching
	tab.LockScreen.Visible = tab._locked == true and not searching
	tab:_paintButton()
	if changed and not self._searching then
		local pad = tab.Page:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingTop = UDim.new(0, 14)
			tween(pad, { PaddingTop = UDim.new(0, 6) }, 0.22)
		end
	end
	-- history for the toolbar's back / forward buttons
	if not self._navigating and changed then
		local h = self._history or { list = {}, index = 0 }
		for i = #h.list, h.index + 1, -1 do
			table.remove(h.list, i)
		end
		table.insert(h.list, tab)
		h.index = #h.list
		self._history = h
	end
	if self.PaneTitle and not self._searching then
		self.PaneTitle.Text = tab.Name
	end
	self:_updateNav()
	self:_updateDivider()
end

function Window:HideTab(t) local x = self:GetTab(t) if x then x:Hide() end end
function Window:ShowTab(t) local x = self:GetTab(t) if x then x:Show() end end
function Window:LockTab(t, why) local x = self:GetTab(t) if x then x:Lock(why) end end
function Window:UnlockTab(t) local x = self:GetTab(t) if x then x:Unlock() end end

function Tab:_section()
	if not self._cur then
		self._cur = self:Section(nil)
	end
	return self._cur
end

function Tab:Section(title)
	local W = self.Window
	self._order += 1
	local header
	if title and title ~= "" then
		-- Sonoma group header: semibold, normal case, a little air above it
		header = W:_text(self.Page, title, 13, W_SEMI, "Text", {
			Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 10 + self._order, TextYAlignment = Enum.TextYAlignment.Bottom,
		})
		padding(header, 0, 0, 2, 4)
		self._order += 1
	end
	-- outer has no layout, so the lock overlay can sit on top of the card instead of being laid out in it
	local outer = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 10 + self._order, Parent = self.Page })
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = outer })
	corner(card, 10)
	W:_bind(card, "BackgroundColor3", "Surface")
	W:_bind(card, "BackgroundTransparency", "CardT")
	W:_stroke(card)
	list(card, 0)
	local sec = setmetatable({ Window = W, Card = card, Outer = outer, Header = header, Tab = self, Title = title, _n = 0 }, Section)
	self._cur = sec
	table.insert(self._sections, sec)
	self:_touched()
	return sec
end
Tab.AddSection = Tab.Section

function Section:_applyVisible()
	self.Outer.Visible = not self._hidden
	if self.Header then self.Header.Visible = not self._hidden end
end

function Section:_applyLock()
	self.Window:_lockOverlay(self, self.Outer, self._locked, self._why, 10)
	self.Window:RefreshKeybinds()
end

--════════════════════════════════════════════════════════════════════════════
-- Elements: shared plumbing
--════════════════════════════════════════════════════════════════════════════
function Section:_row(h)
	local W = self.Window
	self._n += 1
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, h or W.ROW), BackgroundTransparency = 1, BackgroundColor3 = W.T.Accent, LayoutOrder = self._n, Parent = self.Card })
	if self._n > 1 then
		local d = new("Frame", { Name = "Divider", Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0), BorderSizePixel = 0, Parent = row })
		W:_bind(d, "BackgroundColor3", "Stroke")
		W:_bind(d, "BackgroundTransparency", "StrokeT")
	end
	return row
end

-- creates the element object, its row and its Options entry
function Section:_new(kind, id, cfg, h)
	local W = self.Window
	cfg = cfg or {}
	local el = setmetatable({
		Window = W, Type = kind, Id = id, Title = cfg.Title or cfg.Name or id or "", Description = cfg.Description,
		Callback = cfg.Callback, Keywords = cfg.Keywords, Section = self, Tab = self.Tab, _changed = {},
		_save = id ~= nil and cfg.Save ~= false, _cfg = cfg,
	}, Element)
	el.Row = self:_row(h)
	if id then
		if W.Options[id] then
			warn("[MacKit] duplicate element id: " .. tostring(id))
		end
		W.Options[id] = el
	end
	table.insert(W._elements, el)
	self.Tab:_touched()
	return el, el.Row
end

-- saved value for this element (nil when none or not saved)
function Element:_saved()
	if self._save then
		return self.Window.Config._peek(self.Id)
	end
	return nil -- explicit: tonumber(el:_saved()) needs an argument
end

function Element:_fire(...)
	local W = self.Window
	W:_safe(self.Callback, ...)
	for _, fn in ipairs(self._changed) do
		W:_safe(fn, ...)
	end
	if self._save then
		W:_dirty()
	end
end

function Element:OnChanged(fn)
	table.insert(self._changed, fn)
	self.Window:_safe(fn, self.Value)
end

function Element:SetValue(...)
	if self._set then
		self:_set(...)
	end
end

function Element:_applyVisible()
	self.Row.Visible = not self._hidden
	if self.Type == "Keybind" then self.Window:RefreshKeybinds() end
end

function Element:_applyLock()
	self.Window:_lockOverlay(self, self.Row, self._locked, self._why)
	if self.Type == "Keybind" then self.Window:RefreshKeybinds() end
end

function Element:_encode() return self.Value end
function Element:_reset() if self._set then self:_set(self._default) end end
function Element:_load(v) if self._set then self:_set(v) end end
function Element:Destroy()
	local W = self.Window
	if self.Type == "Keybind" then
		W:_indexKey(self, self.Value, nil)
		W:RefreshKeybinds()
	end
	self.Row:Destroy()
	if self.Id and W.Options[self.Id] == self then W.Options[self.Id] = nil end
end

-- left label (+ description) taking the row minus `rightW`
-- Title (+ description) on the left of a row. A description wraps onto as many lines as it needs
-- and the row grows to fit (it never gets shorter than a normal row + 10 px).
function Window:_labelStack(row, x, rightW, title, desc, weight, colorKey)
	if not desc or desc == "" then
		local holder = new("Frame", { Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(rightW + x + 20), 1, 0), BackgroundTransparency = 1, Parent = row })
		local l = self:_text(holder, title, self.BODY, weight, colorKey, { Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd })
		return holder, l
	end
	local minH = row.Size.Y.Offset + 10
	row.Size = UDim2.new(1, 0, 0, minH)
	row.AutomaticSize = Enum.AutomaticSize.Y
	local holder = new("Frame", {
		Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(rightW + x + 20), 0, minH),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = row,
	})
	padding(holder, 8, 0, 8, 0)
	list(holder, 1).VerticalAlignment = Enum.VerticalAlignment.Center
	local l = self:_text(holder, title, self.BODY, weight, colorKey, { Size = UDim2.new(1, 0, 0, 17), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1 })
	local d = self:_text(holder, desc, self.Compact and 13 or 11, W_REG, "Sec", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
	})
	return holder, l, d
end

function Section:_label(el, row, rightW)
	local W = self.Window
	local holder, l, d = W:_labelStack(row, 12, rightW, el.Title, el.Description, W_REG, "Text")
	el.DescLabel = d
	W:_tooltip(holder, el._cfg.Tooltip)
	el.TitleLabel = l
	return l
end

--════════════════════════════════════════════════════════════════════════════
-- Elements
--════════════════════════════════════════════════════════════════════════════
local function switchControl(W, row, onColorFn)
	local tw, th, kn = 38, 22, 18
	if W.Compact then tw, th, kn = 51, 31, 27 end
	local track = new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(tw, th), Parent = row,
	})
	corner(track, th // 2 + 1)
	local knob = new("Frame", { Size = UDim2.fromOffset(kn, kn), BackgroundColor3 = WHITE, Parent = track })
	corner(knob, kn // 2 + 1)
	new("UIStroke", { Color = BLACK, Transparency = 0.9, Thickness = 0.5, Parent = knob })
	local hover = false
	local state = false
	local api = {}
	function api.render(v, animate)
		state = v
		local x = v and (tw - kn - 2) or 2
		local on = onColorFn(W.T)
		local bg = v and (hover and mix(on, WHITE, 0.9) or on) or (hover and W.T.ControlHover or W.T.Control)
		knob.Size = UDim2.fromOffset(kn, kn)
		if animate then
			tween(knob, { Position = UDim2.fromOffset(x, (th - kn) / 2) }, 0.2)
			tween(track, { BackgroundColor3 = bg }, 0.2)
		else
			knob.Position = UDim2.fromOffset(x, (th - kn) / 2)
			track.BackgroundColor3 = bg
		end
	end
	onEnter(track, function() hover = true api.render(state, true) end)
	onLeave(track, function() hover = false api.render(state, true) end)
	track.MouseButton1Down:Connect(function()
		tween(knob, { Size = UDim2.fromOffset(kn + 4, kn), Position = UDim2.fromOffset(state and (tw - kn - 6) or 2, (th - kn) / 2) }, 0.15)
	end)
	api.button = track
	return api, tw
end

function Section:Toggle(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Toggle", id, cfg)
	local sw, w = switchControl(W, row, function(T) return cfg.Color == "Green" and GREEN or T.Accent end)
	self:_label(el, row, w)
	el._default = cfg.Default == true
	function el:_set(v, silent)
		v = v == true
		local changed = v ~= self.Value
		self.Value = v
		sw.render(v, true)
		if changed and not silent then self:_fire(v) end
	end
	function el:_load(v) if type(v) == "boolean" then self:_set(v) end end
	local saved = el:_saved()
	el.Value = (type(saved) == "boolean") and saved or el._default
	W:_onTheme(function() sw.render(el.Value, false) end)
	sw.button.MouseButton1Click:Connect(function() el:_set(not el.Value) end)
	el:_fire(el.Value)
	return el
end

function Section:Checkbox(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Checkbox", id, cfg)
	local size = W.Compact and 22 or 16
	local btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = row })
	local box = new("Frame", { Position = UDim2.new(0, 12, 0.5, -size / 2), Size = UDim2.fromOffset(size, size), Parent = btn })
	corner(box, W.Compact and 6 or 4)
	local st = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box })
	local marks = checkmark(box, size, WHITE, 2)
	W:_text(btn, el.Title, W.BODY, W_REG, "Text", { Position = UDim2.fromOffset(size + 22, 0), Size = UDim2.new(1, -size - 34, 1, 0) })
	W:_tooltip(btn, cfg.Tooltip)
	local hover = false
	local function render()
		local v = el.Value
		box.BackgroundColor3 = v and (hover and mix(W.T.Accent, WHITE, 0.9) or W.T.Accent) or W.T.Surface
		st.Color = v and W.T.Accent or W.T.Box
		st.Transparency = v and 0 or (hover and W.T.BoxT - 0.1 or W.T.BoxT)
		for _, m in ipairs(marks) do m.Visible = v end
	end
	onEnter(btn, function() hover = true render() end)
	onLeave(btn, function() hover = false render() end)
	el._default = cfg.Default == true
	function el:_set(v, silent)
		v = v == true
		local changed = v ~= self.Value
		self.Value = v
		render()
		local sc = box:FindFirstChildOfClass("UIScale") or new("UIScale", { Parent = box })
		sc.Scale = 0.85
		tween(sc, { Scale = 1 }, 0.18)
		if changed and not silent then self:_fire(v) end
	end
	function el:_load(v) if type(v) == "boolean" then self:_set(v) end end
	local saved = el:_saved()
	el.Value = (type(saved) == "boolean") and saved or el._default
	W:_onTheme(render)
	btn.MouseButton1Click:Connect(function() el:_set(not el.Value) end)
	el:_fire(el.Value)
	return el
end

function Section:Slider(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Slider", id, cfg)
	local min, max = cfg.Min or 0, cfg.Max or 100
	local decimals = cfg.Rounding or 0
	local trackW = W.Compact and 190 or 150
	local valW = 40
	self:_label(el, row, trackW + valW + 10)
	local knobS = W.Compact and 26 or 18
	local hit = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(12 + valW + 10), 0.5, 0), Size = UDim2.fromOffset(trackW, math.max(knobS, 24)), Parent = row,
	})
	local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, W.Compact and 5 or 4), BorderSizePixel = 0, Parent = hit })
	corner(track, 3)
	W:_bind(track, "BackgroundColor3", "Control")
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track })
	corner(fill, 3)
	W:_bind(fill, "BackgroundColor3", "Accent")
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(knobS, knobS), BackgroundColor3 = WHITE, ZIndex = 2, Parent = hit })
	corner(knob, knobS)
	new("UIStroke", { Color = BLACK, Transparency = 0.85, Thickness = 0.5, Parent = knob })
	local valLabel = W:_text(row, "", W.Compact and 13 or 11, W_MED, "Sec", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(valW, 20),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local fillTw, knobTw
	local function render(animate)
		local rel = (el.Value - min) / math.max(max - min, 1e-9)
		if fillTw then fillTw:Cancel() knobTw:Cancel() fillTw, knobTw = nil, nil end
		if animate then
			fillTw = tween(fill, { Size = UDim2.fromScale(rel, 1) }, 0.12)
			knobTw = tween(knob, { Position = UDim2.fromScale(rel, 0.5) }, 0.12)
		else
			fill.Size = UDim2.fromScale(rel, 1)
			knob.Position = UDim2.fromScale(rel, 0.5)
		end
		valLabel.Text = string.format("%." .. decimals .. "f", el.Value) .. (cfg.Suffix or "")
	end
	el.Min, el.Max, el.Rounding = min, max, decimals
	el._default = math.clamp(tonumber(cfg.Default) or min, min, max)
	local dragging = false
	function el:_set(v, silent)
		v = tonumber(v)
		if not v then return end
		v = math.clamp(round(v, decimals), min, max)
		local changed = v ~= self.Value
		if not changed and not silent then return end -- same step while dragging: no work at all
		self.Value = v
		render(not dragging) -- direct writes while dragging (no tween per mouse move)
		if changed and not silent then self:_fire(v) end
	end
	function el:SetMax(m) max = m self:_set(math.min(self.Value, m)) render(false) end
	function el:SetMin(m) min = m self:_set(math.max(self.Value, m)) render(false) end
	local saved = tonumber(el:_saved())
	el.Value = saved and math.clamp(round(saved, decimals), min, max) or el._default
	render(false)
	local function fromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		el:_set(min + rel * (max - min))
	end
	local function onMove(i) fromX(i.Position.X) end
	local function onEnd()
		dragging = false
		tween(knob, { Size = UDim2.fromOffset(knobS, knobS) }, 0.12)
	end
	hit.InputBegan:Connect(function(i)
		if isClick(i) then
			tween(knob, { Size = UDim2.fromOffset(knobS * 1.1, knobS * 1.1) }, 0.12)
			fromX(i.Position.X) -- first jump animates
			dragging = true
			W:_beginDrag(onMove, onEnd)
		end
	end)
	el:_fire(el.Value)
	return el
end

function Section:Input(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Input", id, cfg, W.Compact and 52 or 42)
	local fw = W.Compact and 220 or 190
	self:_label(el, row, fw)
	local h = W.Compact and 36 or 24
	local wrap = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(fw, h), Parent = row })
	corner(wrap, W.Compact and 8 or 6)
	W:_bind(wrap, "BackgroundColor3", "Field")
	local st = W:_stroke(wrap)
	local ringHolder = new("Frame", { Size = UDim2.new(1, 2, 1, 2), Position = UDim2.fromOffset(-1, -1), BackgroundTransparency = 1, Parent = wrap })
	corner(ringHolder, (W.Compact and 8 or 6) + 1)
	local ring = new("UIStroke", { Thickness = 3, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ringHolder })
	W:_bind(ring, "Color", "Accent")
	local box = new("TextBox", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
		Text = "", PlaceholderText = cfg.Placeholder or "", ClearTextOnFocus = false,
		TextSize = W.BODY, FontFace = font(W_REG), TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = wrap,
	})
	W:_bind(box, "TextColor3", "Text")
	W:_bind(box, "PlaceholderColor3", "Sec")
	local numeric = cfg.Numeric == true
	local function asNumber(text)
		local n = tonumber(text)
		if not n then return nil end
		if cfg.Min then n = math.max(n, cfg.Min) end
		if cfg.Max then n = math.min(n, cfg.Max) end
		return round(n, cfg.Decimals or 0)
	end
	local function out(text)
		if numeric then
			return asNumber(text) or asNumber(el._default) or cfg.Min or 0
		end
		return text
	end
	el._default = tostring(cfg.Default or "")
	local busy = false
	function el:_set(text, silent)
		text = tostring(text or "")
		if numeric then
			local n = asNumber(text)
			text = n and tostring(n) or el._default
		end
		if cfg.MaxLength then text = text:sub(1, cfg.MaxLength) end
		local changed = text ~= self.Value
		self.Value = text
		self.Number = numeric and out(text) or nil
		busy = true
		box.Text = text
		busy = false
		if changed and not silent then self:_fire(out(text)) end
	end
	function el:_load(v) if type(v) == "string" then self:_set(v) end end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if busy then return end
		local t = box.Text
		if numeric then
			local f = t:gsub("[^%d%.%-]", "")
			if f ~= t then busy = true box.Text = f busy = false t = f end
		end
		if cfg.MaxLength and #t > cfg.MaxLength then
			t = t:sub(1, cfg.MaxLength)
			busy = true box.Text = t busy = false
		end
		if not cfg.Finished and not numeric and t ~= el.Value then
			el.Value = t
			el:_fire(t)
		end
	end)
	box.Focused:Connect(function()
		tween(ring, { Transparency = 0.6 }, 0.15)
		st.Color = W.T.Accent
		st.Transparency = 0
	end)
	box.FocusLost:Connect(function()
		tween(ring, { Transparency = 1 }, 0.15)
		st.Color = W.T.Stroke
		st.Transparency = W.T.StrokeT
		if numeric or cfg.Finished then
			el:_set(box.Text)
		end
	end)
	local saved = el:_saved()
	el.Value = type(saved) == "string" and saved or el._default
	if numeric then
		local n = asNumber(el.Value)
		el.Value = n and tostring(n) or el._default
		el.Number = out(el.Value)
	end
	busy = true
	box.Text = el.Value
	busy = false
	el.Box = box
	el:_fire(out(el.Value))
	return el
end

-- pop-up button used by Dropdown and Colorpicker
function Section:_popupButton(row, w)
	local W = self.Window
	local h = W.Compact and 36 or 24
	local b = new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(w, h), Parent = row,
	})
	corner(b, W.Compact and 8 or 6)
	W:_bind(b, "BackgroundColor3", "Popup")
	W:_stroke(b)
	onEnter(b, function() tween(b, { BackgroundColor3 = W.T.PopupHover }, 0.15) end)
	onLeave(b, function() tween(b, { BackgroundColor3 = W.T.Popup }, 0.15) end)
	W:_press(b)
	return b, h
end

function Section:Dropdown(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Dropdown", id, cfg)
	local multi = cfg.Multi == true
	el.Multi = multi
	el.Values = {}
	local index = {} -- value -> true, so membership checks are O(1)
	for _, v in ipairs(cfg.Values or cfg.Options or {}) do
		table.insert(el.Values, v)
		index[v] = true
	end
	local bw = W.Compact and 200 or 176
	self:_label(el, row, bw)
	-- Sonoma pop-up: borderless, value right-aligned with grey ⌃⌄, a soft background on hover
	local h = W.Compact and 36 or 24
	local btn = new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(bw, h), BackgroundTransparency = 1, Parent = row,
	})
	corner(btn, 6)
	W:_bind(btn, "BackgroundColor3", "Hover")
	onEnter(btn, function() tween(btn, { BackgroundTransparency = W.T.HoverT }, 0.12) end)
	onLeave(btn, function() tween(btn, { BackgroundTransparency = 1 }, 0.12) end)
	W:_press(btn)
	local text = W:_text(btn, "", W.BODY, W_REG, "Sec", {
		Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -28, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local chevs = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(10, 14), BackgroundTransparency = 1, Parent = btn })
	chevron(chevs, 5, 4.4, true, W.T.Sec, 2)
	chevron(chevs, 5, 9.6, false, W.T.Sec, 2)
	W:_onTheme(function()
		for _, bar in ipairs(chevs:GetChildren()) do bar.BackgroundColor3 = W.T.Sec end
	end)

	local function has(v) return v ~= nil and index[v] == true end
	local function listOf(set)
		local out = {}
		for _, v in ipairs(el.Values) do if set[v] then table.insert(out, v) end end
		return out
	end
	local function label()
		if multi then
			local picked = listOf(el.Value)
			text.Text = #picked == 0 and "None" or table.concat(picked, ", ")
		else
			text.Text = el.Value ~= nil and tostring(el.Value) or "Select…"
		end
	end
	local function fire()
		if multi then
			el:_fire(el.Value, listOf(el.Value))
		else
			el:_fire(el.Value)
		end
	end
	function el:_set(v, silent)
		if multi then
			local set = {}
			if type(v) == "table" then
				for k, x in pairs(v) do
					if type(k) == "number" and has(x) then set[x] = true elseif x == true and has(k) then set[k] = true end
				end
			end
			self.Value = set
		else
			if v ~= nil and not has(v) then return end
			if v == nil and not cfg.AllowNull and #self.Values > 0 then return end
			self.Value = v
		end
		label()
		if not silent then fire() end
	end
	function el:_encode()
		if multi then return listOf(self.Value) end
		return self.Value == nil and false or self.Value
	end
	function el:_load(v)
		if v == false then v = nil end
		self:_set(v)
	end
	function el:Refresh(values, keepAll)
		self.Values = {}
		index = {}
		for _, x in ipairs(values or {}) do
			table.insert(self.Values, x)
			index[x] = true
		end
		if multi then
			local set = {}
			for k in pairs(self.Value) do if has(k) then set[k] = true end end
			self.Value = set
		elseif self.Value ~= nil and not has(self.Value) and not keepAll then
			self.Value = (not cfg.AllowNull) and self.Values[1] or nil
			fire()
		end
		label()
	end
	el.SetValues = el.Refresh
	function el:GetActiveValues()
		return multi and listOf(self.Value) or self.Value
	end

	local function open()
		local panel, shell = W:_popupFrame(math.max(bw + 24, 210))
		W:_placePopup(shell, btn, -12)
		padding(panel, 5)
		list(panel, 4)
		local ih = W.Compact and 40 or 24
		local maxRows = W:_popupRows(ih + 1) -- fewer rows on short (phone) screens
		local search
		if #el.Values > 10 then
			local sf = new("Frame", { Size = UDim2.new(1, 0, 0, ih + 2), LayoutOrder = 1, ZIndex = 52, Parent = panel })
			corner(sf, 6)
			W:_bind(sf, "BackgroundColor3", "Control")
			W:_icon(sf, "search", 13, "Sec", { Position = UDim2.new(0, 8, 0.5, -6.5), ZIndex = 53 })
			search = new("TextBox", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -30, 1, 0), Text = "",
				PlaceholderText = "Search", ClearTextOnFocus = false, TextSize = W.BODY, FontFace = font(W_REG),
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53, Parent = sf,
			})
			W:_bind(search, "TextColor3", "Text")
			W:_bind(search, "PlaceholderColor3", "Sec")
		end
		local scroll = new("ScrollingFrame", {
			Size = UDim2.new(1, 0, 0, math.min(#el.Values, maxRows) * (ih + 1)), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), LayoutOrder = 2,
			ZIndex = 52, Parent = panel,
		})
		W:_bind(scroll, "ScrollBarImageColor3", "Sec")
		list(scroll, 1)
		local items = {}
		for i, v in ipairs(el.Values) do
			local it = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, -4, 0, ih), BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 53, Parent = scroll })
			corner(it, 5)
			it.BackgroundColor3 = W.T.AccentFill
			local on = multi and el.Value[v] or (not multi and v == el.Value)
			local mark
			if multi then
				local box = new("Frame", { Position = UDim2.new(0, 8, 0.5, -7), Size = UDim2.fromOffset(14, 14), ZIndex = 54, Parent = it })
				corner(box, 4)
				local st = new("UIStroke", { Thickness = 1, Color = W.T.Box, Transparency = W.T.BoxT, Parent = box })
				local m = checkmark(box, 14, WHITE, 55)
				mark = { box = box, st = st, m = m }
				local function paint(x)
					box.BackgroundColor3 = x and W.T.Accent or W.T.Menu
					st.Enabled = not x
					for _, f in ipairs(m) do f.Visible = x end
				end
				mark.paint = paint
				paint(on)
			elseif on then
				checkmark(new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 7, 0.5, -7), Size = UDim2.fromOffset(14, 14), ZIndex = 54, Parent = it }), 14, W.T.Text, 55)
			end
			local lbl = W:_text(it, tostring(v), W.BODY, W_REG, "Text", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), ZIndex = 54, TextTruncate = Enum.TextTruncate.AtEnd })
			onEnter(it, function() it.BackgroundTransparency = 0 lbl.TextColor3 = WHITE end)
			onLeave(it, function() it.BackgroundTransparency = 1 lbl.TextColor3 = W.T.Text end)
			it.MouseButton1Click:Connect(function()
				if multi then
					el.Value[v] = (not el.Value[v]) or nil
					mark.paint(el.Value[v] == true)
					label()
					fire()
				else
					if v == el.Value and cfg.AllowNull then
						el.Value = nil
					else
						el.Value = v
					end
					label()
					W:_closePopups()
					fire()
				end
			end)
			items[i] = { it = it, text = string.lower(tostring(v)) }
		end
		if search then
			search:GetPropertyChangedSignal("Text"):Connect(function()
				local q = string.lower(search.Text)
				local n = 0
				for _, x in ipairs(items) do
					x.it.Visible = q == "" or x.text:find(q, 1, true) ~= nil
					if x.it.Visible then n += 1 end
				end
				scroll.Size = UDim2.new(1, 0, 0, math.max(1, math.min(n, maxRows)) * (ih + 1))
			end)
			if not TOUCH then -- on phones focusing would pop the on-screen keyboard over the list
				task.defer(function() search:CaptureFocus() end)
			end
		end
	end
	btn.MouseButton1Click:Connect(open)

	-- initial value: saved → default
	local saved = el:_saved()
	if multi then
		el.Value = {}
		local src = type(saved) == "table" and saved or cfg.Default
		if type(src) == "table" then
			for k, x in pairs(src) do
				if type(k) == "number" and has(x) then el.Value[x] = true elseif x == true and has(k) then el.Value[k] = true end
			end
		end
		el._default = cfg.Default or {}
	else
		local v = saved
		if v == false then v = nil end
		if v == nil or not has(v) then
			v = cfg.Default
			if type(v) == "number" and not has(v) then v = el.Values[v] end
		end
		if v == nil and not cfg.AllowNull then v = el.Values[1] end
		if v ~= nil and not has(v) then v = nil end
		el.Value = v
		el._default = cfg.Default
	end
	label()
	fire()
	return el
end

function Section:Segmented(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Segmented", id, cfg, W.Compact and 52 or 40)
	local opts = cfg.Values or cfg.Options or {}
	local pos = {} -- value -> segment index
	for i, v in ipairs(opts) do
		if pos[v] == nil then pos[v] = i end
	end
	local segW = cfg.SegmentWidth or (W.Compact and 76 or 66)
	local total = segW * #opts + 4
	self:_label(el, row, total)
	local h = W.Compact and 36 or 26
	local bar = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(total, h), Parent = row })
	corner(bar, 7)
	W:_bind(bar, "BackgroundColor3", "Control")
	local pill = new("Frame", { Size = UDim2.fromOffset(segW, h - 4), Position = UDim2.fromOffset(2, 2), Parent = bar })
	corner(pill, 5)
	W:_bind(pill, "BackgroundColor3", "SegOn")
	new("UIStroke", { Color = BLACK, Transparency = 0.92, Thickness = 0.5, Parent = pill })
	local function render(animate)
		local i = el.Value ~= nil and pos[el.Value]
		if i then
			local p = UDim2.fromOffset(2 + (i - 1) * segW, 2)
			if animate then tween(pill, { Position = p }, 0.2) else pill.Position = p end
		end
	end
	for i, v in ipairs(opts) do
		local b = new("TextButton", {
			Text = tostring(v), AutoButtonColor = false, BackgroundTransparency = 1, TextSize = W.Compact and 14 or 12,
			FontFace = font(W_MED), Position = UDim2.fromOffset(2 + (i - 1) * segW, 2), Size = UDim2.fromOffset(segW, h - 4), ZIndex = 2, Parent = bar,
		})
		corner(b, 5)
		W:_bind(b, "TextColor3", "Text")
		W:_bind(b, "BackgroundColor3", "Hover")
		onEnter(b, function() if v ~= el.Value then tween(b, { BackgroundTransparency = W.T.HoverT }, 0.12) end end)
		onLeave(b, function() tween(b, { BackgroundTransparency = 1 }, 0.12) end)
		W:_press(b)
		b.MouseButton1Click:Connect(function() b.BackgroundTransparency = 1 el:_set(v) end)
	end
	el.Values = opts
	el._default = cfg.Default or opts[1]
	function el:_set(v, silent)
		if v == nil or not pos[v] then return end
		local changed = v ~= self.Value
		self.Value = v
		render(true)
		if changed and not silent then self:_fire(v) end
	end
	local saved = el:_saved()
	el.Value = (saved ~= nil and pos[saved]) and saved or el._default
	render(false)
	el:_fire(el.Value)
	return el
end

function Section:Radio(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local opts = cfg.Values or cfg.Options or {}
	local hasTitle = cfg.Title and cfg.Title ~= ""
	local el, row = self:_new("Radio", id, cfg, hasTitle and (W.Compact and 40 or 30) or 4)
	if hasTitle then
		W:_text(row, el.Title, W.BODY, W_SEMI, "Text", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, W.Compact and 40 or 30) })
	end
	local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, 0), Parent = row })
	list(holder, 0)
	-- the row grows to hold the options
	local itemH = W.Compact and 44 or 28
	row.Size = UDim2.new(1, 0, 0, (hasTitle and (W.Compact and 40 or 30) or 4) + #opts * itemH + 4)
	holder.Position = UDim2.fromOffset(0, hasTitle and (W.Compact and 40 or 30) or 4)
	local size = W.Compact and 22 or 16
	local items = {}
	local function render()
		for v, it in pairs(items) do
			local on = v == el.Value
			it.ring.BackgroundColor3 = on and W.T.Accent or W.T.Surface
			it.stroke.Color = on and W.T.Accent or W.T.Box
			it.stroke.Transparency = on and 0 or W.T.BoxT
			it.dot.Visible = on
		end
	end
	for i, v in ipairs(opts) do
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i, Size = UDim2.new(1, 0, 0, itemH), Parent = holder })
		local ring = new("Frame", { Position = UDim2.new(0, 12, 0.5, -size / 2), Size = UDim2.fromOffset(size, size), Parent = b })
		corner(ring, size)
		local stroke = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
		local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 0.375, size * 0.375), BackgroundColor3 = WHITE, Parent = ring })
		corner(dot, size)
		W:_text(b, tostring(v), W.BODY, W_REG, "Text", { Position = UDim2.fromOffset(size + 22, 0), Size = UDim2.new(1, -size - 34, 1, 0) })
		items[v] = { ring = ring, stroke = stroke, dot = dot }
		b.MouseButton1Click:Connect(function() el:_set(v) end)
	end
	el.Values = opts
	el._default = cfg.Default or opts[1]
	function el:_set(v, silent)
		if not items[v] then return end
		local changed = v ~= self.Value
		self.Value = v
		render()
		local it = items[v]
		it.dot.Size = UDim2.fromOffset(0, 0)
		tween(it.dot, { Size = UDim2.fromOffset(size * 0.375, size * 0.375) }, 0.18)
		if changed and not silent then self:_fire(v) end
	end
	local saved = el:_saved()
	el.Value = items[saved] and saved or el._default
	W:_onTheme(render)
	el:_fire(el.Value)
	return el
end
Section.RadioGroup = Section.Radio

function Section:Colorpicker(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Colorpicker", id, cfg)
	local hasAlpha = type(cfg.Transparency) == "number"
	local bw = W.Compact and 120 or 100
	self:_label(el, row, bw)
	local btn = self:_popupButton(row, bw)
	local sw = new("Frame", { Position = UDim2.new(0, 3, 0.5, -9), Size = UDim2.fromOffset(18, 18), Parent = btn })
	corner(sw, 4)
	new("UIStroke", { Color = BLACK, Transparency = 0.88, Parent = sw })
	local hexL = W:_text(btn, "", 12, W_MED, "Text", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -32, 1, 0) })
	local h0, s0, v0 = 0, 0, 1
	local function render()
		sw.BackgroundColor3 = el.Value
		sw.BackgroundTransparency = hasAlpha and math.min(el.Transparency, 0.8) or 0
		hexL.Text = "#" .. el.Value:ToHex():upper()
	end
	el._default = cfg.Default or W.AccentColor
	el._defaultA = cfg.Transparency or 0
	function el:_set(color, alpha, silent)
		if typeof(color) ~= "Color3" then return end
		alpha = hasAlpha and math.clamp(tonumber(alpha) or self.Transparency or 0, 0, 1) or 0
		local changed = color ~= self.Value or alpha ~= self.Transparency
		self.Value, self.Transparency = color, alpha
		h0, s0, v0 = color:ToHSV()
		render()
		if changed and not silent then self:_fire(color, alpha) end
	end
	el.SetValueRGB = el._set
	function el:SetValue(c, a) self:_set(c, a) end
	function el:_encode() return encodeColor(self.Value, hasAlpha and self.Transparency or nil) end
	function el:_load(v)
		local c, a = decodeColor(v)
		if c then self:_set(c, a) end
	end
	function el:_reset() self:_set(self._default, self._defaultA) end
	local sc, sa = decodeColor(el:_saved())
	el.Value = sc or el._default
	el.Transparency = hasAlpha and (sa or el._defaultA) or 0
	h0, s0, v0 = el.Value:ToHSV()
	render()

	btn.MouseButton1Click:Connect(function()
		local panel, shell = W:_popupFrame(248)
		W:_placePopup(shell, btn, -(248 - bw))
		padding(panel, 12)
		list(panel, 10)
		local sv = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = WHITE, LayoutOrder = 1, ZIndex = 52, Parent = panel })
		corner(sv, 6)
		local hueG = new("UIGradient", { Color = ColorSequence.new(WHITE, Color3.fromHSV(h0, 1, 1)), Parent = sv })
		local dark = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, ZIndex = 53, Parent = sv })
		corner(dark, 6)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = dark })
		local svKnob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, ZIndex = 55, Parent = sv })
		corner(svKnob, 7)
		new("UIStroke", { Color = WHITE, Thickness = 2, Parent = svKnob })
		local function bar(order)
			local b = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = WHITE, LayoutOrder = order, ZIndex = 52, Parent = panel })
			corner(b, 6)
			local k = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), ZIndex = 54, Parent = b })
			corner(k, 8)
			new("UIStroke", { Color = WHITE, Thickness = 2, Parent = k })
			return b, k
		end
		local hue, hueKnob = bar(2)
		local keys = {}
		for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))) end
		new("UIGradient", { Color = ColorSequence.new(keys), Parent = hue })
		local alphaBar, alphaKnob, alphaG
		if hasAlpha then
			alphaBar, alphaKnob = bar(3)
			alphaG = new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alphaBar })
		end
		local hexRow = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 4, ZIndex = 52, Parent = panel })
		local big = new("Frame", { Size = UDim2.fromOffset(24, 24), ZIndex = 53, Parent = hexRow })
		corner(big, 6)
		W:_text(hexRow, "HEX", 11, W_MED, "Sec", { Position = UDim2.fromOffset(32, 0), Size = UDim2.fromOffset(30, 24), ZIndex = 53 })
		local field = new("TextBox", {
			Position = UDim2.fromOffset(66, 0), Size = UDim2.new(1, -66, 1, 0), ClearTextOnFocus = false,
			TextSize = 12, FontFace = font(W_MED), ZIndex = 53, Parent = hexRow,
		})
		corner(field, 6)
		W:_bind(field, "BackgroundColor3", "Field")
		W:_bind(field, "TextColor3", "Text")
		W:_stroke(field)
		local alpha = el.Transparency
		local function sync()
			local c = Color3.fromHSV(h0, s0, v0)
			svKnob.Position = UDim2.fromScale(s0, 1 - v0)
			hueKnob.Position = UDim2.fromScale(h0, 0.5)
			hueKnob.BackgroundColor3 = Color3.fromHSV(h0, 1, 1)
			hueG.Color = ColorSequence.new(WHITE, Color3.fromHSV(h0, 1, 1))
			big.BackgroundColor3 = c
			big.BackgroundTransparency = math.min(alpha, 0.8)
			field.Text = "#" .. c:ToHex():upper()
			if alphaBar then
				alphaBar.BackgroundColor3 = c
				alphaKnob.Position = UDim2.fromScale(alpha, 0.5)
				alphaKnob.BackgroundColor3 = c
			end
		end
		sync()
		local drag
		local function update(input)
			if drag == "sv" then
				s0 = math.clamp((input.Position.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
				v0 = 1 - math.clamp((input.Position.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
			elseif drag == "hue" then
				h0 = math.clamp((input.Position.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
			elseif drag == "alpha" then
				alpha = round(math.clamp((input.Position.X - alphaBar.AbsolutePosition.X) / alphaBar.AbsoluteSize.X, 0, 1), 2)
			end
			sync()
			el:_set(Color3.fromHSV(h0, s0, v0), alpha)
		end
		local function stop() drag = nil end
		local function start(kind)
			return function(i)
				if isClick(i) then
					drag = kind
					update(i)
					W:_beginDrag(update, stop)
				end
			end
		end
		sv.InputBegan:Connect(start("sv"))
		hue.InputBegan:Connect(start("hue"))
		if alphaBar then
			alphaBar.InputBegan:Connect(start("alpha"))
		end
		field.FocusLost:Connect(function()
			local ok, c = pcall(Color3.fromHex, (field.Text:gsub("#", "")))
			if ok then
				h0, s0, v0 = c:ToHSV()
				el:_set(c, alpha)
			end
			sync()
		end)
	end)
	el:_fire(el.Value, el.Transparency)
	return el
end
Section.ColorPicker = Section.Colorpicker

local MODES = { "Toggle", "Hold", "Always" }
function Section:Keybind(id, cfg)
	if type(id) == "table" then cfg, id = id, id.Flag end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Keybind", id, cfg, W.Compact and 52 or 38)
	self:_label(el, row, 150)
	local h = W.Compact and 34 or 22
	local right = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(150, h), BackgroundTransparency = 1, Parent = row })
	local rl = list(right, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right)
	rl.VerticalAlignment = Enum.VerticalAlignment.Center
	-- the mode label is a button: tap / click cycles Toggle → Hold → Always (right-click the row still works)
	local modeL = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1, TextSize = W.Compact and 13 or 11, FontFace = font(W_MED),
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(W.Compact and 44 or 0, h), LayoutOrder = 1, Parent = right,
	})
	W:_bind(modeL, "TextColor3", "Sec")
	-- touch-only without a keyboard: keys can't be pressed, so the keycap itself runs the bind
	local tapMode = TOUCH and not UIS.KeyboardEnabled
	local chip = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = right })
	corner(chip, 5)
	W:_bind(chip, "BackgroundColor3", "Keycap")
	local st = W:_stroke(chip)
	padding(chip, 0, 8)
	local lbl = W:_text(chip, "", W.Compact and 14 or 12, W_MED, "Text", { Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Center })
	W:_press(chip)
	el.ShowInList = cfg.ShowInList ~= false
	el._default = keyString(cfg.Default) or ""
	el._defaultMode = table.find(MODES, cfg.Mode) and cfg.Mode or "Toggle"
	el.Toggled = false
	el.Held = false
	local listening = false
	local function render()
		local active = tapMode and el.Mode ~= "Always" and el:GetState()
		lbl.Text = listening and "Press a key…" or (tapMode and el.Value == "" and "Tap") or keyName(el.Value)
		lbl.TextColor3 = listening and W.T.Sec or W.T.Text
		st.Color = (listening or active) and W.T.Accent or W.T.Stroke
		st.Transparency = (listening or active) and 0 or W.T.StrokeT
		modeL.Text = el.Mode
	end
	function el:_set(key, mode, silent)
		key = keyString(key) or self.Value
		mode = table.find(MODES, mode) and mode or self.Mode
		local changed = key ~= self.Value or mode ~= self.Mode
		if key ~= self.Value then
			W:_indexKey(self, self.Value, key)
			if self.Held then -- rebinding mid-hold: release so Hold never sticks on
				self.Held = false
				W:_safe(self.Callback, false)
			end
		end
		self.Value, self.Mode = key, mode
		if mode == "Always" then self.Toggled = true end
		render()
		W:RefreshKeybinds()
		if changed and not silent then
			W:_safe(cfg.ChangedCallback, key, mode)
			if self._save then W:_dirty() end
		end
	end
	function el:SetValue(key, mode) self:_set(key, mode) end
	function el:_encode() return { Key = self.Value, Mode = self.Mode } end
	function el:_load(v)
		if type(v) == "table" and type(v.Key) == "string" then self:_set(v.Key, v.Mode) end
	end
	function el:_reset() self:_set(self._default, self._defaultMode) end
	function el:GetState()
		if self.Mode == "Always" then return true end
		if self.Mode == "Hold" then return self.Held end
		return self.Toggled
	end
	local saved = el:_saved()
	el.Value = (type(saved) == "table" and type(saved.Key) == "string") and saved.Key or el._default
	el.Mode = (type(saved) == "table" and table.find(MODES, saved.Mode)) and saved.Mode or el._defaultMode
	if el.Mode == "Always" then el.Toggled = true end
	W:_onTheme(render)
	-- while listening, the window hands every InputBegan to this one function (and nothing else runs)
	local function listen(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.Keyboard then
			local k = input.KeyCode
			listening = false
			W._listen = nil
			if k == Enum.KeyCode.Escape then
				render()
			elseif k == Enum.KeyCode.Backspace then
				el:_set("", nil)
			else
				el:_set(k.Name)
			end
		elseif t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then
			listening = false
			W._listen = nil
			el:_set(t.Name)
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			listening = false -- clicked / tapped elsewhere: cancel, keep the old key
			W._listen = nil
			render()
		end
	end
	local function blocked()
		return el._locked or (el.Section and el.Section._locked) or (el.Tab and el.Tab._locked) or W._dead
	end
	if tapMode then
		chip.MouseButton1Click:Connect(function()
			if el.Mode == "Toggle" then el:_key(true, true) end
		end)
		chip.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch and el.Mode == "Hold" then el:_key(true, true) end
		end)
		chip.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch and el.Mode == "Hold" then el:_key(false, true) end
		end)
	else
		chip.MouseButton1Click:Connect(function()
			listening = true
			W._listen = listen
			render()
		end)
	end
	local function cycleMode()
		if blocked() then return end
		if el.Held then el:_key(false, true) end
		el:_set(el.Value, MODES[(table.find(MODES, el.Mode) or 0) % #MODES + 1])
	end
	modeL.MouseButton1Click:Connect(cycleMode)
	row.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton2 then cycleMode() end
	end)
	-- called by the window's dispatcher only for keys bound to this element
	-- (also called by the keycap itself on touch devices)
	function el:_key(down)
		if down then
			if blocked() then
				return
			end
			if self.Mode == "Toggle" then
				self.Toggled = not self.Toggled
				W:_safe(self.Callback, self.Toggled)
			elseif self.Mode == "Hold" then
				if self.Held then return end
				self.Held = true
				W:_safe(self.Callback, true)
			else
				return
			end
		elseif self.Mode == "Hold" and self.Held then
			self.Held = false
			W:_safe(self.Callback, false)
		else
			return
		end
		W:RefreshKeybinds()
		if tapMode then render() end
	end
	W:_indexKey(el, nil, el.Value)
	table.insert(W._keybinds, el)
	render()
	W:RefreshKeybinds()
	return el
end

function Section:Paragraph(id, cfg)
	if type(id) == "table" then cfg, id = id, nil end
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Paragraph", id, cfg)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Size = UDim2.new(1, 0, 0, 0)
	local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = row })
	padding(inner, 12)
	list(inner, 4)
	local t = W:_text(inner, cfg.Title or "", W.BODY, W_SEMI, "Text", { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, TextWrapped = true })
	local c = W:_text(inner, cfg.Content or "", W.BODY, W_REG, "Sec", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.1, LayoutOrder = 2,
	})
	W:_tooltip(inner, cfg.Tooltip)
	el._default = { Title = cfg.Title or "", Content = cfg.Content or "" }
	function el:_set(v)
		if type(v) == "table" then
			if type(v.Title) == "string" then t.Text = v.Title end
			if type(v.Content) == "string" then c.Text = v.Content end
		end
		self.Value = { Title = t.Text, Content = c.Text }
		t.Visible = t.Text ~= ""
		if self._save then W:_dirty() end
	end
	function el:Set(title, content) self:_set({ Title = title, Content = content }) end
	function el:SetTitle(title) self:_set({ Title = title }) end
	function el:SetDesc(content) self:_set({ Content = content }) end
	local saved = el:_saved()
	el:_set(type(saved) == "table" and saved or el._default)
	return el
end

-- full-width action row (title + description + chevron)
function Section:Button(cfg)
	local W = self.Window
	local el, row = self:_new("Button", nil, cfg)
	local colorKey = cfg.Style == "Destructive" and "Danger" or (cfg.Style == "Primary" and "Link") or "Text"
	-- the label lives in the row (so a wrapping description can grow it); the button covers the row on top
	local _, l = W:_labelStack(row, 12, 12, el.Title, el.Description, W_MED, colorKey)
	local btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = row })
	W:_bind(btn, "BackgroundColor3", "Hover")
	-- disclosure chevron
	local chev = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(8, 10), BackgroundTransparency = 1, Parent = btn })
	for side = -1, 1, 2 do
		local bar = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 5 + side * 1.6), Size = UDim2.fromOffset(5, 1.6),
			Rotation = -45 * side, BorderSizePixel = 0, Parent = chev, -- "›": top bar "\", bottom bar "/"
		})
		W:_bind(bar, "BackgroundColor3", "Sec")
	end
	W:_tooltip(btn, cfg.Tooltip)
	onEnter(btn, function() tween(btn, { BackgroundTransparency = W.T.HoverT }, 0.12) end)
	onLeave(btn, function() tween(btn, { BackgroundTransparency = 1 }, 0.12) end)
	btn.MouseButton1Down:Connect(function() tween(btn, { BackgroundTransparency = W.T.HoverT - 0.05 }, 0.08) end)
	W:_press(btn)
	btn.MouseButton1Click:Connect(function() W:_safe(cfg.Callback) end)
	function el:SetTitle(t) l.Text = t self.Title = t end
	function el:SetDesc(d) self.Description = d end
	el.Instance = btn
	return el
end

-- a row of push buttons: Buttons({ {Title, Style, Callback}, ... }, { Align = "Left"|"Right" })
function Section:Buttons(defs, cfg)
	cfg = cfg or {}
	local W = self.Window
	local el, row = self:_new("Buttons", nil, { Title = "" }, W.Compact and 56 or 44)
	local inner = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = row })
	padding(inner, 0, 12)
	local l = list(inner, 8, Enum.FillDirection.Horizontal, cfg.Align == "Left" and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right)
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	el.Instances = {}
	for i, b in ipairs(defs or {}) do
		local btn = W:_button(inner, b.Title or b.Name, b.Style or "Secondary", b.Callback)
		btn.LayoutOrder = i
		W:_tooltip(btn, b.Tooltip)
		table.insert(el.Instances, btn)
	end
	return el
end

function Section:Label(cfg)
	cfg = type(cfg) == "table" and cfg or { Text = tostring(cfg) }
	local W = self.Window
	local el, row = self:_new("Label", nil, { Title = cfg.Text or cfg.Title, Tooltip = cfg.Tooltip, Keywords = cfg.Keywords })
	local x = 12
	if cfg.Icon then
		W:_icon(row, cfg.Icon, 16, "Sec", { Position = UDim2.new(0, 12, 0.5, -8) })
		x = 36
	end
	local l = W:_text(row, el.Title, W.BODY, W_REG, "Text", { Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 12, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	W:_tooltip(l, cfg.Tooltip)
	function el:Set(t) l.Text = t self.Title = t end
	el.SetText = el.Set
	return el
end

function Section:Separator()
	local el, row = self:_new("Separator", nil, { Title = "" }, 9)
	local W = self.Window
	local d = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = row })
	W:_bind(d, "BackgroundColor3", "Stroke")
	W:_bind(d, "BackgroundTransparency", "StrokeT")
	local div = row:FindFirstChild("Divider")
	if div then div:Destroy() end
	return el
end

function Section:Progress(cfg)
	local W = self.Window
	local el, row = self:_new("Progress", nil, cfg)
	local bw, valW = 150, 38
	self:_label(el, row, bw + valW + 10)
	local track = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(12 + valW + 10), 0.5, 0), Size = UDim2.fromOffset(bw, 6),
		ClipsDescendants = true, Parent = row,
	})
	corner(track, 3)
	W:_bind(track, "BackgroundColor3", "Control")
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Parent = track })
	corner(fill, 3)
	W:_bind(fill, "BackgroundColor3", "Accent")
	local pct = W:_text(row, "", W.Compact and 13 or 11, W_MED, "Sec", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(valW, 20), TextXAlignment = Enum.TextXAlignment.Right,
	})
	local loop -- one repeating tween for the indeterminate bar, created once and reused
	function el:Set(v)
		if loop then loop:Cancel() end
		v = math.clamp(tonumber(v) or 0, 0, 1)
		self.Value = v
		fill.Position = UDim2.new()
		tween(fill, { Size = UDim2.fromScale(v, 1) }, 0.25)
		pct.Text = math.floor(v * 100 + 0.5) .. "%"
	end
	el.SetValue = el.Set
	function el:SetIndeterminate()
		if loop and loop.PlaybackState == Enum.PlaybackState.Playing then return end
		pct.Text = ""
		fill.Size = UDim2.fromScale(0.28, 1)
		fill.Position = UDim2.fromScale(-0.3, 0)
		loop = loop or TweenService:Create(fill, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1), { Position = UDim2.fromScale(1, 0) })
		loop:Play()
	end
	if cfg.Indeterminate then el:SetIndeterminate() else el:Set(cfg.Value or 0) end
	return el
end

function Section:Spinner(cfg)
	local W = self.Window
	local el, row = self:_new("Spinner", nil, cfg)
	local holder = new("Frame", { Position = UDim2.new(0, 12, 0.5, -8), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Parent = row })
	local bars = {}
	for i = 0, 7 do
		local arm = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), Rotation = i * 45, BackgroundTransparency = 1, Parent = holder })
		local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(8, 1), Size = UDim2.fromOffset(2, 5), BorderSizePixel = 0, Parent = arm })
		corner(bar, 1)
		W:_bind(bar, "BackgroundColor3", "Text")
		bars[i + 1] = bar
	end
	local label = W:_text(row, el.Title ~= "" and el.Title or "Loading…", W.BODY, W_REG, "Text", { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -130, 1, 0) })
	local cap = W:_text(row, cfg.Caption or "", W.Compact and 13 or 11, W_MED, "Sec", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 90, 1, 0), TextXAlignment = Enum.TextXAlignment.Right,
	})
	local running = false
	function el:Start()
		if running then return end
		running = true
		holder.Visible = true
		task.spawn(function()
			local step = 0
			local page = el.Tab and el.Tab.Page
			while running and holder.Parent and not W._dead do
				-- off-screen (window hidden or another tab open): skip the 8 property writes
				if W.Visible and (not page or page.Visible) then
					for i, b in ipairs(bars) do
						b.BackgroundTransparency = math.min(0.8, ((step - (i - 1)) % 8) * 0.11)
					end
					step += 1
				end
				task.wait(0.9 / 8)
			end
		end)
	end
	function el:Stop() running = false holder.Visible = false end
	function el:SetText(t, c) label.Text = t or label.Text cap.Text = c or cap.Text end
	el:Start()
	return el
end

-- ModedUI / Fluent style aliases: Tab:AddToggle(id, cfg) etc.
for name in pairs(ELEMENTS) do
	Section["Add" .. name] = Section[name]
end

function Window:RefreshDropdown(id, values)
	local o = self.Options[id]
	if o and o.Refresh then
		o:Refresh(values)
	end
end

--════════════════════════════════════════════════════════════════════════════
-- Search
--════════════════════════════════════════════════════════════════════════════
function Window:_buildSearchPage()
	local page = new("ScrollingFrame", {
		Name = "SearchResults", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = self.Pages,
	})
	padding(page, 6, 20, 20, 20)
	list(page, 8)
	page:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:_updateDivider() end)
	self.SearchPage = page
end

local function visibleChain(el)
	return not el._hidden and not (el.Section and el.Section._hidden) and not (el.Tab and el.Tab._hidden)
end

-- typing is debounced (one rebuild per pause, not per keystroke); clearing applies immediately
function Window:_search(text)
	self._searchToken = (self._searchToken or 0) + 1
	local trimmed = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then
		return self:_runSearch(text)
	end
	local my = self._searchToken
	task.delay(0.12, function()
		if my == self._searchToken and not self._dead then
			self:_runSearch(text)
		end
	end)
end

-- lowercase search text per element, rebuilt only when its title / description change
local function haystack(el)
	local title, desc = el.Title or "", el.Description or ""
	if el._hayTitle ~= title or el._hayDesc ~= desc then
		el._hayTitle, el._hayDesc = title, desc
		el._hay = string.lower(table.concat({ title, desc, el.Keywords or "", el.Tab and el.Tab.Name or "" }, " "))
	end
	return el._hay
end

function Window:_runSearch(text)
	local q = string.lower((text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
	local page = self.SearchPage
	if self._searchCard then
		self._searchCard:Destroy()
		self._searchCard = nil
	end
	if q == "" then
		if not self._searching then
			return
		end
		self._searching = false
		page.Visible = false
		self:SelectTab(self.Selected)
		return
	end
	if not self._searching then
		-- entering search: only the selected tab is showing, so hide just that one
		self._searching = true
		self:_closePopups()
		local cur = self.Selected
		if cur then
			cur.Page.Visible = false
			cur.LockScreen.Visible = false
			cur:_paintButton()
		end
		page.Visible = true
	end
	if self.PaneTitle then
		self.PaneTitle.Text = "Results for “" .. text .. "”"
	end
	self:_updateDivider()
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = page })
	self._searchCard = card
	corner(card, 10)
	self:_bind(card, "BackgroundColor3", "Surface")
	self:_bind(card, "BackgroundTransparency", "CardT")
	self:_stroke(card)
	list(card, 0)
	local n = 0
	for _, el in ipairs(self._elements) do
		if el.Title ~= "" and el.Row.Parent and visibleChain(el) and haystack(el):find(q, 1, true) then
			n += 1
			if n > 60 then break end
			local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, self.ROW + 8), LayoutOrder = n, Parent = card })
			self:_bind(b, "BackgroundColor3", "Hover")
			-- the tab's icon tile, like Spotlight / Settings search results
			local x = 12
			if el.Tab and el.Tab.Tile then
				local tile = el.Tab.Tile:Clone()
				tile.Position = UDim2.new(0, 12, 0.5, -10)
				tile.Parent = b
				x = 42
			end
			self:_text(b, el.Title, self.BODY, W_MED, "Text", { Position = UDim2.fromOffset(x, 4), Size = UDim2.new(1, -x - 12, 0.5, 0), TextTruncate = Enum.TextTruncate.AtEnd })
			local where = (el.Tab and el.Tab.Name or "") .. ((el.Section and el.Section.Title) and ("  ›  " .. el.Section.Title) or "")
			self:_text(b, where, 11, W_REG, "Sec", { Position = UDim2.new(0, x, 0.5, 2), Size = UDim2.new(1, -x - 12, 0.5, -6), TextTruncate = Enum.TextTruncate.AtEnd })
			onEnter(b, function() b.BackgroundTransparency = self.T.HoverT end)
			onLeave(b, function() b.BackgroundTransparency = 1 end)
			b.MouseButton1Click:Connect(function() self:_jumpTo(el) end)
		end
	end
	if n == 0 then
		self:_text(card, "No results", self.BODY, W_REG, "Sec", { Size = UDim2.new(1, 0, 0, 44), TextXAlignment = Enum.TextXAlignment.Center })
	end
end

function Window:_jumpTo(el)
	if self.SearchBox then
		self.SearchBox.Text = ""
	end
	self:SelectTab(el.Tab)
	task.wait()
	local page = el.Tab.Page
	local s = self.Scale.Scale
	local y = (el.Row.AbsolutePosition.Y - page.AbsolutePosition.Y) / s + page.CanvasPosition.Y - 40
	page.CanvasPosition = Vector2.new(0, math.max(0, y))
	el.Row.BackgroundColor3 = self.T.Accent
	el.Row.BackgroundTransparency = 0.75
	tween(el.Row, { BackgroundTransparency = 1 }, 1.2, Enum.EasingStyle.Quad)
end

--════════════════════════════════════════════════════════════════════════════
-- Overlays: watermark and keybind list (draggable, positions saved per profile)
--════════════════════════════════════════════════════════════════════════════
function Window:_overlayCard(name, pos)
	local f = new("Frame", {
		Name = name, Position = pos, Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 0.06, ZIndex = 70, Parent = self.Gui,
	})
	corner(f, 10)
	self:_bind(f, "BackgroundColor3", "Window")
	self:_stroke(f)
	self:_draggable(f, f, function() self:_dirty() end)
	self._overlays[name] = f
	return f
end

function Window:_buildWatermark()
	local f = self:_overlayCard("Watermark", UDim2.new(0.5, -110, 0, 12))
	padding(f, 6, 12)
	list(f, 8, Enum.FillDirection.Horizontal).VerticalAlignment = Enum.VerticalAlignment.Center
	local dot = new("Frame", { Size = UDim2.fromOffset(8, 8), LayoutOrder = 1, ZIndex = 71, Parent = f })
	corner(dot, 4)
	self:_bind(dot, "BackgroundColor3", "Accent")
	self.WatermarkText = self:_text(f, self.Title, 12, W_MED, "Text", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), LayoutOrder = 2, ZIndex = 71 })
	local on = self.Config._peek("UI_Watermark")
	if on == nil then on = self.Opts.ShowWatermark ~= false end
	f.Visible = on
	self.Watermark = f
end

function Window:_buildKeybindList()
	local f = self:_overlayCard("Keybinds", UDim2.new(0, 16, 0.5, -60))
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Size = UDim2.fromOffset(200, 0)
	padding(f, 8, 10)
	list(f, 2)
	self:_text(f, "KEYBINDS", 11, W_SEMI, "Sec", { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 0, ZIndex = 71 })
	self.KeybindRows = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 71, Parent = f })
	list(self.KeybindRows, 2)
	local on = self.Config._peek("UI_KeybindList")
	if on == nil then
		if self.Opts.ShowKeybindList == nil then
			on = not TOUCH -- phones have no keys to press, so the list starts hidden there
		else
			on = self.Opts.ShowKeybindList ~= false
		end
	end
	self.KeybindListOn = on
	self.KeybindList = f
	f.Visible = false
end

-- keybind index: self._keys[keyName] = { [element] = true }; moving an element is O(1)
function Window:_indexKey(el, old, key)
	local keys = self._keys
	if old and old ~= "" and keys[old] then
		keys[old][el] = nil
		if next(keys[old]) == nil then keys[old] = nil end
	end
	if key and key ~= "" then
		local bucket = keys[key]
		if not bucket then bucket = {} keys[key] = bucket end
		bucket[el] = true
	end
end

-- Coalesced: any number of calls in one frame cause one redraw on the next resumption point.
-- Rows are built once per keybind and reused (texts updated in place), never destroyed and rebuilt.
function Window:RefreshKeybinds()
	if self._kbQueued or not self.KeybindRows or self._dead then
		return
	end
	self._kbQueued = true
	task.defer(function()
		self._kbQueued = false
		if not self._dead then
			self:_renderKeybinds()
		end
	end)
end

function Window:_renderKeybinds()
	local n = 0
	for i, el in ipairs(self._keybinds) do
		local show = el.ShowInList and el.Value ~= "" and el.Row.Parent ~= nil and visibleChain(el)
		local r = el._kbRow
		if show and not r then
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 71, Parent = self.KeybindRows })
			r = { frame = f, on = false }
			r.title = self:_text(f, "", 12, W_REG, "Text", { Size = UDim2.new(1, -90, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 71 })
			r.key = self:_text(f, "", 11, W_MED, "Sec", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 0), Size = UDim2.new(0, 50, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 71 })
			r.state = self:_text(f, "", 11, W_SEMI, function(T) return r.on and T.Accent or T.Sec end, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 34, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 71 })
			el._kbRow = r
		end
		if r then
			r.frame.Visible = show
			if show then
				n += 1
				local locked = el._locked or (el.Section and el.Section._locked) or (el.Tab and el.Tab._locked)
				local state = locked and "LOCK" or (el.Mode == "Hold" and (el.Held and "HOLD" or "OFF")) or (el:GetState() and "ON" or "OFF")
				r.title.Text = el.Title
				r.key.Text = keyName(el.Value)
				r.state.Text = state
				r.on = state == "ON"
				r.state.TextColor3 = r.on and self.T.Accent or self.T.Sec
			end
		end
	end
	self.KeybindList.Visible = self.KeybindListOn and n > 0
end

function Window:_overlayRects()
	local out = {}
	for name, f in pairs(self._overlays) do
		local p = f.Position
		out[name] = { XS = p.X.Scale, X = p.X.Offset, YS = p.Y.Scale, Y = p.Y.Offset }
	end
	return out
end

function Window:_applyOverlayRects(rects)
	if type(rects) ~= "table" then
		return
	end
	for name, r in pairs(rects) do
		local f = self._overlays[name]
		if f and type(r) == "table" and tonumber(r.X) and tonumber(r.Y) then
			f.Position = UDim2.new(tonumber(r.XS) or 0, r.X, tonumber(r.YS) or 0, r.Y)
		end
	end
end

function Window:_tickSecond()
	if self.Watermark and self.Watermark.Visible then
		local ping = 0
		pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000 + 0.5) end)
		self.WatermarkText.Text = string.format("%s  ·  %d fps  ·  %d ms  ·  %s", self.Title, self._fps or 0, ping, os.date("%H:%M"))
	end
	if self._infoTick then
		pcall(self._infoTick)
	end
end

--════════════════════════════════════════════════════════════════════════════
-- Finalize: Info + Settings tabs, saved window rect, welcome toast
--════════════════════════════════════════════════════════════════════════════
function Window:Finalize()
	if self._finalized or self._dead then
		return
	end
	self._finalized = true
	if self.Opts.InfoTab ~= false then
		self:_buildInfoTab()
	end
	if self.Opts.SettingsTab ~= false then
		self:_buildSettingsTab() -- its Background section loads the saved / default background
	elseif self.Opts.BackgroundUrl then
		self:SetBackground(self.Opts.BackgroundUrl)
	end
	local p = self.Config._profile()
	self:_applyRect(p.Window)
	self:_applyOverlayRects(p.Overlays)
	self:RefreshKeybinds()
	self._ready = true
	if self.Opts.WelcomeToast ~= false then
		local how = TOUCH and "Tap the yellow light to hide it, then the floating button to bring it back."
			or string.format("Press %s to show or hide.", keyName(self.MenuKey))
		self:Notify(self.Title, string.format("Loaded in %.2fs. %s", os.clock() - self._started, how), 4, "Success")
	end
end

function Window:_buildInfoTab()
	local tab = self:Tab("Info", "info", { _system = true })
	local MarketplaceService = game:GetService("MarketplaceService")
	local game_ = tab:Section("Game")
	local gameName = game_:Paragraph({ Title = "Loading…", Content = "Place " .. game.PlaceId })
	task.spawn(function()
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
		if ok and info then gameName:Set(info.Name, "Place " .. game.PlaceId) end
	end)
	local server = tab:Section("Server")
	local players = server:Label({ Text = "", Icon = "users" })
	local job = server:Label({ Text = "Server " .. (game.JobId ~= "" and game.JobId:sub(1, 8) or "Studio"), Icon = "map" })
	local session = tab:Section("Session")
	local uptime = session:Label({ Text = "", Icon = "timer" })
	local exec = "Unknown"
	pcall(function() exec = identifyexecutor and table.concat({ identifyexecutor() }, " ") or exec end)
	session:Label({ Text = "Executor: " .. exec, Icon = "code" })
	session:Label({ Text = self.Title .. " " .. self.Version .. "  ·  MacKit " .. MacKit.Version, Icon = "package" })
	local log = self.Opts.Changelog
	if type(log) == "table" and #log > 0 then
		tab:Section("Changelog"):Paragraph({ Title = "", Content = table.concat(log, "\n") })
	end
	local t0 = os.clock()
	self._infoTick = function()
		players:Set(string.format("%d / %d players", #Players:GetPlayers(), Players.MaxPlayers))
		local s = math.floor(os.clock() - t0)
		uptime:Set(string.format("Session %02d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60))
	end
	self._infoTick()
	local _ = job
end

function Window:_buildSettingsTab()
	local W = self
	local tab = self:Tab("Settings", "settings", { _system = true })
	local C = self.Config

	local ui = tab:Section("Interface")
	ui:Dropdown("UI_Theme", { Title = "Theme", Values = { "Light", "Dark" }, Default = self.ThemeName, Callback = function(v)
		if v then W:SetTheme(v) end
	end })
	ui:Colorpicker("UI_Accent", { Title = "Accent colour", Default = self.AccentColor, Callback = function(c) W:SetAccent(c) end })
	ui:Slider("UI_Scale", { Title = "UI scale", Min = 0.75, Max = 1.25, Rounding = 2, Default = 1, Callback = function(v)
		W.UserScale = v
		if W.Visible then tween(W.Scale, { Scale = W:_scale() }, 0.2) end
	end })
	ui:Keybind("UI_MenuKey", { Title = "Menu key", Default = self.MenuKey, ShowInList = false, ChangedCallback = function(k)
		if k and k ~= "" then W.MenuKey = k end
	end })
	ui:Toggle("UI_PlayerCard", { Title = "Player card", Default = self.PlayerCardOn, Callback = function(v)
		W.PlayerCardOn = v
		W:_layoutSidebar()
	end })
	ui:Toggle("UI_Watermark", { Title = "Watermark", Description = "Name, FPS, ping and time", Default = self.Watermark.Visible, Callback = function(v)
		W.Watermark.Visible = v
	end })
	ui:Toggle("UI_KeybindList", { Title = "Keybind list", Default = self.KeybindListOn, Callback = function(v)
		W.KeybindListOn = v
		W:RefreshKeybinds()
	end })
	ui:Toggle("UI_Mute", { Title = "Mute notifications", Description = "Errors are still shown", Default = false, Callback = function(v)
		W._muted = v
	end })

	local bg = tab:Section("Background")
	W._bgStatusEl = bg:Paragraph({ Title = "", Content = W._bgStatusText or "No background." })
	-- these three run before the link so the first image already uses them
	bg:Toggle("UI_BackgroundShow", { Title = "Show background", Default = true, Callback = function(v)
		W._bgShow = v
		W.BgImage.Visible = v and W._bgOn == true
		W:_applyTheme()
	end })
	bg:Slider("UI_BackgroundOpacity", { Title = "Image visibility", Min = 5, Max = 100, Default = 60, Rounding = 0, Suffix = "%", Callback = function(v)
		W:_bgSetTransparency(1 - v / 100)
	end })
	bg:Toggle("UI_BackgroundAnimate", { Title = "Animate GIFs", Description = "Pauses while the window is hidden", Default = true, Callback = function(v)
		W._bgAnimate = v
	end })
	local link = bg:Input("UI_BackgroundUrl", {
		Title = "Image link", Description = "PNG, JPG, WebP, GIF, Discord, Imgur, GitHub or an asset id",
		Placeholder = "https://…", Default = W.Opts.BackgroundUrl or "", Finished = true,
		Callback = function(url) W:SetBackground(url) end,
	})
	bg:Buttons({
		{ Title = "Clear image cache", Callback = function()
			local n = MacKit.ClearImageCache(W.Folder)
			W:Notify("Background", string.format("Removed %d cached file(s).", n), 3, "Success")
		end },
		{ Title = "Remove background", Style = "Destructive", Callback = function()
			link:SetValue("")
		end },
	})

	local anim = tab:Section("Animations")
	anim:Dropdown("UI_AnimationStyle", { Title = "Open / close animation", Values = { "Zoom", "Fade", "Slide", "Pop", "None" }, Default = self.AnimStyle, Callback = function(v)
		W.AnimStyle = v or "Zoom"
	end })
	anim:Toggle("UI_ThemeFade", { Title = "Smooth theme fade", Default = self.ThemeFade, Callback = function(v) W.ThemeFade = v end })

	local cfg = tab:Section("Config")
	local info = cfg:Paragraph({ Title = "", Content = "" })
	local profile
	local function refreshInfo()
		info:Set("Profile: " .. C.Current(), C.HasFileAccess and C.Path() or "No file access: settings only live in memory.")
		if profile then profile:Refresh(C.Profiles(), true) profile:_set(C.Current(), true) end
	end
	profile = cfg:Dropdown("UI_Profile", { Title = "Profile", Values = C.Profiles(), Default = C.Current(), Save = false, Callback = function(v)
		if v and v ~= C.Current() and W:IsReady() then
			C.Switch(v)
			refreshInfo()
			W:Notify("Config", "Switched to " .. v, 3, "Success")
		end
	end })
	local nameBox = cfg:Input("UI_ProfileName", { Title = "Profile name", Placeholder = "New name", Save = false, Finished = true })
	local function withName(fn, verb)
		local ok, err = fn(nameBox.Value)
		if ok then
			nameBox:_set("", true)
			refreshInfo()
			W:Notify("Config", verb .. " " .. C.Current(), 3, "Success")
		else
			W:Notify("Config", err or "Couldn't do that.", 4, "Warning")
		end
	end
	cfg:Buttons({
		{ Title = "Create", Callback = function() withName(C.Create, "Created") end },
		{ Title = "Duplicate", Callback = function() withName(C.Duplicate, "Duplicated to") end },
		{ Title = "Rename", Callback = function() withName(C.Rename, "Renamed to") end },
	})
	cfg:Toggle("UI_AutoSave", { Title = "Autosave", Default = C._data.AutoSave, Save = false, Callback = function(v)
		C._setAutoSave(v)
		if W:IsReady() then C.Save() end
	end })
	cfg:Slider("UI_AutoSaveDelay", { Title = "Autosave delay", Min = 0.5, Max = 10, Rounding = 1, Suffix = " s", Default = C._data.AutoSaveDelay, Save = false, Callback = function(v)
		C._setAutoSave(nil, v)
	end })
	local importBox = cfg:Input("UI_Import", { Title = "Import JSON", Placeholder = "Paste a profile", Save = false, Finished = true })
	cfg:Buttons({
		{ Title = "Export", Callback = function()
			local json = C.Export()
			if setclipboard then
				setclipboard(json)
				W:Notify("Config", "Profile copied to the clipboard.", 3, "Success")
			else
				print(json)
				W:Notify("Config", "No clipboard: the JSON was printed to the console (F9).", 4, "Info")
			end
		end },
		{ Title = "Import", Callback = function()
			local ok, err = C.Import(importBox.Value)
			W:Notify("Config", ok and "Imported into " .. C.Current() or err, 4, ok and "Success" or "Error")
			if ok then importBox:_set("", true) end
		end },
		{ Title = "Save now", Style = "Primary", Callback = function()
			if not C.HasFileAccess then
				W:Notify("Config", "No file access: settings only live in memory.", 4, "Warning")
			else
				local wrote = C.Save()
				W:Notify("Config", wrote and "Saved." or "Already up to date.", 3, wrote and "Success" or "Info")
			end
		end },
	})
	cfg:Buttons({
		{ Title = "Reset profile", Callback = function()
			W:Confirm("Reset " .. C.Current() .. "?", "Every setting in this profile goes back to its default.", function()
				C.Reset()
				W:Notify("Config", "Profile reset.", 3, "Success")
			end, "Reset")
		end },
		{ Title = "Delete profile", Style = "Destructive", Callback = function()
			W:Confirm("Delete " .. C.Current() .. "?", "This profile is removed from the config file.", function()
				C.Delete()
				refreshInfo()
				W:Notify("Config", "Now using " .. C.Current(), 3, "Success")
			end, "Delete")
		end },
	})
	refreshInfo()

	local perf = tab:Section("Server & UI")
	perf:Buttons({
		{ Title = "Rejoin", Callback = function()
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
		end },
		{ Title = "Copy JobId", Callback = function()
			if setclipboard then
				setclipboard(game.JobId)
				W:Notify("Server", "JobId copied.", 3, "Success")
			else
				W:Notify("Server", game.JobId, 8, "Info")
			end
		end },
		{ Title = "Reload UI", Callback = function()
			if type(W.Opts.Reload) == "function" then
				W:Reload()
			else
				W:Notify("Reload", "This hub didn't give a Reload function.", 4, "Warning")
			end
		end },
		{ Title = "Unload", Style = "Destructive", Callback = function()
			W:Confirm("Unload " .. W.Title .. "?", "The window closes and everything it runs is stopped.", function() W:Unload() end, "Unload")
		end },
	}, { Align = "Left" })
end

return MacKit
