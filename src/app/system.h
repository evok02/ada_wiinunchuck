#ifndef INC_SYSTEM_H
#define INC_SYSTEM_H

#include <libopencm3/cm3/systick.h>
#include <libopencm3/cm3/vector.h>
#include <libopencm3/stm32/rcc.h>
#include <libopencm3/stm32/gpio.h>

#define SYSTEM_ONBOARD_LED_GPIO_PORT     GPIOC
#define SYSTEM_ONBOARD_LED_GPIO_PIN      GPIO13

void system_setup(void);
void system_delay(uint32_t duration_ms);

#endif
