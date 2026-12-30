/* power.h — the Objective-C side of awake: IOKit power assertions. */
#ifndef AWAKE_POWER_H
#define AWAKE_POWER_H

#ifdef __cplusplus
extern "C" {
#endif

#define AWAKE_NAME 128
#define AWAKE_TYPE 128
#define AWAKE_MAX 128

typedef struct {
    int pid;
    int level;                    /* 0 = idle sleep prevented, 255 = display only */
    char name[AWAKE_NAME];        /* process name */
    char type[AWAKE_TYPE];        /* assertion type, e.g. PreventUserIdleSystemSleep */
} awake_item;

/* Fill out[0..cap) with the assertions held right now.
   Returns the number written, or -1 if IOKit could not be read. */
int awake_assertions(awake_item *out, int cap);

#ifdef __cplusplus
}
#endif

#endif
