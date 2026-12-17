# AppSwitcher.spoon

A [Hammerspoon](https://www.hammerspoon.org) Spoon that opens apps with keyboard shortcuts, such as Cmd+1 for Terminal. If the app is already running, it comes to the front.

## Install

1. Install [Hammerspoon](https://www.hammerspoon.org) (`brew install --cask hammerspoon`), open it, and allow it under **System Settings > Privacy & Security > Accessibility**.
2. Clone this repo into your Spoons folder:
   ```sh
   git clone https://github.com/EricNelson12/AppSwitcher.spoon.git ~/.hammerspoon/Spoons/AppSwitcher.spoon
   ```
3. Add this to `~/.hammerspoon/init.lua`:
   ```lua
   hs.loadSpoon("AppSwitcher")
   spoon.AppSwitcher.apps = {
     {shortcut = "1", name = "Terminal"},
     {shortcut = "2", name = "Safari"},
   }
   spoon.AppSwitcher:start()
   ```
4. Choose **Reload Config** from the Hammerspoon menu bar icon.

## Settings

Set these before `start()`.

- **`modifiers`:** the keys held with every shortcut. The default is `{"cmd"}`.
- **`apps`:** the list of shortcuts.
- **`holdTime`:** how long to hold a shortcut to open its picker, in seconds. The default is `3`.

Your shortcuts replace whatever apps already use for the same keys. Cmd+1, for example, no longer switches browser tabs.

### Switching one shortcut between apps

Give a shortcut `choices` instead of a `name`:

```lua
{shortcut = "2", choices = {
  {name = "Visual Studio Code"},
  {name = "Autodesk Fusion"},
}},
```

Pressing it opens the first app in the list. Hold it for 3 seconds to pick a different one, which is then remembered, even after a restart.

### Starting an app through Terminal

Some apps only work properly when started from Terminal, for example to use its microphone permission. Give those a `terminalCommand`, plus the `bundleID` used to check whether the app is already running:

```lua
{shortcut = "6", name = "kdenlive", bundleID = "org.kde.Kdenlive",
 terminalCommand = "/Applications/kdenlive.app/Contents/MacOS/kdenlive"},
```

## License

[MIT](LICENSE)
