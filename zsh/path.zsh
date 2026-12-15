# PATH の設定 (zsh/zshrc から、oh-my-zsh より前に 1 回だけ読み込む)
#
#   zsh/libexec         設定の中から呼ぶ小さなスクリプト (fzf-preview など)
#   zsh/vendor/bin      ./bin/install-tools が取得したツール
#   zsh/vendor/fzf/bin  ./bin/install-fzf が取得した fzf
#
# PATH は起動の途中で変えないようにしている。zsh は PATH が変わると、次にコマンドを
# 探すときに PATH の全フォルダを読み直すため。
#
# --- WSL: Windows 側のフォルダを PATH から外す ----------------------
# WSL は Windows の PATH (/mnt/c/...) を足すが、そこを読むのは遅い
# (26 フォルダで約 0.2 秒。起動のたびにかかる)。そこで:
#   - よく使う Windows のコマンド (WIN_COMMANDS) は zsh/vendor/winbin にリンクを作って PATH に入れる
#   - それ以外の Windows のコマンドも、名前で打てば外したフォルダから探して実行する
#     (command_not_found_handler。zsh で直接打ったときだけで、スクリプトからは見えない)
#   - Windows 側でアプリを入れ直したときなどは win-rehash で winbin を作り直す
# 外したくなければ ~/.zshenv に DOTFILES_KEEP_WINDOWS_PATH=1 と書く。

typeset -U path
path=($DOTFILES/zsh/libexec $DOTFILES/zsh/vendor/bin(N/) $DOTFILES/zsh/vendor/fzf/bin(N/) $path)

if [[ -n $WSL_DISTRO_NAME && -z $DOTFILES_KEEP_WINDOWS_PATH ]]; then
    typeset -ga WIN_PATH=( ${(M)path:#/mnt/[a-z]/*} )
    path=( ${path:#/mnt/[a-z]/*} )

    (( ${+WIN_COMMANDS} )) || typeset -ga WIN_COMMANDS=(
        code explorer.exe clip.exe cmd.exe powershell.exe wt.exe wsl.exe notepad.exe
    )
    typeset -g _WINBIN=$DOTFILES/zsh/vendor/winbin

    # WIN_COMMANDS を WIN_PATH から (PATH と同じ順で) 探し、winbin にリンクを作る
    win-rehash() {
        rm -rf -- $_WINBIN
        mkdir -p -- $_WINBIN
        local c d
        for c in $WIN_COMMANDS; do
            for d in $WIN_PATH; do
                if [[ -f $d/$c && -x $d/$c ]]; then
                    ln -s -- $d/$c $_WINBIN/$c
                    break
                fi
            done
        done
        hash -r
    }
    [[ -d $_WINBIN ]] || win-rehash
    path+=($_WINBIN)

    # 外したフォルダから Windows のコマンドを探す。見つかれば REPLY にパスを入れる
    _win_command_find() {
        local d c
        for d in $WIN_PATH; do
            for c in $1 $1.exe; do
                if [[ -f $d/$c && -x $d/$c ]]; then
                    REPLY=$d/$c
                    return 0
                fi
            done
        done
        return 1
    }

    # command_not_found_handler に組み込む。他の設定 (competitive-env など) が
    # 先に定義していれば、Windows のコマンドが見つからなかったときにそちらへ渡す。
    # 他の設定に上書きされないよう、zsh/zshrc の最後の方で呼ぶ。
    _win_hook_command_not_found() {
        if (( $+functions[command_not_found_handler] )) \
            && [[ $functions[command_not_found_handler] != *_win_command_find* ]]; then
            functions -c command_not_found_handler _win_cnf_prev
        fi
        command_not_found_handler() {
            if _win_command_find "$1"; then
                "$REPLY" "${@:2}"
                return
            fi
            if (( $+functions[_win_cnf_prev] )); then
                _win_cnf_prev "$@"
                return
            fi
            print -u2 "zsh: command not found: $1"
            return 127
        }
    }
fi
