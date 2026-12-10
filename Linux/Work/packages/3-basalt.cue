// Basalt local inference server, opt-in via --profile ai. The CUDA toolkit is
// needed to build it, not to drive the display: Omarchy keeps the NVIDIA
// driver, and Basalt reaches the GPU through CUDA only.
{
	"packages": [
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
		}
	]
}
