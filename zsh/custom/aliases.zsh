# エイリアスと小さな関数
#
# oh-my-zsh がすでに用意しているもの (ここには書かない):
#   mkcd / take   ディレクトリを作って移動
#   clipcopy / clippaste   クリップボード (WSL では clip.exe / powershell.exe)
#   git プラグインの gst, gco, gp などの短縮形 (一覧は `alias | grep '^g'`)

alias reload='exec zsh'

# macOS と同じ名前でクリップボードを使う
alias pbcopy=clipcopy
alias pbpaste=clippaste

# WSL 用の open / wtab / notify は wsl.zsh
