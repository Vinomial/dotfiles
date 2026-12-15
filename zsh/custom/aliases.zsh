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

# --- WSL: Windows 側のアプリと連携 -------------------------------
if [[ -n $WSL_DISTRO_NAME ]]; then
    # open [パス|URL]: エクスプローラーや既定のアプリで開く
    # 引数なしなら今いるディレクトリをエクスプローラーで開く
    open() {
        local target=${1:-.}
        [[ -e $target ]] && target=$(wslpath -w "$target")
        # explorer.exe は成功しても終了コード 1 を返すので無視する
        explorer.exe "$target" || true
    }
fi
