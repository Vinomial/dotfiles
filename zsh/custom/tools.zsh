# CLI ツール (eza / bat / fd / ripgrep) を使う設定
#
# 本体は ./bin/install-tools で zsh/vendor/bin に取得する。
# 入っていないツールの設定は飛ばすので、無い環境でもエラーにはならない。

# --- eza (ls の代わり) ---------------------------------------
# oh-my-zsh の l / ll / la も eza に置き換える。--git で git の状態列が出る。
# アイコンを出したいとき (Nerd Font が必要) は export EZA_ICONS_AUTO=1
if (( $+commands[eza] )); then
    alias ls='eza --group-directories-first'
    alias l='eza -la --git --group-directories-first'
    alias ll='eza -l --git --group-directories-first'
    alias la='eza -la --git --group-directories-first'
    alias lt='eza --tree --level=2 --group-directories-first --git-ignore'
fi

# --- bat (色付きの cat) --------------------------------------
# cat は置き換えない (スクリプトやコピー用途で素の出力が欲しいことがあるため)。
# ファイルを眺めるときは bat を使う。
if (( $+commands[bat] )); then
    export BAT_STYLE='numbers,changes,header'
fi

# --- fzf を fd で速くし、プレビューを付ける ------------------
# fd は .gitignore を見て node_modules などを飛ばすので、Ctrl-T や ** 補完が速くなる。
if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    _fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1" }
    _fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1" }
fi
export FZF_CTRL_T_OPTS="--preview 'fzf-preview {}' --preview-window=right,55%"
export FZF_ALT_C_OPTS="--preview 'fzf-preview {}' --preview-window=right,55%"

# --- gtrash (ゴミ箱) -----------------------------------------
#   del <ファイル...>   ゴミ箱へ移す (rm と違って後から戻せる)
#   undel               ゴミ箱の中身を選んで元の場所へ戻す
#   gtrash prune --day 30   30 日より古いものを完全に消す
# rm 自体は置き換えない (スクリプトや他人の手順と動きが変わらないように)。
if (( $+commands[gtrash] )); then
    alias del='gtrash put'
    alias undel='gtrash restore'
fi

# --- fkill: プロセスを選んで終了 ------------------------------
#   fkill [シグナル]   CPU 使用率の高い順に並べ、選んだもの (Tab で複数) に送る。既定は TERM
fkill() {
    local sig=${1:-TERM}
    local -a pids
    pids=( ${(f)"$(
        ps -u $USER -o pid,ppid,etime,%cpu,%mem,cmd --sort=-%cpu \
            | fzf --multi --header-lines=1 --prompt="kill -$sig> " \
                --preview 'ps -o pid,lstart,cmd --no-headers -p {1}' \
                --preview-window=down,3,wrap \
            | awk '{print $1}'
    )"} )
    (( $#pids )) || return 0
    kill -$sig $pids && print -r -- "kill -$sig: $pids"
}
