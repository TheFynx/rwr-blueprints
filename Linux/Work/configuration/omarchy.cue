// Personalize the installed Omarchy desktop: the personal plugin and theme
// set, with three work-mandated differences.
//   1. Idle lock fires at 1800 s, exactly the fleet maximum. The screensaver
//      shows at 1500 s, the lock five minutes later, and only while the
//      screensaver is still showing (input cancels both).
//   2. The lock stays password-protected. Lock-explorer replaces the stock
//      omarchy.lock service but cannot end a lock on its own: only the
//      PAM-backed password, fingerprint, face, or FIDO2 field does. blankMs
//      blanks the display AFTER the lock is up. No lid or sleep-key handling
//      here: those stay on distro defaults.
//   3. Default browser is brave-origin, not brave-bin.
// RWR reconciles only these declared settings.
configurations: [{
    name: "desktop"
    tool: "omarchy"
    action: "set"

    plugins: [
        {
            id: "expose.window-overview"
            source: {git: "https://github.com/kristofferR/omarchy-expose.git"}
            enabled: true
            settings: {hotCornerEnabled: false}
        },
        {
            // Overlay alt-tab switcher: loads via keepLoaded, widget kept off
            // the bar. enabled stays undeclared on purpose - the shell reports
            // a bar-widget's enabled state from bar placement, so declaring
            // enabled with a hidden widget can never converge.
            id: "io.github.woogy7.workspaces"
            source: {git: "https://github.com/Woogy7/omarchy-workspace-switcher.git"}
            settings: {minWorkspaces: 5, maxWorkspaces: 5}
        },
        {
            id: "omarchy.workspaces"
            enabled: true
            widget: {visible: true, section: "left", after: "levi.menu"}
        },
        {
            id: "io.github.sirjul1337.lock-explorer"
            source: {git: "https://github.com/SirJul1337/omarchy-lock-explorer.git"}
            enabled: true
            settings: {
                blankMs: 60000
                unlock: "fade"
                boot: "theme"
            }
        },
        {
            id: "mirador"
            source: {git: "https://github.com/sanjyay/Mirador.git"}
            enabled: true
        },
        {
            id: "io.github.mtolhuys.theme-manager"
            source: {git: "https://github.com/mtolhuys/omarchy-theme-manager.git"}
            enabled: true
        },
        {
            id: "io.github.twiking.omacontrol"
            source: {git: "https://github.com/twiking/omacontrol.git"}
            enabled: true
        },

        {
            id: "jankeesvw.notification-center"
            source: {git: "https://github.com/jankeesvw/omarchy-notification-center.git"}
            enabled: true
        },
        {
            id: "eduardodallecort.weather-radar"
            source: {git: "https://github.com/eduardodallecort/omarchy-weather-radar.git"}
            enabled: true
        },
        {
            id: "omaplug"
            source: {git: "https://github.com/fross100/omaplug.git"}
            enabled: true
        },
        {
            // Multi-monitor profiles with hotplug and lid handling. The plugin
            // is the editor and preview guard; the manager itself is the
            // `hyprmoncfg` package it offers to install from the panel (AUR
            // binary or source), so that install is the one third-party binary
            // this plugin can bring in. Reviewed 2026-12-06: the plugin makes
            // no network calls of its own.
            id: "crmne.hyprmoncfg"
            source: {git: "https://github.com/crmne/omarchy-hyprmoncfg.git"}
            enabled: true
        },
        {
            // Spotify client for the shell. It is inert until first use runs
            // its setup, which builds/pins its own librespot backend (an
            // attested GitHub release, else a locked cargo build) and stores
            // the Spotify refresh token in the login keyring. Reviewed
            // 2026-12-06: it contacts Spotify hosts only. Needs a Premium
            // account; the first click guides the rest.
            id: "quickshell.spotify"
            source: {git: "https://github.com/stappmus/Omarchy-Spotify.git"}
            enabled: true
        },
        {
            // Security-key setup and control center. Installing/enabling it
            // does NOT change authentication: every PAM, LUKS, SSH, OpenPGP
            // or keyring change is an explicit terminal action after review.
            // Reviewed 2026-12-06: no network calls, no telemetry, PAM changes
            // are backed up and rollbackable. New project (Nov 2026), so treat
            // its PAM edits as security-critical.
            id: "yubikey.setup"
            source: {git: "https://github.com/marselnenaj/omarchy-yubikey.git"}
            enabled: true
        },
        {id: "omarchy.lock", enabled: false},
        {id: "omarchy.idle", enabled: true},
    ]

    shell: {
        idle: {screensaver: 1500, lock: 1800}
        bar: {position: "top", transparent: false, centerAnchor: "omarchy.clock"}
    }

    defaults: {browser: "brave-origin", terminal: "ghostty", editor: "code"}
}, {
    tool: "omarchy"
    name: "shared-themes"
    action: "set"
    // Shared themes configuration, COPIED into this tree: activates
    // minecraft-deepstone, installs the copied levi.menu widget and the
    // theme hooks, and disables the stock omarchy.menu.
    plugins: [{
        id: "levi.menu"
        source: {path: "../files/src/theme-src/levi.menu"}
        enabled: true
        widget: {visible: true, section: "left", index: 0}
    }, {id: "omarchy.menu", enabled: false}]
    theme: {name: "minecraft-deepstone", active: true}
    hooks: [
        {event: "theme-set", name: "50-omasettings-render", source: "../files/src/theme-src/hooks/50-omasettings-render"},
        {event: "theme-set", name: "90-minecraft-integration", source: "../files/src/theme-src/hooks/90-minecraft-integration"},
        {event: "post-boot", name: "90-minecraft-integration", source: "../files/src/theme-src/hooks/90-minecraft-integration"},
    ]
}]
