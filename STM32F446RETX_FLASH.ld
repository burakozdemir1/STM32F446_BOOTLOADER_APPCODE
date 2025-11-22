/*
******************************************************************************
**
** @file        : LinkerScript.ld (APP - STM32F446RE)
**
**  Flash layout:
**    Bootloader : 0x0800 0000 - 0x0801 FFFF  (128 KB, Sectors 0-4)
**    APP        : 0x0802 0000 - 0x0805 FFFF  (256 KB, Sectors 5-6)
**    CFG (DB)   : 0x0806 0000 - 0x0806 3FFF  (16 KB, Sector 7'nin başı)
**    Sector 7   : 0x0806 0000 - 0x0807 FFFF  (tamamı erase edilebilir, kod konmaz)
**
******************************************************************************
*/

ENTRY(Reset_Handler)

/* Highest address of the user mode stack */
_estack = ORIGIN(RAM) + LENGTH(RAM); /* end of "RAM" */

/* Heap/Stack */
_Min_Heap_Size = 0x200;  /* required amount of heap  */
_Min_Stack_Size = 0x400;  /* required amount of stack */

/* -------------------------- */
/*  FLASH layout definitions  */
/* -------------------------- */

/* ŞİMDİLİK (boot yokken) */
CFG_START     = 0x08060000;   /* Sector 7 base */
CFG_SIZE      = 0x00004000;   /* 16 KB */
CFG_SLOT_SIZE = 0x00002000;   /* 8 KB + 8 KB */

APP_START     = 0x08020000;   /* Sector 5 base, uygulama vektör tablosu buradan başlayacak */
APP_FLASH_LEN = CFG_START - APP_START;  /* 0x08060000 - 0x08020000 = 0x00040000 (256 KB) */


PROVIDE(__app_start     = APP_START);
PROVIDE(__app_end       = APP_START + APP_FLASH_LEN);
PROVIDE(__cfg_start     = CFG_START);
PROVIDE(__cfg_end       = CFG_START + CFG_SIZE);
PROVIDE(__cfg_slot_size = CFG_SLOT_SIZE);

ASSERT(APP_START < CFG_START, "APP_START must be below CFG_START");
ASSERT(APP_FLASH_LEN > 0,     "APP flash length must be positive");

/* Memories definition */
MEMORY
{
  RAM   (xrw) : ORIGIN = 0x20000000, LENGTH = 128K
  FLASH (rx)  : ORIGIN = APP_START,  LENGTH = APP_FLASH_LEN
}

/* Sections */
SECTIONS
{
  /* The startup code into "FLASH" */
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector)) /* Startup code */
    . = ALIGN(4);
  } >FLASH

  /* Program code and read-only data */
  .text :
  {
    . = ALIGN(4);
    *(.text)           /* .text sections (code) */
    *(.text*)          /* .text* sections (code) */
    *(.glue_7)         /* glue arm to thumb code */
    *(.glue_7t)        /* glue thumb to arm code */
    *(.eh_frame)

    KEEP (*(.init))
    KEEP (*(.fini))

    . = ALIGN(4);
    _etext = .;        /* end of code */
  } >FLASH

  /* Constant data into "FLASH" */
  .rodata :
  {
    . = ALIGN(4);
    *(.rodata)         /* .rodata sections (constants, strings, etc.) */
    *(.rodata*)        /* .rodata* sections (constants, strings, etc.) */
    . = ALIGN(4);
  } >FLASH

  .ARM.extab (READONLY) :
  {
    . = ALIGN(4);
    *(.ARM.extab* .gnu.linkonce.armextab.*)
    . = ALIGN(4);
  } >FLASH

  .ARM (READONLY) :
  {
    . = ALIGN(4);
    __exidx_start = .;
    *(.ARM.exidx*)
    __exidx_end = .;
    . = ALIGN(4);
  } >FLASH

  .preinit_array (READONLY) :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN (__preinit_array_start = .);
    KEEP (*(.preinit_array*))
    PROVIDE_HIDDEN (__preinit_array_end = .);
    . = ALIGN(4);
  } >FLASH

  .init_array (READONLY) :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN (__init_array_start = .);
    KEEP (*(SORT(.init_array.*)))
    KEEP (*(.init_array*))
    PROVIDE_HIDDEN (__init_array_end = .);
    . = ALIGN(4);
  } >FLASH

  .fini_array (READONLY) :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN (__fini_array_start = .);
    KEEP (*(SORT(.fini_array.*)))
    KEEP (*(.fini_array*))
    PROVIDE_HIDDEN (__fini_array_end = .);
    . = ALIGN(4);
  } >FLASH

  /* Used by the startup to initialize data */
  _sidata = LOADADDR(.data);

  /* Initialized data sections into "RAM" */
  .data :
  {
    . = ALIGN(4);
    _sdata = .;        /* data start */
    *(.data)
    *(.data*)
    *(.RamFunc)
    *(.RamFunc*)

    . = ALIGN(4);
    _edata = .;        /* data end */
  } >RAM AT> FLASH

  /* Uninitialized data section into "RAM" */
  . = ALIGN(4);
  .bss :
  {
    _sbss = .;         /* bss start */
    __bss_start__ = _sbss;
    *(.bss)
    *(.bss*)
    *(COMMON)

    . = ALIGN(4);
    _ebss = .;         /* bss end */
    __bss_end__ = _ebss;
  } >RAM

  /* User_heap_stack section, used to check that there is enough RAM left */
  ._user_heap_stack :
  {
    . = ALIGN(8);
    PROVIDE ( end  = . );
    PROVIDE ( _end = . );
    . = . + _Min_Heap_Size;
    . = . + _Min_Stack_Size;
    . = ALIGN(8);
  } >RAM

  /* Remove information from compiler libraries */
  /DISCARD/ :
  {
    libc.a ( * )
    libm.a ( * )
    libgcc.a ( * )
  }

  .ARM.attributes 0 : { *(.ARM.attributes) }
}
