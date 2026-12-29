#include "app_main.h"
#include "drivers/spi1_bus.h"

void app_init(void)
{
    /* TODO: 应用层初始化 */
}

void app_run(void)
{
    app_init();

    while (1) {
        spi1_poll();
    }
}
