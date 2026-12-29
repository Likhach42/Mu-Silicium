#if REQUIRES_KERNEL_HEADER == 1
_Header:
  // Jump to Entry Point
  b     _Entry
  nop

  .quad PAYLOAD_BASE   // Kernel Offset
  .quad PAYLOAD_SIZE   // Kernel Size
  .quad 0              // Kernel Flags
  .quad 0              // Reserved
  .quad 0              // Reserved
  .quad 0              // Reserved
  .ascii "ARM\x64"     // Magic Number
  .long 0              // Reserved
#endif

_Entry:
  // Get Destination Payload Memory Details
  ldr   x0, =PAYLOAD_BASE
  ldr   x1, =PAYLOAD_SIZE

  // Get current Payload Memory Location
  adr   x2, _Payload

  // Compare Memory Locations
  cmp   x2, x0
  beq   _Jump

  // Save Destination Address
  mov   x5, x0

_CopyLoop:
  // Reallocate Payload
  ldp   x3, x4, [x2], #16
  stp   x3, x4, [x5], #16
  subs  x1, x1, #16

  // Continue Reallocation
  b.gt  _CopyLoop

  // Synchronize Data & Context
  dsb   sy
  isb

  // Optional HakiOS XNUP payload appended after the UEFI FD: copy it to XNUP_BASE.
  // x2 points one past the FD in the source, x5 one past it in the destination.
  ldr   w3, [x2]
  movz  w4, #0x4E58
  movk  w4, #0x5055, lsl #16
  cmp   w3, w4
  b.ne  _Jump
  ldr   w6, [x2, #4]    // payload body size after the 8-byte header
  add   x6, x6, #23     // round header + body up to 16 bytes
  and   x6, x6, #~15
  movz  x4, #0x0400, lsl #16    // XNUP_MAX_SIZE = 0x04000000
  cmp   x6, x4
  b.hi  _Jump
  movz  x5, #((XNUP_BASE) >> 16), lsl #16
  movk  x5, #((XNUP_BASE) & 0xFFFF)

_XnupCopyLoop:
  ldp   x3, x4, [x2], #16
  stp   x3, x4, [x5], #16
  subs  x6, x6, #16
  b.ne  _XnupCopyLoop
  dsb   sy
  isb

_Jump:
  // Jump to Payload
  br    x0

_Dead:
  // Infinite Loop
  wfi
  b     _Dead

.text
.align 4

_Payload:
