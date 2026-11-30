# wiresx-pi-setup

Raspberry Pi 4 / 5 と無線機(HRI-200 / PDN)だけで、YAESU の WIRES-X(Windows 用)を動かすためのセットアップキットです。
box64 + Wine で動かします。手順は手引きサイトを参照してください。

- **自己責任でお使いください。サポートは行っていません**
- 八重洲無線株式会社とは関係ありません。WIRES-X 本体・ロゴ・アイコンはこのリポジトリに含まれません(各自が公式サイトから入手します)

## Wine 10.0 の控えについて

- 元のファイル: https://github.com/Kron4ek/Wine-Builds/releases/tag/10.0 の `wine-10.0-amd64-wow64.tar.xz`
- 置き場所: [`mirror/`](mirror/) に3分割(`.part0`〜`.part2`。1ファイル 25 MiB 未満)で置いています
  - 元に戻すには、順につなげます: `cat wine-10.0-amd64-wow64.tar.xz.part* > wine-10.0-amd64-wow64.tar.xz`
- 内容は本家と同一です(無改変)。SHA-256 は [`mirror/wine-10.0-SHA256SUMS`](mirror/wine-10.0-SHA256SUMS)(つなげた後のファイルと、各分割ファイル)
- セットアップは、本家 → この控え の順に取得し、SHA-256 が一致しない場合は導入を中止します
- Wine は GNU LGPL 2.1 以降のソフトウェアです
  - Wine のソース: https://dl.winehq.org/wine/source/10.0/wine-10.0.tar.xz(WineHQ)
  - ビルド手順: https://github.com/Kron4ek/Wine-Builds(Kron4ek/Wine-Builds のスクリプト)
- WIRES-X 用に直した Wine の部品(wininet.dll / msgsm32.acm / comctl32.dll)は、このファイルとは別にキットに同梱しています。ソースは Wine 10.0 と、キット内のパッチ `wiresx/lab/share/wine-fixes/wine-10.0-wiresx.patch` です

## ライセンス

- このキット本体は MIT ライセンスです(`Copyright (c) compact`。[`LICENSE`](LICENSE))
- キットに同梱・セットアップ中に取得する第三者の部品と、そのライセンスは [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) にまとめています(Wine とその修正版は GNU LGPL 2.1 以降)
- AppImage 版の第三者のソフトウェアは `appimage/THIRD_PARTY_NOTICES.md` を参照してください
- WIRES-X は八重洲無線株式会社、Raspberry Pi は Raspberry Pi Ltd、Windows は Microsoft Corporation の商標または登録商標です
