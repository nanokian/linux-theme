pragma Singleton

import Quickshell
import Caelestia.Config

Singleton {
    id: root

    // Qt supplies an unnamed placeholder when the last output drops during resume.
    readonly property list<ShellScreen> screens: Quickshell.screens.filter(s => s && s.name.length > 0 && GlobalConfig.forScreen(s.name).enabled)

    function isExcluded(screen: ShellScreen): bool {
        return !GlobalConfig.forScreen(screen.name).enabled;
    }
}
