package rp2350

import "base:intrinsics"

ATOMIC_XOR :: uintptr(0x1000)
ATOMIC_SET :: uintptr(0x2000)
ATOMIC_CLR :: uintptr(0x3000)

Subsystems :: bit_set[Subsystem; u32]

Subsystem :: enum(u32)
{
  ADC,
  BUSCTRL,
  DMA,
  HSTX,
  I2C0,
  I2C1,
  IO_BANK0,
  IO_QSPI,
  JTAG,
  PADS_BANK0,
  PADS_QSPI,
  PIO0,
  PIO1,
  PIO2,
  PLL_SYS,
  PLL_USB,
  PWM,
  SHA256,
  SPI0,
  SPI1,
  SYSCFG,
  SYSINFO,
  TBMAN,
  TIMER0,
  TIMER1,
  TRNG,
  UART0,
  UART1,
  USBCTRL,
}

Resets_Regs :: struct
{
  reset:      Subsystems,
  wdsel:      Subsystems,
  reset_done: Subsystems,
}

SIO_Regs :: struct
{
  cpuid:           u32,
  gpio_in:         u32,
  gpio_hi_in:      u32,
  _:               [0x4]u8,
  gpio_out:        u32,
  gpio_hi_out:     u32,
  gpio_out_set:    u32,	
  gpio_hi_out_set: u32,	
  gpio_out_clr:    u32,	
  gpio_hi_out_clr: u32,	
  gpio_out_xor:    u32,	
  gpio_hi_out_xor: u32,	
  gpio_oe:         u32,
  gpio_hi_oe:      u32,
  gpio_oe_set:     u32,
  gpio_hi_oe_set:  u32,
  gpio_oe_clr:     u32,
  gpio_hi_oe_clr:  u32,
  gpio_oe_xor:     u32,
  gpio_hi_oe_xor:  u32,
}

PPB_Regs :: struct
{
  _:           [PPB_SYST_CSR-PPB_BASE]u8,
  syst_csr:    bit_field(u32)
  {
    enable:    u32 | 1,
    tickint:   u32 | 1,
    clksource: u32 | 1,
    _:         u32 | 13,
    countflag: u32 | 1,
    _:         u32 | 15,
  },
  syst_rvr:    u32,
  syst_cvr:    u32,
  syst_calib:  u32,
  _:           [PPB_CPUID-PPB_SYST_CALIB]u8,
  cpuid:       u32,
  icsr:        u32,
  vtor:        u32,
  aircr:       u32,
  csr:         u32,
  ccr:         u32,
}

Pads_Bank_Regs :: struct
{
  voltage_select: u32,
  gpio:           [48]bit_field(u32) 
  {
    slewfast: u32 | 1,
    schmitt:  u32 | 1,
    pde:      u32 | 1,
    pue:      u32 | 1,
    drive:    u32 | 2,
    ie:       u32 | 1,
    od:       u32 | 1,
    iso:      u32 | 1,
    _:        u32 | 23,
  },
}

IO_Bank_Regs :: struct
{
  gpio: [48]struct
  {
    status: bit_field(u32)
    {
    },
    ctrl: bit_field(u32)
    {
      funcsel: u32 | 5,
      _:       u32 | 7,
      outover: u32 | 2,
      oeover:  u32 | 2,
      inover:  u32 | 2,
      _:       u32 | 10,
      irqover: u32 | 2,
      _:       u32 | 2,
    },
  },
}

resets         :: cast(^Resets_Regs) RESETS_BASE
resets_xor     :: cast(^Resets_Regs) (RESETS_BASE + ATOMIC_XOR)
resets_set     :: cast(^Resets_Regs) (RESETS_BASE + ATOMIC_SET)
resets_clr     :: cast(^Resets_Regs) (RESETS_BASE + ATOMIC_CLR)
sio            :: cast(^SIO_Regs) SIO_BASE
ppb            :: cast(^PPB_Regs) PPB_BASE
pads_bank0     :: cast(^Pads_Bank_Regs) PADS_BANK0_BASE
pads_bank0_xor :: cast(^Pads_Bank_Regs) (PADS_BANK0_BASE + ATOMIC_XOR)
pads_bank0_set :: cast(^Pads_Bank_Regs) (PADS_BANK0_BASE + ATOMIC_SET)
pads_bank0_clr :: cast(^Pads_Bank_Regs) (PADS_BANK0_BASE + ATOMIC_CLR)
io_bank0       :: cast(^IO_Bank_Regs) IO_BANK0_BASE

RESETS_BASE       :: uintptr(0x4002_0000)
RESETS_RESET      :: RESETS_BASE + offset_of(Resets_Regs{}.reset)
RESETS_WDSEL      :: RESETS_BASE + offset_of(Resets_Regs{}.wdsel)
RESETS_RESET_DONE :: RESETS_BASE + offset_of(Resets_Regs{}.reset_done)

SIO_BASE            :: uintptr(0xD000_0000)
SIO_CPUID           :: SIO_BASE + 0x0
SIO_GPIO_IN         :: SIO_BASE + 0x4
SIO_GPIO_HI_IN      :: SIO_BASE + 0x8
SIO_GPIO_OUT        :: SIO_BASE + 0x10
SIO_GPIO_HI_OUT     :: SIO_BASE + 0x14
SIO_GPIO_OUT_SET    :: SIO_BASE + 0x18
SIO_GPIO_HI_OUT_SET :: SIO_BASE + 0x1C
SIO_GPIO_OUT_CLR    :: SIO_BASE + 0x20
SIO_GPIO_HI_OUT_CLR :: SIO_BASE + 0x24
SIO_GPIO_OUT_XOR    :: SIO_BASE + 0x28
SIO_GPIO_HI_OUT_XOR :: SIO_BASE + 0x2C
SIO_GPIO_OE         :: SIO_BASE + 0x30
SIO_GPIO_HI_OE      :: SIO_BASE + 0x34
SIO_GPIO_OE_SET     :: SIO_BASE + 0x38
SIO_GPIO_HI_OE_SET  :: SIO_BASE + 0x3C
SIO_GPIO_OE_CLR     :: SIO_BASE + 0x40
SIO_GPIO_HI_OE_CLR  :: SIO_BASE + 0x44
SIO_GPIO_OE_XOR     :: SIO_BASE + 0x48
SIO_GPIO_HI_OE_XOR  :: SIO_BASE + 0x4C

PPB_BASE       :: uintptr(0xE000_0000)
PPB_SYST_CSR   :: PPB_BASE + 0xE010
PPB_SYST_RVR   :: PPB_BASE + 0xE014
PPB_SYST_CVR   :: PPB_BASE + 0xE018
PPB_SYST_CALIB :: PPB_BASE + 0xE01C
PPB_NVIC_IPR15 :: PPB_BASE + 0xE43C
PPB_CPUID      :: PPB_BASE + 0xED00
PPB_VTOR       :: PPB_BASE + 0xED08

IO_BANK0_BASE :: uintptr(0x4002_8000)

PADS_BANK0_BASE           :: uintptr(0x4003_8000)
PADS_BANK0_VOLTAGE_SELECT :: PADS_BANK0_BASE + 0x0
PADS_BANK0_GPIO0          :: PADS_BANK0_BASE + 0x4
