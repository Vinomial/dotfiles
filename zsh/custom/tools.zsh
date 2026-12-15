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
