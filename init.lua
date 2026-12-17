--- === AppSwitcher ===
---
--- Opens or focuses apps with keyboard shortcuts, such as Cmd+1 for Terminal.

local obj = {}
obj.__index = obj

obj.name = "AppSwitcher"
obj.version = "1.0"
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
obj.apps = {}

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

--- AppSwitcher:start()
--- Method
--- Turns the shortcuts on.
function obj:start()
  self:stop()
  for _, app in ipairs(self.apps) do
    table.insert(self.hotkeys, hs.hotkey.bind(self.modifiers, app.shortcut, function()
      if app.terminalCommand then
        focusOrRunInTerminal(app)
      else
        hs.application.launchOrFocus(app.name)
      end
    end))
  end
  return self
end

--- AppSwitcher:stop()
--- Method
--- Turns the shortcuts off.
function obj:stop()
  for _, hotkey in ipairs(self.hotkeys or {}) do hotkey:delete() end
  self.hotkeys = {}
  return self
end

return obj
