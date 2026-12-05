package rp2350

import "base:intrinsics"

LED_PIN :: 25

mmio_write :: #force_inline proc "contextless" (addr: uintptr, value: u32)
{
	intrinsics.volatile_store(cast(^u32) addr, value)
}

mmio_read :: #force_inline proc "contextless" (addr: uintptr) -> u32
{
	return intrinsics.volatile_load(cast(^u32) addr)
}
