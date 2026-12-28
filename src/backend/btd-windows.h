/* SPDX-License-Identifier: GPL-2.0-or-later */
/*
 * Big Tabbed Dock — window tracking interface.
 *
 * Backends:
 *   x11      EWMH/ICCCM on the X root window (Window Maker): list, state,
 *            activate (_NET_ACTIVE_WINDOW), minimise (WM_CHANGE_STATE),
 *            close (_NET_CLOSE_WINDOW). Event driven (PropertyNotify).
 *   wlr      zwlr_foreign_toplevel_manager_v1 when the compositor has it:
 *            list, state, activate, minimise, close.
 *   ext      ext_foreign_toplevel_list_v1 (wlmaker): list only. Activation
 *            falls back to relaunching through GIO with an xdg-activation
 *            token, which single-instance applications honour.
 *   none     no tracking (unknown session).
 */
#pragma once

#include <gtk/gtk.h>

G_BEGIN_DECLS

typedef enum {
    BTD_WIN_CAP_LIST = 1 << 0,
    BTD_WIN_CAP_STATE = 1 << 1,    /* knows active/minimised */
    BTD_WIN_CAP_ACTIVATE = 1 << 2,
    BTD_WIN_CAP_MINIMIZE = 1 << 3,
    BTD_WIN_CAP_CLOSE = 1 << 4,
    BTD_WIN_CAP_SET_STATE = 1 << 5, /* fullscreen / maximized on and off */
} BtdWindowCaps;

/* States set_state() can switch (EWMH _NET_WM_STATE). */
typedef enum {
    BTD_WIN_STATE_FULLSCREEN,
    BTD_WIN_STATE_MAXIMIZED,
} BtdWindowState;

typedef struct {
    guint64 id;
    guint64 serial;               /* creation order */
    char *app_id;                 /* Wayland app_id or _GTK_APPLICATION_ID */
    char *wm_class;
    char *wm_instance;
    char *title;
    char *launched_desktop_file;  /* GIO_LAUNCHED_DESKTOP_FILE of the client */
    char *exe;                    /* basename of /proc/<pid>/exe */
    int pid;
    gboolean active;
    gboolean minimized;
    gboolean fullscreen;          /* known only with BTD_WIN_CAP_SET_STATE */
    gboolean maximized;           /* both directions */
    gpointer handle;              /* backend data */
    /* X11: frame-independent position of the client window on the root
     * (for the per-monitor docks); has_geometry FALSE when unknown */
    int x, y, width, height;
    gboolean has_geometry;
    int monitor_hint;             /* monitor of the window centre, -1 unknown */
    char *desktop_id;             /* resolved by the dock, cached */
    /* X11: the window's own icon (_NET_WM_ICON, the size closest above
     * 64 px), for an application with no .desktop; NULL when it has none
     * (and always on Wayland). icon_serial is unique to each icon read. */
    cairo_surface_t *icon;
    guint icon_serial;
    gboolean resolved;
    struct _BtdWindowTracker *tracker;
} BtdWindow;

typedef struct _BtdWindowTracker BtdWindowTracker;
typedef void (*BtdWindowsChangedFunc)(BtdWindowTracker *tracker, gpointer user_data);
typedef void (*BtdShortcutFunc)(int action, gpointer user_data); /* 1..9 tab, -1 prev, -2 next */

struct _BtdWindowTracker {
    const char *name;
    guint caps;
    GHashTable *windows; /* guint64* id -> BtdWindow* */
    guint64 next_serial;
    BtdWindowsChangedFunc changed;
    gpointer changed_data;
    guint idle_id;
    /* Windows taken out of the table, freed only after the changed callback:
     * until then the dock's groups still point to them. */
    GPtrArray *retired;

    void (*activate)(BtdWindowTracker *t, BtdWindow *w, guint32 time);
    void (*minimize)(BtdWindowTracker *t, BtdWindow *w);
    void (*close)(BtdWindowTracker *t, BtdWindow *w);
    /* A window without a title bar (fullscreen) has no window menu of its
     * own under Window Maker: the dock is then the way back. */
    void (*set_state)(BtdWindowTracker *t, BtdWindow *w, BtdWindowState state, gboolean on);
    void (*destroy)(BtdWindowTracker *t);
};

/* Picks the backend for the GDK display in use. Never returns NULL. */
BtdWindowTracker *btd_window_tracker_new(GdkDisplay *display);
void btd_window_tracker_free(BtdWindowTracker *t);
void btd_window_tracker_set_changed_func(BtdWindowTracker *t, BtdWindowsChangedFunc func, gpointer data);

/* Sorted by creation order. Free the list (not the windows). */
GList *btd_window_tracker_list(BtdWindowTracker *t);

/* For backends. */
void btd_window_tracker_init_base(BtdWindowTracker *t, const char *name, guint caps);
BtdWindow *btd_window_new(BtdWindowTracker *t, guint64 id);
void btd_window_tracker_queue_changed(BtdWindowTracker *t);
void btd_window_set_string(char **field, const char *value, gboolean *changed);

#ifdef BTD_HAVE_X11
BtdWindowTracker *btd_x11_tracker_new(GdkDisplay *display);
/* Grabs Super+Alt+1..9 and Super+Alt+Page_Up/Page_Down on the root window.
 * Returns the number of grabs that succeeded (others belong to someone else). */
int btd_x11_grab_shortcuts(GdkDisplay *display, BtdShortcutFunc func, gpointer data);
void btd_x11_ungrab_shortcuts(GdkDisplay *display);
/* Width taken by Window Maker's Dock and Clip (their columns of tiles) at
 * the left and right of the shelf's body (root coordinates: the strip it
 * reserves, not the whole window), for the full-width shelf. Rules in
 * core/btd-geometry.h. */
void btd_x11_wm_dock_margins(GdkDisplay *display, const GdkRectangle *body, int *left, int *right);
typedef void (*BtdWmDockFunc)(gpointer data);
/* Called when one of those tiles maps, moves or goes. */
void btd_x11_set_wm_dock_func(BtdWmDockFunc func, gpointer data);
#endif
#ifdef BTD_HAVE_WAYLAND
BtdWindowTracker *btd_wayland_tracker_new(GdkDisplay *display);
/* Connector name of a monitor (xdg-output); NULL until known. */
const char *btd_wayland_monitor_name(GdkMonitor *monitor);
/* TRUE too when the compositor does not tell where the windows are. */
gboolean btd_wayland_window_on_monitor(BtdWindow *w, GdkMonitor *monitor);
void btd_wayland_set_names_changed(void (*func)(void));
#endif
/* Whether the window (its centre, on X11) is on the monitor, for the
 * per-monitor docks; TRUE when that is not known. */
gboolean btd_window_on_monitor(BtdWindow *w, GdkMonitor *monitor);
/* Stable monitor name: RandR output on X11, xdg-output name on Wayland. */
const char *btd_monitor_name(GdkMonitor *monitor);

G_END_DECLS
