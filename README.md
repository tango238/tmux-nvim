# tmux-nvim

macOS 向け Neovim + tmux + Ghostty の IDE 環境セットアップ。

Ghostty の Cmd キーパススルーにより、VSCode ライクなキーバインドで Neovim を操作できます。

## 構成

```
config/
  nvim/          Neovim 設定 (lazy.nvim + Catppuccin)
  tmux/          tmux 設定 (TPM + Catppuccin)
  ghostty/       Ghostty ターミナル設定
bin/
  ide            tmux + Neovim IDE ランチャー
setup.sh         インストールスクリプト
```

## インストール

```bash
git clone https://github.com/<your-user>/tmux-nvim.git ~/.tmux-nvim
cd ~/.tmux-nvim
./setup.sh
```

設定ファイルのみ（Homebrew をスキップ）:

```bash
./setup.sh --config-only
```

### 依存関係

`setup.sh` が Homebrew 経由で自動インストール:

- [Neovim](https://neovim.io/)
- [tmux](https://github.com/tmux/tmux)
- [fzf](https://github.com/junegunn/fzf)
- [fd](https://github.com/sharkdp/fd)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [Ghostty](https://ghostty.org/)

フォント: [PlemolJP Console NF](https://github.com/yuru7/PlemolJP) を別途インストールしてください。

## 使い方

### IDE ランチャー

```bash
ide              # ~/projects からfzfで選択
ide .            # カレントディレクトリで起動
ide ~/my-project # 指定ディレクトリで起動
```

プロジェクトディレクトリの変更:

```bash
export IDE_PROJECTS_DIR=~/work
```

### キーバインド

#### Ghostty Cmd キー (VSCode 互換)

| キー | 機能 |
|------|------|
| `Cmd+P` | ファイル検索 |
| `Cmd+Shift+F` | プロジェクト内検索 |
| `Cmd+Shift+P` | コマンドパレット |
| `Cmd+B` | サイドバー (Neo-tree) トグル |
| `Cmd+/` | コメントトグル |
| `Cmd+\`` | 下部ターミナル |
| `Cmd+J` | 右側ターミナル |
| `Cmd+Shift+J` | フローティングターミナル |

#### Neovim Leader キー

| キー | 機能 |
|------|------|
| `Space+ff` | ファイル検索 |
| `Space+fg` | Live grep |
| `Space+fb` | バッファ一覧 |
| `Space+e` | Explorer トグル |
| `Space+hs` | Git hunk ステージ |

#### tmux

| キー | 機能 |
|------|------|
| `Ctrl+B \|` | 横分割 |
| `Ctrl+B -` | 縦分割 |
| `Ctrl+H/J/K/L` | ペイン移動 (Neovim 連携) |
| `Alt+矢印` | ペインリサイズ |

## アーキテクチャ

Cmd キーは3層を経由して Neovim に届きます:

```
Ghostty (super+p → ESC sequence)
  → tmux (user-keys → CSI u format)
    → Neovim (<D-p> → FzfLua files)
```

## リモート環境 (Tailscale SSH)

リモートから SSH 経由で接続する場合、Ghostty の Cmd キーパススルーは使えません。
代わりに Leader キー (`Space+...`) を使ってください。すべての主要機能は Leader キーでもアクセス可能です。

## ライセンス

MIT
