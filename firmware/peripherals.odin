package firmware

import rp "rp2350"

subsystem_enable :: proc(subsystems: rp.Subsystems)
{
	mmio_write(&rp.resets_clr^.reset, subsystems)
	for (mmio_read(&rp.resets^.reset_done) & subsystems) != subsystems {}
}

gpio_read :: proc "contextless" (mask: u32) -> u32
{
	return mmio_read(&rp.sio^.gpio_in) & mask
}

gpio_write :: proc "contextless" (mask: u32, val: u32)
{
	reg := val > 0 ? &rp.sio^.gpio_out_set : &rp.sio^.gpio_out_clr
	mmio_write(reg, mask)
}

gpio_toggle :: proc "contextless" (mask: u32) -> u32
{
	return mmio_read(&rp.sio^.gpio_out_xor) & mask
}
