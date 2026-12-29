#include "spi1_bus.h"

#define LCD_BLOCK_BYTES 64u

static tdc_try_read_fn try_read;
static lcd_write_fn write_lcd;
static size_t lcd_offset;
static size_t lcd_remaining;

void spi1_set_tdc_reader(tdc_try_read_fn reader)
{
    try_read = reader;
}

bool spi1_submit_lcd(lcd_write_fn write_block, size_t bytes)
{
    if (write_lcd || !write_block || !bytes) {
        return false;
    }
    write_lcd = write_block;
    lcd_offset = 0;
    lcd_remaining = bytes;
    return true;
}

void spi1_poll(void)
{
    if (try_read) {
        /* 每轮都检查两路，避免 A 连续就绪时漏掉 B。 */
        bool read_a = try_read(TDC_A);
        bool read_b = try_read(TDC_B);
        if (read_a || read_b) {
            return;
        }
    }

    if (write_lcd) {
        size_t bytes = lcd_remaining < LCD_BLOCK_BYTES ? lcd_remaining : LCD_BLOCK_BYTES;
        if (write_lcd(lcd_offset, bytes)) {
            lcd_offset += bytes;
            lcd_remaining -= bytes;
            if (!lcd_remaining) {
                write_lcd = NULL;
            }
        }
    }
}
