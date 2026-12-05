package firmware

import "base:intrinsics"
import rp "rp2350"

RED_LED_PIN :: 19
BUTTON_PIN  :: 15

tick_count: u32

firmware_main :: proc()
{
	subsystem_enable({.PADS_BANK0, .IO_BANK0})
	led_init(rp.LED_PIN)
	led_init(RED_LED_PIN)
	button_init()
	systick_init(5_750_000 / 1000)

	for
	{
		t := intrinsics.volatile_load(&tick_count)
		if (t / 1000) % 2 == 0
		{
			gpio_write(bit(rp.LED_PIN), 1)
			gpio_write(bit(RED_LED_PIN), 0)
		}
		else
		{
			gpio_write(bit(RED_LED_PIN), 1)
			gpio_write(bit(rp.LED_PIN), 0)
		}
	}
}

systick_init :: proc(reload: u32)
{
	mmio_write(&rp.ppb^.syst_rvr, reload - 1)
	mmio_write(&rp.ppb^.syst_cvr, 0)
	mmio_write(&rp.ppb^.syst_csr, {enable=1, clksource=1, tickint=1})
}

systick_handler :: proc "c" ()
{
	t := intrinsics.volatile_load(&tick_count)
	intrinsics.volatile_store(&tick_count, t + 1)

	if gpio_read(bit(BUTTON_PIN)) == 0
	{
		reboot_to_bootsel()
	}
}

led_init :: proc(pin: u32)
{
	mmio_write(&rp.pads_bank0_clr^.gpio[pin], {iso=1})
	mmio_write(&rp.io_bank0^.gpio[pin].ctrl, {funcsel=5})
	mmio_write(&rp.sio^.gpio_oe_set, bit(pin))
}

button_init :: proc()
{
	mmio_write(&rp.pads_bank0^.gpio[BUTTON_PIN], {ie=1, pue=1, schmitt=1})
	mmio_write(&rp.io_bank0^.gpio[BUTTON_PIN].ctrl, {funcsel=5})
}
