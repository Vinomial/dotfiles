# WSL で Windows 側と連携する設定 (WSL 以外では何もしない)
#
#   open [パス|URL]   エクスプローラーや既定のアプリで開く (引数なしなら今いる場所)
#   wtab              今いる場所で Windows Terminal の新しいタブを開く
#   notify <タイトル> [本文]   Windows の通知を出す (zsh/libexec/notify)
#
# 時間のかかったコマンド (既定 30 秒以上) が終わると、自動で通知を出す。
#   NOTIFY_MIN=60        通知する下限の秒数 (0 で止める)
#   NOTIFY_IGNORE+=(foo) 通知しないコマンド (エディタや対話するものなど。パターンも可)
# 設定は ~/.zshrc.local で変えられる。

[[ -n $WSL_DISTRO_NAME ]] || return 0

open() {
    local target=${1:-.}
    [[ -e $target ]] && target=$(wslpath -w "$target")
    # explorer.exe は成功しても終了コード 1 を返すので無視する
    explorer.exe "$target" || true
}

wtab() {
    wt.exe -w 0 new-tab wsl.exe -d "$WSL_DISTRO_NAME" --cd "$PWD"
}

# --- 時間のかかったコマンドの通知 ----------------------------------
zmodload zsh/datetime
: ${NOTIFY_MIN:=30}
# パターンで書ける (run<-> は run0, run12 などの数字付き)
(( ${+NOTIFY_IGNORE} )) || typeset -ga NOTIFY_IGNORE=(
    vim nvim vi nano less more man ssh top htop btop watch tail
    tig lazygit claude python python3 node fzf zi ci rgf
    run 'run<->' runi    # 競技プログラミング: キーボードから入力しながら動かすもの
)

_notify_preexec() {
    _notify_cmd=$1
    _notify_start=$EPOCHREALTIME
}

_notify_precmd() {
    local exit_status=$?
    (( ${+_notify_start} )) || return 0
    local -F elapsed=$(( EPOCHREALTIME - _notify_start ))
    unset _notify_start
    (( NOTIFY_MIN > 0 && elapsed >= NOTIFY_MIN )) || return 0

    # 先頭の単語 (sudo などの後ろではなく、打った通りの先頭) で除外を判定する
    # (1 語だけのときに文字列扱いされて 1 文字目を取らないよう、配列に入れてから取り出す)
    local -a words=( ${(z)_notify_cmd} )
    local pat
    for pat in $NOTIFY_IGNORE; do
        [[ $words[1] == ${~pat} ]] && return 0
    done

    local took
    if (( $+functions[_prompt_fmt_time] )); then
        took=$(_prompt_fmt_time $elapsed)
    else
        took="$(( int(elapsed) ))s"
    fi
    local title
    if (( exit_status )); then
        title="✘ 失敗 (終了コード $exit_status, $took)"
    else
        title="✔ 完了 ($took)"
    fi
    notify "$title" "$_notify_cmd" &!
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _notify_preexec
add-zsh-hook precmd _notify_precmd
