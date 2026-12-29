add_library(drivers
    spi1_bus.c
)

target_include_directories(drivers PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/..)
