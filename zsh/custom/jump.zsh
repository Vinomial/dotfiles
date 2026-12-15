# よく行くディレクトリへの移動と VS Code で開く操作 (zoxide)
#
# zoxide は cd した場所と回数を覚えていて、キーワードの一部だけで移動できる。
#
#   z  foo        foo を含む、よく行くディレクトリへ移動
#   z  foo bar    foo と bar の両方を含むものへ移動
#   zi [foo]      候補を fzf で選んで移動 (右に中身と README を表示)
#   c  [foo]      移動して VS Code で開く (引数なしなら今いる場所を開く)
#   ci [foo]      fzf で選んで移動し、VS Code で開く
#   Ctrl-G        zi と同じ (入力途中の文字は消えずに後で戻る)
#   Ctrl-O        ci と同じ
#   cdw [パス]    Windows 形式のパス (C:\...) へ移動。引数なしならクリップボードから (WSL)
#
# 移動するたびに中身を表示する (AUTO_LS=0 で止める)。
# 競技プログラミングの問題フォルダは zoxide に記録しない (下の ZOXIDE_PROBLEM_ROOTS)。
# zoxide 本体は ./bin/install-tools で zsh/vendor/bin に取得する。

# --- 移動したら中身を表示 ---------------------------------------
# 出力先が端末のときだけ表示する ($(cd x && ...) の結果に混ざらないように)。
# 項目が多すぎるときは件数だけ出す。
: ${AUTO_LS:=1}
: ${AUTO_LS_MAX:=80}
_auto_ls() {
    (( AUTO_LS )) && [[ -t 1 ]] || return 0
    local -a entries=( *(N) )
    if (( ${#entries} > AUTO_LS_MAX )); then
        print -P "%F{242}(${#entries} 項目)%f"
    elif (( $+commands[eza] )); then
        eza --group-directories-first 2>/dev/null
    else
        command ls --color=auto --group-directories-first 2>/dev/null
    fi
}
typeset -ga chpwd_functions
(( ${chpwd_functions[(Ie)_auto_ls]} )) || chpwd_functions+=(_auto_ls)

# --- Windows のパスで移動 (WSL) -----------------------------------
# エクスプローラーの「パスのコピー」で付く "" と、末尾の改行は取り除く。
# ファイルのパスなら、そのファイルのあるディレクトリへ移動する。
#   cdw 'C:\Users\me\Desktop'   (\ が消えないよう引用符で囲む)
if [[ -n $WSL_DISTRO_NAME ]]; then
    cdw() {
        local win=${1-$(clippaste)}
        win=${win//$'\r'/}
        win=${win%%$'\n'*}
        win=${${win#\"}%\"}
        [[ -n $win ]] || { print -u2 "cdw: パスが空"; return 1 }
        local dir
        dir=$(wslpath -u "$win") || return
        [[ -f $dir ]] && dir=${dir:h}
        cd -- "$dir"
    }
fi

# --- zoxide ----------------------------------------------------
if (( ! $+commands[zoxide] )); then
    print -u2 "zsh/custom/jump.zsh: zoxide が無い -> ./bin/install-tools"
    return
fi

# zi の見た目。_ZO_FZF_OPTS は zoxide の既定を丸ごと置き換えるので、既定にあった
# 操作 (Tab で下へ など) もここに書く。{2..} は候補のパス部分。
export _ZO_FZF_OPTS="--height=60% --layout=reverse --border --info=inline \
--cycle --keep-right --tabstop=1 --exit-0 --select-1 \
--bind=ctrl-z:ignore,btab:up,tab:down \
--preview='fzf-preview {2..}' --preview-window=right,55%"

# 記録しない場所: 競技プログラミングの問題フォルダ。
# ZOXIDE_PROBLEM_ROOTS の下で、そのフォルダかその上の階層に .cpp / .py があれば
# 問題フォルダとみなす (問題ごとに 100 個以上あり、zi の候補が埋まってしまうため)。
# 階層の深さがまちまちなので、zoxide の _ZO_EXCLUDE_DIRS (パスのパターン) ではなく、
# 記録するフックを自前にして判定している。コンテストのフォルダは今までどおり記録する。
(( ${+ZOXIDE_PROBLEM_ROOTS} )) || typeset -ga ZOXIDE_PROBLEM_ROOTS=(
    $HOME/Github/personal/competitive-programming/cp-solutions
)

_jump_is_problem_dir() {
    local root d
    for root in $ZOXIDE_PROBLEM_ROOTS; do
        [[ $PWD == $root/* ]] || continue
        d=$PWD
        while [[ $d == $root/* ]]; do
            local -a src=( $d/*.(cpp|py)(N[1]) )
            (( $#src )) && return 0
            d=${d:h}
        done
    done
    return 1
}

_jump_zoxide_add() {
    _jump_is_problem_dir || zoxide add -- "$PWD"
}

eval "$(zoxide init zsh --hook none)"
(( ${chpwd_functions[(Ie)_jump_zoxide_add]} )) || chpwd_functions+=(_jump_zoxide_add)

c() {
    if (( $# )); then
        z "$@" || return
    fi
    code .
}

ci() {
    zi "$@" && code .
}

# --- キー割り当て -----------------------------------------------
# fzf で選んだあと、移動コマンドを入力して実行した形にする (履歴には残さない:
# 先頭の空白は hist_ignore_space で無視される)。こうするとプロンプトの更新や
# 移動時のフックが、手で打ったときと同じように動く。
_jump_widget() {   # $1: 選んだ場所に対して実行するコマンド
    local dir
    dir=$(zoxide query -i 2>/dev/null)
    if [[ -z $dir ]]; then
        zle reset-prompt
        return
    fi
    zle push-line   # 入力途中の文字を退避 (次のプロンプトで戻る)
    BUFFER=" $1 ${(q)dir}"
    zle accept-line
}
_jump_cd_widget()   { _jump_widget cd }
_jump_code_widget() { _jump_widget c }
zle -N _jump_cd_widget
zle -N _jump_code_widget
bindkey -M emacs '^G' _jump_cd_widget
bindkey -M viins '^G' _jump_cd_widget
bindkey -M emacs '^O' _jump_code_widget
bindkey -M viins '^O' _jump_code_widget
