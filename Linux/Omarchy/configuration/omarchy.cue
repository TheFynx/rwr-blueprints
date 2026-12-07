// Personalize the installed Omarchy desktop after login. RWR reconciles only
// these declared settings and preserves unrelated shell/plugin configuration.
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
                // 60 s, not 300: a bright full-screen lock snapshot parked
                // on the panel for five minutes is burn-in fuel, and the
                // display dropping out is what re-triggers the logind
                // suspend re-evaluation on a closed-lid machine (see
                // scripts/laptop-logind.sh).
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
        // Idle durations are shell settings. Keep the stock idle service instead
        // of maintaining a user-namespaced clone for them.
        {id: "omarchy.idle", enabled: true},
    ]

    shell: {
        // 10 minutes to the screensaver, 15 minutes to the lock: the lock
        // fires five minutes after the screensaver is up, and only while the
        // screensaver is still showing (input dismisses it and cancels the
        // lock).
        idle: {screensaver: 600, lock: 900}
        bar: {position: "top", transparent: false, centerAnchor: "omarchy.clock"}
    }

    defaults: {browser: "brave", terminal: "ghostty", editor: "code"}
}, {
    tool: "omarchy"
    import: "../../../Common/omarchy/themes/configuration.cue"
}]
