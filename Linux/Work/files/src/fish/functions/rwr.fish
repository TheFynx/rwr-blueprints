function rwr --description 'rwr with Omarchy theme hooks run in the foreground'
    # Omarchy runs the theme-set hooks in the background unless the caller is a
    # terminal or sets OMARCHY_THEME_WAIT. rwr checks each hook result as soon
    # as `omarchy theme set` returns, so without this a run that changes the
    # theme fails with "theme hook ... did not report successful execution".
    # Scoped to rwr on purpose: set globally, it would also slow every switch
    # from the theme picker. Harmless on machines without Omarchy.
    OMARCHY_THEME_WAIT=1 command rwr $argv
end
