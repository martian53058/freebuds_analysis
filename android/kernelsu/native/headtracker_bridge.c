#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <linux/uhid.h>
#include <linux/input.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

#define SOCKET_NAME "freebuds_headtracker_v1"
#define REPORT_ID 1
#define FEATURE_ID 2

static const uint8_t descriptor[] = {
  0x05,0x20,0x09,0xE1,0xA1,0x01,
  0x85,0x02,0x0A,0x08,0x03,0x15,0x00,0x25,0xFF,0x75,0x08,0x96,0x17,0x00,0xB1,0x02,
  0x0A,0x0D,0x03,0x15,0x00,0x25,0xFF,0x75,0x08,0x96,0x10,0x00,0xB1,0x02,
  0x85,0x01,
  0x0A,0x0E,0x03,0x15,0x00,0x25,0x3F,0x35,0x0A,0x45,0x64,0x75,0x06,0x95,0x01,0x0A,0x01,0x03,0x55,0x0D,0xB1,0x02,
  0x0A,0x44,0x05,0x16,0x01,0x80,0x26,0xFF,0x7F,0x17,0x60,0x4F,0x46,0xED,0x27,0xA1,0xB0,0xB9,0x12,0x55,0x08,0x75,0x10,0x95,0x03,0x81,0x02,
  0x0A,0x45,0x16,0x01,0x80,0x26,0xFF,0x7F,0x36,0xE0,0xFF,0x46,0x20,0x00,0x55,0x00,0x75,0x10,0x95,0x03,0x81,0x02,
  0x0A,0x46,0x16,0x00,0x00,0x26,0xFF,0x00,0x35,0x00,0x45,0x00,0x55,0x00,0x75,0x08,0x95,0x01,0x81,0x02,
  0xC0
};

static int write_event(int fd, struct uhid_event *ev) {
  ssize_t n = write(fd, ev, sizeof(*ev));
  return n == (ssize_t)sizeof(*ev) ? 0 : -1;
}

static int create_uhid(int fd) {
  struct uhid_event ev;
  memset(&ev, 0, sizeof(ev));
  ev.type = UHID_CREATE2;
  snprintf((char *)ev.u.create2.name, sizeof(ev.u.create2.name), "FreeBuds Pro 3 Head Tracker");
  snprintf((char *)ev.u.create2.phys, sizeof(ev.u.create2.phys), "freebuds/headtracker");
  ev.u.create2.bus = BUS_VIRTUAL;
  ev.u.create2.vendor = 0xFBD3;
  ev.u.create2.product = 0x0001;
  ev.u.create2.version = 1;
  ev.u.create2.country = 0;
  ev.u.create2.rd_size = sizeof(descriptor);
  memcpy(ev.u.create2.rd_data, descriptor, sizeof(descriptor));
  return write_event(fd, &ev);
}

static int socket_server(void) {
  int fd = socket(AF_UNIX, SOCK_SEQPACKET | SOCK_CLOEXEC, 0);
  if (fd < 0) return -1;
  struct sockaddr_un addr;
  memset(&addr, 0, sizeof(addr));
  addr.sun_family = AF_UNIX;
  addr.sun_path[0] = '\0';
  memcpy(addr.sun_path + 1, SOCKET_NAME, sizeof(SOCKET_NAME));
  if (bind(fd, (struct sockaddr *)&addr, offsetof(struct sockaddr_un, sun_path) + 1 + sizeof(SOCKET_NAME)) < 0) { close(fd); return -1; }
  if (listen(fd, 1) < 0) { close(fd); return -1; }
  return fd;
}

int main(void) {
  int uhid = open("/dev/uhid", O_RDWR | O_CLOEXEC);
  if (uhid < 0) { perror("open /dev/uhid"); return 2; }
  if (create_uhid(uhid) < 0) { perror("UHID_CREATE2"); close(uhid); return 3; }
  int server = socket_server();
  if (server < 0) { perror("abstract socket"); goto destroy; }
  for (;;) {
    int client = accept4(server, NULL, NULL, SOCK_CLOEXEC);
    if (client < 0) { if (errno == EINTR) continue; break; }
    for (;;) {
      uint8_t payload[13];
      ssize_t n = recv(client, payload, sizeof(payload), MSG_TRUNC);
      if (n == 0) break;
      if (n != (ssize_t)sizeof(payload)) { if (n < 0 && errno == EINTR) continue; break; }
      struct uhid_event ev;
      memset(&ev, 0, sizeof(ev));
      ev.type = UHID_INPUT2;
      ev.u.input2.size = sizeof(payload) + 1;
      ev.u.input2.data[0] = REPORT_ID;
      memcpy(ev.u.input2.data + 1, payload, sizeof(payload));
      if (write_event(uhid, &ev) < 0) break;
    }
    close(client);
  }
  close(server);
destroy:
  {
    struct uhid_event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = UHID_DESTROY;
    write_event(uhid, &ev);
  }
  close(uhid);
  return 0;
}
