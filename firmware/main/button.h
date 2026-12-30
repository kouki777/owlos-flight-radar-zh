#pragma once
#include <stdint.h>

enum { BTN_NONE, BTN_SHORT, BTN_LONG, BTN_DOUBLE };

void button_init(void);
/* call every frame. long press fires at 700 ms while still held, so the turn
 * starts without waiting for release. short press fires on release, on the board
 * without a touch panel 300 ms after it: a second press by then makes it BTN_DOUBLE */
int  button_poll(uint32_t now_ms);
