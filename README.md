# dotfiles

個人の環境設定（シェル・エディタなど）をまとめるリポジトリ。

`~/.zshrc` などの本体ファイルはこのリポジトリに置かず、必要な部分だけを
`source` する方式にしている（`~/.zshrc` は薄いまま保ち、変更はこのリポジトリ側だけで行う）。

## 構成

```text
dotfiles/
└── zsh/
    └── prompt.zsh   （zsh のプロンプト設定。PROMPT / RPROMPT を管理）
```

## 導入

`~/.zshrc` に次の変更を加える。

1. oh-my-zsh のテーマを無効化する（プロンプトは `prompt.zsh` に一本化するため）:

   ```zsh
   ZSH_THEME=""
   ```

2. `source $ZSH/oh-my-zsh.sh` の**後**に、このリポジトリのファイルを `source` する:

   ```zsh
   # dotfiles
   source "$HOME/Github/personal/dotfiles/zsh/prompt.zsh"
   ```

以降、プロンプトの見た目を変えたいときは `~/.zshrc` ではなく
`zsh/prompt.zsh` を編集する。

## メモ

- `zsh/prompt.zsh` の初期状態は oh-my-zsh の `clean` テーマの見た目を
  `vcs_info`（zsh 組み込み）で再現したもの
- git の未コミット判定 (`check-for-changes true`) が大きいリポジトリで重い場合は
  `zsh/prompt.zsh` 内で `false` にする
