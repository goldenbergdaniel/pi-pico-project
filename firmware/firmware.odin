package firmware

import "base:intrinsics"
import rp "rp2350"

RESET_BUTTON :: 15

tick_count: u32

firmware_main :: proc()
{
	subsystems_enable({.PADS_BANK0, .IO_BANK0})
	led_init()
	button_init()
	systick_init(5_750_000 / 1000)

	for
	{
		t := intrinsics.volatile_load(&tick_count)
		if t % 1000 == 0
		{
			rp.sio^.gpio_out_xor = bit(rp.LED_PIN)
		}
	}
}

systick_init :: proc(reload: u32)
{
	rp.ppb^.syst_rvr = reload - 1
	rp.ppb^.syst_cvr = 0
	rp.ppb^.syst_csr |= {enable=1, clksource=1, tickint=1}
}

systick_handler :: proc "c" ()
{
	t := intrinsics.volatile_load(&tick_count)
	intrinsics.volatile_store(&tick_count, t + 1)

	if button_down()
	{
		rp.reboot_to_bootsel()
	}
}

subsystems_enable :: proc(subsystems: rp.Subsystems)
{
	rp.resets_clr^.reset = subsystems
	for (rp.resets^.reset_done & subsystems) != subsystems {}
}

led_init :: proc()
{
	rp.pads_bank0_clr^.gpio[rp.LED_PIN] = {iso=1}
	rp.io_bank0^.gpio[rp.LED_PIN].ctrl = {funcsel=5}
	rp.sio^.gpio_oe_set = bit(rp.LED_PIN)
}

button_init :: proc()
{
	rp.pads_bank0^.gpio[RESET_BUTTON] = {ie=1, pue=1, schmitt=1}
	rp.io_bank0^.gpio[RESET_BUTTON].ctrl = {funcsel=5}
}

button_down :: #force_inline proc "contextless" () -> bool
{
	return (rp.sio^.gpio_in & bit(RESET_BUTTON)) == 0
}
