#include <efi.h>
#include <efilib.h>

// Expect a symbol exported from the Otter language object
extern int otter_main();

EFI_STATUS
efi_main(EFI_HANDLE ImageHandle, EFI_SYSTEM_TABLE *SystemTable) {
    InitializeLib(ImageHandle, SystemTable);
    Print(L"UEFI stub: starting Otter stage-2...\n");
    int rc = otter_main();
    Print(L"Otter returned: %d\n", rc);
    return EFI_SUCCESS;
}
