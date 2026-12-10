#define _POSIX_C_SOURCE 200809L
/* Local UHID bridge for the owner's paired FreeBuds. Linux UHID / AOSP HID v1.
 * Input: fixed 14-byte input reports on stdin, with report ID 1.
 * --managed-presence keeps the sensor registered while its stdin pipe is open.
 * This process owns only its virtual sensor. No radio I/O or policy changes.
 */
#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <linux/input.h>
#include <linux/uhid.h>
#include <poll.h>
#include <stdbool.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static const uint8_t descriptor[] = {
    0x05, 0x20, 0x09, 0xe1, 0xa1, 0x01, 0x85, 0x02, 0x0a, 0x08, 0x03, 0x15,
    0x00, 0x26, 0xff, 0x00, 0x75, 0x08, 0x95, 0x17, 0xb1, 0x03, 0x0a, 0x02,
    0x03, 0x95, 0x10, 0xb1, 0x03, 0x85, 0x01, 0x0a, 0x16, 0x03, 0x15, 0x00,
    0x25, 0x01, 0x75, 0x01, 0x95, 0x01, 0xa1, 0x02, 0x0a, 0x40, 0x08, 0x0a,
    0x41, 0x08, 0xb1, 0x00, 0xc0, 0x0a, 0x19, 0x03, 0xa1, 0x02, 0x0a, 0x55,
    0x08, 0x0a, 0x51, 0x08, 0xb1, 0x00, 0xc0, 0x0a, 0x0e, 0x03, 0x15, 0x00,
    0x25, 0x3f, 0x35, 0x0a, 0x45, 0x64, 0x75, 0x06, 0x95, 0x01, 0x66, 0x01,
    0x10, 0x55, 0x0d, 0xb1, 0x02, 0x65, 0x00, 0x0a, 0x44, 0x05, 0x16, 0x01,
    0x80, 0x26, 0xff, 0x7f, 0x37, 0x5f, 0x4f, 0x46, 0xed, 0x47, 0xa1, 0xb0,
    0xb9, 0x12, 0x55, 0x08, 0x75, 0x10, 0x95, 0x03, 0x81, 0x02, 0x0a, 0x45,
    0x05, 0x35, 0xe0, 0x45, 0x20, 0x55, 0x00, 0x81, 0x02, 0x0a, 0x46, 0x05,
    0x15, 0x00, 0x26, 0xff, 0x00, 0x35, 0x00, 0x45, 0x00, 0x75, 0x08, 0x95,
    0x01, 0x81, 0x02, 0xc0
};
static volatile sig_atomic_t stop_requested;
static void stop(int sig) { (void)sig; stop_requested = 1; }
static uint64_t now_ms(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t) != 0) return 0;
    return (uint64_t)t.tv_sec * 1000 + (uint64_t)t.tv_nsec / 1000000;
}
static int hex(int c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    return -1;
}
static bool parse_address(const char *s, uint8_t *dst) {
    if (strlen(s) != 17) return false;
    bool nonzero = false;
    for (unsigned i = 0; i < 6; ++i) {
        int a = hex(s[3*i]), b = hex(s[3*i+1]);
        if (a < 0 || b < 0 || (i != 5 && s[3*i+2] != ':')) return false;
        dst[i] = (uint8_t)(16*a+b);
        nonzero |= dst[i] != 0;
    }
    return nonzero;
}
static int send_event(int fd, const struct uhid_event *e) {
    ssize_t n;
    do { n = write(fd, e, sizeof *e); } while (n < 0 && errno == EINTR && !stop_requested);
    return n == (ssize_t)sizeof *e ? 0 : -1;
}
static bool valid_pose(const uint8_t *packet) {
    if (packet[0] != 1) return false;
    for (unsigned i = 1; i < 13; i += 2) {
        if (packet[i] == 0 && packet[i+1] == 128) return false; /* -32768 reserved */
    }
    return true;
}
static int handle_host(int fd, const uint8_t uuid[16], uint8_t *state) {
    struct uhid_event in = {0}, out = {0};
    ssize_t n = read(fd, &in, sizeof in);
    if (n < 0 && (errno == EAGAIN || errno == EINTR)) return 0;
    if (n < (ssize_t)sizeof in.type) return -1;
    switch (in.type) {
    case UHID_GET_REPORT:
        out.type = UHID_GET_REPORT_REPLY;
        out.u.get_report_reply.id = in.u.get_report.id;
        if (in.u.get_report.rtype != UHID_FEATURE_REPORT) {
            out.u.get_report_reply.err = EINVAL;
        } else if (in.u.get_report.rnum == 1) {
            out.u.get_report_reply.size = 2;
            out.u.get_report_reply.data[0] = 1;
            out.u.get_report_reply.data[1] = *state;
        } else if (in.u.get_report.rnum == 2) {
            out.u.get_report_reply.size = 40;
            out.u.get_report_reply.data[0] = 2;
            memcpy(out.u.get_report_reply.data + 1, "#AndroidHeadTracker#1.0", 23);
            memcpy(out.u.get_report_reply.data + 24, uuid, 16);
        } else {
            out.u.get_report_reply.err = EINVAL;
        }
        return send_event(fd, &out);
    case UHID_SET_REPORT:
        out.type = UHID_SET_REPORT_REPLY;
        out.u.set_report_reply.id = in.u.set_report.id;
        if (in.u.set_report.rtype == UHID_FEATURE_REPORT &&
                in.u.set_report.rnum == 1 && in.u.set_report.size == 2 &&
                in.u.set_report.data[0] == 1) {
            uint8_t old = *state;
            *state = in.u.set_report.data[1];
            if ((old & 3) != (*state & 3)) {
                fprintf(stderr, "native reporting %s mono_ms=%" PRIu64
                        " reporting_requested=%u power_enabled=%u\n",
                        (*state & 3) == 3 ? "on" : "off", now_ms(),
                        (unsigned)(*state & 1), (unsigned)((*state >> 1) & 1));
            }
        } else {
            out.u.set_report_reply.err = EINVAL;
        }
        return send_event(fd, &out);
    case UHID_OPEN:
        fprintf(stderr, "native host_open mono_ms=%" PRIu64 "\n", now_ms());
        return 0;
    case UHID_CLOSE:
        fprintf(stderr, "native host_close mono_ms=%" PRIu64 "\n", now_ms());
        return 0;
    case UHID_STOP:
        fprintf(stderr, "native host_stop mono_ms=%" PRIu64 "\n", now_ms());
        return -1;
    default:
        return 0;
    }
}
int main(int argc, char **argv) {
    uint8_t uuid[16] = {0};
    uuid[8] = 'B';
    uuid[9] = 'T';
    const bool managed_presence = argc == 3 && strcmp(argv[2], "--managed-presence") == 0;
    if ((argc != 2 && !managed_presence) || !parse_address(argv[1], uuid+10)) {
        fprintf(stderr, "Expected the selected paired audio device address [--managed-presence].\n");
        return 2;
    }
    struct sigaction sa = {0};
    sa.sa_handler = stop;
    sigemptyset(&sa.sa_mask);
    sigaction(SIGTERM, &sa, NULL);
    sigaction(SIGINT, &sa, NULL);
    signal(SIGPIPE, SIG_IGN);
    int fd = open("/dev/uhid", O_RDWR | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) { perror("open UHID"); return 3; }
    struct uhid_event evt = {0};
    evt.type = UHID_CREATE2;
    memcpy(evt.u.create2.name, "FreeBuds HVS Bridge", sizeof "FreeBuds HVS Bridge");
    /* Local virtual device: Bluetooth association is in the feature UUID, not
       an emulated pairing, vendor ID, or remote Bluetooth device. */
    memcpy(evt.u.create2.uniq, "freebuds-local-hvs", sizeof "freebuds-local-hvs");
    evt.u.create2.bus = BUS_USB;
    evt.u.create2.rd_size = (uint16_t)sizeof descriptor;
    memcpy(evt.u.create2.rd_data, descriptor, sizeof descriptor);
    if (send_event(fd, &evt) != 0) { perror("create UHID"); close(fd); return 4; }
    fprintf(stderr, "virtual head tracker created\n");
    struct pollfd fds[]={{fd,POLLIN,0},{STDIN_FILENO,POLLIN,0}};
    uint8_t packet[14], state = 0;
    size_t used = 0;
    int result = 0;
    /* Give the SensorService/Spatializer discovery callbacks time to settle.
       The device stays enumerated during a short gap but emits no repeated or
       synthetic pose. Fresh input remains gated by the producer. */
    uint64_t last = managed_presence ? 0 : now_ms();
    const uint64_t limit = 8000;
    bool first_sent = false;
    uint64_t accepted = 0, suppressed = 0, written = 0, last_write = 0, next_delivery_log = 0;
    const char *end = "signal";
    while (!stop_requested) {
        if (!managed_presence) {
            uint64_t now = now_ms();
            if (now == 0 || now - last > limit) {
                end = "manual_pose_timeout";
                fprintf(stderr, "head pose timed out\n");
                result = 5;
                break;
            }
        }
        int ready = poll(fds, 2, managed_presence ? -1 : 50);
        if (ready < 0 && errno == EINTR) continue;
        if (ready < 0 || (fds[0].revents & (POLLERR|POLLHUP|POLLNVAL))) {
            end = "uhid_poll_failed";
            result = 6;
            break;
        }
        if ((fds[0].revents & POLLIN) && handle_host(fd, uuid, &state) != 0) {
            end = "uhid_host_closed_or_error";
            result = 6;
            break;
        }
        if (fds[1].revents & (POLLERR|POLLNVAL|POLLHUP)) { end = "parent_pipe_closed"; break; }
        if (!(fds[1].revents & POLLIN)) continue;
        ssize_t n = read(STDIN_FILENO, packet+used, sizeof packet-used);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) { end = "parent_pipe_eof_or_error"; break; }
        used += (size_t)n;
        if (used != sizeof packet) continue;
        used = 0;
        if (!valid_pose(packet)) {
            end = "invalid_pose";
            fprintf(stderr, "invalid pose report\n"); result = 7; break;
        }
        accepted++;
        uint64_t receipt = now_ms();
        if (!managed_presence) last = receipt;
        if ((state & 3) != 3) {
            suppressed++;
            if (receipt >= next_delivery_log) {
                fprintf(stderr, "native delivery mono_ms=%" PRIu64
                        " accepted=%" PRIu64 " suppressed=%" PRIu64
                        " written=%" PRIu64 " last_write_ms=%" PRIu64 "\n",
                        receipt, accepted, suppressed, written, last_write);
                next_delivery_log = receipt + 10000;
            }
            continue;
        }
        memset(&evt, 0, sizeof evt);
        evt.type = UHID_INPUT2;
        evt.u.input2.size = sizeof packet;
        memcpy(evt.u.input2.data, packet, sizeof packet);
        if (send_event(fd, &evt) != 0) { end = "uhid_input_failed"; result = 8; break; }
        written++;
        last_write = now_ms();
        if (last_write >= next_delivery_log) {
            fprintf(stderr, "native delivery mono_ms=%" PRIu64
                    " accepted=%" PRIu64 " suppressed=%" PRIu64
                    " written=%" PRIu64 " last_write_ms=%" PRIu64 "\n",
                    last_write, accepted, suppressed, written, last_write);
            next_delivery_log = last_write + 10000;
        }
        if (!first_sent) {
            fprintf(stderr, "first live pose delivered\n");
            first_sent = true;
        }
    }
    memset(&evt, 0, sizeof evt);
    fprintf(stderr, "native end reason=%s mono_ms=%" PRIu64
            " accepted=%" PRIu64 " suppressed=%" PRIu64 " written=%" PRIu64
            " last_write_ms=%" PRIu64 "\n", end, now_ms(), accepted, suppressed, written, last_write);
    evt.type = UHID_DESTROY;
    (void)send_event(fd, &evt);
    close(fd);
    return result;
}
