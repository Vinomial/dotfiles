# ファイラーのように、矢印キーでフォルダをたどって移動する
#
#   Ctrl-N        今いる場所から始める。入力途中ならカーソル直前のパスから始める
#   nav [場所]    同じ画面をコマンドで開く
#
#   →       選んだフォルダの中へ
#   ←       一つ上へ (いたフォルダにカーソルを合わせる)
#   Enter   選んだフォルダへ移動する (ファイルなら VS Code で開く)
#           ./ を選ぶと今見ている場所へ移動する
#           何か入力している途中で Ctrl-N を押したときは、移動せずにパスを入力欄に入れる
#   Ctrl-O  選んだものを VS Code で開く
#   Alt-H   隠しファイルの表示を切り替える (NAV_HIDDEN=1 で最初から表示)
#   文字を打つと絞り込み、Esc でやめる
#
# Tab 補完 (fzf-tab) の中でも → でフォルダに入り、← で戻れる (plugins.zsh)。
# 入力欄でも、入力候補を → で確定して進んだパスを ← で 1 段戻せる (このファイルの最後)。

# 画面を出して選ばせる。選んだパス (絶対パス) を REPLY に、操作を NAV_ACTION に入れる。
# NAV_ACTION: pick (Enter) / code (Ctrl-O)。やめたときは 1 を返す。
_nav_pick() {
    local dir=${${1:-$PWD}:A} hidden=${NAV_HIDDEN:-0} focus= out key sel pos
    local -a dirs files lines
    while true; do
        if (( hidden )); then
            dirs=( $dir/*(DN-/:t) ) files=( $dir/*(DN^-/:t) )
        else
            dirs=( $dir/*(N-/:t) ) files=( $dir/*(N^-/:t) )
        fi
        lines=( ./ ${^dirs}/ $files )

        # ← で上がったときは、いたフォルダの位置から始める
        pos=1
        if [[ -n $focus ]]; then
            pos=${lines[(ie)$focus/]}
            (( pos > $#lines )) && pos=1
        fi

        out=$(print -rl -- $lines | fzf --no-multi --height=70% --layout=reverse --border \
                --prompt="${(D)dir%/}/ > " \
                --header='→ 中へ  ← 上へ  Enter 移動  Ctrl-O VS Code  Alt-H 隠しファイル' \
                --expect=right,left,alt-h,ctrl-o \
                --bind="load:pos($pos)" \
                --preview="fzf-preview ${(q)dir}/{}" --preview-window=right,55%) || return 1

        # --expect: 1 行目が押したキー (Enter なら空)、2 行目が選んだ行
        key=${out%%$'\n'*}
        sel=${out#*$'\n'}
        focus=
        case $key in
            right)
                [[ $sel != ./ && -d $dir/$sel ]] && dir=${${:-$dir/$sel}:A}
                ;;
            left)
                if [[ $dir != / ]]; then
                    focus=${dir:t}
                    dir=${dir:h}
                fi
                ;;
            alt-h)
                (( hidden = !hidden ))
                ;;
            ctrl-o)
                REPLY=${${:-$dir/$sel}:A} NAV_ACTION=code
                return 0
                ;;
            *)
                REPLY=${${:-$dir/$sel}:A} NAV_ACTION=pick
                return 0
                ;;
        esac
    done
}

nav() {
    _nav_pick "$@" || return 0
    if [[ $NAV_ACTION == code || ! -d $REPLY ]]; then
        code "$REPLY"
    else
        cd -- "$REPLY"
    fi
}

_nav_widget() {
    # カーソル直前の単語がフォルダなら、そこから始めて、選んだパスで置き換える
    local -a words=( ${(z)LBUFFER} )
    local word=${words[-1]} start=$PWD replace=0
    if [[ -n $word && $LBUFFER != *[[:space:]] && -d ${word/#\~/$HOME} ]]; then
        start=${word/#\~/$HOME}
        replace=1
    fi

    if ! _nav_pick $start; then
        zle reset-prompt
        return
    fi

    if [[ -z ${BUFFER//[[:space:]]/} ]]; then
        # 何も入力していない: 移動する (ファイルや Ctrl-O なら VS Code で開く)。
        # 打ったのと同じ形で実行し、プロンプトの更新などを通常どおり動かす
        # (先頭の空白で履歴には残さない)
        if [[ $NAV_ACTION == code || ! -d $REPLY ]]; then
            BUFFER=" code ${(q)REPLY}"
        else
            BUFFER=" cd -- ${(q)REPLY}"
        fi
        zle accept-line
    else
        # 入力途中: パスを入れる (今いる場所の下なら相対パスで)
        local p=$REPLY
        [[ $p == $PWD/* ]] && p=${p#$PWD/}
        [[ -d $REPLY ]] && p+=/
        if (( replace )); then
            LBUFFER=${LBUFFER%$word}${(q)p}
        else
            LBUFFER+=${(q)p}
        fi
        zle reset-prompt
    fi
}
zle -N _nav_widget
bindkey -M emacs '^N' _nav_widget
bindkey -M viins '^N' _nav_widget

# --- 入力欄の ← で、入力中のパスを一つ上に戻す ------------------------
# 入力候補 (zsh-autosuggestions) は Tab 補完の先頭の候補を出すので、→ で確定していくと
# フォルダを 1 段ずつ深く入っていける。その逆として、← で 1 段戻れるようにする。
# カーソルが行末にあり、最後の単語が / で終わる実在のフォルダのときだけ戻る
# (numa-timer/assets/ -> numa-timer/ -> 単語ごと消す)。それ以外はふつうのカーソル移動。
# 行末からカーソルを動かしたいときは Ctrl-B か Alt-B (単語単位) を使う。
_nav_path_up_or_backward_char() {
    if [[ -z $RBUFFER && -n $LBUFFER && $LBUFFER != *[[:space:]] ]]; then
        local -a words=( ${(z)LBUFFER} )
        local w=${words[-1]}
        local dir=${(Q)w}
        dir=${dir/#\~/$HOME}
        if [[ $w == */ && -d $dir ]]; then
            local p=${w%/}
            if [[ $p == */* ]]; then
                LBUFFER=${LBUFFER%$w}${p%/*}/
            else
                LBUFFER=${LBUFFER%$w}
            fi
            return
        fi
    fi
    zle backward-char
}
zle -N _nav_path_up_or_backward_char
() {
    local key
    for key in "${terminfo[kcub1]}" '^[[D' '^[OD'; do
        [[ -n $key ]] && bindkey -M emacs "$key" _nav_path_up_or_backward_char
    done
}
