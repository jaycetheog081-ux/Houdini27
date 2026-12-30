#pragma once

#include <stdbool.h>

// MobileGoose RemoteCall port: an animated walking goose overlay with periodic
// HONK bubbles hosted in a transparent SpringBoard window.
bool ch_mobilegoose_apply(double speed, double gooseSize);
bool ch_mobilegoose_stop(void);
