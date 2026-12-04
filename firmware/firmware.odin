package firmware

import "base:intrinsics"
import "rp2"

// ---- Registers -----------------------------------------------------------
RESETS_BASE     :: 0x4002_0000
IO_BANK0_BASE   :: 0x4002_8000
PADS_BANK0_BASE :: 0x4003_8000
ATOMIC_CLR      :: 0x3000

BOARD_LED_PIN :: 25
BUTTON_PIN 		:: 15

firmware_main :: proc()
{
	led_init()
	button_init()

	for
	{
		rp2.sio().gpio_out_xor = 1 << BOARD_LED_PIN

		delay(800_000)
	}
}

delay :: proc "contextless" (n: u32)
{
	x: u32
	for i in 0..<n
	{
		if button_down() do rp2.reboot_to_bootsel()
		intrinsics.volatile_store(&x, i)
	}
}

led_init :: proc "contextless" ()
{
	MASK :: u32((1 << 6) | (1 << 9)) // IO_BANK0, PADS_BANK0
	mmio_write(RESETS_BASE + ATOMIC_CLR, MASK)
	for (mmio_read(RESETS_BASE + 0x8) & MASK) != MASK {} // wait for RESET_DONE

	// RP2350 pads start isolated; clear the ISO bit (bit 8)
	mmio_write(PADS_BANK0_BASE + 0x04 + 4*BOARD_LED_PIN + ATOMIC_CLR, 1 << 8)
	mmio_write(IO_BANK0_BASE + 8*BOARD_LED_PIN + 4, 5)  // FUNCSEL = SIO
	mmio_write(rp2.SIO_BASE + 0x038, 1 << BOARD_LED_PIN)    // GPIO_OE_SET
}

button_init :: proc "contextless" ()
{
  MASK :: u32((1 << 6) | (1 << 9)) // IO_BANK0, PADS_BANK0
	mmio_write(RESETS_BASE + ATOMIC_CLR, MASK)
	for (mmio_read(RESETS_BASE + 0x8) & MASK) != MASK {} // wait for RESET_DONE

	pad := uintptr(PADS_BANK0_BASE + 0x04 + 4*BUTTON_PIN)
	// IE (bit 6) | PUE (bit 3) | SCHMITT (bit 1); PDE, OD and ISO all cleared
	mmio_write(pad, (1 << 6) | (1 << 3) | (1 << 7))
	mmio_write(IO_BANK0_BASE + 8*BUTTON_PIN + 4, 5)   // FUNCSEL = SIO
}

button_down :: #force_inline proc "contextless" () -> bool
{
	return (rp2.sio().gpio_in & bit(BUTTON_PIN)) == 0
}
