package firmware

import "base:intrinsics"
import rp "rp2350"

LED_PIN       :: 19
RESET_BTN_PIN :: 12
SPEED_BTN_PIN :: 14

tick_count: u32
delay: u32 = 3000

firmware_main :: proc()
{
  peripheral_enable({.PADS_BANK0, .IO_BANK0})

  gpio_init(rp.LED_PIN, .Out)
  gpio_init(LED_PIN, .Out)
  gpio_init(RESET_BTN_PIN, .In)
  gpio_init(SPEED_BTN_PIN, .In)

  systick_init(5_750_000 / 1000)

  for
  {
    t := intrinsics.volatile_load(&tick_count)
    if (t / delay) % 2 == 0
    {
      gpio_write(bit(LED_PIN), 0)
      // gpio_write(bit(rp.LED_PIN), 1)
    }
    else
    {
      gpio_write(bit(LED_PIN), 1)
      // gpio_write(bit(rp.LED_PIN), 0)
    }
  }
}

systick_init :: proc(reload: u32)
{
  reg_write(&rp.ppb^.syst_rvr, reload - 1)
  reg_write(&rp.ppb^.syst_cvr, 0)
  reg_write(&rp.ppb^.syst_csr, {enable=1, clksource=1, tickint=1})
}

systick_handler :: proc "c" ()
{
  t := intrinsics.volatile_load(&tick_count)
  intrinsics.volatile_store(&tick_count, t + 1)

  if gpio_read(bit(RESET_BTN_PIN)) == 0
  {
    reboot_to_bootsel()
  }
}
