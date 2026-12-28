#!/usr/bin/python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Janela de teste do wl-area: título largura altura altura_mínima [nova_altura segundos].

Grava em $WORK/size-<título> o tamanho que o programa tem de fato. SIGUSR1
maximiza e restaura. Com "insiste" no título, volta a pedir a nova altura
sempre que fica menor, e conta os pedidos em $WORK/asked-<título>.
"""

import os
import signal
import sys

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("Gtk", "3.0")
from gi.repository import Gdk, GLib, Gtk

title = sys.argv[1]
width, height, min_height = map(int, sys.argv[2:5])
later = int(sys.argv[5]) if len(sys.argv) > 6 else 0
work = os.environ["WORK"]
asked = 0


def write(kind: str, text: str) -> None:
    with open(f"{work}/{kind}-{title}", "w", encoding="utf-8") as out:
        out.write(text)


def grow() -> bool:
    global asked
    asked += 1
    write("asked", str(asked))
    window.resize(width, later)
    return GLib.SOURCE_REMOVE


def allocated(*_args) -> None:
    now = window.get_size()
    write("size", f"{now.width}x{now.height}")
    if asked and "insiste" in title and now.height < later:
        GLib.idle_add(grow)


def toggle_maximized() -> bool:
    (window.unmaximize if window.is_maximized() else window.maximize)()
    return GLib.SOURCE_CONTINUE


GLib.set_prgname(title)
Gdk.set_program_class(title)
window = Gtk.Window(title=title)
window.set_default_size(width, height)
area = Gtk.DrawingArea()
area.set_size_request(50, min_height)
window.add(area)
window.connect("size-allocate", allocated)
window.connect("destroy", Gtk.main_quit)
GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGUSR1, toggle_maximized)
if later:
    GLib.timeout_add(int(float(sys.argv[6]) * 1000), grow)
window.show_all()
Gtk.main()
