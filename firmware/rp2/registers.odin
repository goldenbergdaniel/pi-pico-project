package rp2

import "base:intrinsics"

SIO_Regs :: struct
{
  cpuid:           u32,
  gpio_in:         u32,
  gpio_hi_in:      u32,
  _res0:           [1]u32,
  gpio_out:        u32,
  gpio_hi_out:     u32,
  gpio_out_set:    u32,	
  gpio_hi_out_set: u32,	
  gpio_out_clr:    u32,	
  gpio_hi_out_clr: u32,	
  gpio_out_xor:    u32,	
  gpio_hi_out_xor: u32,	
}

PPB_Regs :: struct
{
  _pad0:      [0xE010]u8,
  syst_csr:   u32,
  syst_vsr:   u32,
  syst_cvr:   u32,
  syst_calib: u32,
}

SIO_BASE :: 0xD000_0000
PPB_BASE :: 0xE000_0000

SIO :: cast(^SIO_Regs) uintptr(SIO_BASE)
PPB :: cast(^PPB_Regs) uintptr(PPB_BASE)

sio :: #force_inline proc "contextless" () -> ^SIO_Regs { return SIO }
ppb :: #force_inline proc "contextless" () -> ^PPB_Regs { return PPB }
