# THIRD_PARTY_NOTICES(AppImage 版 / AppImage edition)

[日本語](#日本語) / [English](#english)

## 日本語

WIRES-X Linux キット(AppImage 版。このフォルダ `appimage/`)のキット本体(キットが書いたスクリプト・設定・画面)は MIT ライセンスです(リポジトリのルートの `LICENSE`。AppImage の中にも同じものを入れています)。
AppImage に同梱している第三者のソフトウェアと、そのライセンスは次のとおりです。

### 同梱しているもの

| 部品 | AppImage 内の場所(導入後は `~/.local/share/wiresx/`) | ライセンス | ソース |
|---|---|---|---|
| Wine 10.0(Kron4ek/Wine-Builds の `wine-10.0-amd64-wow64`。下の4ファイル以外は無改変) | `payload/runtime/wine/` | GNU LGPL 2.1 以降 | https://dl.winehq.org/wine/source/10.0/wine-10.0.tar.xz(WineHQ)/ ビルド手順: https://github.com/Kron4ek/Wine-Builds 。同じソースを、各リリースにも添付します |
| Wine の修正版(wininet.dll / msgsm32.acm / comctl32.dll / user32.dll。i386) | `payload/runtime/wine/wine-10.0-amd64-wow64/lib/wine/i386-windows/`(控え: `payload/share/wine-fixes/`) | GNU LGPL 2.1 以降 | Wine 10.0(https://gitlab.winehq.org/wine/wine の `wine-10.0` タグ)に、同梱のパッチ `wine-10.0-wiresx.patch`(wininet / msgsm32 / comctl32)と `wine-10.0-user32-dbcs-fixes.patch`(user32)を当てて、i386 向けにビルドしたもの。パッチは `appimage/src/share/wine-fixes/` と各リリースにあります |
| box64 v0.4.4(aarch64 版だけ) | `payload/runtime/box64/` | MIT | https://github.com/ptitSeb/box64(`v0.4.4` タグ。`appimage/build-tools.sh` でビルド) |
| box64 に付属の x86_64 用ライブラリ(libstdc++.so.6 / libgcc_s.so.1。aarch64 版だけ) | `payload/runtime/box64/x64lib/` | GPL-3.0(GCC Runtime Library Exception 付き) | https://github.com/ptitSeb/box64 の `x64lib/`(元は GCC。https://gcc.gnu.org/) |
| yad 14.1(画面の部品) | `payload/runtime/tools/yad` | GPL-3.0 | https://github.com/v1cont/yad(`v14.1` タグ。`appimage/build-tools.sh` でビルド)。同じソースを、各リリースにも添付します |
| Noto Sans JP(日本語フォント) | `payload/share/fonts/` | SIL Open Font License 1.1 | https://github.com/notofonts/noto-cjk(`Sans2.004` タグの `Sans/SubsetOTF/JP/NotoSansJP-Regular.otf`)。ライセンス文: `payload/share/fonts/LICENSE-NotoSansJP.txt` |
| AppImage のランタイム(type2-runtime) | AppImage ファイルの先頭 | MIT | https://github.com/AppImage/type2-runtime |

### 同梱しないもの

| 部品 | 取得のしかた | ライセンス |
|---|---|---|
| WIRES-X | 利用者が八重洲無線株式会社の公式サイトから入手 | 八重洲無線株式会社のソフトウェア |
| wine-mono(.NET が必要と判定されたときだけ) | `wx-prefix mono` が https://github.com/madewokherd/wine-mono から取得 | MIT ほか(wine-mono の配布物に記載) |

### 注意

- WIRES-X は八重洲無線株式会社のソフトウェアです。このキットには含まれず、利用者が公式サイトから入手します。WIRES-X のロゴやアイコンも同梱していません(メニューのアイコンは、利用者が入手した WIRES-X 本体から、導入時に取り出します)
- このキットは非公式のものです。八重洲無線株式会社とは関係ありません
- このキットは無保証です。自己責任でお使いください(`LICENSE` を参照)
- WIRES-X は八重洲無線株式会社、Windows は Microsoft Corporation、Raspberry Pi は Raspberry Pi Ltd の商標または登録商標です。そのほかの名前も、各社の商標または登録商標です

## English

The WIRES-X Linux Kit (AppImage edition, this folder `appimage/`) itself — the scripts, settings and screens written for the kit — is under the MIT License (`LICENSE` at the root of this repository; the same file is inside the AppImage).
The third-party software bundled in the AppImage, and its licenses:

### Bundled

| Component | Location in the AppImage (after installing: `~/.local/share/wiresx/`) | License | Source |
|---|---|---|---|
| Wine 10.0 (Kron4ek/Wine-Builds `wine-10.0-amd64-wow64`; unmodified except the four files below) | `payload/runtime/wine/` | GNU LGPL 2.1 or later | https://dl.winehq.org/wine/source/10.0/wine-10.0.tar.xz (WineHQ) / build scripts: https://github.com/Kron4ek/Wine-Builds . The same source is attached to every release |
| Wine fixes (wininet.dll / msgsm32.acm / comctl32.dll / user32.dll, i386) | `payload/runtime/wine/wine-10.0-amd64-wow64/lib/wine/i386-windows/` (copies: `payload/share/wine-fixes/`) | GNU LGPL 2.1 or later | Wine 10.0 (tag `wine-10.0` of https://gitlab.winehq.org/wine/wine) with the included patches `wine-10.0-wiresx.patch` (wininet / msgsm32 / comctl32) and `wine-10.0-user32-dbcs-fixes.patch` (user32), built for i386. The patches are in `appimage/src/share/wine-fixes/` and attached to every release |
| box64 v0.4.4 (aarch64 only) | `payload/runtime/box64/` | MIT | https://github.com/ptitSeb/box64 (tag `v0.4.4`, built by `appimage/build-tools.sh`) |
| x86_64 libraries shipped with box64 (libstdc++.so.6 / libgcc_s.so.1; aarch64 only) | `payload/runtime/box64/x64lib/` | GPL-3.0 with the GCC Runtime Library Exception | `x64lib/` of https://github.com/ptitSeb/box64 (originally GCC, https://gcc.gnu.org/) |
| yad 14.1 (dialogs) | `payload/runtime/tools/yad` | GPL-3.0 | https://github.com/v1cont/yad (tag `v14.1`, built by `appimage/build-tools.sh`). The same source is attached to every release |
| Noto Sans JP (Japanese font) | `payload/share/fonts/` | SIL Open Font License 1.1 | https://github.com/notofonts/noto-cjk (`Sans/SubsetOTF/JP/NotoSansJP-Regular.otf` of tag `Sans2.004`). License text: `payload/share/fonts/LICENSE-NotoSansJP.txt` |
| AppImage runtime (type2-runtime) | at the start of the AppImage file | MIT | https://github.com/AppImage/type2-runtime |

### Not bundled

| Component | How it is obtained | License |
|---|---|---|
| WIRES-X | downloaded by the user from the official website of YAESU MUSEN CO., LTD. | software of YAESU MUSEN CO., LTD. |
| wine-mono (only when .NET is found to be needed) | `wx-prefix mono` downloads it from https://github.com/madewokherd/wine-mono | MIT and others (see the wine-mono package) |

### Notes

- WIRES-X is software of YAESU MUSEN CO., LTD. It is not included in this kit; users download it from the official website. The WIRES-X logo and icons are not included either (the menu icon is taken from the user's own copy of WIRES-X when it is installed)
- This kit is unofficial and not affiliated with YAESU MUSEN CO., LTD.
- This kit comes with no warranty. Use it at your own risk (see `LICENSE`)
- WIRES-X is a trademark or registered trademark of YAESU MUSEN CO., LTD., Windows of Microsoft Corporation, Raspberry Pi of Raspberry Pi Ltd. Other names are trademarks or registered trademarks of their respective owners
