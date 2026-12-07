package rp2350

import "base:intrinsics"

LED_PIN :: 25

reg_write :: proc{reg_write_addr, reg_write_ptr}
reg_read :: proc{reg_read_addr, reg_read_ptr}

reg_write_addr :: #force_inline proc "contextless" (addr: uintptr, value: u32)
{
	intrinsics.volatile_store(cast(^u32) addr, value)
}

reg_write_ptr :: #force_inline proc "contextless" (ptr: ^$T, value: T)
{
	intrinsics.volatile_store(ptr, value)
}

reg_read_addr :: #force_inline proc "contextless" (addr: uintptr) -> u32
{
	return intrinsics.volatile_load(cast(^u32) addr)
}

reg_read_ptr :: #force_inline proc "contextless" (ptr: ^$T) -> T
{
	return intrinsics.volatile_load(ptr)
}
