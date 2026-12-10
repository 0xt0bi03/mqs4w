#!/usr/bin/env python3
"""Native folder picker for Wall_switcher.qml.

Quickshell panel windows cannot parent a Qt FolderDialog, so the wallpaper
picker launches this small GTK dialog instead. It prints the chosen directory
to stdout (and nothing when cancelled).
"""

import sys

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk


def main():
    start = sys.argv[1] if len(sys.argv) > 1 else ""

    dialog = Gtk.FileChooserDialog(
        title="Select wallpaper directory",
        action=Gtk.FileChooserAction.SELECT_FOLDER,
    )
    dialog.add_button("Cancel", Gtk.ResponseType.CANCEL)
    dialog.add_button("Select", Gtk.ResponseType.ACCEPT)

    if start:
        dialog.set_current_folder(start)

    try:
        if dialog.run() == Gtk.ResponseType.ACCEPT:
            chosen = dialog.get_filename()
            if chosen:
                print(chosen, flush=True)
    finally:
        dialog.destroy()


if __name__ == "__main__":
    main()
