/* SPDX-License-Identifier: GPL-2.0-or-later */
/*
 * Big Tabbed Dock — writing the files the dock and its controller keep:
 * settings, their backup, autostart entries.
 *
 * A file is replaced whole (a temporary file in the same directory, renamed
 * over it), so a crash of the program leaves the old contents or the new,
 * never half of each. There is no fsync: a sync on a busy disk stalls the
 * main loop for seconds, and these files only hold program state. A file
 * the user exports is theirs: GLib writes that one.
 */
#pragma once

#include <glib.h>

G_BEGIN_DECLS

/* Replaces path with len bytes of data (len < 0: a NUL-terminated string);
 * mode as for open(2), umask applied. */
gboolean btd_file_replace(const char *path, const char *data, gssize len, int mode, GError **error);

G_END_DECLS
