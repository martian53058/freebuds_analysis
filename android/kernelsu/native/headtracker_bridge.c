#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <linux/uhid.h>
#include <poll.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <time.h>
#include <unistd.h>

#define SOCKET_NAME "freebuds_headtracker_v1"
#define REPORT_ID_INPUT 1
#define REPORT_ID_FEATURE 2
#define POSE_SIZE 13
#define RATE_WINDOW 101
#define MIN_SOURCE_HZ 50.0

/* Android AOSP Head Tracker HID 1.0 example, with a 20 ms minimum interval.
 * Report ID 2: description (23 bytes) + standalone persistent UUID (16 zeros).
 * Report ID 1: reporting state (1 bit), power state (1 bit), interval (6 bits),
 *              then input rotation vector (3x int16), angular velocity (3x int16),
 *              and reference-frame reset counter (uint8).
 */
static const uint8_t descriptor[] = {
    0x05,0x20, 0x09,0xE1, 0xA1,0x01,
    0x85,0x02,
    0x0A,0x08,0x03, 0x15,0x00, 0x25,0xFF, 0x75,0x08, 0x95,0x17, 0xB1,0x03,
    0x0A,0x02,0x03, 0x15,0x00, 0x25,0xFF, 0x75,0x08, 0x95,0x10, 0xB1,0x03,

    0x85,0x01,
    0x0A,0x16,0x03, 0x15,0x00, 0x25,0x01, 0x75,0x01, 0x95,0x01,
    0xA1,0x02, 0x0A,0x40,0x08, 0x0A,0x41,0x08, 0xB1,0x00, 0xC0,
    0x0A,0x19,0x03, 0x15,0x00, 0x25,0x01, 0x75,0x01, 0x95,0x01,
    0xA1,0x02, 0x0A,0x55,0x08, 0x0A,0x51,0x08, 0xB1,0x00, 0xC0,
    0x0A,0x0E,0x03, 0x15,0x00, 0x25,0x3F, 0x35,0x14, 0x45,0x64,
    0x75,0x06, 0x95,0x01, 0x0A,0x10,0x01, 0x55,0x0D, 0xB1,0x02,

    0x0A,0x44,0x05, 0x16,0x01,0x80, 0x26,0xFF,0x7F,
    0x17,0x60,0x4F,0x46,0xED, 0x27,0xA1,0xB0,0xB9,0x12,
    0x55,0x08, 0x75,0x10, 0x95,0x03, 0x81,0x02,
    0x0A,0x45,0x05, 0x16,0x01,0x80, 0x26,0xFF,0x7F,
    0x35,0xE0, 0x45,0x20, 0x55,0x00, 0x75,0x10, 0x95,0x03, 0x81,0x02,
    0x0A,0x46,0x05, 0x16,0x00,0x00, 0x26,0xFF,0x00,
    0x35,0x00, 0x45,0x00, 0x55,0x00, 0x75,0x08, 0x95,0x01, 0x81,0x02,
    0xC0
};

static const uint8_t sensor_description[23] = {
    '#','A','n','d','r','o','i','d','H','e','a','d','T','r','a','c','k','e','r','#','1','.','0'
};

struct tracker_state {
    uint8_t reporting_state;
    uint8_t power_state;
    uint8_t interval_code;
    bool host_open;
    uint64_t last_report_ns;
};

static int write_event(int fd, const struct uhid_event *ev) {
    ssize_t n = write(fd, ev, sizeof(*ev));
    return n == (ssize_t)sizeof(*ev) ? 0 : -1;
}

static int create_uhid(int fd) {
    struct uhid_event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = UHID_CREATE2;
    snprintf((char *)ev.u.create2.name, sizeof(ev.u.create2.name),
             "FreeBuds Pro 3 virtual head tracker (standalone)");
    snprintf((char *)ev.u.create2.phys, sizeof(ev.u.create2.phys),
             "freebuds/virtual-headtracker");
    ev.u.create2.bus = BUS_VIRTUAL;
    /* Deliberately no real headset VID/PID, Bluetooth address, or UUID. */
    ev.u.create2.vendor = 0;
    ev.u.create2.product = 0;
    ev.u.create2.version = 1;
    ev.u.create2.country = 0;
    ev.u.create2.rd_size = (uint16_t)sizeof(descriptor);
    memcpy(ev.u.create2.rd_data, descriptor, sizeof(descriptor));
    return write_event(fd, &ev);
}

static void destroy_uhid(int fd) {
    if (fd < 0) return;
    struct uhid_event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = UHID_DESTROY;
    (void)write_event(fd, &ev);
}

static int open_uhid(void) {
    int fd = open("/dev/uhid", O_RDWR | O_CLOEXEC | O_NONBLOCK);
    if (fd < 0) return -1;
    if (create_uhid(fd) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static int socket_server(void) {
    int fd = socket(AF_UNIX, SOCK_SEQPACKET | SOCK_CLOEXEC, 0);
    if (fd < 0) return -1;
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    addr.sun_path[0] = '\0';
    memcpy(addr.sun_path + 1, SOCKET_NAME, sizeof(SOCKET_NAME));
    socklen_t len = (socklen_t)(offsetof(struct sockaddr_un, sun_path) + 1 + sizeof(SOCKET_NAME));
    if (bind(fd, (struct sockaddr *)&addr, len) < 0 || listen(fd, 1) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static uint64_t now_boottime_ns(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_BOOTTIME, &ts) < 0) return 0;
    return (uint64_t)ts.tv_sec * 1000000000ULL + (uint64_t)ts.tv_nsec;
}

static double source_rate_hz(const uint64_t *times, size_t count) {
    if (count < 2) return 0.0;
    uint64_t first = times[0], last = times[count - 1];
    if (last <= first) return 0.0;
    return (double)(count - 1) * 1000000000.0 / (double)(last - first);
}

static bool source_rate_ok(const uint64_t *times, size_t count) {
    if (count < RATE_WINDOW) return false;
    for (size_t i = 1; i < count; ++i) {
        if (times[i] <= times[i - 1] || times[i] - times[i - 1] > 40000000ULL)
            return false;
    }
    return source_rate_hz(times, count) >= MIN_SOURCE_HZ;
}

static bool valid_pose_payload(const uint8_t p[POSE_SIZE]) {
    double r2 = 0.0, v2 = 0.0;
    for (int i = 0; i < 3; ++i) {
        int16_t x = (int16_t)((uint16_t)p[i * 2] | ((uint16_t)p[i * 2 + 1] << 8));
        double radians = (double)x * 3.14159265358979323846 / 32767.0;
        r2 += radians * radians;
    }
    for (int i = 0; i < 3; ++i) {
        int16_t x = (int16_t)((uint16_t)p[6 + i * 2] | ((uint16_t)p[7 + i * 2] << 8));
        double radians_per_second = (double)x * 32.0 / 32767.0;
        v2 += radians_per_second * radians_per_second;
    }
    return r2 <= 3.14159265358979323846 * 3.14159265358979323846 + 1e-6
        && v2 <= 32.0 * 32.0 + 1e-6;
}

static uint8_t feature_state_byte(const struct tracker_state *s) {
    return (uint8_t)((s->reporting_state & 1U)
        | ((s->power_state & 1U) << 1)
        | ((s->interval_code & 0x3FU) << 2));
}

static void handle_get_report(int fd, const struct uhid_get_report_req *req,
                              const struct tracker_state *state) {
    struct uhid_event reply;
    memset(&reply, 0, sizeof(reply));
    reply.type = UHID_GET_REPORT_REPLY;
    reply.u.get_report_reply.id = req->id;
    if (req->rtype != UHID_FEATURE_REPORT) {
        reply.u.get_report_reply.err = EOPNOTSUPP;
    } else if (req->rnum == REPORT_ID_INPUT) {
        reply.u.get_report_reply.size = 1;
        reply.u.get_report_reply.data[0] = feature_state_byte(state);
    } else if (req->rnum == REPORT_ID_FEATURE) {
        memcpy(reply.u.get_report_reply.data, sensor_description, sizeof(sensor_description));
        /* All-zero persistent UUID means standalone; no audio-device spoofing. */
        memset(reply.u.get_report_reply.data + sizeof(sensor_description), 0, 16);
        reply.u.get_report_reply.size = (uint16_t)(sizeof(sensor_description) + 16);
    } else {
        reply.u.get_report_reply.err = EOPNOTSUPP;
    }
    (void)write_event(fd, &reply);
}

static void handle_set_report(int fd, const struct uhid_set_report_req *req,
                              struct tracker_state *state) {
    struct uhid_event reply;
    memset(&reply, 0, sizeof(reply));
    reply.type = UHID_SET_REPORT_REPLY;
    reply.u.set_report_reply.id = req->id;
    if (req->rtype != UHID_FEATURE_REPORT || req->rnum != REPORT_ID_INPUT) {
        reply.u.set_report_reply.err = EOPNOTSUPP;
    } else {
        const uint8_t *data = req->data;
        size_t size = req->size;
        if (size == 2 && data[0] == REPORT_ID_INPUT) {
            ++data;
            --size;
        }
        if (size != 1) {
            reply.u.set_report_reply.err = EINVAL;
        } else {
            uint8_t value = data[0];
            state->reporting_state = value & 1U;
            state->power_state = (value >> 1) & 1U;
            state->interval_code = (value >> 2) & 0x3FU;
            state->last_report_ns = 0;
        }
    }
    (void)write_event(fd, &reply);
}

static void handle_uhid_event(int fd, struct tracker_state *state) {
    struct uhid_event ev;
    memset(&ev, 0, sizeof(ev));
    ssize_t n = read(fd, &ev, sizeof(ev));
    if (n < (ssize_t)sizeof(ev.type)) return;
    switch (ev.type) {
        case UHID_GET_REPORT:
            handle_get_report(fd, &ev.u.get_report, state);
            break;
        case UHID_SET_REPORT:
            handle_set_report(fd, &ev.u.set_report, state);
            break;
        case UHID_START:
        case UHID_OPEN:
            state->host_open = true;
            break;
        case UHID_STOP:
        case UHID_CLOSE:
            state->host_open = false;
            state->last_report_ns = 0;
            break;
        default:
            break;
    }
}

static uint64_t interval_ns(uint8_t code) {
    /* HID logical [0..63] maps to physical [20..100] ms in the descriptor.
     * Logical zero is therefore 20 ms, NOT a disabled/zero interval.
     * The host disables reports through Reporting State / Power State.
     */
    uint64_t millis = 20U + ((uint64_t)code * 80U + 31U) / 63U;
    return millis * 1000000ULL;
}

static void send_input_report(int fd, const uint8_t payload[POSE_SIZE]) {
    struct uhid_event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = UHID_INPUT2;
    ev.u.input2.size = POSE_SIZE + 1;
    ev.u.input2.data[0] = REPORT_ID_INPUT;
    memcpy(ev.u.input2.data + 1, payload, POSE_SIZE);
    (void)write_event(fd, &ev);
}

static bool peer_is_expected_app(int fd, uid_t expected_uid) {
    struct ucred cred;
    socklen_t len = sizeof(cred);
    if (getsockopt(fd, SOL_SOCKET, SO_PEERCRED, &cred, &len) < 0) return false;
    return cred.uid == expected_uid && cred.uid != 0;
}

static int run_client(int client, uid_t expected_uid) {
    if (!peer_is_expected_app(client, expected_uid)) {
        fprintf(stderr, "reject peer credentials\n");
        return 2;
    }

    int uhid = -1;
    struct tracker_state state = {
        .reporting_state = 0,
        .power_state = 1,
        .interval_code = 0,
        .host_open = false,
        .last_report_ns = 0
    };
    uint64_t times[RATE_WINDOW] = {0};
    size_t count = 0, next = 0;
    bool rate_ready = false;
    uint64_t last_sample_ns = 0;
    uint64_t last_rate_log_ns = 0;

    for (;;) {
        struct pollfd fds[2];
        fds[0].fd = client;
        fds[0].events = POLLIN | POLLHUP | POLLERR;
        fds[0].revents = 0;
        fds[1].fd = uhid;
        fds[1].events = uhid >= 0 ? POLLIN | POLLHUP | POLLERR : 0;
        fds[1].revents = 0;
        int pr = poll(fds, 2, 250);
        if (pr < 0) {
            if (errno == EINTR) continue;
            break;
        }
        if (pr == 0) {
            uint64_t check_now = now_boottime_ns();
            if (uhid >= 0 && last_sample_ns != 0 && check_now > last_sample_ns
                    && check_now - last_sample_ns > 500000000ULL) {
                destroy_uhid(uhid);
                close(uhid);
                uhid = -1;
                state.reporting_state = 0;
                state.last_report_ns = 0;
                fprintf(stderr, "UHID device removed: no fresh HVS samples for 500 ms\\n");
            }
            continue;
        }
        if (fds[1].fd >= 0 && (fds[1].revents & POLLIN)) handle_uhid_event(uhid, &state);
        if (fds[1].fd >= 0 && (fds[1].revents & (POLLHUP | POLLERR))) {
            destroy_uhid(uhid);
            close(uhid);
            uhid = -1;
            state.reporting_state = 0;
            state.last_report_ns = 0;
        }
        if (fds[0].revents & (POLLHUP | POLLERR)) break;
        if (fds[0].revents & POLLIN) {
            uint8_t payload[POSE_SIZE];
            ssize_t n = recv(client, payload, sizeof(payload), MSG_TRUNC);
            if (n == 0) break;
            /* A one-byte shutdown token is accepted only from the configured app UID. */
            if (n == 1 && payload[0] == 0xFF) return 10;
            if (n != POSE_SIZE || !valid_pose_payload(payload)) continue;

            uint64_t now = now_boottime_ns();
            if (now == 0 || (last_sample_ns != 0 && now <= last_sample_ns)) continue;
            last_sample_ns = now;
            times[next] = now;
            next = (next + 1) % RATE_WINDOW;
            if (count < RATE_WINDOW) ++count;

            uint64_t ordered[RATE_WINDOW];
            if (count == RATE_WINDOW) {
                for (size_t i = 0; i < RATE_WINDOW; ++i)
                    ordered[i] = times[(next + i) % RATE_WINDOW];
            }
            rate_ready = count == RATE_WINDOW && source_rate_ok(ordered, count);
            if (count == RATE_WINDOW && (last_rate_log_ns == 0 || now - last_rate_log_ns >= 2000000000ULL)) {
                fprintf(stderr, "measured HVS arrival rate %.1f Hz; minimum for HID exposure is 50 Hz\\n",
                        source_rate_hz(ordered, count));
                last_rate_log_ns = now;
            }

            if (rate_ready && uhid < 0) {
                uhid = open_uhid();
                if (uhid < 0) {
                    perror("create UHID device");
                    break;
                }
                fprintf(stderr, "UHID head tracker exposed after measured source rate >= 50 Hz\n");
            } else if (!rate_ready && uhid >= 0) {
                destroy_uhid(uhid);
                close(uhid);
                uhid = -1;
                state.reporting_state = 0;
                state.last_report_ns = 0;
                fprintf(stderr, "UHID device removed: source rate below 50 Hz\n");
            }

            if (uhid >= 0 && state.host_open && state.reporting_state == 1 && state.power_state == 1) {
                uint64_t interval = interval_ns(state.interval_code);
                if (interval != 0 && (state.last_report_ns == 0 || now - state.last_report_ns >= interval)) {
                    send_input_report(uhid, payload);
                    state.last_report_ns = now;
                }
            }
        }
    }

    if (uhid >= 0) {
        destroy_uhid(uhid);
        close(uhid);
    }
    return 0;
}

int main(int argc, char **argv) {
    if (argc != 3 || strcmp(argv[1], "--uid") != 0) {
        fprintf(stderr, "usage: freebuds-headtracker --uid APP_UID\n");
        return 64;
    }
    char *end = NULL;
    unsigned long parsed = strtoul(argv[2], &end, 10);
    if (!end || *end != '\0' || parsed == 0 || parsed > 0xFFFFFFFFUL) {
        fprintf(stderr, "invalid app uid\n");
        return 64;
    }
    uid_t expected_uid = (uid_t)parsed;
    if (geteuid() != 0) {
        fprintf(stderr, "must run as root\n");
        return 77;
    }
    int server = socket_server();
    if (server < 0) {
        perror("create abstract socket");
        return 1;
    }
    fprintf(stderr, "waiting for authorized app uid %u on @%s\n",
            (unsigned)expected_uid, SOCKET_NAME);
    for (;;) {
        int client = accept4(server, NULL, NULL, SOCK_CLOEXEC);
        if (client < 0) {
            if (errno == EINTR) continue;
            break;
        }
        int result = run_client(client, expected_uid);
        close(client);
        if (result == 10) break;
    }
    close(server);
    return 0;
}
