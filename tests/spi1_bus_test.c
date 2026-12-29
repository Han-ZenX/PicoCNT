#include "drivers/spi1_bus.h"
#include <assert.h>

static bool ready[2];
static unsigned reads[2];
static size_t written;
static bool busy;

static bool try_read(enum tdc_channel channel)
{
    if (!ready[channel]) {
        return false;
    }
    ready[channel] = false;
    ++reads[channel];
    return true;
}

static bool write_block(size_t offset, size_t bytes)
{
    assert(offset == written && bytes > 0 && bytes <= 64);
    if (busy) {
        return false;
    }
    written += bytes;
    return true;
}

int main(void)
{
    spi1_set_tdc_reader(try_read);
    assert(spi1_submit_lcd(write_block, 130));
    assert(!spi1_submit_lcd(write_block, 64));
    ready[TDC_A] = ready[TDC_B] = true;
    spi1_poll();
    assert(reads[TDC_A] == 1 && reads[TDC_B] == 1 && written == 0);

    spi1_poll();
    assert(written == 64);
    ready[TDC_B] = true;
    spi1_poll();
    assert(reads[TDC_B] == 2 && written == 64);
    busy = true;
    spi1_poll();
    assert(written == 64);
    busy = false;
    spi1_poll();
    assert(written == 128);
    spi1_poll();
    assert(written == 130);
    assert(spi1_submit_lcd(write_block, 2));
    return 0;
}
