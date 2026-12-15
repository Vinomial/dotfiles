# 履歴と補完の設定
#
# oh-my-zsh の lib/history.zsh と lib/completion.zsh が基本の設定を済ませている
# (share_history、大文字小文字を区別しない補完など)。ここには足りない分だけを書く。

# --- 履歴 -----------------------------------------------------
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_all_dups   # 同じコマンドは古い方を消して 1 つだけ残す
setopt hist_save_no_dups      # ファイルに保存するときも重複を書かない
setopt hist_find_no_dups      # 履歴を検索するとき同じものを何度も出さない
setopt hist_reduce_blanks     # 余分な空白を詰めて保存する

# --- 補完 -----------------------------------------------------
# 候補を ls と同じ色で表示する (fzf-tab もこの色を使う)
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# 候補のグループ名を表示する (fzf-tab の , . によるグループ切り替えに必要)
zstyle ':completion:*:descriptions' format '[%d]'
