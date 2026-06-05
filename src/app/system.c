#include "system.h"

#define SYSTICK_RELOAD_VALUE (rcc_ahb_frequency * 1e-3)

uint32_t counter;

void sys_tick_handler(void) {
    counter++;
}

static void rcc_setup(void) {
    rcc_clock_setup_pll(&rcc_hse_configs[RCC_CLOCK_HSE8_72MHZ]);
    rcc_periph_clock_enable(RCC_GPIOC);
}

static inline void gpio_setup(void) {
    gpio_set_mode(SYSTEM_ONBOARD_LED_GPIO_PORT, GPIO_MODE_OUTPUT_2_MHZ, 
                  GPIO_CNF_OUTPUT_PUSHPULL, SYSTEM_ONBOARD_LED_GPIO_PIN);
}

static void systick_setup(void) {
    systick_set_clocksource(STK_CSR_CLKSOURCE_AHB);
    systick_set_reload(SYSTICK_RELOAD_VALUE);
    systick_counter_enable();
    systick_interrupt_enable();
}

static inline uint32_t get_current_counter(void) {
    return counter;
}

void system_delay(uint32_t duration_ms) {
    uint32_t delay_stop = get_current_counter() + duration_ms;
    while (get_current_counter() <= delay_stop) __asm__("nop");
}

void system_setup(void) {
    rcc_setup();
    gpio_setup();
    systick_setup();
}
