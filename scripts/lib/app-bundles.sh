#!/bin/zsh
# The bundle ID of the app behind each name that the typing scripts take after --apps (sourced, not run).
# Side effects: none
#
#   bundle_id APP    prints the bundle ID; nothing for a name that is not there. "focused" is the app
#                    in front, which only typing/run.sh knows (focused_bundle)

bundle_id() {
  case "$1" in
    safari) echo com.apple.Safari ;;
    chrome) echo com.google.Chrome ;; vscode) echo com.microsoft.VSCode ;;
    terminal) echo com.apple.Terminal ;;
    edge) echo com.microsoft.edgemac ;; firefox) echo org.mozilla.firefox ;;
    brave) echo com.brave.Browser ;; vivaldi) echo com.vivaldi.Vivaldi ;; zen) echo app.zen-browser.zen ;;
    notes) echo com.apple.Notes ;; textedit) echo com.apple.TextEdit ;; mail) echo com.apple.mail ;;
    grokbuild*) echo com.todesktop.230313mzl4w4u92 ;;
    vscodefile) echo com.microsoft.VSCode ;;
    sublime) echo com.sublimetext.4 ;; ghostty|ghosttyvim) echo com.mitchellh.ghostty ;;
    zed) echo dev.zed.Zed ;; xcode|xcodeswift) echo com.apple.dt.Xcode ;; antigravity) echo com.google.antigravity ;;
    obsidian) echo md.obsidian ;; notion) echo notion.id ;;
    xterm|tiptap|gdocs|wordweb) echo com.google.Chrome ;;
    gdocssafari) echo com.apple.Safari ;;
    vscodeterm|vscodeswitch) echo com.microsoft.VSCode ;;
    webstorm|webstormterm) echo com.jetbrains.WebStorm ;;
    telegram) echo ru.keepcoder.Telegram ;;
    warp) echo dev.warp.Warp-Stable ;;
    pages) echo com.apple.Pages ;;
    focused) focused_bundle ;;
  esac
}
