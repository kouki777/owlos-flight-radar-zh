// BOOT button, polled from the screen task
#include "button.h"
#include "board.h"
#include "driver/gpio.h"

#define LONG_MS 700u            // long press
#define DOUBLE_MS 300u          // from one press let go to the next one down

#if PIN_BUTTON < 0
/* the Tab5: nothing on a pin, its power button is the charger chip's */
void button_init(void) { }
int button_poll(uint32_t now) { (void)now; return BTN_NONE; }
#else

static int      s_down;
static uint32_t s_since;
static int      s_fired;
#if RADAR_NO_GLASS
static uint32_t s_once;         // a press let go, waiting whether another follows. 0: none
#endif

void button_init(void)
{
    gpio_config_t c = {
        .pin_bit_mask = 1ULL << PIN_BUTTON,
        .mode = GPIO_MODE_INPUT,
        .pull_up_en = GPIO_PULLUP_ENABLE,
    };
    gpio_config(&c);
}

int button_poll(uint32_t now)
{
    int down = gpio_get_level(PIN_BUTTON) == 0;
    int ev = BTN_NONE;
#if RADAR_NO_GLASS
    if (s_once && !down && !s_down && now - s_once >= DOUBLE_MS) {
        s_once = 0;
        return BTN_SHORT;
    }
#endif
    if (down && !s_down) {
        s_since = now;
        s_fired = 0;
    } else if (down && !s_fired && now - s_since >= LONG_MS) {
        s_fired = 1;
        ev = BTN_LONG;
#if RADAR_NO_GLASS
        s_once = 0;
#endif
    } else if (!down && s_down && !s_fired && now - s_since >= 30u) {
#if RADAR_NO_GLASS
        if (s_once) { s_once = 0; ev = BTN_DOUBLE; }
        else s_once = now ? now : 1u;
#else
        ev = BTN_SHORT;                        // under 30 ms it's just contact bounce
#endif
    }
    s_down = down;
    return ev;
}
#endif
