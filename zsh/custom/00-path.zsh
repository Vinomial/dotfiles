# PATH の設定 (ZSH_CUSTOM の中で最初に読まれるよう 00- を付けている)
#
#   zsh/vendor/bin      ./bin/install-tools が取得したツール (zoxide, eza, bat, fd, rg)
#   zsh/vendor/fzf/bin  ./bin/install-fzf が取得した fzf
#   zsh/libexec         fzf のプレビューなど、設定の中から呼ぶ小さなスクリプト

typeset -U path   # 重複を除く (plugins.zsh も fzf を足すため)
() {
    local zsh_dir=${${(%):-%x}:A:h:h}
    path=($zsh_dir/libexec $zsh_dir/vendor/bin(N/) $zsh_dir/vendor/fzf/bin(N/) $path)
}
