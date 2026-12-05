package firmware 

import "base:runtime"
import "base:intrinsics"
import rp "rp2350"

// ---- Symbols defined in link.ld ------------------------------------------
// The library name is never actually linked; we link by hand with arm-none-eabi-ld.
foreign import linker_syms "system:linker_syms"

foreign linker_syms
{
	@(link_name = "__data_start") data_start: u32
	@(link_name = "__data_end")   data_end:   u32
	@(link_name = "__data_load")  data_load:  u32
	@(link_name = "__bss_start")  bss_start:  u32
	@(link_name = "__bss_end")    bss_end:    u32
}

// ---- RP2350 boot ROM image header (IMAGE_DEF, ARM secure executable) ------
// Without this block the boot ROM will not run an image from flash.
@(export, link_section = ".embedded_block")
image_def := [5]u32{0xffffded3, 0x10210142, 0x000001ff, 0x00000000, 0xab123579}

Handler :: proc "c" ()

Vector_Table :: struct
{
	initial_sp:   u32,
	reset:        Handler,
	nmi:          Handler,
	hard_fault:   Handler,
	mem_manage:   Handler,
	bus_fault:    Handler,
	usage_fault:  Handler,
	secure_fault: Handler,
	_res0:   			[3]u32,
	sv_call:      Handler,
	debug_mon:    Handler,
	_res1:   			u32,
	pend_sv:      Handler,
	sys_tick:     Handler,
	// add the 52 external IRQ entries here once you use interrupts
}

default_handler :: proc "c" () { for {} }

@(export, link_section = ".vectors")
vector_table := Vector_Table{
	initial_sp   = 0x2008_2000, // top of the 520K SRAM; keep in sync with link.ld
	reset        = reset_handler,
	nmi          = default_handler,
	hard_fault   = default_handler,
	mem_manage   = default_handler,
	bus_fault    = default_handler,
	usage_fault  = default_handler,
	secure_fault = default_handler,
	sv_call      = default_handler,
	debug_mon    = default_handler,
	pend_sv      = default_handler,
	sys_tick     = systick_handler,
}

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

@(export, link_name = "reset_handler")
reset_handler :: proc "c" ()
{
	// Volatile accesses stop LLVM turning these loops into memcpy/memset calls,
	// which don't exist yet at this point.
	src := cast([^]u32) &data_load
	dst := cast([^]u32) &data_start
	n := (uintptr(&data_end) - uintptr(&data_start)) / 4
	for i in 0..<n
	{
		intrinsics.volatile_store(&dst[i], intrinsics.volatile_load(&src[i]))
	}

	bss := cast([^]u32)&bss_start
	m := (uintptr(&bss_end) - uintptr(&bss_start)) / 4
	for i in 0..<m
	{
		intrinsics.volatile_store(&bss[i], 0)
	}

	context = runtime.default_context()

	rp.ppb^.vtor = u32(uintptr(&vector_table))
	
	firmware_main()
}

bit :: #force_inline proc "contextless" (b: u32) -> u32
{
  return 1 << b
}

mmio_read :: rp.mmio_read
mmio_write :: rp.mmio_write
