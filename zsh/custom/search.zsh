# ファイルの中身を検索して VS Code で開く (ripgrep × fzf)
#
#   rgf [検索語]   入力するたびに ripgrep で検索し直し、右に該当行の前後を表示する。
#                  Enter で選んだ行を VS Code で開く (Tab で複数選択)。
#                  Ctrl-F で「検索結果をさらにあいまい検索で絞り込む」モードに切り替え、
#                  Ctrl-R で検索に戻る。
#
# 大文字を含むときだけ大文字小文字を区別する (--smart-case)。.gitignore にあるものは探さない。

rgf() {
    if (( ! $+commands[rg] )); then
        print -u2 "rgf: ripgrep (rg) が無い -> ./bin/install-tools"
        return 1
    fi
    local rg='rg --column --line-number --no-heading --color=always --smart-case --hidden --glob=!.git/'
    local preview='if command -v bat >/dev/null; then bat --color=always --style=numbers --highlight-line {2} -- {1}; else cat -n -- {1}; fi'
    local -a picked
    picked=( ${(f)"$(
        fzf --ansi --disabled --multi --query "$*" \
            --prompt='rg> ' --delimiter=: \
            --header='Enter: VS Code で開く  Tab: 複数選択  Ctrl-F: 結果を絞り込む  Ctrl-R: 検索に戻る' \
            --bind "start:reload:$rg -- {q} || true" \
            --bind "change:reload:sleep 0.1; $rg -- {q} || true" \
            --bind 'ctrl-f:unbind(change,ctrl-f)+change-prompt(filter> )+enable-search+clear-query+rebind(ctrl-r)' \
            --bind "ctrl-r:unbind(ctrl-r)+change-prompt(rg> )+disable-search+reload($rg -- {q} || true)+rebind(change,ctrl-f)" \
            --preview "$preview" \
            --preview-window='right,55%,+{2}+3/3,~3'
    )"} )
    (( $#picked )) || return 0

    # "ファイル:行:列:内容" から "ファイル:行:列" を取り出して code -g に渡す
    local -a targets
    local p
    for p in $picked; do
        targets+=( ${${(s.:.)p}[1]}:${${(s.:.)p}[2]}:${${(s.:.)p}[3]} )
    done
    code -g $targets
}
