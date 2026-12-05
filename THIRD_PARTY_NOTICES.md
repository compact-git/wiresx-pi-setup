# THIRD_PARTY_NOTICES(第三者の部品とライセンス)

wiresx-pi-setup(このキット)本体は MIT ライセンスです(`LICENSE`)。
キットに同梱しているもの、セットアップ中に取得・導入するものは、それぞれ次のライセンスに従います。

## 同梱しているもの

| 部品 | 場所 | ライセンス | ソース |
|---|---|---|---|
| Wine の修正版(wininet.dll / msgsm32.acm / comctl32.dll / user32.dll) | `wiresx/lab/share/wine-fixes/` | GNU LGPL 2.1 以降 | Wine 10.0(https://gitlab.winehq.org/wine/wine の `wine-10.0` タグ)に、同梱の `wine-10.0-wiresx.patch` を当てて i386 向けにビルドしたもの |

## セットアップ中に取得・導入するもの(キットには同梱しない)

| 部品 | 取得のしかた | ライセンス | 備考 |
|---|---|---|---|
| Wine 10.0(Kron4ek/Wine-Builds の `wine-10.0-amd64-wow64`) | Kron4ek/Wine-Builds の配布ファイル(取得できないときは https://github.com/compact-git/wiresx-pi-setup の `mirror/` にある無改変の控え)。SHA-256 で確かめる | GNU LGPL 2.1 以降 | ソース: https://dl.winehq.org/wine/source/10.0/wine-10.0.tar.xz / ビルド手順: https://github.com/Kron4ek/Wine-Builds |
| box64 | Pi-Apps-Coders のリポジトリ(https://pi-apps-coders.github.io/box64-debs/)から deb で導入(Pi 5 は `box64-rpi5arm64`、Pi 4 は `box64-rpi4arm64`)。入らないときだけ、予備として https://github.com/ptitSeb/box64 のソースからビルド | MIT | 既定は `BOX64_SOURCE="repo"`(`/etc/wiresx-lab.conf`) |
| WhiteSur GTK テーマ | https://github.com/vinceliuice/WhiteSur-gtk-theme | MIT | |
| WhiteSur アイコンテーマ | https://github.com/vinceliuice/WhiteSur-icon-theme | GPL-3.0 | |
| Raspberry Pi OS / Debian のパッケージ(Xfce、fcitx5、Mozc、yad、xrdp、x11vnc、Samba、Mousepad、nomacs(nomacs-l10n)、VLC など) | apt | 各パッケージのライセンス | |
| Remo Frost(Host) | 「追加の部品・機能」または SD カードの作成で「ブラウザ(Remo Frost)」を選んだときだけ、https://github.com/compact-git/remo-frost の配布元の導入スクリプトで取得 | MIT | |
| 「追加の部品・機能」で入れるコーデック(ffmpeg、GStreamer のプラグイン) | apt(利用者が選んだときだけ) | 各パッケージのライセンス | |
| 利用者が追加するアプリ(Flatpak / deb / AppImage / Windows アプリ) | 利用者が取得 | 各アプリのライセンス | |

## 含まれないもの・注意

- WIRES-X は八重洲無線株式会社のソフトウェアです。このキットには含まれず、利用者が公式サイトから入手します。WIRES-X のロゴやアイコンも同梱していません(起動アイコンは、利用者が入手した WIRES-X 本体から、導入時に取り出します)
- このキットは非公式のものです。八重洲無線株式会社とは関係ありません
- このキットは無保証です。自己責任でお使いください(`LICENSE` を参照)
- WIRES-X は八重洲無線株式会社、Raspberry Pi は Raspberry Pi Ltd、Windows は Microsoft Corporation の商標または登録商標です。そのほかの名前も、各社の商標または登録商標です
