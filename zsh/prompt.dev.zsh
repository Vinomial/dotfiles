# <<<DEV-ONLY
# ここは zsh プロンプトの「開発版」。このリポジトリのディレクトリ配下に
# cd している間だけ、これが使われる (zsh/prompt-devswitch.zsh が自動で切替)。
#
# ここを自由に編集し、`prompt-reload` で今のシェルに反映して見た目を確認する。
# いい感じになったら `./bin/promote-prompt` で prompt.zsh (安定版) へ反映して
# コミットする。この先頭の注記ブロックは promote 時に自動で取り除かれる。
# DEV-ONLY>>>

# zsh プロンプト設定 (v1)
#
# 1 行:  <パス> <branch><flags>  [✘ <code>]  ❯
#   ❯ の色 = 成功:緑 / 失敗:赤 / root:#。右端 (RPROMPT) = 実行時間(下限超) + 現在時刻
#
# 調整用の変数 (source 前 or ここで設定):
#   _PROMPT_CMD_TIME_MIN  実行時間を出す下限秒数            (既定 2)
#   _PROMPT_PATH_DEPTH    パスを末尾何階層まで出すか        (既定 4)
#   _PROMPT_GIT_EXTRA     untracked / ahead-behind / stash  (既定 1、重ければ 0)

setopt prompt_subst
zmodload zsh/datetime          # $EPOCHREALTIME
: ${_PROMPT_CMD_TIME_MIN:=2}
: ${_PROMPT_PATH_DEPTH:=4}
: ${_PROMPT_GIT_EXTRA:=1}

# パス表記: 末尾 N 階層まで、深いときは …/ を前置 (%(n~|true|false) を組み立て)
_prompt_pwd='%('$(( _PROMPT_PATH_DEPTH + 1 ))'~|…/%'$_PROMPT_PATH_DEPTH'~|%~)'

# SSH のときだけ user@host を前置 (ローカルでは出さない)
if [[ -n $SSH_CONNECTION || -n $SSH_TTY ]]; then
    _prompt_host="%F{242}%n@%m%f "
else
    _prompt_host=""
fi

# --- 実行時間 (preexec/precmd で計測) -----------------------------
_prompt_fmt_time() {
    local -F t=$1
    if (( t < 60 )); then
        (( t < 10 )) && printf '%.1fs' $t || printf '%ds' $t
    elif (( t < 3600 )); then
        printf '%dm%02ds' $(( t / 60 )) $(( t % 60 ))
    else
        printf '%dh%02dm' $(( t / 3600 )) $(( (t % 3600) / 60 ))
    fi
}

_prompt_preexec() { _prompt_cmd_start=$EPOCHREALTIME }
if [[ -z ${preexec_functions[(r)_prompt_preexec]} ]]; then
    preexec_functions+=(_prompt_preexec)
fi

# --- git 情報 (vcs_info + フック) --------------------------------
autoload -Uz vcs_info
zstyle ':vcs_info:*'     enable git
zstyle ':vcs_info:git:*' check-for-changes true          # 重い場合は false
zstyle ':vcs_info:git:*' stagedstr   '%F{green}+%f'
zstyle ':vcs_info:git:*' unstagedstr '%F{yellow}!%f'
# msg_0_ = ブランチ, msg_1_ = 状態フラグ (%c=staged %u=unstaged %m=misc)
zstyle ':vcs_info:git:*' formats       '%b' '%c%u%m'
zstyle ':vcs_info:git:*' actionformats '%b %F{red}%a%f' '%c%u%m'

if (( _PROMPT_GIT_EXTRA )); then
    zstyle ':vcs_info:git*+set-message:*' hooks git-untracked git-aheadbehind git-stash
fi

# これらは vcs_info の formats/actionformats それぞれで呼ばれる。
# misc(%m) を含むのは 2 番目 (index 1) だけなので、そこ以外は何もしない
# (でないと ? などが二重に付く)。
+vi-git-untracked() {
    emulate -L zsh
    (( $1 == 1 )) || return 0
    [[ -n $(git ls-files --others --exclude-standard 2>/dev/null | head -1) ]] \
        && hook_com[misc]+='%F{cyan}?%f'
}
+vi-git-aheadbehind() {
    emulate -L zsh
    (( $1 == 1 )) || return 0
    local ahead behind
    ahead=$(git rev-list --count '@{upstream}..HEAD' 2>/dev/null)
    behind=$(git rev-list --count 'HEAD..@{upstream}' 2>/dev/null)
    (( ahead  )) && hook_com[misc]+=" %F{blue}⇡${ahead}%f"
    (( behind )) && hook_com[misc]+=" %F{blue}⇣${behind}%f"
}
+vi-git-stash() {
    emulate -L zsh
    (( $1 == 1 )) || return 0
    local n
    n=$(git stash list 2>/dev/null | wc -l)
    (( n )) && hook_com[misc]+=" %F{242}≡${n}%f"
}

# --- precmd: 終了ステータス / 実行時間 / git をまとめて組み立てる ---
_prompt_precmd() {
    local exit_status=$?

    # 実行時間: 下限を超えたときだけ RPROMPT 用の文字列を作る。
    # ( %F{...} の } が ${x:+...} の閉じ括弧と衝突するので RPROMPT 側では組み立てない )
    _prompt_rtime=""
    if (( ${+_prompt_cmd_start} )); then
        local -F elapsed=$(( EPOCHREALTIME - _prompt_cmd_start ))
        unset _prompt_cmd_start
        (( elapsed >= _PROMPT_CMD_TIME_MIN )) \
            && _prompt_rtime="%F{yellow}$(_prompt_fmt_time $elapsed)%f  "
    fi

    # 入力記号は色コードごと組み立てる (PROMPT 本体で %F{${x}} と入れ子にすると
    #  } の対応が壊れるため)
    if (( exit_status )); then
        _prompt_status="%F{red}✘ ${exit_status}%f "
        _prompt_sym="%F{red}%(!.#.❯)%f"
    else
        _prompt_status=""
        _prompt_sym="%F{green}%(!.#.❯)%f"
    fi

    vcs_info
    if [[ -n $vcs_info_msg_0_ ]]; then
        local flags=$vcs_info_msg_1_
        if [[ -z ${flags// /} ]]; then
            flags=" %F{green}✔%f"          # 変更なし
        else
            flags=" ${flags}"               # ブランチ名との間に 1 スペース
        fi
        _prompt_git=" %F{yellow}%B ${vcs_info_msg_0_}%b%f${flags}"
    else
        _prompt_git=""
    fi
}
if [[ -z ${precmd_functions[(r)_prompt_precmd]} ]]; then
    precmd_functions+=(_prompt_precmd)
fi

# --- プロンプト本体 (1 行) --------------------------------------
PROMPT='${_prompt_host}%F{blue}${_prompt_pwd}%f${_prompt_git} ${_prompt_status}${_prompt_sym} '

# 右側: 実行時間 (下限超のみ) + 現在時刻
RPROMPT='${_prompt_rtime}%F{242}%*%f'

# 読み込み直後にも 1 度回してセグメントを埋める (prompt-reload 後の 1 フレーム対策)
_prompt_precmd
