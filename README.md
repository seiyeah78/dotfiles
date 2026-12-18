# dotfiles

macOS向けの開発環境構築用dotfilesです。Neovim、tmux、zsh、各種CLIツールの設定を含みます。

## 特徴

- **エディタ**: Neovim with lazy.nvim (LSP, completion, git integration)
- **シェル**: zsh with zinit + Powerlevel10k
- **ターミナルマルチプレクサ**: tmux
- **パッケージ管理**: Homebrew, mise, aqua
- **開発ツール**: Docker, Kubernetes, Go, Python, Node.js, Ruby
- **便利ツール**: fzf, ripgrep, lazygit, bat, eza, ghq

## 既存の ~/dotfiles から移行する

このリポジトリでは `.chezmoiroot` で管理元を `home/` に限定しています。
従来のリンク先にあった設定ファイルは移動済みです。移行後の初回は次の手順でリンクを切り替えてください。

```sh
cd ~/dotfiles
brew install chezmoi  # 未導入の場合
./install.sh --apply-only
chezmoi --source "$PWD" verify
```

`--apply-only` は、旧インストーラーがこのリポジトリに向けて作った
`~/.config` 直下のリンクを、管理対象外のローカル設定も含めて実体に置き換えます。
`~/.config` 全体がリンクの場合も、リンク先の内容をコピーして通常のディレクトリに切り替えます。
元のデータはコピー元に残り、chezmoi は `home/` にある設定を配置します。
既存ファイルの上書きを確認されたら差分を確認してください。

## 新しい Mac でのセットアップ

リポジトリを取得して `./install.sh` を実行します。

```sh
git clone https://github.com/seiyeah78/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` は Command Line Tools と Homebrew を準備し、chezmoi の標準の管理元
（通常は `~/.local/share/chezmoi`）を初期化します。続けて設定、Brewfile のパッケージ、
mise のツール、zinit、kubectl のプラグインマネージャー Krew をセットアップします。
Krew には `ctx`、`ns`、`view-secret`、`resource-capacity`、`rbac-tool` をインストールします。
初期化後は `chezmoi cd` で管理元に移動できます。
既に管理元を初期化済みなら、そこで `./install.sh` を実行できます。
再実行時、Homebrew は不足しているパッケージをインストールします。既存パッケージは依存関係で必要な場合に更新されます。

## 日常の操作

標準の管理元では、初期化後に以下のコマンドをそのまま使えます。
以前 `sourceDir` を設定した場合は、`chezmoi edit-config` でその行を削除すると標準の管理元に戻ります。
`~/dotfiles` のチェックアウトを明示的に使う場合は、`--source "$HOME/dotfiles"` を指定します。

```sh
# 管理元を編集して差分を確認、反映
chezmoi edit ~/.zshrc
chezmoi diff
chezmoi apply

# ホーム側で変更したファイルを管理元に取り込む
chezmoi re-add ~/.config/nvim/lazy-lock.json
```

設定は原則として通常ファイルとして配置されます。認証情報などを取り込まないよう、
新規追加時は `chezmoi add` に対象ファイルを個別に指定してください。

| 管理元 | 配置先 |
| --- | --- |
| `home/dot_zshrc` | `~/.zshrc` |
| `home/dot_gitignore` | `~/.gitignore`（リポジトリ用の `.gitignore` とは別管理） |
| `home/dot_config/nvim/` | `~/.config/nvim/` |
| `home/dot_config/nvim/symlink_after` | `~/.config/nvim/after` → `../../.vim/after` |
| `home/dot_config/tmux/executable_layout.sh` | `~/.config/tmux/layout.sh`（実行可能） |

## 主要設定

### Neovim

- **プラグインマネージャ**: lazy.nvim
- **LSP**: Mason経由で各言語のLSP (Go, Python, TypeScript, Ruby等)
- **補完**: nvim-cmp with snippet support
- **Git統合**: gitsigns, fugitive, diffview
- **UI**: Snacks.nvim, lualine
- **ファジーファインダー**: fzf-lua

設定ファイル: `~/.config/nvim/`

### tmux

- プレフィックスキー: `Ctrl+a`
- ステータスライン設定: `~/.config/tmux/statusline.conf`
- マウスサポート有効

設定ファイル: `.tmux.conf`, `~/.config/tmux/`

### zsh

- **プラグインマネージャ**: zinit
- **テーマ**: Powerlevel10k
- **プラグイン**: 
  - zsh-autosuggestions (コマンド補完)
  - fast-syntax-highlighting (シンタックスハイライト)
  - zsh-autopair (括弧自動補完)
  - z.lua (ディレクトリジャンプ)
- **バージョン管理**: mise

設定ファイル: `.zshrc`, `.zshenv`, `.p10k.zsh`

### Git

- デフォルトエディタ: `nvim`
- Diff表示: delta
- エイリアス多数設定済み

設定ファイル: `.gitconfig`

## 主要なツール

### 開発ツール

- **エディタ**: Neovim, VSCode
- **ターミナル**: WezTerm, Kitty, iTerm2
- **コンテナ**: Docker Desktop
- **Kubernetes**: kubectl, k9s, kubectx, stern, lazygit

### CLI ユーティリティ

- **ファイル操作**: eza, bat, fd, ripgrep, fzf
- **Git**: lazygit, gh (GitHub CLI), hub, delta
- **テキスト処理**: jq, gron, yq
- **モニタリング**: htop, watch
- **その他**: direnv, tldr, navi, pet

### 言語・ランタイム

- Go (+ golangci-lint, delve)
- Python (+ poetry)
- Node.js (+ yarn)
- Ruby (+ ruby-lsp)

Node.js は `22.23` 系の最新パッチを使います。`./install.sh` を再実行すると Node.js のパッチも更新します。
Node.js だけを更新する場合は `mise upgrade node` を実行してください。

## カスタマイズ

### プライベート設定の追加

gitで管理しないプライベート設定は以下に配置：

- zsh: `~/.zshrc.local`
- git: `~/.gitconfig.local`

### Neovim設定の拡張

`~/.config/nvim/lua/plugins/` 配下にLuaファイルを追加することで、lazy.nvim経由でプラグインを追加できます。

### Brewfileのカスタマイズ

必要なパッケージを `Brewfile` に追加して：

```sh
brew bundle
```

## トラブルシューティング

### Command Line Toolsのエラー

```sh
xcode-select --install
# または
./install.sh --update-commandline-tools
```

### Homebrewのパス問題 (Apple Silicon)

```sh
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### zsh補完が効かない

```sh
rm ~/.zcompdump*
exec zsh
```

## 必要要件

- macOS (Intel / Apple Silicon)
- Git
- インターネット接続

## ライセンス

個人用設定ファイルのため、自由に利用・改変してください。

## 参考

- [Neovim](https://neovim.io/)
- [zinit](https://github.com/zdharma-continuum/zinit)
- [Homebrew](https://brew.sh/)
- [mise](https://mise.jdx.dev/)
- [aqua](https://aquaproj.github.io/)
