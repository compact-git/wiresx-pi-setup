#!/usr/bin/env python3
"""X11 window helper for WIRES-X (replaces xdotool / wmctrl / xprop / xwininfo)

  wxwin.py main
      Print "<window id> <width> <height>" of the WIRES-X main window
      (WM_CLASS contains wires-x.exe, at least 600x400). Exit 1 when there is none.
  wxwin.py fit <window id> [--watch SECONDS]
      If the window (title bar and frame included) does not fit in the usable area of the screen
      (_NET_WORKAREA, without the panels), maximize it. With --watch, keep checking for that many
      seconds and maximize it again when WIRES-X restores its own size (it does so when the ID
      activation screen opens). Prints "fit_window: ..." lines for the run record (*.meta).
  wxwin.py xim
      Print the input methods that accept Japanese input from X programs such as Wine
      (XIM_SERVERS on the root window, e.g. "fcitx"). Exit 1 when there is none.

Only libX11 is used, through ctypes. Exit 2 when the screen cannot be opened.
"""
import ctypes
import ctypes.util
import sys
import time

XA_ATOM, XA_CARDINAL, XA_WINDOW = 4, 6, 33
ClientMessage = 33
SubstructureNotifyMask = 1 << 19
SubstructureRedirectMask = 1 << 20


class XWindowAttributes(ctypes.Structure):
    _fields_ = [("x", ctypes.c_int), ("y", ctypes.c_int), ("width", ctypes.c_int), ("height", ctypes.c_int),
                ("border_width", ctypes.c_int), ("depth", ctypes.c_int), ("visual", ctypes.c_void_p),
                ("root", ctypes.c_ulong), ("c_class", ctypes.c_int), ("bit_gravity", ctypes.c_int),
                ("win_gravity", ctypes.c_int), ("backing_store", ctypes.c_int), ("backing_planes", ctypes.c_ulong),
                ("backing_pixel", ctypes.c_ulong), ("save_under", ctypes.c_int), ("colormap", ctypes.c_ulong),
                ("map_installed", ctypes.c_int), ("map_state", ctypes.c_int), ("all_event_masks", ctypes.c_long),
                ("your_event_mask", ctypes.c_long), ("do_not_propagate_mask", ctypes.c_long),
                ("override_redirect", ctypes.c_int), ("screen", ctypes.c_void_p)]


class XClientMessageEvent(ctypes.Structure):
    _fields_ = [("type", ctypes.c_int), ("serial", ctypes.c_ulong), ("send_event", ctypes.c_int),
                ("display", ctypes.c_void_p), ("window", ctypes.c_ulong), ("message_type", ctypes.c_ulong),
                ("format", ctypes.c_int), ("data", ctypes.c_long * 5)]


class XEvent(ctypes.Union):
    _fields_ = [("type", ctypes.c_int), ("xclient", XClientMessageEvent), ("pad", ctypes.c_long * 24)]


class X:
    def __init__(self):
        path = ctypes.util.find_library("X11") or "libX11.so.6"
        x = ctypes.CDLL(path)
        x.XOpenDisplay.restype = ctypes.c_void_p
        x.XOpenDisplay.argtypes = [ctypes.c_char_p]
        x.XDefaultRootWindow.restype = ctypes.c_ulong
        x.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
        x.XInternAtom.restype = ctypes.c_ulong
        x.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
        x.XGetWindowProperty.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_long, ctypes.c_long,
                                         ctypes.c_int, ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong),
                                         ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_ulong),
                                         ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_void_p)]
        x.XFree.argtypes = [ctypes.c_void_p]
        x.XGetAtomName.restype = ctypes.c_void_p
        x.XGetAtomName.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
        x.XGetWindowAttributes.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.POINTER(XWindowAttributes)]
        x.XTranslateCoordinates.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_int, ctypes.c_int,
                                            ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int),
                                            ctypes.POINTER(ctypes.c_ulong)]
        x.XSendEvent.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_long, ctypes.POINTER(XEvent)]
        x.XFlush.argtypes = [ctypes.c_void_p]
        x.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]
        x.XCloseDisplay.argtypes = [ctypes.c_void_p]
        self.handler = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p)(lambda d, e: 0)
        x.XSetErrorHandler(self.handler)    # a window that disappeared must not stop us
        self.x = x
        self.dpy = x.XOpenDisplay(None)
        if not self.dpy:
            raise OSError("cannot open display")
        self.root = x.XDefaultRootWindow(self.dpy)

    def atom(self, name):
        return self.x.XInternAtom(self.dpy, name.encode(), 0)

    def prop(self, win, name, req_type=0):
        """Returns (type, format, list of values or bytes)"""
        t, f, n, after = ctypes.c_ulong(), ctypes.c_int(), ctypes.c_ulong(), ctypes.c_ulong()
        data = ctypes.c_void_p()
        rc = self.x.XGetWindowProperty(self.dpy, win, self.atom(name), 0, 4096, 0, req_type, ctypes.byref(t),
                                       ctypes.byref(f), ctypes.byref(n), ctypes.byref(after), ctypes.byref(data))
        if rc != 0 or not data.value:
            return None, 0, []
        try:
            if f.value == 32:
                arr = ctypes.cast(data, ctypes.POINTER(ctypes.c_ulong))
                return t.value, 32, [arr[i] for i in range(n.value)]
            if f.value == 8:
                return t.value, 8, ctypes.string_at(data, n.value)
            return t.value, f.value, []
        finally:
            self.x.XFree(data)

    def cardinals(self, win, name):
        _, f, v = self.prop(win, name)
        return v if f == 32 else []

    def wm_class(self, win):
        _, f, v = self.prop(win, "WM_CLASS")
        return v.decode("utf-8", "replace").replace("\0", ".").lower() if f == 8 else ""

    def attrs(self, win):
        a = XWindowAttributes()
        if not self.x.XGetWindowAttributes(self.dpy, win, ctypes.byref(a)):
            return None
        return a

    def abs_pos(self, win):
        x, y, child = ctypes.c_int(), ctypes.c_int(), ctypes.c_ulong()
        self.x.XTranslateCoordinates(self.dpy, win, self.root, 0, 0, ctypes.byref(x), ctypes.byref(y), ctypes.byref(child))
        return x.value, y.value

    def maximized(self, win):
        st = self.cardinals(win, "_NET_WM_STATE")
        return self.atom("_NET_WM_STATE_MAXIMIZED_VERT") in st and self.atom("_NET_WM_STATE_MAXIMIZED_HORZ") in st

    def maximize(self, win):
        ev = XEvent()
        ev.xclient.type = ClientMessage
        ev.xclient.window = win
        ev.xclient.message_type = self.atom("_NET_WM_STATE")
        ev.xclient.format = 32
        ev.xclient.data[0] = 1  # add
        ev.xclient.data[1] = self.atom("_NET_WM_STATE_MAXIMIZED_VERT")
        ev.xclient.data[2] = self.atom("_NET_WM_STATE_MAXIMIZED_HORZ")
        ev.xclient.data[3] = 1  # normal application
        self.x.XSendEvent(self.dpy, self.root, 0, SubstructureRedirectMask | SubstructureNotifyMask, ctypes.byref(ev))
        self.x.XFlush(self.dpy)


def find_main(x):
    for w in x.cardinals(x.root, "_NET_CLIENT_LIST"):
        if "wires-x.exe" not in x.wm_class(w):
            continue
        a = x.attrs(w)
        if a and a.width >= 600 and a.height >= 400 and a.map_state == 2:
            return w, a.width, a.height
    return None


def measure(x, win):
    """(fits?, description)"""
    a = x.attrs(win)
    if not a:
        return None, "window is gone"
    fe = x.cardinals(win, "_NET_FRAME_EXTENTS")
    fl, fr, ft, fb = fe[:4] if len(fe) >= 4 else (0, 0, 30, 0)   # no frame info: assume a 30px title bar
    wa = x.cardinals(x.root, "_NET_WORKAREA")
    cur = (x.cardinals(x.root, "_NET_CURRENT_DESKTOP") or [0])[0]
    if len(wa) >= 4 * (cur + 1):
        wx_, wy, ww, wh = wa[4 * cur:4 * cur + 4]
    else:
        geo = x.attrs(x.root)
        wx_, wy, ww, wh = 0, 26, geo.width, geo.height - 26
    ax, ay = x.abs_pos(win)
    outer_w, outer_h = a.width + fl + fr, a.height + ft + fb
    bottom = ay + a.height + fb
    fits = not (outer_w > ww or outer_h > wh or bottom > wy + wh)
    desc = (f"client={a.width}x{a.height} frame={fl},{fr},{ft},{fb} outer={outer_w}x{outer_h} "
            f"bottom={bottom} workarea={wx_},{wy},{ww}x{wh}")
    return fits, desc


def cmd_fit(x, win, watch):
    fits, desc = measure(x, win)
    if fits is None:
        print(f"fit_window: {desc}")
        return 0
    print(f"fit_window: {desc}")
    if fits:
        print("fit_window: fits, left as it is")
        return 0
    x.maximize(win)
    print("fit_window: does not fit, maximized")
    sys.stdout.flush()
    end, again = time.time() + watch, 0
    while time.time() < end and again < 10:
        time.sleep(2)
        if x.attrs(win) is None:
            break
        if x.maximized(win):
            continue
        fits, desc = measure(x, win)
        if fits is None:
            break
        if not fits:
            x.maximize(win)
            again += 1
            print(f"fit_window: WIRES-X restored its size ({desc}), maximized again")
            sys.stdout.flush()
    return 0


def cmd_xim(x):
    """XIM servers announce themselves as atoms "@server=<name>" in XIM_SERVERS on the root window"""
    if not x.x.XInternAtom(x.dpy, b"XIM_SERVERS", 1):     # only_if_exists: nobody ever registered one
        return 1
    _, f, atoms = x.prop(x.root, "XIM_SERVERS", XA_ATOM)
    names = []
    for a in atoms if f == 32 else []:
        p = x.x.XGetAtomName(x.dpy, a)
        if p:
            names.append(ctypes.string_at(p).decode("utf-8", "replace").replace("@server=", ""))
            x.x.XFree(p)
    if not names:
        return 1
    print(" ".join(names))
    return 0


def main(argv):
    if len(argv) < 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    try:
        x = X()
    except OSError:
        return 2
    if argv[1] == "main":
        r = find_main(x)
        if not r:
            return 1
        print(f"0x{r[0]:x} {r[1]} {r[2]}")
        return 0
    if argv[1] == "xim":
        return cmd_xim(x)
    if argv[1] == "fit" and len(argv) >= 3:
        watch = 0
        if "--watch" in argv:
            watch = int(argv[argv.index("--watch") + 1])
        return cmd_fit(x, int(argv[2], 0), watch)
    print(__doc__.strip(), file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
