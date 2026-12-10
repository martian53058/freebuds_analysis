#define _POSIX_C_SOURCE 200809L
#include <assert.h>
#include <errno.h>
#include <stdarg.h>
#include <stddef.h>
#include <linux/uhid.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static unsigned ticks, inputs, destroys, writes;
static int expected_timeout;
enum { IDLE, ENABLED, DISABLED, BAD, SIGNAL, LIFECYCLE } scenario;
static int fake_open(const char *path,int flags,...) {
    (void)flags; assert(strcmp(path,"/dev/uhid")==0); return 9;
}
static int fake_close(int fd){assert(fd==9);return 0;}
static int fake_clock(clockid_t id,struct timespec *ts){
    (void)id;ts->tv_sec=1+5*ticks;ts->tv_nsec=0;return 0;
}
static int fake_poll(struct pollfd *fds,nfds_t count,int timeout){
    assert(count==2&&timeout==expected_timeout);ticks++;fds[0].revents=fds[1].revents=0;
    if(scenario==LIFECYCLE){
        if(ticks==1||ticks==2||ticks==4||ticks==6){fds[0].revents=POLLIN;return 1;}
        if(ticks==3||ticks==5){fds[1].revents=POLLIN;return 1;}
        if(ticks==7){fds[1].revents=POLLHUP;return 1;}
    }
    if(ticks==1&&scenario==ENABLED){fds[0].revents=POLLIN;return 1;}
    if(ticks==2&&(scenario==ENABLED||scenario==DISABLED||scenario==BAD)){
        fds[1].revents=POLLIN; return 1;
    }
    if(ticks==3&&scenario==SIGNAL){raise(SIGTERM);errno=EINTR;return -1;}
    if(ticks==3){fds[1].revents=POLLHUP;return 1;}
    return 0;
}
static ssize_t fake_read(int fd,void *buffer,size_t len){
    if(fd==9){
        struct uhid_event *event=buffer;
        assert(len==sizeof *event);
        memset(event,0,len);
        if(scenario==LIFECYCLE&&(ticks==1||ticks==6)){
            event->type=ticks==1?UHID_OPEN:UHID_CLOSE;
            return (ssize_t)len;
        }
        event->type=UHID_SET_REPORT;event->u.set_report.rtype=UHID_FEATURE_REPORT;
        event->u.set_report.rnum=1;event->u.set_report.size=2;
        event->u.set_report.data[0]=1;event->u.set_report.data[1]=scenario==LIFECYCLE&&ticks==4?0:3;
    }else{
        assert(fd==STDIN_FILENO&&len==14);
        uint8_t *p=buffer;memset(p,0,len);p[0]=scenario==BAD?2:1;p[1]=42;
    }
    return (ssize_t)len;
}
static ssize_t fake_write(int fd,const void *buffer,size_t len){
    const struct uhid_event *event=buffer;assert(fd==9&&len==sizeof *event);
    writes++;
    if(event->type==UHID_INPUT2){
        assert(event->u.input2.size==14&&event->u.input2.data[0]==1&&event->u.input2.data[1]==42);inputs++;
    }
    if(event->type==UHID_DESTROY)destroys++;
    return (ssize_t)len;
}
#define main bridge_entry
#define open fake_open
#define close fake_close
#define clock_gettime fake_clock
#define poll fake_poll
#define read fake_read
#define write fake_write
#include "bridge.c"
#undef main

static void run_case(int mode,int managed,int expected,unsigned ninput){
    scenario=mode;expected_timeout=managed?-1:50;stop_requested=0;ticks=inputs=destroys=writes=0;
    char *argv[]={"bridge","12:34:56:78:9A:BC","--managed-presence",NULL};
    assert(bridge_entry(managed?3:2,argv)==expected);
    assert(inputs==ninput&&destroys==1);
}
int main(void){
    run_case(IDLE,0,5,0);
    run_case(IDLE,1,0,0);assert(ticks==3); // Managed survives >8s and ends only at HUP.
    run_case(ENABLED,1,0,1);
    run_case(DISABLED,1,0,0);
    run_case(BAD,1,7,0);
    run_case(SIGNAL,1,0,0);
    run_case(LIFECYCLE,1,0,1);assert(ticks==7);
    char *bad[]={"bridge","12:34:56:78:9A:BC","--wrong",NULL};
    char *zero[]={"bridge","00:00:00:00:00:00","--managed-presence",NULL};
    assert(bridge_entry(3,bad)==2&&bridge_entry(3,zero)==2);
    puts("9 managed-presence native scenarios passed");
}
