// No dictation on macOS. Superwhisper is quit, its login item deleted, the
// cask uninstalled, and the app bundle and its data removed. Nothing here
// depends on it being present: every step is a no-op on a clean machine.
//
// The login item gets its own step because it survives the app bundle, and a
// dangling item is what relaunches a dictation agent after a reinstall.
{
	"scripts": [
		{
			"name": "remove_superwhisper",
			"action": "run",
			"content": "#!/bin/bash\nset -uo pipefail\n\nif pgrep -x superwhisper >/dev/null 2>&1; then\n  osascript -e 'quit app \"superwhisper\"' >/dev/null 2>&1 || true\nfi\n\nosascript -e 'tell application \"System Events\" to delete login item \"superwhisper\"' >/dev/null 2>&1 || true\n\nif command -v brew >/dev/null 2>&1 && brew list --cask superwhisper >/dev/null 2>&1; then\n  brew uninstall --cask --zap superwhisper >/dev/null 2>&1 || echo \"superwhisper: cask uninstall failed\" >&2\nfi\n\n# A direct download leaves the bundle and its data behind, so remove both.\nrm -rf /Applications/superwhisper.app \"$HOME/Applications/superwhisper.app\"\nrm -rf \"$HOME/Library/Application Support/superwhisper\" \\\n  \"$HOME/Library/Application Support/Superwhisper\" \\\n  \"$HOME/Library/Caches/superwhisper\" \\\n  \"$HOME/Library/Caches/Superwhisper\" \\\n  \"$HOME/Library/Containers/com.superwhisper.app\" \\\n  \"$HOME/Library/Preferences/com.superwhisper.app.plist\" \\\n  \"$HOME/Library/HTTPStorages/com.superwhisper.app\" \\\n  \"$HOME/Library/Saved Application State/com.superwhisper.app.savedState\"\n\nfor plist in \"$HOME/Library/LaunchAgents/\"*superwhisper*; do\n  [ -e \"$plist\" ] || continue\n  launchctl bootout \"gui/$(id -u)\" \"$plist\" >/dev/null 2>&1 || true\n  rm -f \"$plist\"\n done\n\necho \"superwhisper: removed if it was present\"\n"
		}
	]
}
