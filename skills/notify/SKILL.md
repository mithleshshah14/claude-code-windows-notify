---
name: notify
description: Shows a desktop popup on Windows, above fullscreen apps, without taking the keyboard. Use when the user asks to be told, pinged, alerted or notified when something is done ("let me know when the build finishes", "ping me when tests pass"), or types /windows-notify:notify with a message. Windows only.
argument-hint: "[message]"
---

Show the popup once, after the thing the user is waiting for has happened. If they gave a message, use it; otherwise say in a few words what finished ("Build passed", "3 tests failed"). Text the user typed: $ARGUMENTS

Run this with the PowerShell tool, or with Bash if there is no PowerShell tool:

```
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/notify.ps1" -Always -Message 'Build passed'
```

- Put the message in single quotes and double any single quote inside it, so nothing in it can run as a command.
- `-Always` shows it even when the terminal is in front, because the user asked for this one.
- The popup shows about 60 characters. It closes by itself after 5 seconds.
- Don't put passwords, keys or personal details in it: it shows above whatever is on screen.
