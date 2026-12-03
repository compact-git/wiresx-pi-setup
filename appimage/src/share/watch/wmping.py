#!/usr/bin/env python3
"""窓が応答しているかを確かめる(Windows の「応答なし」と同じ考え方)

  wmping.py <窓ID(0x...)> [待つ秒数(既定 5)]
    終了コード 0 = 応答あり / 1 = 応答なし / 2 = 確かめられない(画面に接続できないなど)

X11 の _NET_WM_PING を窓に送り、返事が来るかを見ます。
Wine は、窓を作ったスレッドがメッセージを処理しているときだけ返事をするので、
画面の処理が止まっている(固まっている)と返事が来ません。
外部のライブラリは使わず、libX11 を ctypes で直接呼びます。
"""
import ctypes
import ctypes.util
import select
import sys
import time

ClientMessage = 33
SubstructureNotifyMask = 1 << 19
SubstructureRedirectMask = 1 << 20
NoEventMask = 0


class XClientMessageEvent(ctypes.Structure):
    _fields_ = [
        ("type", ctypes.c_int),
        ("serial", ctypes.c_ulong),
        ("send_event", ctypes.c_int),
        ("display", ctypes.c_void_p),
        ("window", ctypes.c_ulong),
        ("message_type", ctypes.c_ulong),
        ("format", ctypes.c_int),
        ("data", ctypes.c_long * 5),
    ]


class XEvent(ctypes.Union):
    _fields_ = [("type", ctypes.c_int), ("xclient", XClientMessageEvent), ("pad", ctypes.c_long * 24)]


def main():
    if len(sys.argv) < 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    win = int(sys.argv[1], 0)
    timeout = float(sys.argv[2]) if len(sys.argv) > 2 else 5.0
    path = ctypes.util.find_library("X11") or "libX11.so.6"
    try:
        x = ctypes.CDLL(path)
    except OSError:
        return 2
    x.XOpenDisplay.restype = ctypes.c_void_p
    x.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x.XDefaultRootWindow.restype = ctypes.c_ulong
    x.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
    x.XInternAtom.restype = ctypes.c_ulong
    x.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
    x.XSelectInput.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_long]
    x.XSendEvent.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_long, ctypes.POINTER(XEvent)]
    x.XFlush.argtypes = [ctypes.c_void_p]
    x.XPending.argtypes = [ctypes.c_void_p]
    x.XNextEvent.argtypes = [ctypes.c_void_p, ctypes.POINTER(XEvent)]
    x.XConnectionNumber.argtypes = [ctypes.c_void_p]
    x.XCloseDisplay.argtypes = [ctypes.c_void_p]
    # 窓が消えていたときのエラーで止まらないようにする
    handler_t = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)
    errors = []
    on_error = handler_t(lambda d, e: errors.append(1) or 0)
    x.XSetErrorHandler(on_error)

    dpy = x.XOpenDisplay(None)
    if not dpy:
        return 2
    root = x.XDefaultRootWindow(dpy)
    wm_protocols = x.XInternAtom(dpy, b"WM_PROTOCOLS", 0)
    net_wm_ping = x.XInternAtom(dpy, b"_NET_WM_PING", 0)
    # 返事はルート窓に送られてくるので、ルート窓の通知を受け取る
    x.XSelectInput(dpy, root, SubstructureNotifyMask)

    stamp = int(time.time() * 1000) & 0x7FFFFFFF
    ev = XEvent()
    ev.xclient.type = ClientMessage
    ev.xclient.window = win
    ev.xclient.message_type = wm_protocols
    ev.xclient.format = 32
    ev.xclient.data[0] = net_wm_ping
    ev.xclient.data[1] = stamp
    ev.xclient.data[2] = win
    x.XSendEvent(dpy, win, 0, NoEventMask, ctypes.byref(ev))
    x.XFlush(dpy)
    if errors:
        x.XCloseDisplay(dpy)
        return 2

    fd = x.XConnectionNumber(dpy)
    end = time.time() + timeout
    got = False
    while not got:
        while x.XPending(dpy):
            x.XNextEvent(dpy, ctypes.byref(ev))
            c = ev.xclient
            if (ev.type == ClientMessage and c.message_type == wm_protocols
                    and c.data[0] == net_wm_ping and c.data[1] == stamp):
                got = True
                break
        if got:
            break
        left = end - time.time()
        if left <= 0:
            break
        select.select([fd], [], [], left)
    x.XCloseDisplay(dpy)
    if errors and not got:
        return 2
    return 0 if got else 1


if __name__ == "__main__":
    sys.exit(main())
