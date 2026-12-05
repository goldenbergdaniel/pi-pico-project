package rp2350

import "base:intrinsics"

// ---- Boot ROM: reboot into BOOTSEL ---------------------------------------
@(private) ROM_TABLE_LOOKUP_PTR :: 0x0000_0016
@(private) ROM_FUNC_REBOOT      :: u32(0x4252) // 'R' | 'B' << 8
@(private) RT_FLAG_FUNC_ARM_SEC :: u32(0x0004)
@(private) REBOOT_TYPE_BOOTSEL  :: u32(0x0002)
@(private) REBOOT_NO_RETURN     :: u32(0x0100)

@(private) ROM_Lookup_Fn :: proc "c" (code, mask: u32) -> rawptr
@(private) ROM_Reboot_Fn :: proc "c" (flags, delay_ms, p0, p1: u32) -> i32

reboot_to_bootsel :: proc "contextless" ()
{
	lookup_addr := intrinsics.volatile_load(cast(^u16) uintptr(ROM_TABLE_LOOKUP_PTR))
	lookup := transmute(ROM_Lookup_Fn) uintptr(lookup_addr)

	fn := lookup(ROM_FUNC_REBOOT, RT_FLAG_FUNC_ARM_SEC)
	if fn != nil
  {
		reboot := transmute(ROM_Reboot_Fn) fn
		reboot(REBOOT_TYPE_BOOTSEL | REBOOT_NO_RETURN, 10, 0, 0)
	}

	for {}
}
