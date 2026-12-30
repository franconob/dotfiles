local wezterm = require("wezterm")
local act = wezterm.action

local config = wezterm.config_builder()
local is_mac = wezterm.target_triple:find("darwin") ~= nil

config.font = wezterm.font("MesloLGS Nerd Font Mono")
-- Linux calcula los puntos a 96 DPI y macOS a 72: el mismo número se ve más grande
config.font_size = is_mac and 15 or 12

config.default_prog = { "/bin/zsh", "-l" }
-- prompts only when something besides an idle shell is running
config.window_close_confirmation = "AlwaysPrompt"
config.automatically_reload_config = true

-- Shift+Enter newline in Claude Code and richer key reporting in nvim
config.enable_kitty_keyboard = true
-- don't resize the window on font-size changes (fights AeroSpace tiling)
config.adjust_window_size_when_changing_font_size = false
config.audible_bell = "Disabled"
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.75 }

if is_mac then
  config.front_end = "WebGpu"
end
config.max_fps = 120
config.animation_fps = 120

config.scrollback_lines = 10000

config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

config.window_decorations = "TITLE | RESIZE"
config.window_padding = {
  left = 6,
  right = 6,
  top = 4,
  bottom = 2,
}
config.window_background_opacity = 0.97
config.macos_window_background_blur = 14

config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

config.keys = {
  { key = "|", mods = "LEADER|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "-", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  { key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = false }) },
  { key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
  { key = "&", mods = "LEADER|SHIFT", action = act.CloseCurrentTab({ confirm = false }) },
  { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
  { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
  { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
  { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
  { key = "H", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Left", 4 }) },
  { key = "J", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Down", 4 }) },
  { key = "K", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Up", 4 }) },
  { key = "L", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Right", 4 }) },
  { key = "p", mods = "LEADER", action = act.ActivateCommandPalette },
  { key = "f", mods = "LEADER", action = act.Search("CurrentSelectionOrEmptyString") },
  { key = "w", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES|TABS" }) },
  { key = "s", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|DOMAINS" }) },
  { key = "[", mods = "LEADER", action = act.ActivateCopyMode },
  -- Leader + Ctrl-a sends a literal Ctrl-a to the shell (beginning-of-line)
  { key = "a", mods = "LEADER|CTRL", action = act.SendKey({ key = "a", mods = "CTRL" }) },
  -- Option+Left/Right: move by word (ESC b / ESC f work in zsh, bash, readline and nvim)
  { key = "LeftArrow", mods = "OPT", action = act.SendString("\x1bb") },
  { key = "RightArrow", mods = "OPT", action = act.SendString("\x1bf") },
}

-- splits directos: Cmd en macOS; en Linux, Super lo usa GNOME
local splits = is_mac
    and { { "d", "CMD", "SplitHorizontal" }, { "d", "CMD|SHIFT", "SplitVertical" } }
  or { { "D", "CTRL|SHIFT", "SplitHorizontal" }, { "E", "CTRL|SHIFT", "SplitVertical" } }
for _, s in ipairs(splits) do
  table.insert(config.keys, {
    key = s[1],
    mods = s[2],
    action = act[s[3]]({ domain = "CurrentPaneDomain" }),
  })
end

for i = 1, 9 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = "LEADER",
    action = act.ActivateTab(i - 1),
  })
end

-- my coolnight colorscheme:
config.colors = {
  foreground = "#CBE0F0",
  background = "#011423",
  cursor_bg = "#47FF9C",
  cursor_border = "#47FF9C",
  cursor_fg = "#011423",
  selection_bg = "#033259",
  selection_fg = "#CBE0F0",
  ansi = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#0FC5ED", "#a277ff", "#24EAF7", "#CBE0F0" },
  brights = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#A277FF", "#a277ff", "#24EAF7", "#FFFFFF" },
  split = "#214969",
  scrollbar_thumb = "#214969",
  tab_bar = {
    background = "#011423",
    active_tab = { bg_color = "#033259", fg_color = "#CBE0F0" },
    inactive_tab = { bg_color = "#011423", fg_color = "#5B7C99" },
    inactive_tab_hover = { bg_color = "#033259", fg_color = "#CBE0F0" },
    new_tab = { bg_color = "#011423", fg_color = "#5B7C99" },
    new_tab_hover = { bg_color = "#033259", fg_color = "#CBE0F0" },
  },
}

local function short_host(h)
  return (h:gsub("%..*$", "")):lower()
end

wezterm.on("update-right-status", function(window, pane)
  local cwd_uri = pane:get_current_working_dir()
  local cwd = "~"
  local remote_host = nil
  if cwd_uri then
    local path = cwd_uri.file_path or cwd_uri.path or ""
    local home = wezterm.home_dir
    if home and path:sub(1, #home) == home then
      path = "~" .. path:sub(#home + 1)
    end
    if path ~= "" then
      cwd = path
    end
    local host = cwd_uri.host
    if host and host ~= "" and short_host(host) ~= short_host(wezterm.hostname()) then
      remote_host = host
    end
  end

  local items = {}
  if remote_host then
    table.insert(items, { Foreground = { Color = "#FFE073" } })
    table.insert(items, { Text = " " .. remote_host .. " " })
  end
  table.insert(items, { Foreground = { Color = "#2CF9ED" } })
  table.insert(items, { Text = " " .. window:active_workspace() .. " " })
  table.insert(items, { Foreground = { Color = "#CBE0F0" } })
  table.insert(items, { Text = cwd .. " " })
  window:set_right_status(wezterm.format(items))
end)

if not is_mac then
  config.enable_wayland = false
end

return config
