WIRES-X Linux Kit: fixed parts of Wine 10.0 (32-bit / i386)  /  Wine 10.0 の修正版(32 ビット部品)

  wininet.dll   HTTP_QUERY_RAW_HEADERS(_CRLF) with a non-zero index returns ERROR_HTTP_HEADER_NOT_FOUND, as on Windows
                (WIRES-X looped on its update check and stayed OFFLINE)
                0 以外の番号で問い合わせたとき、Windows と同じく ERROR_HTTP_HEADER_NOT_FOUND を返す(OFFLINE のままになる問題)
  msgsm32.acm   GSM 6.10 acmFormatSuggest fills in cbSize itself
                (WIRES-X could not prepare the received audio conversion and crashed when the radio received)
                cbSize を自分で埋める(無線機が受信した瞬間に落ちる問題)
  comctl32.dll  columns after the first of a virtual list view (LVS_OWNERDATA) have no icon unless the application sets one
                (an "A" icon in every column of the station list)
                仮想リストの2列目以降はアイコンなし(局リストの全列に「A」が出る問題)
  user32.dll    1) IsDialogMessageA keeps a DBCS lead byte only for messages to its own dialog
                   (Japanese typed in WIRES-X's setting fields lost every first byte: ルーム → 擬)
                2) ANSI edit controls report and accept EM_GETSEL / EM_SETSEL positions in bytes on DBCS code pages
                   (Delphi programs such as Turbo HAMLOG/Win turned あいう into ・う)
                1) 宛先でない画面で DBCS の1バイト目を預からない  2) ANSI の入力欄の選択位置をバイト単位で扱う

License / ライセンス: GNU LGPL 2.1 or later (the same as Wine)
Source / ソース:      Wine 10.0 (tag wine-10.0 of https://gitlab.winehq.org/wine/wine) with
                      wine-10.0-wiresx.patch (wininet / msgsm32 / comctl32) and
                      wine-10.0-user32-dbcs-fixes.patch (user32), built for i386
Used with / 対象:     Kron4ek/Wine-Builds wine-10.0-amd64-wow64 (lib/wine/i386-windows)
