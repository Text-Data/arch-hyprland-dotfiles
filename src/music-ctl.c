#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/stat.h>
#include <signal.h>
#include <fcntl.h>

#define SOCK_PATH "/tmp/mpv-music.sock"
#define SHUFFLE_STATE "/tmp/mpv-shuffle.state"

static int connect_ipc(int timeout_ms) {
    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    if (timeout_ms > 0) {
        struct timeval tv = { timeout_ms / 1000, (timeout_ms % 1000) * 1000 };
        setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
        setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof(tv));
    }
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    strncpy(addr.sun_path, SOCK_PATH, sizeof(addr.sun_path) - 1);
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static int send_ipc(const char *cmd, char *resp, size_t resp_sz) {
    int fd = connect_ipc(150);
    if (fd < 0) return 0;
    size_t len = strlen(cmd);
    if (write(fd, cmd, len) != (ssize_t)len || write(fd, "\n", 1) != 1) {
        close(fd);
        return 0;
    }
    if (resp && resp_sz > 0) {
        ssize_t n = read(fd, resp, resp_sz - 1);
        resp[n > 0 ? n : 0] = '\0';
    }
    close(fd);
    return 1;
}

static void trigger_waybar(void) {
    if (fork() == 0) {
        int devnull = open("/dev/null", O_WRONLY);
        if (devnull >= 0) { dup2(devnull, 1); dup2(devnull, 2); close(devnull); }
        execlp("systemctl", "systemctl", "--user", "kill", "-s", "RTMIN+8", "waybar.service", NULL);
        _exit(0);
    }
}

static void notify(const char *msg) {
    if (fork() == 0) {
        int devnull = open("/dev/null", O_WRONLY);
        if (devnull >= 0) { dup2(devnull, 1); dup2(devnull, 2); close(devnull); }
        execlp("notify-send", "notify-send", "-t", "1500", "Music", msg, NULL);
        _exit(0);
    }
}

static void get_music_dir(char *out, size_t sz) {
    const char *home = getenv("HOME");
    if (!home) home = "/tmp";
    char env_path[512];
    snprintf(env_path, sizeof(env_path), "%s/.config/user-paths.env", home);
    FILE *f = fopen(env_path, "r");
    if (f) {
        char line[512];
        while (fgets(line, sizeof(line), f)) {
            if (strncmp(line, "MUSIC_DIR=", 10) == 0) {
                char *val = line + 10;
                val[strcspn(val, "\r\n")] = 0;
                if (*val == '"' || *val == '\'') val++;
                size_t l = strlen(val);
                if (l > 0 && (val[l - 1] == '"' || val[l - 1] == '\'')) val[l - 1] = 0;
                if (strncmp(val, "$HOME", 5) == 0) {
                    snprintf(out, sz, "%s%s", home, val + 5);
                } else if (*val) {
                    snprintf(out, sz, "%s", val);
                }
                fclose(f);
                return;
            }
        }
        fclose(f);
    }
    snprintf(out, sz, "%s/Music", home);
}

static void spawn_mpv(const char *target, int shuffle) {
    int r = system("pkill -x mpv >/dev/null 2>&1");
    (void)r;
    unlink(SOCK_PATH);
    unlink(SHUFFLE_STATE);

    if (shuffle) {
        FILE *sf = fopen(SHUFFLE_STATE, "w");
        if (sf) { fputs("1", sf); fclose(sf); }
    }

    if (fork() == 0) {
        setsid();
        int devnull = open("/dev/null", O_RDWR);
        if (devnull >= 0) { dup2(devnull, 0); dup2(devnull, 1); dup2(devnull, 2); close(devnull); }
        if (shuffle) {
            execlp("mpv", "mpv", "--no-video", "--loop-playlist=inf", "--audio-buffer=0.05",
                   "--input-ipc-server=" SOCK_PATH, "--shuffle", target, NULL);
        } else {
            execlp("mpv", "mpv", "--no-video", "--loop-playlist=inf", "--audio-buffer=0.05",
                   "--input-ipc-server=" SOCK_PATH, target, NULL);
        }
        _exit(0);
    }

    for (int i = 0; i < 25; i++) {
        if (access(SOCK_PATH, F_OK) == 0) break;
        usleep(15000);
    }
    trigger_waybar();
}

static void escape_json_utf8(const char *src, char *dst, size_t dst_sz, int max_chars) {
    size_t di = 0;
    int chars = 0;
    const unsigned char *p = (const unsigned char *)src;
    while (*p && chars < max_chars && di + 6 < dst_sz) {
        if ((*p & 0xC0) != 0x80) chars++;
        if (chars > max_chars) break;
        if (*p == '"' || *p == '\\') {
            dst[di++] = '\\';
            dst[di++] = (char)*p++;
        } else if (*p == '\n' || *p == '\r') {
            dst[di++] = ' ';
            p++;
        } else {
            dst[di++] = (char)*p++;
        }
    }
    dst[di] = '\0';
}

static void extract_title(const char *json, char *title_out, size_t out_sz) {
    const char *p = strstr(json, "\"data\":\"");
    if (!p) return;
    p += 8;
    char raw[512];
    size_t ri = 0;
    while (*p && ri + 1 < sizeof(raw)) {
        if (*p == '\\' && *(p + 1)) {
            p++;
            raw[ri++] = *p++;
        } else if (*p == '"') {
            break;
        } else {
            raw[ri++] = *p++;
        }
    }
    raw[ri] = '\0';
    if (ri > 0) escape_json_utf8(raw, title_out, out_sz, 28);
}

static void watch_loop(void) {
    char last_out[1024] = "";
    printf("{\"text\":\"\",\"class\":\"empty\"}\n");
    fflush(stdout);
    strcpy(last_out, "{\"text\":\"\",\"class\":\"empty\"}");

    while (1) {
        int fd = connect_ipc(0);
        if (fd >= 0) {
            const char *sub = "{\"command\":[\"observe_property\",1,\"pause\"]}\n"
                              "{\"command\":[\"observe_property\",2,\"media-title\"]}\n";
            if (write(fd, sub, strlen(sub)) < 0) { close(fd); usleep(200000); continue; }
            trigger_waybar();

            FILE *fp = fdopen(fd, "r");
            if (!fp) { close(fd); usleep(200000); continue; }

            int paused = 0;
            char title[256] = "Music";
            char line[2048];
            char out[1024];

            while (fgets(line, sizeof(line), fp)) {
                if (strstr(line, "\"id\":1")) {
                    if (strstr(line, "\"data\":true")) paused = 1;
                    else if (strstr(line, "\"data\":false")) paused = 0;
                } else if (strstr(line, "\"id\":2")) {
                    extract_title(line, title, sizeof(title));
                }
                const char *icon = paused ? "\uF04C" : "\uF04B";
                snprintf(out, sizeof(out), "{\"text\":\"%s %s\",\"class\":\"active\"}", icon, title);
                if (strcmp(out, last_out) != 0) {
                    printf("%s\n", out);
                    fflush(stdout);
                    strcpy(last_out, out);
                }
            }
            fclose(fp);
            if (strcmp(last_out, "{\"text\":\"\",\"class\":\"empty\"}") != 0) {
                printf("{\"text\":\"\",\"class\":\"empty\"}\n");
                fflush(stdout);
                strcpy(last_out, "{\"text\":\"\",\"class\":\"empty\"}");
            }
            trigger_waybar();
        }
        usleep(200000);
    }
}

int main(int argc, char **argv) {
    signal(SIGCHLD, SIG_IGN);
    const char *cmd = (argc > 1) ? argv[1] : "toggle";

    if (strcmp(cmd, "watch") == 0) {
        watch_loop();
    } else if (strcmp(cmd, "play") == 0 && argc > 2) {
        spawn_mpv(argv[2], 0);
    } else if (strcmp(cmd, "toggle") == 0) {
        if (!send_ipc("{\"command\":[\"cycle\",\"pause\"]}", NULL, 0)) {
            char dir[512];
            get_music_dir(dir, sizeof(dir));
            struct stat st;
            if (stat(dir, &st) == 0 && S_ISDIR(st.st_mode)) spawn_mpv(dir, 1);
        }
    } else if (strcmp(cmd, "next") == 0) {
        send_ipc("{\"command\":[\"playlist-next\",\"weak\"]}", NULL, 0);
        send_ipc("{\"command\":[\"set_property\",\"pause\",false]}", NULL, 0);
    } else if (strcmp(cmd, "prev") == 0) {
        send_ipc("{\"command\":[\"playlist-prev\",\"weak\"]}", NULL, 0);
        send_ipc("{\"command\":[\"set_property\",\"pause\",false]}", NULL, 0);
    } else if (strcmp(cmd, "seek-fwd") == 0) {
        send_ipc("{\"command\":[\"seek\",10]}", NULL, 0);
    } else if (strcmp(cmd, "seek-back") == 0) {
        send_ipc("{\"command\":[\"seek\",-10]}", NULL, 0);
    } else if (strcmp(cmd, "loop") == 0) {
        char resp[512];
        if (send_ipc("{\"command\":[\"get_property\",\"loop-file\"]}", resp, sizeof(resp))) {
            if (strstr(resp, "\"data\":\"inf\"")) {
                send_ipc("{\"command\":[\"set_property\",\"loop-file\",\"no\"]}", NULL, 0);
                send_ipc("{\"command\":[\"set_property\",\"loop-playlist\",\"no\"]}", NULL, 0);
                notify("Loop: Off");
            } else if (send_ipc("{\"command\":[\"get_property\",\"loop-playlist\"]}", resp, sizeof(resp))) {
                if (strstr(resp, "\"data\":\"inf\"")) {
                    send_ipc("{\"command\":[\"set_property\",\"loop-playlist\",\"no\"]}", NULL, 0);
                    send_ipc("{\"command\":[\"set_property\",\"loop-file\",\"inf\"]}", NULL, 0);
                    notify("Loop: Single Track");
                } else {
                    send_ipc("{\"command\":[\"set_property\",\"loop-playlist\",\"inf\"]}", NULL, 0);
                    notify("Loop: Playlist");
                }
            }
        }
    } else if (strcmp(cmd, "shuffle") == 0) {
        if (access(SOCK_PATH, F_OK) == 0) {
            if (access(SHUFFLE_STATE, F_OK) == 0) {
                send_ipc("{\"command\":[\"playlist-unshuffle\"]}", NULL, 0);
                unlink(SHUFFLE_STATE);
                notify("Random: Off");
            } else {
                send_ipc("{\"command\":[\"playlist-shuffle\"]}", NULL, 0);
                FILE *sf = fopen(SHUFFLE_STATE, "w");
                if (sf) { fputs("1", sf); fclose(sf); }
                notify("Random: On");
            }
        }
    } else if (strcmp(cmd, "stop") == 0) {
        int r = system("pkill -x mpv >/dev/null 2>&1");
        (void)r;
        unlink(SOCK_PATH);
        unlink(SHUFFLE_STATE);
        trigger_waybar();
    }
    return 0;
}
