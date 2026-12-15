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
# Tab 補完 (fzf-tab) の中でも → でフォルダに入れる (plugins.zsh の continuous-trigger)。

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
