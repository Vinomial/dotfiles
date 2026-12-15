# リポジトリをクローンして VS Code で開く
#
#   gcl <URL | owner/repo>
#     gcl https://github.com/owner/repo
#     gcl git@github.com:owner/repo.git
#     gcl owner/repo                      (GitHub。GCL_PROTOCOL で ssh / https を選ぶ)
#
# 置き場所は ~/Github/<グループ>/<repo>。グループは owner から次の順に決める。
#   1. GCL_OWNER_DIRS に書いた対応 (自分のアカウント -> personal など)
#   2. ~/Github/<owner> というフォルダがあればそこ (組織など)
#   3. どれでもなければ external
# 既にあればクローンせずに移動して開く。移動先は zoxide にも記録される。
#
# 設定は ~/.zshrc.local で上書きできる。
# oh-my-zsh の git プラグインの gcl (git clone --recurse-submodules) を置き換える。
# サブモジュールも一緒に取得するのはそのまま。

: ${GCL_ROOT:=$HOME/Github}
: ${GCL_PROTOCOL:=ssh}
: ${GCL_DEFAULT_DIR:=external}
(( ${+GCL_OWNER_DIRS} )) || typeset -gA GCL_OWNER_DIRS=( [Vinomial]=personal )

unalias gcl 2>/dev/null

gcl() {
    if (( $# != 1 )); then
        print -u2 "使い方: gcl <URL | owner/repo>"
        return 1
    fi
    local src=$1 url p
    p=${${src%/}%.git}
    if [[ $p == *://* ]]; then          # https://host/owner/repo
        p=${${p#*://}#*/}
        url=$src
    elif [[ $p == *@*:* ]]; then        # git@host:owner/repo
        p=${p#*:}
        url=$src
    elif [[ $p == */* ]]; then          # owner/repo
        if [[ $GCL_PROTOCOL == https ]]; then
            url="https://github.com/$p.git"
        else
            url="git@github.com:$p.git"
        fi
    else
        print -u2 "gcl: owner/repo の形になっていない: $src"
        return 1
    fi

    local owner=${p%%/*} repo=${p##*/} group
    if [[ -n ${GCL_OWNER_DIRS[$owner]} ]]; then
        group=${GCL_OWNER_DIRS[$owner]}
    elif [[ -d $GCL_ROOT/$owner ]]; then
        group=$owner
    else
        group=$GCL_DEFAULT_DIR
    fi
    local dest=$GCL_ROOT/$group/$repo

    if [[ -d $dest ]]; then
        print -P "%F{242}既にある: $dest%f"
    else
        git clone --recurse-submodules -- "$url" "$dest" || return
    fi
    cd -- "$dest" && code .
}
