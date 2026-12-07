package firmware

import rp "rp2350"

peripheral_enable :: proc "contextless" (subsystems: rp.Subsystems)
{
	reg_write(&rp.resets_clr^.reset, subsystems)
	for (reg_read(&rp.resets^.reset_done) & subsystems) != subsystems {}
}

gpio_init :: proc "contextless" (pin: u32, dir: enum{In, Out})
{
  switch dir
  {
  case .In:
    reg_write(&rp.pads_bank0^.gpio[pin], {ie=1, pue=1, schmitt=1})
    reg_write(&rp.io_bank0^.gpio[pin].ctrl, {funcsel=5})

  case .Out:
    reg_write(&rp.pads_bank0_clr^.gpio[pin], {iso=1})
    reg_write(&rp.io_bank0^.gpio[pin].ctrl, {funcsel=5})
    reg_write(&rp.sio^.gpio_oe_set, bit(pin))
  }
}

gpio_read :: proc "contextless" (mask: u32) -> u32
{
	return reg_read(&rp.sio^.gpio_in) & mask
}

gpio_write :: proc "contextless" (mask: u32, val: u32)
{
	reg := val > 0 ? &rp.sio^.gpio_out_set : &rp.sio^.gpio_out_clr
	reg_write(reg, mask)
}

gpio_toggle :: proc "contextless" (mask: u32) -> u32
{
	return reg_read(&rp.sio^.gpio_out_xor) & mask
}
