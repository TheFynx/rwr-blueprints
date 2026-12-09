// The macOS fleet ranges from 32 GB to 64 GB of unified memory. Use the 27B
// MLX build throughout; the 125B model is intentionally not provisioned.
// Gated to the "ai" profile: pulling a multi-GB model on a machine that never
// named the profile would just be waste.
//
// The daemon is started from this script rather than a services blueprint
// because rwr's macOS service actions are all `launchctl` calls against
// /Library/LaunchDaemons: every action derives its target from the service
// name, so there is no way to point one at the per-user LaunchAgent that
// `brew services` registers for ollama.
{
	"scripts": [
		{
			"name": "pull_ollama_model",
			"profiles": ["ai"],
			"action": "run",
			"content": "#!/bin/bash\nset -euo pipefail\n\nmodel=\"qwen3.8:27b-mlx\"\n\n# Registers ~/Library/LaunchAgents/homebrew.mxcl.ollama.plist and starts it\n# now. Tolerated on purpose: a machine that already has the agent loaded exits\n# non-zero here, and the readiness loop below is what decides success.\nbrew services start ollama || true\n\nfor _ in {1..30}; do\n  if curl --fail --silent http://127.0.0.1:11434/ >/dev/null; then\n    break\n  fi\n  sleep 1\ndone\n\nif ! curl --fail --silent http://127.0.0.1:11434/ >/dev/null; then\n  echo \"Ollama service did not become ready at 127.0.0.1:11434\" >&2\n  exit 1\nfi\n\nif ollama show \"$model\" >/dev/null 2>&1; then\n  echo \"$model is already present\"\nelse\n  ollama pull \"$model\"\nfi\n"
		}
	]
}
