hl.config({
	input = {
		accel_profile = "flat",
	},
	general = {
		allow_tearing = true,
	},
	misc = {
		vrr = 3,
	},
	render = {
		cm_auto_hdr = 0,
		direct_scanout = 2,
	},
})

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

local aorus = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. AORUS FO32U2P"

local function set_hdr(enabled)
	hl.monitor({
		output = aorus,
		mode = "3840x2160@240",
		position = "0x0",
		scale = 1.5,
		bitdepth = 10,
		cm = enabled and "hdr" or "srgb",
		sdrbrightness = 1.4,
	})
end

local initial_monitor = hl.get_monitor(aorus)
set_hdr(initial_monitor ~= nil and initial_monitor.cm == "hdr")

hl.bind("SUPER + D", function()
	local current_monitor = hl.get_monitor(aorus)
	if current_monitor then
		set_hdr(current_monitor.cm ~= "hdr")
	end
end)

for workspace = 1, 10 do
	hl.workspace_rule({
		workspace = tostring(workspace),
		monitor = aorus,
	})
end

hl.on("hyprland.start", function()
	hl.exec_cmd("discord & steam -silent &")
end)

local window_workspaces = {
	discord = 6,
	["brave-origin"] = 8,
	steam = 9,
}

for class, workspace in pairs(window_workspaces) do
	hl.window_rule({
		name = class .. "-workspace",
		match = { class = class },
		workspace = workspace,
	})
end

hl.window_rule({
	name = "mpv-content-type",
	match = { class = "mpv" },
	content = "none",
})

local game_rules = {
	{ class = "^(steam_app_\\d+|gamescope|cs2|tf_linux64)$" },
	{ xdg_tag = "proton-game" },
}

for i, rule in ipairs(game_rules) do
	hl.window_rule({
		name = "games-" .. i,
		match = rule,
		fullscreen = true,
		workspace = 10,
		content = "game",
		immediate = true,
	})
end
