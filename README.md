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

Your shortcuts replace whatever apps already use for the same keys. Cmd+1, for example, no longer switches browser tabs.

### Starting an app through Terminal

Some apps only work properly when started from Terminal, for example to use its microphone permission. Give those a `terminalCommand`, plus the `bundleID` used to check whether the app is already running:

```lua
{shortcut = "6", name = "kdenlive", bundleID = "org.kde.Kdenlive",
 terminalCommand = "/Applications/kdenlive.app/Contents/MacOS/kdenlive"},
```

## License

[MIT](LICENSE)
