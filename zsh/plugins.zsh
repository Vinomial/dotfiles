# zsh 入力補助プラグイン
#
# ~/.zshrc の (oh-my-zsh.sh より後の) 末尾で source する:
#   source "$HOME/Github/personal/dotfiles/zsh/plugins.zsh"
#
# 本体は git submodule (zsh/vendor/*)。初回は:
#   git submodule update --init --recursive
#   ./bin/install-fzf            # fzf バイナリの取得
#
# 読み込み順は各プラグインの推奨に従う:
#   fzf → fzf-tab → autosuggestions → syntax-highlighting → history-substring-search

(( ${+_ZSH_PLUGINS_LOADED} )) && return
_ZSH_PLUGINS_LOADED=1

_zp_dir=${0:A:h}/vendor
_zp_missing=()
_zp_have() { [[ -r $1 ]] || { _zp_missing+=("${1:t}"); return 1; }; }

# --- fzf (バイナリ + 補完 + キーバインド) -----------------------
# 普段は zsh/path.zsh で PATH に入っている。PATH を変えるとコマンドの探し直しが
# 起きて遅くなるので、入っていないときだけ足す。
if [[ -x $_zp_dir/fzf/bin/fzf ]] && (( ! ${path[(Ie)$_zp_dir/fzf/bin]} )); then
    path=($_zp_dir/fzf/bin $path)
fi
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'
    _zp_have $_zp_dir/fzf/shell/completion.zsh   && source $_zp_dir/fzf/shell/completion.zsh
    _zp_have $_zp_dir/fzf/shell/key-bindings.zsh && source $_zp_dir/fzf/shell/key-bindings.zsh
else
    _zp_missing+=("fzf(binary)")
fi

# --- fzf-tab (Tab 補完を fzf UI に) ----------------------------
# compinit の後、compdef を呼ぶプラグインの後、下の 2 つより前に読む
if _zp_have $_zp_dir/fzf-tab/fzf-tab.plugin.zsh; then
    source $_zp_dir/fzf-tab/fzf-tab.plugin.zsh
    zstyle ':fzf-tab:*' switch-group ',' '.'
    # → で選んだものを確定して、すぐに続きを補完する (フォルダならその中へ入れる)。既定は /
    zstyle ':fzf-tab:*' continuous-trigger 'right'

    # ← で一つ上のフォルダの補完に戻る。fzf-tab にはこの機能が無いので、
    #   1. 補完の画面で ← を押すと、目印のファイルを作って画面を閉じる
    #   2. Tab の処理を包み、目印があれば入力中のパスを一つ上に書き換えて、補完を開き直す
    # パスでない補完 (git のサブコマンドなど) で入力を壊さないよう、パスに / を含むときか、
    # パスを取るコマンド (FTB_UP_COMMANDS) のときだけ戻る。
    typeset -g _FTB_UP_FLAG=${TMPDIR:-/tmp}/zsh-ftb-up.$$
    zstyle ':fzf-tab:*' fzf-bindings "left:execute-silent(touch ${(q)_FTB_UP_FLAG})+abort"
    (( ${+FTB_UP_COMMANDS} )) || typeset -ga FTB_UP_COMMANDS=(
        cd z ls l ll la lt eza tree code cat bat less vim nvim nano
        cp mv rm del mkdir rmdir open nav source
    )

    # 入力中のパス $1 の一つ上を REPLY に入れる (空は今いる場所)。上が無ければ 1 を返す
    _ftb_up_path() {
        local w=$1 base p
        if [[ $w == */ ]]; then
            base=$w
        elif [[ $w == */* ]]; then
            base=${w%/*}/            # 打ちかけの名前は捨てて、そのフォルダから
        else
            base=
        fi
        if [[ -z $base ]]; then
            REPLY=../
        elif [[ $base == / ]]; then
            return 1
        elif [[ -z ${base//..\//} ]]; then
            REPLY=$base../           # ../ や ../../ はさらに上へ
        else
            p=${base%/}
            if [[ $p == '~' ]]; then
                REPLY=${HOME:h}/
            elif [[ $p == */* ]]; then
                REPLY=${p%/*}/       # Github/personal -> Github/、/usr -> /
            else
                REPLY=               # ahc -> 今いる場所
            fi
        fi
    }

    _ftb_complete_with_up() {
        local -a words
        local w
        rm -f -- $_FTB_UP_FLAG
        zle fzf-tab-complete
        while [[ -e $_FTB_UP_FLAG ]]; do
            rm -f -- $_FTB_UP_FLAG
            words=( ${(z)LBUFFER} )
            [[ $LBUFFER == *[[:space:]] ]] && w= || w=${words[-1]}
            [[ $w == */* ]] || (( ${FTB_UP_COMMANDS[(Ie)$words[1]]} )) || break
            _ftb_up_path "$w" || break
            LBUFFER=${LBUFFER%$w}$REPLY
            zle fzf-tab-complete
        done
    }
    zle -N _ftb_complete_with_up
    bindkey -M emacs '^I' _ftb_complete_with_up
    bindkey -M viins '^I' _ftb_complete_with_up
    # 移動先やファイルを開くコマンドの補完では、中身をプレビューする
    # (fzf-preview は zsh/libexec。ディレクトリなら一覧と README、ファイルなら中身)
    zstyle ':fzf-tab:complete:(cd|z|__zoxide_z|code|cat|bat|less|vim|nvim):*' \
        fzf-preview 'fzf-preview $realpath'
fi

# --- zsh-autosuggestions (予測補完) ---------------------------
# strategy=completion: 履歴からの推測ではなく、Tab を押したときに出る
# 補完候補の先頭を使う (cd なら実在するディレクトリ名になる)。非同期実行。
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'
ZSH_AUTOSUGGEST_STRATEGY=(completion)
if _zp_have $_zp_dir/zsh-autosuggestions/zsh-autosuggestions.zsh; then
    source $_zp_dir/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# --- zsh-syntax-highlighting (末尾付近で) --------------------
if _zp_have $_zp_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; then
    source $_zp_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# --- zsh-history-substring-search (↑ で部分一致履歴) ----------
# syntax-highlighting より後に読む (公式推奨)
if _zp_have $_zp_dir/zsh-history-substring-search/zsh-history-substring-search.zsh; then
    source $_zp_dir/zsh-history-substring-search/zsh-history-substring-search.zsh
    bindkey "${terminfo[kcuu1]:-^[[A}" history-substring-search-up
    bindkey "${terminfo[kcud1]:-^[[B}" history-substring-search-down
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
fi

if (( ${#_zp_missing} )); then
    print -u2 "zsh/plugins.zsh: 未取得 -> ${_zp_missing[*]}"
    print -u2 "  git submodule update --init --recursive && ./bin/install-fzf"
fi
unset _zp_dir _zp_missing
unfunction _zp_have
