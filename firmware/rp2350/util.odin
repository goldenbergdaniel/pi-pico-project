package rp2350

import "base:intrinsics"

LED_PIN :: 25

mmio_write :: proc{mmio_write_addr, mmio_write_ptr}
mmio_read :: proc{mmio_read_addr, mmio_read_ptr}

mmio_write_addr :: #force_inline proc "contextless" (addr: uintptr, value: u32)
{
	intrinsics.volatile_store(cast(^u32) addr, value)
}

mmio_write_ptr :: #force_inline proc "contextless" (ptr: ^$T, value: T)
{
	intrinsics.volatile_store(ptr, value)
}

mmio_read_addr :: #force_inline proc "contextless" (addr: uintptr) -> u32
{
	return intrinsics.volatile_load(cast(^u32) addr)
}

mmio_read_ptr :: #force_inline proc "contextless" (ptr: ^$T) -> T
{
	return intrinsics.volatile_load(ptr)
}
