# dotfiles

個人の環境設定（シェル・エディタなど）をまとめるリポジトリ。

**使えるキー操作とコマンドの一覧は [docs/cheatsheet.md](docs/cheatsheet.md)。**

`~/.zshrc` はこのリポジトリの `zsh/zshrc` へのシンボリックリンクにしている。
`zsh/zshrc` には読み込む順番だけを書き、設定の中身は `zsh/` の各ファイルに置く。
この PC だけの設定や秘密の値は `~/.zshrc.local`（git 管理外）に書く。

## 構成

```text
dotfiles/
├── docs/cheatsheet.md        （キー操作とコマンドの早見表）
├── .github/workflows/check.yml  （push のたびに検査と bin/setup の動作確認）
├── .editorconfig             （基本の書式。~/.editorconfig の実体）
├── windows/                  （Windows 側のアプリの設定のコピー。bin/win-settings で同期）
│   ├── vscode/               （keybindings.json と snippets/ の C）
│   └── terminal/             （Windows Terminal の settings.json）
├── git/
│   ├── gitconfig             （git の共通設定。~/.gitconfig から [include] で読み込む）
│   └── ignore                （どのリポジトリでも無視するファイル。~/.config/git/ignore の実体）
├── bin/
│   ├── setup                 （新しい環境で一式を用意する。何度実行してもよい）
│   ├── install-fzf           （fzf バイナリを zsh/vendor/fzf/bin へ取得）
│   ├── win-settings          （windows/ と Windows 側の設定を比べる・取り込む・書き戻す）
│   ├── install-tools         （zoxide / eza / bat / fd / ripgrep / delta / tldr / gtrash を zsh/vendor/bin へ取得）
│   └── promote-prompt        （開発版プロンプトを安定版へ反映するスクリプト）
└── zsh/
    ├── zshrc                 （~/.zshrc の実体。読み込み順だけを書く）
    ├── zshenv                （~/.zshenv の実体。Ubuntu の二重 compinit を止める・cargo）
    ├── path.zsh              （PATH。oh-my-zsh より前に 1 回だけ決める。WSL では Windows 側を外す）
    ├── custom/               （ZSH_CUSTOM。*.zsh を oh-my-zsh がファイル名順に自動で読み込む）
    │   ├── aliases.zsh       （エイリアス）
    │   ├── git-fzf.zsh       （gsw / ga / gcode / glf）
    │   ├── jump.zsh          （zoxide: z / zi / c / ci、Ctrl-G / Ctrl-O、cdw、自動 ls）
    │   ├── nav.zsh           （Ctrl-N / nav: 矢印キーでフォルダをたどる）
    │   ├── options.zsh       （履歴・補完の設定）
    │   ├── projects.zsh      （gcl: クローンして VS Code で開く）
    │   ├── prompt.zsh        （prompt-devswitch.zsh を読み込む入口）
    │   ├── search.zsh        （rgf: 中身を検索して VS Code で開く）
    │   ├── tools.zsh         （eza / bat / fd / gtrash の設定、fkill）
    │   ├── wsl.zsh           （open / wtab / 長いコマンドの完了通知。WSL のときだけ）
    │   └── completions/      （install-tools が置く補完ファイル。git 管理外）
    ├── libexec/
    │   ├── fzf-preview       （fzf のプレビュー。フォルダなら一覧と README、ファイルなら中身）
    │   ├── diff-view         （差分を delta で表示。無ければそのまま）
    │   └── notify            （Windows のトースト通知を出す）
    ├── prompt.zsh            （安定版プロンプト。通常はこれが使われる）
    ├── prompt.dev.zsh        （開発版プロンプト。テーマ作業中はここを編集する）
    ├── prompt-devswitch.zsh  （プロンプトの入口。cd で安定版 / 開発版を自動切替）
    ├── plugins.zsh           （入力補助プラグインの読み込み。zshrc の最後で source）
    └── vendor/               （プラグイン本体 = git submodule）
        ├── zsh-autosuggestions/
        ├── zsh-syntax-highlighting/
        ├── zsh-history-substring-search/
        ├── fzf-tab/
        ├── fzf/
        ├── bin/              （install-tools が取得するバイナリ。git 管理外）
        └── winbin/           （path.zsh が作る Windows のコマンドへのリンク。git 管理外）
```

## セットアップ

oh-my-zsh を入れたうえで（無ければ https://ohmyz.sh の手順で先に入れる）:

```zsh
./bin/setup
exec zsh
```

`bin/setup` は次をまとめて行う。何度実行してもよい。

1. プラグイン（git submodule）を取得
2. fzf と CLI ツール（zoxide / eza / bat / fd / ripgrep / delta / tldr / gtrash）を取得（入っていれば飛ばす）
3. 設定ファイルをこのリポジトリへのシンボリックリンクにする
   （`~/.zshrc` → `zsh/zshrc`、`~/.zshenv` → `zsh/zshenv`、`~/.config/git/ignore` → `git/ignore`、`~/.editorconfig` → `.editorconfig`。
   既存のファイルは `<名前>.bak-<日時>` に退避）
4. `~/.gitconfig` に `[include] path = .../git/gitconfig` を追記
   （名前・メールアドレス・認証は `~/.gitconfig` に残し、このリポジトリには入れない）
5. tldr のページを取得

ツールのバージョンを上げるときは `bin/install-tools` の表を書き換えて再実行する。

## テーマ開発の流れ

1. このリポジトリのディレクトリ配下に `cd` すると、プロンプトが自動で
   **開発版**（`zsh/prompt.dev.zsh`）に切り替わり、左端に `[dev]` が付く。
   リポジトリの外に出ると自動で安定版に戻る。
2. `zsh/prompt.dev.zsh` を編集し、`prompt-reload` で今のシェルに反映して
   見た目を確認する（同じディレクトリのままでも反映される）。
3. いい感じになったら `./bin/promote-prompt` を実行して
   `zsh/prompt.zsh`（安定版）へ反映する。差分が表示されるので確認して commit する。
   これで他の場所でも新しい見た目になる。

- `[dev]` マーカが不要なら `zsh/zshrc` の `source $ZSH/oh-my-zsh.sh` より前で `_PROMPT_DEV_MARKER=0` を
  設定する。
- `prompt.dev.zsh` は最初は `prompt.zsh` と同一。ここから自由に手を入れる。

## 入力補助プラグイン（`zsh/plugins.zsh`）

`zsh/zshrc` の最後の 1 行で、次を推奨順に読み込む。本体は `zsh/vendor/*`（submodule）。

| プラグイン | 効果 | 主な操作 |
|---|---|---|
| zsh-autosuggestions | 入力中に履歴からの予測を薄字で表示 | `→` / `End` で確定 |
| zsh-syntax-highlighting | コマンドラインを色付け（未知コマンドは赤） | — |
| zsh-history-substring-search | 部分文字列を含む履歴を遡る | 入力途中で `↑` / `↓` |
| fzf-tab | Tab 補完を fzf のあいまい検索 UI に | `Tab`、`→` で中へ / `←` で上へ、`,`/`.` でグループ切替 |
| fzf | `^R` 履歴 / `^T` ファイル / `Alt-C` cd（`^T` / `Alt-C` は fd で探し、プレビュー付き） | 各キー |

- 予測の色などは `zsh/plugins.zsh` の `ZSH_AUTOSUGGEST_*` / `FZF_DEFAULT_OPTS` で調整。
- fzf のバージョンを上げるときは submodule を更新して `./bin/install-fzf` を再実行。
- 一時的に無効化したいときは `zsh/zshrc` の `source .../plugins.zsh` をコメントアウト。
- `cd` / `z` / `code` などの Tab 補完では、候補の中身を右にプレビューする。

## oh-my-zsh の拡張（`zsh/custom/`）

`ZSH_CUSTOM` に置いた `*.zsh` は、oh-my-zsh が compinit とプラグインの後に
ファイル名順で読み込む。ファイルを足せばそのまま有効になる。

### よく行く場所へ移動する・VS Code で開く（`jump.zsh`）

zoxide は `cd` した場所と回数を覚えていて、名前の一部だけで移動できる。
fzf で選ぶときは、右にフォルダの中身と README の冒頭が出る。

| 操作 | 動作 |
|---|---|
| `z foo` | `foo` を含む、よく行くディレクトリへ移動（`z foo bar` で絞り込み） |
| `zi [foo]` / `Ctrl-G` | 候補を fzf で選んで移動 |
| `c [foo]` | 移動して `code .`（引数なしなら今いる場所を開く） |
| `ci [foo]` / `Ctrl-O` | fzf で選んで移動し、`code .` |
| `cdw [パス]` | Windows 形式のパス（`C:\...`）へ移動。引数なしならクリップボードから（WSL） |

- `Ctrl-G` / `Ctrl-O` は入力途中でも使える。打ちかけの文字は次のプロンプトに戻る。
- `cdw` に直接渡すときは `\` が消えないよう引用符で囲む: `cdw 'C:\Users\me'`。
  ファイルのパスなら、そのファイルのあるフォルダへ移動する。
- 競技プログラミングの問題フォルダ（`cp-solutions` の下で、そのフォルダか上の階層に `.cpp` / `.py`
  があるもの）は zoxide に記録しない。`next` / `back` で移動しても `zi` の候補が埋まらない。
  コンテストのフォルダは記録する。対象の場所は `ZOXIDE_PROBLEM_ROOTS`。
- 移動するたびに中身を表示する。項目が 80 を超えるときは件数だけ出す。
  止めるときは `AUTO_LS=0`、件数の上限は `AUTO_LS_MAX`（`~/.zshrc.local` に書く）。

### 矢印キーでフォルダをたどる（`nav.zsh`）

`Ctrl-N`（または `nav [場所]`）で、ファイラーのように矢印キーでフォルダを移動できる。
右に中身と README を表示する。

| キー | 動作 |
|---|---|
| `→` / `←` | 選んだフォルダの中へ / 一つ上へ（いたフォルダにカーソルを合わせる） |
| `Enter` | 選んだフォルダへ移動（ファイルなら VS Code で開く。`./` で今見ている場所へ） |
| `Ctrl-O` | 選んだものを VS Code で開く |
| `Alt-H` | 隠しファイルの表示を切り替え |
| 文字を打つ / `Esc` | 絞り込み / やめる |

- 何か入力している途中で `Ctrl-N` を押すと、移動せずに選んだパスを入力欄に入れる
  （カーソル直前の単語がフォルダなら、そこから始めてそのパスを置き換える）。`cp ` や `code ` の後などに使える。
- Tab 補完（fzf-tab）の中でも、`→` でフォルダに入り、`←` で一つ上のフォルダの補完に戻れる
  （`→` は既定の `/` から変更）。`←` で戻るのは、パスに `/` を含むときか、`cd` や `code` のように
  パスを取るコマンド（`FTB_UP_COMMANDS`）のときだけ（`git ch` などの補完では入力を変えずに閉じる）。
- 入力欄でも、薄い文字の入力候補を `→` で確定していくとフォルダを 1 段ずつ深く入れ、`←` で 1 段戻れる。
  `←` で戻るのは、カーソルが行末にあり、最後の単語が `/` で終わる実在のフォルダのときだけ
  （`numa-timer/assets/` → `numa-timer/` → 単語ごと消す）。それ以外はふつうのカーソル移動。
  行末からカーソルを動かしたいときは `Ctrl-B` か `Alt-B`（単語単位）を使う。

### 検索して開く・クローンして開く（`search.zsh`・`projects.zsh`）

| コマンド | 動作 |
|---|---|
| `rgf [検索語]` | 入力するたびに ripgrep で中身を検索。右に該当行の前後、`Enter` でその行を VS Code で開く（`Tab` で複数） |
| `gcl <URL \| owner/repo>` | `~/Github/<グループ>/<repo>` にクローンして VS Code で開く。既にあれば開くだけ |

- `rgf` の中で `Ctrl-F` を押すと、検索結果をさらにあいまい検索で絞り込める（`Ctrl-R` で戻る）。
- `gcl` のグループは、`Vinomial` → `personal`、`~/Github/<owner>` があればそこ（`sitmathclub` など）、
  それ以外は `external`。`GCL_OWNER_DIRS` / `GCL_PROTOCOL`（`ssh` か `https`）を `~/.zshrc.local` で変えられる。
- oh-my-zsh の `gcl`（`git clone --recurse-submodules`）を置き換えている。サブモジュールも一緒に取得する。

### git × fzf（`git-fzf.zsh`）

| コマンド | 動作 |
|---|---|
| `gsw` | ブランチを選んで切り替える。リモートにしかないブランチも選べる（追跡ブランチを作る） |
| `ga` | 変更されたファイルを選んで `git add`（`Tab` で複数選択、右に差分） |
| `gcode` | 変更されたファイルを選んで VS Code で開く |
| `glf [git log の引数]` | コミット履歴を眺める。右に差分、`Enter` で全体表示、`Ctrl-Y` でハッシュをコピー |

`gsw` と `ga` は oh-my-zsh の git プラグインの短縮形を置き換えている。
引数を付ければ今までどおり `git switch` / `git add` として動く。

### CLI ツール（`tools.zsh`）

| ツール | 使い方 |
|---|---|
| eza | `ls` / `l` / `ll` / `la` を置き換え（`--git` で git の状態列）。`lt` でツリー表示 |
| bat | 色付き・行番号付きで表示。`cat` は置き換えない |
| fd | fzf の `Ctrl-T` / `Alt-C` / `**` 補完で使う（`.gitignore` を見て速い） |
| ripgrep | `rg パターン` で高速に検索 |
| delta | `git diff` / `git show` / `ga` / `glf` の差分表示 |
| tldr | `tldr tar` のように、コマンドの使い方を例で表示 |
| gtrash | `del ファイル` でゴミ箱へ、`undel` で選んで戻す、`gtrash prune --day 30` で古いものを消す。`rm` は置き換えない |

`fkill [シグナル]` で、プロセスを CPU 使用率順に並べて選んで終了できる（`Tab` で複数）。

アイコンを出したいとき（Nerd Font が必要）は `export EZA_ICONS_AUTO=1`。

### 追加した oh-my-zsh 標準プラグイン

| プラグイン | 主な操作 |
|---|---|
| sudo | `Esc` 2 回で、今の行（空なら直前のコマンド）の先頭に `sudo` を付ける |
| extract | `x foo.tar.gz` のように形式を気にせず展開 |
| colored-man-pages | man ページに色を付ける |
| copypath / copyfile | `copypath [パス]` でパス、`copyfile ファイル` で中身をクリップボードへ |
| npm | npm の補完とエイリアス |

### WSL と Windows の連携（`wsl.zsh`）

- 30 秒以上かかったコマンドが終わると、Windows の通知を出す（成功は ✔、失敗は ✘ と終了コード）。
  下限は `NOTIFY_MIN`（0 で止める）、通知しないコマンドは `NOTIFY_IGNORE`（vim / less / ssh、
  キーボードから入力しながら動かす `run` / `runN` / `runi` など。`run<->` のようなパターンも書ける）。
- `open [パス|URL]`: エクスプローラーや既定のアプリで開く。引数なしなら今の場所
- `wtab`: 今いる場所で Windows Terminal の新しいタブを開く
- `notify <タイトル> [本文]`: 通知を手で出す（例: `make; notify 終わった`）

### その他（`aliases.zsh`・`options.zsh`）

- `pbcopy` / `pbpaste`: クリップボード（oh-my-zsh の `clipcopy` / `clippaste`）
- `reload`: `exec zsh` で設定を読み直す
- 履歴は 10 万件保存し、重複と余分な空白を除く
- 補完候補を `ls` と同じ色で表示し、グループ名を出す（fzf-tab の `,` / `.` 切替用）

## git（`git/gitconfig`）

- 差分は delta で表示する（行番号付き、`n` / `N` でファイル間を移動）。
  delta が PATH に無いとき（zsh の外など）は less にフォールバックする。
- 差分は histogram アルゴリズム、移動しただけの行は別の色、衝突時は共通の祖先も表示。
- `fetch.prune`、`rebase.autoStash`、`init.defaultBranch = main`。
- エイリアス: `git st`（短い status）、`git lg`（グラフ付き log）、`git amend`、`git undo`（直前のコミットを取り消して変更は残す）、`git unstage`。

## Windows 側の設定（`windows/`・`bin/win-settings`）

VS Code のキー割り当てとスニペット（C）、Windows Terminal の設定のコピーを置いている。
Windows のアプリは WSL のシンボリックリンクをたどれないので、コピーで同期する。

```zsh
./bin/win-settings          # 違いを表示
./bin/win-settings pull     # Windows → リポジトリ（変更の履歴を残す。取り込んだら commit）
./bin/win-settings push     # リポジトリ → Windows（差分を見て確認してから。元は .bak-<日時> に退避）
```

- VS Code は Settings Sync でも同期しているので、普段は `pull` で履歴を残すだけにする。
  `push` は新しい PC を用意するときや、リポジトリ側で直したときに使う。
- このリポジトリは公開しているので、個人情報を含むものは扱わない（Settings Sync に任せる）。
  VS Code の `settings.json`（個人的なパス）と、LaTeX・Typst のスニペット（氏名・所属・学籍番号）。
  同期したくなったら、該当部分をスニペットの穴埋め（`${1:氏名}` など）にしてから対象に加える。

## 書式（`.editorconfig`）

`~/.editorconfig` としてリンクしているので、ホーム以下で自前の `.editorconfig` を持たない
プロジェクトにも効く。UTF-8・LF・末尾の改行・行末の空白の削除（Markdown 以外）と、
慣習がはっきりしている種類のファイルのインデントだけを決めている。
VS Code では拡張機能 EditorConfig.EditorConfig が必要。

## 起動の速さと PATH（`zsh/path.zsh`）

起動は約 0.12 秒。効いているのは次の 2 つ。

1. `zsh/zshenv` の `skip_global_compinit=1`。Ubuntu の `/etc/zsh/zshrc` も compinit を行うため、
   oh-my-zsh の分と二重になっていた（約 0.23 秒 → 0.11 秒）。
2. WSL が足す Windows 側の PATH（`/mnt/c/...`）を外したこと（下記。約 0.47 秒 → 0.25 秒）。


zsh はコマンドを探すときに PATH の全フォルダを読み、Windows 側のフォルダは読むのが遅い
（26 フォルダで約 0.2 秒。PATH を変えるたびにかかる）。

- よく使う Windows のコマンド（`code`、`explorer.exe`、`clip.exe`、`cmd.exe`、`powershell.exe`、`wt.exe`、
  `wsl.exe`、`notepad.exe`）は `zsh/vendor/winbin` にリンクを作って PATH に入れている。足したいときは
  `WIN_COMMANDS` を変えて `win-rehash`。Windows 側でアプリを入れ直したときも `win-rehash`。
- それ以外の Windows のコマンドも、zsh で名前を打てばそのまま動く（`ipconfig`、`hostname.exe` など）。
  ただしスクリプトの中からは見えないので、要るものは `WIN_COMMANDS` に足す。
- 元に戻すには `~/.zshenv` に `DOTFILES_KEEP_WINDOWS_PATH=1` と書く。
- PATH は起動の途中で変えないようにしている（変えると全フォルダを読み直すため）。
  PATH に足すものは `zsh/path.zsh` に書く。

## 自動の確認（`.github/workflows/check.yml`）

push や pull request のたびに、GitHub Actions のまっさらな Ubuntu で次を確かめる。

1. `bin/` と `zsh/libexec/` のシェルスクリプトを shellcheck で検査
2. zsh の設定ファイルの構文チェック（`zsh -n`）
3. oh-my-zsh を入れて `bin/setup` を実行し、zsh がエラーなしで起動して主な関数が定義されていること

## メモ

- `zsh/prompt.zsh` の初期状態は oh-my-zsh の `clean` テーマの見た目を
  `vcs_info`（zsh 組み込み）で再現したもの
- git の未コミット判定 (`check-for-changes true`) が大きいリポジトリで重い場合は
  `zsh/prompt.zsh` 内で `false` にする
- 安定版と開発版は cd のたびに `source` し直して切り替えている。
  開発版だけで追加した `zstyle` などが安定版に戻したあとも残ることがある。
  気になるときは新しいシェルを開く。
