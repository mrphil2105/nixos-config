local aorus = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. AORUS FO32U2P"
local left_monitor = "desc:Dell Inc. DELL S2725DC 9BVTJK4"
local right_monitor = "desc:Dell Inc. DELL S2725DC 9C3VJK4"

hl.monitor({
	output = "eDP-1",
	mode = "1920x1200",
	position = "0x0",
	scale = 1,
})

hl.monitor({
	output = left_monitor,
	mode = "2560x1440",
	position = "-1600x-1440",
	scale = 1,
})

hl.monitor({
	output = right_monitor,
	mode = "2560x1440",
	position = "960x-1440",
	scale = 1,
})

hl.monitor({
	output = aorus,
	mode = "3840x2160",
	position = "-320x-1440",
	scale = 1.5,
})

local function bind_workspaces(first, last, monitor)
	for workspace = first, last do
		hl.workspace_rule({
			workspace = tostring(workspace),
			monitor = monitor,
		})

		if hl.get_workspace(tostring(workspace)) then
			hl.dispatch(hl.dsp.workspace.move({
				workspace = tostring(workspace),
				monitor = monitor,
			}))
		end
	end
end

local function bind_external_workspaces()
	if hl.get_monitor(aorus) then
		bind_workspaces(11, 15, aorus)
	else
		bind_workspaces(11, 12, left_monitor)
		bind_workspaces(13, 15, right_monitor)
	end
end

bind_workspaces(1, 10, "eDP-1")
bind_external_workspaces()

hl.on("monitor.added", bind_external_workspaces)
hl.on("monitor.removed", bind_external_workspaces)

hl.on("hyprland.start", function()
	hl.exec_cmd("slack --startup &")
end)

hl.window_rule({
	name = "slack-workspace",
	match = { class = "slack" },
	workspace = 6,
})
