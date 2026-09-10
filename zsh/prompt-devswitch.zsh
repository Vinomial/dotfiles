# zsh プロンプトの開発用オートスイッチ
#
# ~/.zshrc からはこのファイルを source する:
#   source "$HOME/Github/personal/dotfiles/zsh/prompt-devswitch.zsh"
#
# 通常は zsh/prompt.zsh (安定版) を使う。
# このリポジトリのディレクトリ配下に cd している間だけ zsh/prompt.dev.zsh
# (開発版) に切り替わり、出ると安定版に自動で戻る。
# 開発版が完成したら ./bin/promote-prompt で prompt.zsh へ反映する。
#
# 自動切替なしで安定版だけ使いたい場合は、代わりに prompt.zsh を直接 source する。

# このファイルのあるディレクトリ / リポジトリルート
_PROMPT_DIR=${${(%):-%x}:A:h}
_PROMPT_REPO_ROOT=${_PROMPT_DIR:h}
_PROMPT_STABLE_FILE=${_PROMPT_DIR}/prompt.zsh
_PROMPT_DEV_FILE=${_PROMPT_DIR}/prompt.dev.zsh

# 開発版のとき左端に [dev] を付ける (0 で無効化)
: ${_PROMPT_DEV_MARKER:=1}

_PROMPT_MODE=""

_prompt_load_stable() {
    source "$_PROMPT_STABLE_FILE"
    _PROMPT_MODE=stable
}

_prompt_load_dev() {
    if [[ -r $_PROMPT_DEV_FILE ]]; then
        source "$_PROMPT_DEV_FILE"
    else
        source "$_PROMPT_STABLE_FILE"
    fi
    (( _PROMPT_DEV_MARKER )) && PROMPT="%B%F{magenta}[dev]%f%b ${PROMPT}"
    _PROMPT_MODE=dev
}

# cd のたびに呼ばれ、今いる場所に応じて安定版 / 開発版を切り替える。
# すでに目的のモードなら何もしない (毎 cd の再 source を避ける)。
_prompt_devswitch() {
    if [[ ${PWD:A}/ == ${_PROMPT_REPO_ROOT:A}/* ]]; then
        [[ $_PROMPT_MODE == dev ]] || _prompt_load_dev
    else
        [[ $_PROMPT_MODE == stable ]] || _prompt_load_stable
    fi
}
typeset -ga chpwd_functions
if [[ -z ${chpwd_functions[(r)_prompt_devswitch]} ]]; then
    chpwd_functions+=(_prompt_devswitch)
fi

# prompt.dev.zsh を編集したあと、同じディレクトリのまま今のシェルへ反映する。
prompt-reload() {
    _PROMPT_MODE=""
    _prompt_devswitch
    print -r -- "prompt: reloaded (${_PROMPT_MODE})"
}

# 起動時、現在のディレクトリで初期化
_prompt_devswitch
