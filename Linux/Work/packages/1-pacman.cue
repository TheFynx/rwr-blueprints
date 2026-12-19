// Work pacman packages (no AUR here). Self-contained on purpose: the personal
// Common base carries gaming, imaging, and VPN packages that do not belong on
// the office machine. No GPU driver packages either: Omarchy owns its GPU
// stack, and rwr only adds AI runtime variants under the ai profile.
{
	"packages": [
		// Build and core (the approved candidate list from the brief).
		{
			"action": "install",
			"names": [
				"base-devel",
				"ca-certificates",
				"git",
				"github-cli",
				"gnupg",
				"openssh",
				"jq",
				"rsync",
				"unzip",
				"zip",
				"tree"
			],
			"package_manager": "pacman"
		},
		// Shell and editing: candidate shell tools plus the work editors.
		{
			"action": "install",
			"names": [
				"fish",
				"starship",
				"fzf",
				"bat",
				"eza",
				"ghostty",
				"ghostty-shell-integration",
				"neovim",
				"ripgrep",
				"lazygit",
				"git-delta",
				"difftastic"
			],
			"package_manager": "pacman"
		},
		// Approved work stack from the email. ripgrep backs opencode.
		// Omarchy's repo now supplies brave-origin-bin, visual-studio-code-bin,
		// opencode (v2) and crush-bin, so these come from pacman, not AUR.
		{
			"action": "install",
			"names": [
				"k9s",
				"docker",
				"docker-compose",
				"docker-buildx"
			],
			"package_manager": "pacman"
		},
		{
			"action": "install",
			"names": [
				"brave-origin-bin",
				"visual-studio-code-bin",
				"opencode",
				"crush-bin"
			],
			"package_manager": "pacman"
		},
		// System posture: firewall and firmware updates.
		{
			"action": "install",
			"names": [
				"ufw",
				"fwupd"
			],
			"package_manager": "pacman"
		},
		// Fonts from the candidate list. Omarchy ships its own set too; these
		// are the personal ones worth keeping on a work terminal.
		{
			"action": "install",
			"names": [
				"ttf-jetbrains-mono",
				"noto-fonts",
				"noto-fonts-emoji"
			],
			"package_manager": "pacman"
		},
		// uv backs aur-sleuth.
		{
			"action": "install",
			"names": [
				"uv"
			],
			"package_manager": "pacman"
		},
		// Local AI, NVIDIA build, opt-in via --profile ai. Swap in plain
		// ollama (CPU fallback) when a run should avoid CUDA.
		{
			"action": "install",
			"profiles": ["ai"],
			"names": [
				"ollama-cuda"
			],
			"package_manager": "pacman"
		},
		// Basalt's CUDA toolkit and build tools. These must install before the
		// AUR stage: 2-aur.cue builds llama.cpp-cuda-git, which needs nvcc,
		// cmake and ninja. A file named 3-basalt.cue would run after that AUR
		// build and leave it without its tools.
		{
			"action": "install",
			"profiles": ["ai"],
			"names": [
				"cuda",
				"cmake",
				"ninja",
				"python",
				"ffmpeg",
				"curl"
			],
			"package_manager": "pacman"
		},
		{
			"action": "install",
			"profiles": ["workspace"],
			"names": [
				"cifs-utils"
			],
			"package_manager": "pacman"
		}
	]
}
