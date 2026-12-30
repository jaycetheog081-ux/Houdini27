#pragma once

#include <stdbool.h>

// MilkyWay port: Mac-style floating app windows hosted over SpringBoard.
// Runs on the existing RemoteCall worker; no dylib injection or hooks.
bool ch_milkyway_apply(double windowScale, double cornerRadius, const char *spec);
bool ch_milkyway_stop(void);
void ch_milkyway_forget(void);
