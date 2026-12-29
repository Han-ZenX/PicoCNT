#ifndef SPI1_BUS_H
#define SPI1_BUS_H

#include <stdbool.h>
#include <stddef.h>

enum tdc_channel { TDC_A, TDC_B };

/* 仅主循环调用。回调须同步完成传输并释放片选，ISR 只记录就绪状态。 */
typedef bool (*tdc_try_read_fn)(enum tdc_channel channel);
typedef bool (*lcd_write_fn)(size_t offset, size_t bytes);

/* 检查对应 INT_N，有待处理数据时读取并返回 true。 */
void spi1_set_tdc_reader(tdc_try_read_fn reader);

/* 单次提交一段像素数据。写屏回调按字节偏移设置窗口，成功后返回 true。 */
bool spi1_submit_lcd(lcd_write_fn write_block, size_t bytes);
void spi1_poll(void);

#endif
