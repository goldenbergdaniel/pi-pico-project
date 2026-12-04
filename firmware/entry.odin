package firmware 

import "base:runtime"
import "base:intrinsics"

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
	_reserved0:   [3]u32,
	sv_call:      Handler,
	debug_mon:    Handler,
	_reserved1:   u32,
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
	sys_tick     = default_handler,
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

	firmware_main()
}

bit :: #force_inline proc "contextless"(b: u32) -> u32
{
  return 1 << b
}

mmio_write :: #force_inline proc "contextless" (addr: uintptr, value: u32)
{
	intrinsics.volatile_store(cast(^u32) addr, value)
}

mmio_read :: #force_inline proc "contextless" (addr: uintptr) -> u32
{
	return intrinsics.volatile_load(cast(^u32) addr)
}
