// Package support for the themes, kept self-contained on purpose: the trees
// that import this module do not all import the same Arch bases (Animation
// skips desktop-laptop, where vulkan-icd-loader would otherwise come from), so
// repeating go, unzip and vulkan-icd-loader here is what makes one import
// sufficient. pacman -S --needed makes the repeat free.
packages: [{action: "install", package_manager: "pacman", names: ["python", "qt5ct", "qt6ct", "qt5-svg", "qt6-svg", "yaru-icon-theme", "go", "imagemagick", "python-pillow", "libxcursor", "curl", "unzip", "vulkan-icd-loader"]}]
