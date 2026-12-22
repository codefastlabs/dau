#!/bin/zsh
# Closing a disk image that a script mounted on a folder of its own (sourced, not run).
# Side effects: none
#
#   dmg_detach MOUNT   detaches MOUNT, by force when it is busy, and removes the empty folder.
#                      Always status 0: it runs in EXIT traps, also after it already ran

dmg_detach() { # mount-point
  hdiutil detach "$1" -quiet 2>/dev/null || hdiutil detach "$1" -force -quiet 2>/dev/null || true
  rmdir "$1" 2>/dev/null || true
}
