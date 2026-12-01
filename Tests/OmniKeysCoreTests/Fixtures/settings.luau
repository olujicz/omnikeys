--!strict
-- Same settings as settings.toml, in the shape OmniWM 0.8 canaries write.
local settings: OmniWMSettings = {
    general = {
        animationsEnabled = true,
        hyperKeyModifiers = "Control+Option+Command",
    },
    borders = {
        width = 4.0,
    },
    gaps = {
        outer = {
            left = 8,
        },
    },
    hotkeys = {
        {
            binding = "Hyper+S",
            id = "toggleScratchpad.1",
        },
        {
            binding = "Hyper+Shift+S",
            id = "assignFocusedWindowToScratchpad.1",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.2",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.2",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.3",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.3",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.4",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.4",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.5",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.5",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.6",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.6",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.7",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.7",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.8",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.8",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.9",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.9",
        },
        {
            binding = "Unassigned",
            id = "toggleScratchpad.10",
        },
        {
            binding = "Unassigned",
            id = "assignFocusedWindowToScratchpad.10",
        },
        {
            binding = "Hyper+1",
            id = "switchWorkspace.0",
        },
        {
            binding = "Hyper+Shift+1",
            id = "moveToWorkspace.0",
        },
        {
            binding = "Hyper+2",
            id = "switchWorkspace.1",
        },
        {
            binding = "Hyper+Shift+2",
            id = "moveToWorkspace.1",
        },
        {
            binding = "Hyper+3",
            id = "switchWorkspace.2",
        },
        {
            binding = "Hyper+Shift+3",
            id = "moveToWorkspace.2",
        },
        {
            binding = "Hyper+4",
            id = "switchWorkspace.3",
        },
        {
            binding = "Hyper+Shift+4",
            id = "moveToWorkspace.3",
        },
        {
            binding = "Hyper+5",
            id = "switchWorkspace.4",
        },
        {
            binding = "Hyper+Shift+5",
            id = "moveToWorkspace.4",
        },
        {
            binding = "Hyper+6",
            id = "switchWorkspace.5",
        },
        {
            binding = "Hyper+Shift+6",
            id = "moveToWorkspace.5",
        },
        {
            binding = "Hyper+7",
            id = "switchWorkspace.6",
        },
        {
            binding = "Hyper+Shift+7",
            id = "moveToWorkspace.6",
        },
        {
            binding = "Hyper+8",
            id = "switchWorkspace.7",
        },
        {
            binding = "Hyper+Shift+8",
            id = "moveToWorkspace.7",
        },
        {
            binding = "Hyper+9",
            id = "switchWorkspace.8",
        },
        {
            binding = "Hyper+Shift+9",
            id = "moveToWorkspace.8",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.1",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.1",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.2",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.2",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.3",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.3",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.4",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.4",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.5",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.5",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.6",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.6",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.7",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.7",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.8",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.8",
        },
        {
            binding = "Unassigned",
            id = "switchWorkspaceSlot.9",
        },
        {
            binding = "Unassigned",
            id = "moveToWorkspaceSlot.9",
        },
        {
            binding = "Hyper+Shift+Tab",
            id = "workspaceBackAndForth",
        },
        {
            binding = "Hyper+Down Arrow",
            id = "switchWorkspace.next",
        },
        {
            binding = "Hyper+Up Arrow",
            id = "switchWorkspace.previous",
        },
        {
            binding = "Hyper+H",
            id = "focus.left",
        },
        {
            binding = "Hyper+J",
            id = "focus.down",
        },
        {
            binding = "Hyper+K",
            id = "focus.up",
        },
        {
            binding = "Hyper+L",
            id = "focus.right",
        },
        {
            binding = "Hyper+P",
            id = "focusPrevious",
        },
        {
            binding = "Unassigned",
            id = "focusDownOrLeft",
        },
        {
            binding = "Unassigned",
            id = "focusUpOrRight",
        },
        {
            binding = "Unassigned",
            id = "focusWindowTop",
        },
        {
            binding = "Unassigned",
            id = "focusWindowBottom",
        },
        {
            binding = "Unassigned",
            id = "focusWindowDownOrTop",
        },
        {
            binding = "Unassigned",
            id = "focusWindowUpOrBottom",
        },
        {
            binding = "Unassigned",
            id = "focusWindowOrWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "focusWindowOrWorkspaceUp",
        },
        {
            binding = "Hyper+C",
            id = "centerColumn",
        },
        {
            binding = "Unassigned",
            id = "centerVisibleColumns",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToWorkspaceUp",
        },
        {
            binding = "Unassigned",
            id = "moveWindowToWorkspaceDown",
        },
        {
            binding = "Hyper+Shift+Page Up",
            id = "moveColumnToWorkspaceUp",
        },
        {
            binding = "Hyper+Shift+Page Down",
            id = "moveColumnToWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.0",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.1",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.2",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.3",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.4",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.5",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.6",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.7",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToWorkspace.8",
        },
        {
            binding = "Hyper+Shift+H",
            id = "move.left",
        },
        {
            binding = "Hyper+Shift+J",
            id = "move.down",
        },
        {
            binding = "Hyper+Shift+K",
            id = "move.up",
        },
        {
            binding = "Hyper+Shift+L",
            id = "move.right",
        },
        {
            binding = "Unassigned",
            id = "moveWindowDown",
        },
        {
            binding = "Unassigned",
            id = "moveWindowUp",
        },
        {
            binding = "Unassigned",
            id = "moveWindowDownOrToWorkspaceDown",
        },
        {
            binding = "Unassigned",
            id = "moveWindowUpOrToWorkspaceUp",
        },
        {
            binding = "Hyper+Comma",
            id = "consumeWindowIntoColumn",
        },
        {
            binding = "Hyper+Period",
            id = "expelWindowFromColumn",
        },
        {
            binding = "Hyper+Right Arrow",
            id = "focusMonitorNext",
        },
        {
            binding = "Hyper+Left Arrow",
            id = "focusMonitorPrevious",
        },
        {
            binding = "Hyper+Tab",
            id = "focusMonitorLast",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.left",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.right",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.up",
        },
        {
            binding = "Unassigned",
            id = "moveWorkspaceToMonitor.down",
        },
        {
            binding = "Hyper+Shift+Left Arrow",
            id = "moveWindowToMonitor.left",
        },
        {
            binding = "Hyper+Shift+Right Arrow",
            id = "moveWindowToMonitor.right",
        },
        {
            binding = "Hyper+Shift+Up Arrow",
            id = "moveWindowToMonitor.up",
        },
        {
            binding = "Hyper+Shift+Down Arrow",
            id = "moveWindowToMonitor.down",
        },
        {
            binding = "Hyper+Return",
            id = "toggleFullscreen",
        },
        {
            binding = "Hyper+Shift+Return",
            id = "toggleNativeFullscreen",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.left",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.right",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.up",
        },
        {
            binding = "Unassigned",
            id = "moveColumn.down",
        },
        {
            binding = "Hyper+Shift+Home",
            id = "moveColumnToFirst",
        },
        {
            binding = "Hyper+Shift+End",
            id = "moveColumnToLast",
        },
        {
            binding = "Hyper+T",
            id = "toggleColumnTabbed",
        },
        {
            binding = "Hyper+Home",
            id = "focusColumnFirst",
        },
        {
            binding = "Hyper+End",
            id = "focusColumnLast",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.0",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.1",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.2",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.3",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.4",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.5",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.6",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.7",
        },
        {
            binding = "Unassigned",
            id = "focusColumn.8",
        },
        {
            binding = "Option+Command+1",
            id = "focusWindowInColumn.1",
        },
        {
            binding = "Option+Command+2",
            id = "focusWindowInColumn.2",
        },
        {
            binding = "Option+Command+3",
            id = "focusWindowInColumn.3",
        },
        {
            binding = "Option+Command+4",
            id = "focusWindowInColumn.4",
        },
        {
            binding = "Option+Command+5",
            id = "focusWindowInColumn.5",
        },
        {
            binding = "Option+Command+6",
            id = "focusWindowInColumn.6",
        },
        {
            binding = "Option+Command+7",
            id = "focusWindowInColumn.7",
        },
        {
            binding = "Option+Command+8",
            id = "focusWindowInColumn.8",
        },
        {
            binding = "Option+Command+9",
            id = "focusWindowInColumn.9",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.1",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.2",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.3",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.4",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.5",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.6",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.7",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.8",
        },
        {
            binding = "Unassigned",
            id = "moveColumnToIndex.9",
        },
        {
            binding = "Hyper+R",
            id = "cycleSizeForward",
        },
        {
            binding = "Hyper+Shift+R",
            id = "cycleSizeBackward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowPrimarySpanForward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowPrimarySpanBackward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowSecondarySpanForward",
        },
        {
            binding = "Unassigned",
            id = "cycleWindowSecondarySpanBackward",
        },
        {
            binding = "Hyper+M",
            id = "toggleContainerFullPrimarySpan",
        },
        {
            binding = "Hyper+Shift+M",
            id = "expandContainerToAvailablePrimarySpan",
        },
        {
            binding = "Unassigned",
            id = "resetWindowSecondarySpan",
        },
        {
            binding = "Hyper+Minus",
            id = "setContainerPrimarySpan.decrease10Percent",
        },
        {
            binding = "Hyper+Equal",
            id = "setContainerPrimarySpan.increase10Percent",
        },
        {
            binding = "Unassigned",
            id = "setWindowPrimarySpan.decrease10Percent",
        },
        {
            binding = "Unassigned",
            id = "setWindowPrimarySpan.increase10Percent",
        },
        {
            binding = "Hyper+Shift+Minus",
            id = "setWindowSecondarySpan.decrease10Percent",
        },
        {
            binding = "Hyper+Shift+Equal",
            id = "setWindowSecondarySpan.increase10Percent",
        },
        {
            binding = "Hyper+B",
            id = "balanceSizes",
        },
        {
            binding = "Unassigned",
            id = "moveToRoot",
        },
        {
            binding = "Unassigned",
            id = "toggleSplit",
        },
        {
            binding = "Unassigned",
            id = "swapSplit",
        },
        {
            binding = "Unassigned",
            id = "resizeGrow.horizontal",
        },
        {
            binding = "Unassigned",
            id = "resizeGrow.vertical",
        },
        {
            binding = "Unassigned",
            id = "resizeShrink.horizontal",
        },
        {
            binding = "Unassigned",
            id = "resizeShrink.vertical",
        },
        {
            binding = "Unassigned",
            id = "resizeFocusedWindow.grow",
        },
        {
            binding = "Unassigned",
            id = "resizeFocusedWindow.shrink",
        },
        {
            binding = "Unassigned",
            id = "preselect.left",
        },
        {
            binding = "Unassigned",
            id = "preselect.right",
        },
        {
            binding = "Unassigned",
            id = "preselect.up",
        },
        {
            binding = "Unassigned",
            id = "preselect.down",
        },
        {
            binding = "Unassigned",
            id = "preselectClear",
        },
        {
            binding = "Hyper+Space",
            id = "openCommandPalette",
        },
        {
            binding = "Hyper+G",
            id = "raiseAllFloatingWindows",
        },
        {
            binding = "Hyper+Shift+F",
            id = "toggleFloatingFocus",
        },
        {
            binding = "Unassigned",
            id = "rescueOffscreenWindows",
        },
        {
            binding = "Hyper+F",
            id = "toggleFocusedWindowFloating",
        },
        {
            binding = "Hyper+Q",
            id = "closeFocusedWindow",
        },
        {
            binding = "Hyper+N",
            id = "openMenuAnywhere",
        },
        {
            binding = "Unassigned",
            id = "setWindowMark",
        },
        {
            binding = "Unassigned",
            id = "removeWindowMark",
        },
        {
            binding = "Unassigned",
            id = "toggleWorkspaceBarVisibility",
        },
        {
            binding = "Hyper+I",
            id = "toggleHiddenBarPanel",
        },
        {
            binding = "Hyper+Grave",
            id = "toggleQuakeTerminal",
        },
        {
            binding = "Hyper+E",
            id = "toggleWorkspaceLayout",
        },
        {
            binding = "Hyper+O",
            id = "toggleOverview",
        },
        {
            binding = "Unassigned",
            id = "toggleSystemStats",
        },
    },
    workspaces = {
        {
            displayName = "Code",
            id = "00000000-0000-0000-0000-000000000001",
            name = "1",
            monitorAssignment = {
                type = "specificDisplay",
                output = {
                    displayUUID = "00000000-0000-0000-0000-0000000000AA",
                    name = "Built-in Retina Display",
                },
            },
        },
        {
            id = "00000000-0000-0000-0000-000000000002",
            name = "2",
            monitorAssignment = {
                type = "main",
            },
        },
        {
            id = "00000000-0000-0000-0000-000000000003",
            name = "3",
        },
    },
    appRules = {
        {
            assignToWorkspace = "1",
            bundleId = "org.omnikeys.fixture.editor",
            id = "00000000-0000-0000-0000-00000000A001",
        },
        {
            assignToWorkspace = "1",
            bundleId = "org.omnikeys.fixture.terminal",
            id = "00000000-0000-0000-0000-00000000A002",
        },
        {
            assignToWorkspace = "1",
            bundleId = "org.omnikeys.fixture.editor",
            id = "00000000-0000-0000-0000-00000000A003",
        },
        {
            assignToWorkspace = "2",
            bundleId = "org.omnikeys.fixture.browser",
            id = "00000000-0000-0000-0000-00000000A004",
        },
        {
            assignToWorkspace = "9",
            bundleId = "org.omnikeys.fixture.ghost",
            id = "00000000-0000-0000-0000-00000000A005",
        },
        {
            bundleId = "org.omnikeys.fixture.calculator",
            id = "00000000-0000-0000-0000-00000000A006",
            layout = "float",
        },
        {
            id = "00000000-0000-0000-0000-00000000A007",
            layout = "float",
        },
    },
}
return settings
