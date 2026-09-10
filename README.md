# dotfiles

個人の環境設定（シェル・エディタなど）をまとめるリポジトリ。

`~/.zshrc` などの本体ファイルはこのリポジトリに置かず、必要な部分だけを
`source` する方式にしている（`~/.zshrc` は薄いまま保ち、変更はこのリポジトリ側だけで行う）。

## 構成

```text
dotfiles/
├── bin/
│   ├── promote-prompt        （開発版プロンプトを安定版へ反映するスクリプト）
│   └── install-fzf           （fzf バイナリを zsh/vendor/fzf/bin へ取得）
└── zsh/
    ├── prompt.zsh            （安定版プロンプト。通常はこれが使われる）
    ├── prompt.dev.zsh        （開発版プロンプト。テーマ作業中はここを編集する）
    ├── prompt-devswitch.zsh  （~/.zshrc から source する入口。cd で自動切替）
    ├── plugins.zsh           （入力補助プラグインの読み込み。~/.zshrc の末尾で source）
    └── vendor/               （プラグイン本体 = git submodule）
        ├── zsh-autosuggestions/
        ├── zsh-syntax-highlighting/
        ├── zsh-history-substring-search/
        ├── fzf-tab/
        └── fzf/
```

## クローン直後のセットアップ

```zsh
git submodule update --init --recursive   # zsh/vendor/* を取得
./bin/install-fzf                          # fzf バイナリを取得
```

## 導入

`~/.zshrc` に次の変更を加える。

1. oh-my-zsh のテーマを無効化する（プロンプトはこのリポジトリに一本化するため）:

   ```zsh
   ZSH_THEME=""
   ```

2. `source $ZSH/oh-my-zsh.sh` の**後**に、このリポジトリの入口ファイルを `source` する:

   ```zsh
   # dotfiles: プロンプト
   source "$HOME/Github/personal/dotfiles/zsh/prompt-devswitch.zsh"
   ```

   自動切替が不要なら、代わりに `zsh/prompt.zsh` を直接 `source` してもよい。

3. `~/.zshrc` の**末尾**（他の zle 関係の設定より後）で入力補助プラグインを `source` する:

   ```zsh
   # dotfiles: 入力補助プラグイン
   source "$HOME/Github/personal/dotfiles/zsh/plugins.zsh"
   ```

   syntax-highlighting は最後に読み込む必要があるため末尾に置く。

## テーマ開発の流れ

1. このリポジトリのディレクトリ配下に `cd` すると、プロンプトが自動で
   **開発版**（`zsh/prompt.dev.zsh`）に切り替わり、左端に `[dev]` が付く。
   リポジトリの外に出ると自動で安定版に戻る。
2. `zsh/prompt.dev.zsh` を編集し、`prompt-reload` で今のシェルに反映して
   見た目を確認する（同じディレクトリのままでも反映される）。
3. いい感じになったら `./bin/promote-prompt` を実行して
   `zsh/prompt.zsh`（安定版）へ反映する。差分が表示されるので確認して commit する。
   これで他の場所でも新しい見た目になる。

- `[dev]` マーカが不要なら `~/.zshrc` で `_PROMPT_DEV_MARKER=0` を
  `source` 前に設定する。
- `prompt.dev.zsh` は最初は `prompt.zsh` と同一。ここから自由に手を入れる。

## 入力補助プラグイン（`zsh/plugins.zsh`）

`~/.zshrc` 末尾の 1 行で、次を推奨順に読み込む。本体は `zsh/vendor/*`（submodule）。

| プラグイン | 効果 | 主な操作 |
|---|---|---|
| zsh-autosuggestions | 入力中に履歴からの予測を薄字で表示 | `→` / `End` で確定 |
| zsh-syntax-highlighting | コマンドラインを色付け（未知コマンドは赤） | — |
| zsh-history-substring-search | 部分文字列を含む履歴を遡る | 入力途中で `↑` / `↓` |
| fzf-tab | Tab 補完を fzf のあいまい検索 UI に | `Tab`、`,`/`.` でグループ切替 |
| fzf | `^R` 履歴 / `^T` ファイル / `Alt-C` cd | 各キー |

- 予測の色などは `zsh/plugins.zsh` の `ZSH_AUTOSUGGEST_*` / `FZF_DEFAULT_OPTS` で調整。
- fzf のバージョンを上げるときは submodule を更新して `./bin/install-fzf` を再実行。
- 一時的に無効化したいときは `~/.zshrc` の `source .../plugins.zsh` をコメントアウト。

## メモ

- `zsh/prompt.zsh` の初期状態は oh-my-zsh の `clean` テーマの見た目を
  `vcs_info`（zsh 組み込み）で再現したもの
- git の未コミット判定 (`check-for-changes true`) が大きいリポジトリで重い場合は
  `zsh/prompt.zsh` 内で `false` にする
- 安定版と開発版は cd のたびに `source` し直して切り替えている。
  開発版だけで追加した `zstyle` などが安定版に戻したあとも残ることがある。
  気になるときは新しいシェルを開く。
