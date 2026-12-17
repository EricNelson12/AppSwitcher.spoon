--- === AppSwitcher ===
---
--- Opens or focuses apps with keyboard shortcuts, such as Cmd+1 for Terminal.

local obj = {}
obj.__index = obj

obj.name = "AppSwitcher"
obj.version = "1.1"
obj.author = "Eric Nelson"
obj.license = "MIT - https://opensource.org/licenses/MIT"

--- AppSwitcher.modifiers
--- Variable
--- Modifier keys used by every shortcut. Default: {"cmd"}.
obj.modifiers = {"cmd"}

--- AppSwitcher.apps
--- Variable
--- List of apps, each a table with:
---  * shortcut - the key to press with the modifiers
---  * name - the app's name
---  * terminalCommand - optional; start the app by running this in Terminal
---  * bundleID - required with terminalCommand; used to find the running app
---
--- To switch one shortcut between several apps, give it `choices` instead of a
--- name: a list of apps in the same format, without `shortcut`. Hold the
--- shortcut to pick one. The choice is remembered.
obj.apps = {}

--- AppSwitcher.holdTime
--- Variable
--- How long to hold a shortcut to open its picker, in seconds. Default: 3.
obj.holdTime = 3

local SETTING = "AppSwitcher.choice."  -- + shortcut; where the choice is saved

-- Focus the app if it's running, otherwise start it with a command in Terminal.
-- Looks it up by bundle ID: hs.application.get(name) can return a window whose
-- title contains the name instead of the app.
local function focusOrRunInTerminal(app)
  local running = hs.application.applicationsForBundleID(app.bundleID)[1]
  if running then
    running:activate()
  else
    hs.osascript.applescript(string.format(
      'tell application "Terminal" to do script "%s"', app.terminalCommand))
  end
end

local function open(app)
  if app.terminalCommand then
    focusOrRunInTerminal(app)
  else
    hs.application.launchOrFocus(app.name)
  end
end

-- The app a shortcut opens now. For one with choices, that's the last one
-- picked, or the first in the list.
local function currentApp(entry)
  if not entry.choices then return entry end
  local picked = hs.settings.get(SETTING .. entry.shortcut)
  for _, app in ipairs(entry.choices) do
    if app.name == picked then return app end
  end
  return entry.choices[1]
end

function obj:showPicker(entry)
  if self.picker and self.picker:isVisible() then return end

  local current = currentApp(entry)
  local rows = {}
  for i, app in ipairs(entry.choices) do
    rows[i] = {text = app.name, subText = app == current and "Current" or nil, index = i}
  end

  self.picker = hs.chooser.new(function(row)
    if not row then return end
    local app = entry.choices[row.index]
    hs.settings.set(SETTING .. entry.shortcut, app.name)
    -- The picker gives focus back to the previous window as it closes; wait
    -- for that, or it would cover the app.
    self.openTimer = hs.timer.doAfter(0.3, function() open(app) end)
  end)
  self.picker:placeholderText("App for shortcut " .. entry.shortcut)
  self.picker:choices(rows):rows(#rows):show()
end

--- AppSwitcher:start()
--- Method
--- Turns the shortcuts on.
function obj:start()
  self:stop()
  for _, entry in ipairs(self.apps) do
    local function pressed()
      open(currentApp(entry))
      if entry.choices then
        self:cancelHold()
        self.holdTimer = hs.timer.doAfter(self.holdTime, function() self:showPicker(entry) end)
      end
    end
    local function released() self:cancelHold() end
    table.insert(self.hotkeys, hs.hotkey.bind(self.modifiers, entry.shortcut, pressed, released))
  end
  return self
end

function obj:cancelHold()
  if self.holdTimer then self.holdTimer:stop(); self.holdTimer = nil end
end

--- AppSwitcher:stop()
--- Method
--- Turns the shortcuts off.
function obj:stop()
  self:cancelHold()
  for _, hotkey in ipairs(self.hotkeys or {}) do hotkey:delete() end
  self.hotkeys = {}
  return self
end

return obj
