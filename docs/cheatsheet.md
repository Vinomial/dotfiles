# zsh 早見表

この dotfiles で使えるキー操作とコマンドの一覧。自作のもの（★）と、oh-my-zsh・プラグイン・ツールが
最初から用意しているものをまとめている。設定の詳しい説明は [README](../README.md) を参照。

---

## 1. キー操作

### 入力欄で

| キー | 動作 |
|---|---|
| `Ctrl-G` ★ | よく行く場所を fzf で選んで移動（zoxide） |
| `Ctrl-O` ★ | よく行く場所を fzf で選んで移動し、VS Code で開く |
| `Ctrl-N` ★ | ファイラーのようにフォルダをたどる（下の「Ctrl-N の画面で」） |
| `Ctrl-R` | コマンド履歴を fzf で検索 |
| `Ctrl-T` | ファイルを fzf で選んで入力欄に入れる（右に中身を表示） |
| `Alt-C` | フォルダを fzf で選んで移動 |
| `↑` / `↓` | 入力途中の文字を含む履歴を前 / 次へ |
| `→` / `End` | 薄い文字の入力候補を確定（フォルダなら 1 段ずつ深く入れる） |
| `←` ★ | 行末が `/` で終わるフォルダなら 1 段戻る。それ以外はふつうのカーソル移動 |
| `Esc` `Esc` | 今の行（空なら直前のコマンド）の先頭に `sudo` を付ける |
| `Tab` | 補完を fzf で表示（下の「Tab 補完の画面で」） |
| `Ctrl-B` / `Alt-B` | 1 文字 / 1 単語、左へ（行末で `←` が「戻る」になるときに使う） |

### Tab 補完の画面で

| キー | 動作 |
|---|---|
| 文字を打つ | 絞り込み |
| `Enter` | 確定 |
| `→` ★ | 確定して、すぐに続きを補完（フォルダの中へ入る） |
| `←` ★ | 一つ上のフォルダの補完に戻る（パスの補完のとき） |
| `,` / `.` | 候補のグループを切り替え |
| `Esc` | やめる |

### Ctrl-N（`nav`）の画面で ★

| キー | 動作 |
|---|---|
| `→` / `←` | 選んだフォルダの中へ / 一つ上へ |
| `Enter` | 選んだフォルダへ移動（ファイルなら VS Code で開く。`./` は今見ている場所） |
| `Ctrl-O` | 選んだものを VS Code で開く |
| `Alt-H` | 隠しファイルの表示を切り替え |
| 文字を打つ / `Esc` | 絞り込み / やめる |

入力途中で `Ctrl-N` を押すと、移動せずに選んだパスを入力欄に入れる。

---

## 2. 移動

| コマンド | 動作 |
|---|---|
| `z キーワード` | よく行く場所のうち、キーワードを含むところへ移動（`z dot`、`z club rules`） |
| `zi [キーワード]` | 候補を fzf で選んで移動 |
| `c [キーワード]` ★ | 移動して VS Code で開く。引数なしなら今いる場所を開く |
| `ci [キーワード]` ★ | fzf で選んで移動し、VS Code で開く |
| `nav [場所]` ★ | `Ctrl-N` と同じ画面をコマンドで開く |
| `cdw [パス]` ★ | Windows 形式のパス（`C:\...`）へ移動。引数なしならクリップボードから |
| `gcl <URL\|owner/repo>` ★ | `~/Github/<グループ>/<repo>` にクローンして VS Code で開く |
| `grt` | git リポジトリの一番上へ移動 |
| `-` | 直前にいた場所へ戻る（`cd -`） |
| `...` / `....` | 2 つ / 3 つ上へ（`......` まで） |
| `d` | 最近いた場所の一覧（番号付き） |
| `1` 〜 `9` | `d` の一覧の番号の場所へ移動 |
| `take 名前` / `mkcd 名前` | フォルダを作って移動 |
| `md 名前` / `rd 名前` | フォルダを作る（`mkdir -p`）/ 消す（`rmdir`） |

移動するたびに中身を自動で表示する ★（80 項目を超えるときは件数だけ）。

---

## 3. ファイル・検索

| コマンド | 動作 |
|---|---|
| `rgf [検索語]` ★ | 中身を検索して、選んだ行を VS Code で開く。`Ctrl-F` で結果を絞り込み、`Ctrl-R` で検索に戻る |
| `ls` / `ll` / `l`（`la`） | 一覧 / 詳しい一覧 / 隠しファイルも（eza。git の状態列付き） |
| `lt` | 2 階層までのツリー表示（`.gitignore` にあるものは除く） |
| `bat ファイル` | 色付き・行番号付きで表示 |
| `fd パターン` | ファイルを名前で探す（`.gitignore` にあるものは除く） |
| `rg パターン` | ファイルの中身を検索 |
| `tldr コマンド` | コマンドの使い方を例で表示（`tldr tar`） |
| `x ファイル` | 圧縮ファイルを形式を気にせず展開 |
| `copypath [パス]` | パスをクリップボードへ（引数なしなら今いる場所） |
| `copyfile ファイル` | ファイルの中身をクリップボードへ |
| `del ファイル...` ★ | ゴミ箱へ移す（`rm` と違って戻せる） |
| `undel` ★ | ゴミ箱の中身を選んで元の場所へ戻す |
| `gtrash prune --day 30` | ゴミ箱の中の、30 日より古いものを完全に消す |
| `man コマンド` | マニュアル（色付き） |

---

## 4. git

### fzf で選ぶもの ★

| コマンド | 動作 |
|---|---|
| `gsw` | ブランチを選んで切り替え（リモートにしかないものも）。引数ありなら `git switch` |
| `ga` | 変更されたファイルを選んで `git add`（`Tab` で複数）。引数ありなら `git add` |
| `gcode` | 変更されたファイルを選んで VS Code で開く |
| `glf [log の引数]` | コミット履歴を眺める。`Enter` で全体、`Ctrl-Y` でハッシュをコピー |

### git のエイリアス ★（`git st` のように使う）

| コマンド | 動作 |
|---|---|
| `git st` | 短い status |
| `git lg` | グラフ付きの log |
| `git amend` | 直前のコミットに今の変更を足す（メッセージはそのまま） |
| `git undo` | 直前のコミットを取り消す（変更は残る） |
| `git unstage ファイル` | add を取り消す |

差分（`git diff` / `git show` / `git log -p`）は delta で行番号付きに表示される。`n` / `N` で次 / 前のファイルへ。

### oh-my-zsh の短縮形（よく使うもの。全部で約 200 個。一覧は `alias \| grep '^g'`）

| 短縮形 | 中身 |
|---|---|
| `g` | `git` |
| `gst` / `gss` / `gsb` | `git status` / 短い形 / 短い形 + ブランチ |
| `gaa` / `gapa` | `git add --all` / `git add --patch` |
| `gcmsg "..."` | `git commit --message` |
| `gc` / `gc!` / `gcn!` | `git commit --verbose` / 直前を修正 / 直前を修正（メッセージそのまま） |
| `gd` / `gds` | `git diff` / `git diff --staged` |
| `gco` / `gcb 名前` | `git checkout` / ブランチを作って切り替え |
| `gswc 名前` / `gswm` | `git switch --create` / main（master）へ切り替え |
| `gb` / `gba` / `gbd` | `git branch` / リモートも / 削除 |
| `gl` / `gpr` | `git pull` / `git pull --rebase` |
| `gp` / `gpsup` / `gpf` | `git push` / 初回 push（upstream 設定）/ 安全な強制 push |
| `gf` / `gfa` | `git fetch` / 全リモート・タグ・prune |
| `glo` / `glog` / `gloga` | 1 行 log / グラフ付き / 全ブランチ |
| `glg` | `git log --stat` |
| `gm` | `git merge` |
| `grb` / `grbi` / `grbc` / `grba` | rebase / 対話 / 続ける / やめる |
| `grs` / `grst` | `git restore` / `git restore --staged` |
| `grh` / `grhh` | `git reset` / `git reset --hard` |
| `gsta` / `gstp` / `gstl` | stash に退避 / 戻す / 一覧 |
| `gcp` | `git cherry-pick` |
| `gsh` | `git show` |
| `gwip` / `gunwip` | 作業中の変更を仮コミット / 取り消す |

---

## 5. WSL・Windows 連携 ★

| コマンド | 動作 |
|---|---|
| `open [パス\|URL]` | エクスプローラーや既定のアプリで開く（引数なしなら今いる場所） |
| `code パス` | VS Code で開く |
| `wtab` | 今いる場所で Windows Terminal の新しいタブを開く |
| `notify タイトル [本文]` | Windows の通知を出す（`make; notify 終わった`） |
| `pbcopy` / `pbpaste` | クリップボードへコピー / 貼り付け（`echo hi \| pbcopy`） |
| `win-rehash` | Windows のコマンドへのリンクを作り直す |

- 30 秒以上かかったコマンドが終わると、自動で Windows の通知が出る（成功 ✔ / 失敗 ✘）。
- Windows 側の PATH は外している。`ipconfig` などはそのまま打てば動くが、スクリプトからは見えない。
  スクリプトで使うものは `WIN_COMMANDS` に足して `win-rehash`。

---

## 6. その他

| コマンド | 動作 |
|---|---|
| `reload` | 設定を読み直す（`exec zsh`） |
| `fkill [シグナル]` ★ | プロセスを CPU 使用率順に並べて選んで終了（`Tab` で複数） |
| `zsh_stats` | よく使うコマンドの上位 20 個 |
| `history` | コマンド履歴 |
| `prompt-reload` | プロンプトの開発版を今のシェルに反映（dotfiles の中で） |
| `npmrd` / `npmrb` / `npmst` / `npmt` | `npm run dev` / `run build` / `start` / `test` |
| `npmR スクリプト` / `npmD パッケージ` / `npmg パッケージ` | `npm run` / 開発用に追加 / グローバルに追加 |

---

## 7. 設定を変えるときの変数

`~/.zshrc.local`（この PC だけ・git 管理外）に書く。`DOTFILES_KEEP_WINDOWS_PATH` だけは `~/.zshenv` に書く。

| 変数 | 既定 | 意味 |
|---|---|---|
| `AUTO_LS` / `AUTO_LS_MAX` | `1` / `80` | 移動したときの自動 ls（0 で止める）/ 件数だけにする境目 |
| `NOTIFY_MIN` | `30` | 通知を出す下限の秒数（0 で止める） |
| `NOTIFY_IGNORE` | vim / less / ssh / run など | 通知しないコマンド（パターン可: `'run<->'`） |
| `NAV_HIDDEN` | `0` | `Ctrl-N` で最初から隠しファイルを表示するなら 1 |
| `FTB_UP_COMMANDS` | cd / code / ls など | Tab 補完の `←` で上に戻れるコマンド |
| `ZOXIDE_PROBLEM_ROOTS` | `cp-solutions` | この下の問題フォルダは zoxide に記録しない |
| `GCL_OWNER_DIRS` / `GCL_PROTOCOL` | `Vinomial → personal` / `ssh` | `gcl` の振り分け / クローンの方法 |
| `WIN_COMMANDS` | code / explorer.exe など | PATH に残す Windows のコマンド |
| `EZA_ICONS_AUTO` | 未設定 | 1 で `ls` にアイコン（Nerd Font が必要） |
| `DOTFILES_KEEP_WINDOWS_PATH` | 未設定 | 1 で Windows 側の PATH を外さない |

---

## 8. dotfiles の管理

| コマンド | 動作 |
|---|---|
| `./bin/setup` | 新しい環境で一式を用意（何度実行してもよい） |
| `./bin/install-tools [名前...]` | CLI ツールを取得・更新（バージョンは中の表） |
| `./bin/win-settings [pull\|push]` | VS Code / Windows Terminal の設定と同期（引数なしは差分表示） |
| `./bin/promote-prompt` | プロンプトの開発版を安定版へ反映 |
