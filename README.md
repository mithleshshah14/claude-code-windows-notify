# Claude Code: Windows Notify

A small popup on Windows when Claude Code finishes, or when it needs your approval. It shows above fullscreen apps, so you can watch something else while Claude works.

- **It never takes the keyboard.** If you are typing when it appears, your cursor stays where it was.
- **It stays quiet while you are in a terminal.** You can already see Claude there.
- It plays a soft sound, and closes after 5 seconds or when you click it.

## Install

It is a plugin (an add-on for Claude Code). Type these inside Claude Code, one at a time:

```
/plugin marketplace add mithleshshah14/claude-code-windows-notify
/plugin install windows-notify@claude-code-windows-notify
```

Then restart Claude Code. To remove it: `/plugin uninstall windows-notify@claude-code-windows-notify`.

**Set it up by hand before?** Take the two `notify.ps1` entries out of your Claude Code settings first, or you get two popups.

## Ask for a popup

The plugin also has a skill, so you can ask for a popup yourself:

- "Run the tests and ping me when they finish"
- `/windows-notify:notify Lunch is ready`

A popup you asked for shows even when the terminal is in front.

## Good to know

- Needs Windows 10 or 11. It uses PowerShell 5.1, which is already part of Windows.
- "In a terminal" means Windows Terminal, PowerShell, Command Prompt or Git Bash is the window in front. The terminal inside an editor such as VS Code is not recognised, so you still get the popup there.
- It shows on your main screen.
- One-off runs (`claude -p`) can end before the popup shows.

## Test

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\notify.test.ps1
```

It shows a few popups for about 5 seconds and checks that none of them took the keyboard.

## License

MIT
