# WIRES-X Linux キット(AppImage 版)

[English](README.en.md)

YAESU の WIRES-X(Windows 用)を、すでに使っている Linux のデスクトップで動かすためのキットです。
Raspberry Pi をまっさらな状態から作る「Raspberry Pi キット」とは別に、**今の環境に影響を与えずに**導入できるようにしたものです。

- 非公式のキットです。八重洲無線株式会社とは関係ありません。**自己責任でお使いください(無保証です)**
- WIRES-X 本体は含まれません。八重洲無線の公式サイトから入手してください(日本版・海外版のどちらも使えます)

## できること・しないこと

- Wine(WIRES-X 用の修正入り)と、box64(ARM の PC のみ)を、**あなたのホームフォルダにだけ**入れます
  - 入れる場所: `~/.local/share/wiresx`
  - システムのファイルや、すでに入っている Wine・box64 は使いません。触りもしません
  - シェルの設定にある `WINEPREFIX` や `BOX64_…` などの環境変数も、WIRES-X には影響しません
- WIRES-X 用のフォルダは `~/.wine-wiresx` です(Raspberry Pi キットと同じ場所です)
- メニューに「WIRES-X」の分類を作り、キットのアプリをまとめます。ほかのアプリのメニューや設定には触りません
- AppImage は「インストーラー」です。導入が終わったら、AppImage は削除して構いません

## 動く環境

| 項目 | 内容 |
|---|---|
| PC | x86_64(一般的な PC)/ aarch64(Raspberry Pi 4・5 など 64 ビットの ARM) |
| ディストリビューション | Debian 12 以降・Ubuntu 23.04 以降・Fedora・openSUSE・Arch など(glibc 2.36 以降が目安) |
| デスクトップ | X11、または XWayland のある Wayland(GNOME・KDE・Xfce・Cinnamon・MATE・LXQt・Raspberry Pi OS など)。WIRES-X で日本語を入力するときは X11 をおすすめします(Wayland では日本語入力が WIRES-X に届かないことがあります。Raspberry Pi OS は導入の途中で X11 に切り替えられます) |
| 必要なもの | python3(多くのデスクトップには最初から入っています)、GTK3(画面の部品 yad が使います。無ければ zenity でも動きます) |
| ARM の場合 | 4K ページのカーネルが必要です(Raspberry Pi 5 の標準カーネルは 16K なので、導入の途中で切り替えます。再起動してログインすると、続きを自動で行います) |
| 無線機 | HRI-200、または PDN 用の USB シリアルケーブル(Prolific 製の SCU-20 / SCU-56 など) |

Raspberry Pi キットが入っている PC(`/opt/wiresx-lab` がある PC)には入れられません。

## 導入のしかた

1. [Releases](https://github.com/compact-git/wiresx-pi-setup/releases) から、PC に合った AppImage を入手します
   - 一般的な PC: `WIRES-X-Setup_v<版>-x86_64.AppImage`
   - Raspberry Pi など: `WIRES-X-Setup_v<版>-aarch64.AppImage`
2. 実行の権限を付けます(ファイルのプロパティで「実行可能」にするか、端末で次を実行します)
   ```
   chmod +x WIRES-X-Setup_v*.AppImage
   ```
3. ダブルクリックで開き、画面の案内に沿って進めます
   - 「管理者の権限が必要な設定」の一覧が出ます(下の説明を参照)
   - 最後に、続けて WIRES-X を導入するか聞かれます。公式サイトから入手した WIRES-X の zip をダウンロードフォルダに置いておくと、自動で見つけます
4. 導入が終わったら、AppImage は削除して構いません

端末で進めたいときは `./WIRES-X-Setup_v*.AppImage --cli` で実行します。
AppImage が開かないとき(FUSE が使えないとき)は、`./WIRES-X-Setup_v*.AppImage --appimage-extract-and-run` で実行できます。

### 管理者の権限が必要な設定

どれも1回だけです。一覧を見て「実行」を押すとパスワードを聞かれます(pkexec)。「自分でやる」を選ぶと、実行するコマンドを表示します(`~/wiresx-lab/root-commands.sh` にも保存します)。

| 設定 | 内容 |
|---|---|
| シリアルポートのグループ | あなたを `dialout`(Arch は `uucp`)グループに追加します。ログインし直すと有効になります |
| udev ルール | `/etc/udev/rules.d/70-wiresx-kit.rules` を作ります。無線機のケーブルと HRI-200 を ModemManager から外し、HRI-200 の HID を読めるようにします |
| 言語 | WIRES-X に必要な言語(日本版は `ja_JP.UTF-8`、海外版は `en_US.UTF-8`)が無ければ追加します |
| カーネル(Raspberry Pi 5 のみ) | 4K ページのカーネルを使うように `config.txt` に追記します。再起動すると有効になります |
| デスクトップの方式(Raspberry Pi OS のみ) | Wayland 方式のとき、X11 方式に切り替えます(`raspi-config nonint do_wayland W1`)。再起動すると有効になり、ログイン時に日本語入力(fcitx5)のキーボードの配列を OS の設定に合わせます |

あとから行うときは、メニューの「WIRES-X 環境チェック」→ 6、または端末で `wx-root-tasks` を実行します。

## メニュー(「WIRES-X」の分類)

| 項目 | 内容 |
|---|---|
| WIRES-X | WIRES-X を起動します |
| WIRES-X の導入 | 入手した WIRES-X のインストーラー(zip / exe)を導入します |
| WIRES-X の設定 | ログイン時の自動起動、見張り(落ちたとき・固まったときに起動し直す)、実行中のスリープ抑止、使う機器(HRI-200 / PDN)、表示の言語 |
| WIRES-X 環境チェック | 環境の確認。ログの解析・接続の試験・レポート作成・ネットワークの確認もできます |
| Wine 設定(WIRES-X用) | WIRES-X 用のフォルダだけの Wine 設定です |
| WIRES-X Linux キットのアンインストール | キットを削除します(WIRES-X のフォルダと設定は残します) |

GNOME はメニューの分類を使わないため、アプリの一覧にそのまま並びます。

端末からは、次のコマンドも使えます(`~/.local/bin` が PATH に入っている場合): `wiresx` / `wx-check` / `wx-settings` / `wx-install-wiresx` / `wx-autostart` / `wx-prefix` / `wx-wine` / `wx-uninstall`

## 使い方のメモ

- 初めて WIRES-X を起動すると、ID 認証(アクティベーション)の画面が出ます
- 使う機器は、起動のたびに自動で切り替えます(COM3 = PDN、COM4 = HRI-200)
  - ケーブルは `/dev/serial/by-id/` の名前で探すので、USB の差し込み順が変わっても大丈夫です
  - 環境チェックで「COM1 は COM4 と同じ機器」などと出ることがあります。Wine が自動で付けた番号なので、WIRES-X では COM3 / COM4 を使ってください
- 日本語の入力(fcitx / IBus)が動いていれば、WIRES-X でも使えます。端末から起動したときも、入力方式を見て自動で設定します
- 画面からはみ出すときは、自動で最大化します
- WIRES-X に付いている YmLAN.exe は、自動起動の設定に関係なく常に動く「常駐の見張りソフト」で、自動起動のオン・オフもこのソフトが受け持っています(WIRES-X 本体にはその設定がありません)。キットは YmLAN.exe を動かさず、キット自身の見張りと「WIRES-X の設定」で代わりを務めます。インストーラーの「WIRES-X Auto Startを有効とする」は、導入の最後に一度だけ読んで、ログイン時の起動の初期値に使います。あとからの切り替えは「WIRES-X の設定」で行います
- Raspberry Pi の Wi-Fi が起動時などにつながらないことがある場合(Wi-Fi の部品の認証の時間切れ)、環境チェックが回数を数えて対策を案内します
- ログは `~/wiresx-lab/logs` にあります。困ったときは「WIRES-X 環境チェック」→ 4(共有用レポート)を使ってください

## 更新・アンインストール

- 更新: 新しい AppImage を実行します。WIRES-X 本体と設定はそのまま残ります。新しい版があるかは「WIRES-X 環境チェック」で確かめられます
- アンインストール: メニューの「WIRES-X Linux キットのアンインストール」(または `wx-uninstall`)
  - `~/.wine-wiresx`(WIRES-X 本体・設定・ID 認証)、`~/wiresx-lab`(ログ)、`~/.config/wiresx-lab`(設定)は残します。不要なら自分で削除してください
  - 管理者の権限で行った設定を元に戻すコマンドも表示します

## 自分でビルドするとき

```
docker run --rm -v "$PWD:/src" -w /src debian:bookworm sh appimage/build-tools.sh out/tools-$(uname -m)
appimage/build.sh x86_64 out/tools-x86_64      # aarch64 は aarch64 の PC で作った tools が必要です
```

GitHub Actions(`.github/workflows/appimage.yml`)でも、x86_64 と aarch64 の両方を作ります。`appimage-v<版>` のタグを付けると、リリースを作ります。

## ライセンス

- キット本体: MIT(`Copyright (c) compact`。リポジトリのルートの [`LICENSE`](../LICENSE))
- 同梱している第三者のソフトウェア: [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)(Wine と修正版は GNU LGPL 2.1 以降、yad は GPL-3.0、box64 は MIT、Noto Sans JP は SIL OFL 1.1)
- WIRES-X は八重洲無線株式会社、Windows は Microsoft Corporation、Raspberry Pi は Raspberry Pi Ltd の商標または登録商標です
