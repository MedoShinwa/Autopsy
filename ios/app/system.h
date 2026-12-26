// The parts of the C library and of Grand Central Dispatch that the app uses.
#pragma once
#include "apple.h"

@protocol OS_dispatch_queue <NSObject>
@end
@protocol OS_dispatch_semaphore <NSObject>
@end
typedef NSObject<OS_dispatch_queue> *dispatch_queue_t;
typedef NSObject<OS_dispatch_semaphore> *dispatch_semaphore_t;
struct dispatch_queue_s;
extern struct dispatch_queue_s _dispatch_main_q;
#ifndef MAIN_QUEUE
#define MAIN_QUEUE ((__bridge dispatch_queue_t)(void *)&_dispatch_main_q)
#endif
#define FOREVER (~0ull)
extern dispatch_queue_t dispatch_queue_create(const char *label, id attr) __attribute__((ns_returns_retained));
extern dispatch_semaphore_t dispatch_semaphore_create(long value) __attribute__((ns_returns_retained));
extern long dispatch_semaphore_signal(dispatch_semaphore_t s);
extern long dispatch_semaphore_wait(dispatch_semaphore_t s, uint64_t until);
extern uint64_t dispatch_time(uint64_t from, int64_t nanoseconds);
extern void dispatch_async(dispatch_queue_t q, void (^b)(void));
extern void dispatch_after(uint64_t when, dispatch_queue_t q, void (^b)(void));

typedef NSUInteger UIBackgroundTaskIdentifier;

struct in4 { uint8_t len, family; uint16_t port; uint32_t address; char zero[8]; };
struct span { long seconds; int microseconds; };
extern int socket(int, int, int);
extern int connect(int, const void *, unsigned);
extern int setsockopt(int, int, int, const void *, unsigned);
extern long send(int, const void *, size_t, int);
extern long recv(int, void *, size_t, int);
extern int close(int);
extern char *strstr(const char *, const char *);
extern size_t strlen(const char *);
extern void *malloc(size_t);
extern void free(void *);
extern SEL sel_registerName(const char *);
