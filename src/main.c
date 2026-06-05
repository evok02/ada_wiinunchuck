#include "app/system.h"

int main(void) {
    system_setup();

    while (1) {
        gpio_set(SYSTEM_ONBOARD_LED_PORT, SYSTEM_ONBOARD_LED_PIN);
        system_delay(1000);
        gpio_clear(SYSTEM_ONBOARD_LED_PORT, SYSTEM_ONBOARD_LED_PIN);
        system_delay(1000);
    } 
    return 0;
}
