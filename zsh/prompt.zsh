# zsh プロンプト設定
#
# ~/.zshrc から oh-my-zsh.sh を読み込んだ後に
#   source "$HOME/Github/personal/dotfiles/zsh/prompt.zsh"
# で読み込む。ZSH_THEME="" にして oh-my-zsh のテーマは使わず、
# このファイルだけで PROMPT / RPROMPT を管理する。
# (competitive-env.zsh と同じ「~/.zshrc は薄いまま、リポジトリ管理の
#  ファイルを source する」方式)
#
# 初期状態は oh-my-zsh の "clean" テーマの見た目をそのまま再現している。
# ここから自由に手を入れていく。

setopt prompt_subst

# --- git 情報 (vcs_info) --------------------------------------------
# oh-my-zsh の git_prompt_info の代わりに zsh 組み込みの vcs_info を使う
autoload -Uz vcs_info
zstyle ':vcs_info:*'     enable git
zstyle ':vcs_info:git:*' check-for-changes true   # 重い場合は false にする
zstyle ':vcs_info:git:*' stagedstr   '✗'
zstyle ':vcs_info:git:*' unstagedstr '✗'
# msg_0_ = ブランチ名, msg_1_ = 未コミット印 (✗ または空)
zstyle ':vcs_info:git:*' formats       '%b' '%c%u'
zstyle ':vcs_info:git:*' actionformats '%b|%a' '%c%u'

# precmd で vcs_info を回し、git セグメントを組み立てて _prompt_git に入れる。
# ( ) = 太字青 / branch = 太字黄 / ✗ = 太字赤。リポジトリ外なら空。
_prompt_precmd() {
    vcs_info
    if [[ -n $vcs_info_msg_0_ ]]; then
        _prompt_git="%B%F{blue}(%F{yellow}${vcs_info_msg_0_}%F{red}${vcs_info_msg_1_}%F{blue})%f%b "
    else
        _prompt_git=""
    fi
}
precmd_functions+=(_prompt_precmd)

# --- プロンプト本体 -----------------------------------------------
# 例:  binomial:competitive-env/ (main) $
#   %n            ユーザー名 (太字白)
#   %c/           カレントディレクトリの末尾1階層 + "/" (太字青)
#   ${_prompt_git} git リポジトリ内でのみ "(branch✗) "
#   %(!.#.$)      root なら "#"、それ以外は "$"
PROMPT='%B%F{white}%n%f%b:%B%F{blue}%c/%f%b ${_prompt_git}%(!.#.$) '

# 右側に現在時刻 [HH:MM:SS]
RPROMPT='[%*]'
