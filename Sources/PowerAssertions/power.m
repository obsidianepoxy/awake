// power.m — reads the power assertions IOKit keeps for every process.
#import <Foundation/Foundation.h>
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <libproc.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "power.h"

static void copy_cfstring(CFStringRef s, char *dst, size_t cap) {
    if (!s || cap == 0) return;
    dst[0] = '\0';
    CFStringGetCString(s, dst, (CFIndex)cap, kCFStringEncodingUTF8);
}

int awake_assertions(awake_item *out, int cap) {
    if (!out || cap <= 0) return -1;

    CFDictionaryRef by_proc = NULL;
    IOReturn rc = IOPMCopyAssertionsByProcess(&by_proc);
    if (rc != kIOReturnSuccess || by_proc == NULL) return -1;

    CFIndex count = CFDictionaryGetCount(by_proc);
    if (count <= 0) { CFRelease(by_proc); return 0; }

    const void **keys = (const void **)calloc((size_t)count, sizeof(void *));
    const void **vals = (const void **)calloc((size_t)count, sizeof(void *));
    if (!keys || !vals) {
        free(keys); free(vals);
        CFRelease(by_proc);
        return -1;
    }

    CFDictionaryGetKeysAndValues(by_proc, keys, vals);

    int n = 0;
    for (CFIndex i = 0; i < count && n < cap; i++) {
        int pid = 0;
        if (!CFNumberGetValue((CFNumberRef)keys[i], kCFNumberIntType, &pid)) continue;

        CFArrayRef list = (CFArrayRef)vals[i];
        if (!list || CFGetTypeID(list) != CFArrayGetTypeID()) continue;
        CFIndex m = CFArrayGetCount(list);

        char pname[AWAKE_NAME];
        pname[0] = '\0';
        proc_name(pid, pname, sizeof pname);

        for (CFIndex j = 0; j < m && n < cap; j++) {
            CFDictionaryRef d = (CFDictionaryRef)CFArrayGetValueAtIndex(list, j);
            if (!d || CFGetTypeID(d) != CFDictionaryGetTypeID()) continue;

            awake_item *it = &out[n];
            memset(it, 0, sizeof *it);
            it->pid = pid;
            snprintf(it->name, AWAKE_NAME, "%s", pname[0] ? pname : "unknown");

            CFStringRef type = (CFStringRef)CFDictionaryGetValue(d, kIOPMAssertionTypeKey);
            copy_cfstring(type, it->type, sizeof it->type);

            CFNumberRef level = (CFNumberRef)CFDictionaryGetValue(d, kIOPMAssertionLevelKey);
            int lv = 0;
            if (level) CFNumberGetValue(level, kCFNumberIntType, &lv);
            it->level = lv;

            n++;
        }
    }

    free(keys);
    free(vals);
    CFRelease(by_proc);
    return n;
}
