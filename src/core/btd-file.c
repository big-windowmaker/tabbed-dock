/* SPDX-License-Identifier: GPL-2.0-or-later */
#include "btd-file.h"

#include <errno.h>
#include <fcntl.h>
#include <glib/gstdio.h>
#include <string.h>
#include <unistd.h>

gboolean
btd_file_replace(const char *path, const char *data, gssize len, int mode, GError **error)
{
    gsize size = len < 0 ? strlen(data) : (gsize)len;
    char *tmp = g_strconcat(path, ".XXXXXX", NULL);
    int fd = g_mkstemp_full(tmp, O_WRONLY | O_CLOEXEC, mode);
    if (fd < 0) {
        int saved = errno;
        g_set_error(error, G_FILE_ERROR, g_file_error_from_errno(saved), "cannot create %s: %s", tmp,
                    g_strerror(saved));
        g_free(tmp);
        return FALSE;
    }
    int saved = 0;
    for (gsize done = 0; done < size;) {
        ssize_t n = write(fd, data + done, size - done);
        if (n >= 0) {
            done += (gsize)n;
        } else if (errno != EINTR) {
            saved = errno;
            break;
        }
    }
    if (close(fd) != 0 && saved == 0)
        saved = errno;
    if (saved == 0 && g_rename(tmp, path) != 0)
        saved = errno;
    if (saved != 0) {
        g_unlink(tmp);
        g_set_error(error, G_FILE_ERROR, g_file_error_from_errno(saved), "cannot write %s: %s", path,
                    g_strerror(saved));
    }
    g_free(tmp);
    return saved == 0;
}
