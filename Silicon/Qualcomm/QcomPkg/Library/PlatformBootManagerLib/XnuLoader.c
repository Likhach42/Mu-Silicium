/** @file
  Starts the HakiOS XNU loader carried in the XNUP payload at XNU_PAYLOAD_BASE.

  The resident loader draws its own banner once it starts; this hand-off stays quiet on screen.

  SPDX-License-Identifier: BSD-2-Clause-Patent
**/

#include <Uefi.h>

#include <Library/BaseLib.h>
#include <Library/UefiBootServicesTableLib.h>

#include "XnuLoader.h"

STATIC
VOID
StartPayloadLoader (
  VOID
  )
{
  XNU_PAYLOAD_HEADER  *Header = (XNU_PAYLOAD_HEADER *)(UINTN)XNU_PAYLOAD_BASE;
  UINT8               *Cursor;
  UINT8               *End;

  if ((Header->Magic != XNU_PAYLOAD_MAGIC) ||
      (Header->Size > XNU_PAYLOAD_MAX_SIZE - sizeof (*Header))) {
    return;
  }

  Cursor = (UINT8 *)(Header + 1);
  End    = Cursor + Header->Size;

  while (Cursor + sizeof (XNU_PAYLOAD_ENTRY) <= End) {
    XNU_PAYLOAD_ENTRY  *Entry;
    UINTN               Step;

    Entry = (XNU_PAYLOAD_ENTRY *)Cursor;
    if (Entry->Name[0] == 0) {
      break;
    }

    Step = sizeof (XNU_PAYLOAD_ENTRY) + ALIGN_VALUE (Entry->Size, 16);
    if (Step > (UINTN)(End - Cursor)) {
      break;
    }

    if (AsciiStrnCmp (Entry->Name, "loader.efi", sizeof (Entry->Name)) == 0) {
      EFI_HANDLE  Handle;
      EFI_STATUS  Status;

      Status = gBS->LoadImage (FALSE, gImageHandle, NULL, Entry + 1, Entry->Size, &Handle);
      if (!EFI_ERROR (Status)) {
        (VOID)gBS->StartImage (Handle, NULL, NULL);
      }
      return;
    }

    Cursor += Step;
  }
}

VOID
XnuLoaderMain (
  VOID
  )
{
  StartPayloadLoader ();
}
