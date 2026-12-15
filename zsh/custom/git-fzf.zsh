# git の操作を fzf で選んで行う
#
#   gsw     ブランチを選んで切り替える (リモートだけにあるブランチも選べる)
#   ga      変更されたファイルを選んで git add (Tab で複数選択)
#   gcode   変更されたファイルを選んで VS Code で開く (Tab で複数選択)
#   glf     コミット履歴を眺める (右に差分。Enter で全体を表示、Ctrl-Y でハッシュをコピー)
#
# gsw と ga は oh-my-zsh の git プラグインの短縮形 (git switch / git add) を置き換える。
# 引数を付ければ今までどおり git switch / git add として動き、引数なしのときだけ fzf を出す。
# fzf は呼んだときに探すので、読み込み時点で PATH に無くてもよい。

unalias gsw ga 2>/dev/null

_gfzf_in_repo() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
        || { print -u2 "git リポジトリの中ではない"; return 1 }
}

gsw() {
    if (( $# )); then
        git switch "$@"
        return
    fi
    _gfzf_in_repo || return

    # 最近コミットされた順。ローカルに同名があるリモートブランチと、今のブランチは除く。
    local cur r
    local -a locals remotes only_remote
    cur=$(git branch --show-current)
    locals=( ${(f)"$(git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads)"} )
    remotes=( ${(f)"$(git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/remotes)"} )
    for r in ${(M)remotes:#*/*}; do
        [[ $r == */HEAD ]] && continue
        (( ${locals[(Ie)${r#*/}]} )) || only_remote+=($r)
    done
    locals=( ${locals:#$cur} )

    local branch
    branch=$(print -l -- $locals $only_remote | fzf --no-multi --prompt="switch ($cur)> " \
        --preview 'git log --oneline --graph --color=always --decorate -30 {}') || return

    # リモートのブランチは、名前から remote/ を外して git switch に渡すと
    # 追跡ブランチを作って切り替えてくれる
    (( ${locals[(Ie)$branch]} )) || branch=${branch#*/}
    git switch "$branch"
}

# 変更されたファイルを fzf で選ぶ (右に差分。新しいファイルは中身)。選んだもののパス (リポジトリ直下からの相対) を 1 行ずつ出す。
# 引数は fzf のプロンプト。
_gfzf_pick_changed() {
    local top=$1 prompt=$2
    # status の "XY path" (改名は "XY old -> new") を "XY<TAB>path" にする
    git -C "$top" status --porcelain=v1 --untracked-files=all \
        | sed -E 's/^(..) (.* -> )?/\1\t/' \
        | fzf --multi --delimiter='\t' --prompt="$prompt> " \
            --header='Tab で複数選択' \
            --preview "cd ${(q)top} && if [ -n \"\$(git diff HEAD -- {2} 2>/dev/null | head -c1)\" ]; \
                       then git diff --color=always HEAD -- {2} | diff-view; else fzf-preview {2}; fi" \
            --preview-window=right,60% \
        | cut -f2
}

ga() {
    if (( $# )); then
        git add "$@"
        return
    fi
    _gfzf_in_repo || return
    local top
    top=$(git rev-parse --show-toplevel)
    local -a files
    files=( ${(f)"$(_gfzf_pick_changed $top add)"} )
    (( $#files )) || return 0
    git -C "$top" add -- $files && git status --short
}

gcode() {
    _gfzf_in_repo || return
    local top f
    top=$(git rev-parse --show-toplevel)
    local -a files
    for f in ${(f)"$(_gfzf_pick_changed $top code)"}; do
        [[ -e $top/$f ]] && files+=($top/$f)   # 削除されたファイルは開けないので除く
    done
    (( $#files )) || return 0
    code $files
}

glf() {
    _gfzf_in_repo || return
    # 行の中で最初に出てくる 7 桁以上の16進数がコミットのハッシュ (先頭は --graph の記号)
    local hash_of='grep -oE "\b[0-9a-f]{7,}\b" <<< {} | head -1'
    local out
    out=$(git log --graph --color=always \
            --format='%C(auto)%h%d %s %C(242)%cr  %an%C(reset)' "$@" \
        | fzf --ansi --no-sort --no-multi --tiebreak=index --prompt='log> ' \
            --header='Enter: 全体を表示  Ctrl-Y: ハッシュをコピーして終了' \
            --preview "h=\$($hash_of); [ -n \"\$h\" ] && git show --color=always --stat --patch \$h | diff-view" \
            --preview-window=right,60% \
            --bind "enter:execute:h=\$($hash_of); [ -n \"\$h\" ] && git show \$h" \
            --expect=ctrl-y) || return 0
    # --expect: 1 行目が押したキー、2 行目が選んだ行
    [[ ${out%%$'\n'*} == ctrl-y ]] || return 0
    local h
    h=$(grep -oE '\b[0-9a-f]{7,}\b' <<< ${out#*$'\n'} | head -1)
    [[ -n $h ]] || return 0
    print -rn -- $h | clipcopy
    print -r -- "copied: $h"
}
