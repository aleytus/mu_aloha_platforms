[PcdsFixedAtBuild.common]
gAndromedaPkgTokenSpaceGuid.PcdMipiFrameBufferWidth|1264
gAndromedaPkgTokenSpaceGuid.PcdMipiFrameBufferHeight|2780

# Smbios Info
gAndromedaPkgTokenSpaceGuid.PcdSmbiosSystemBrand|"Oneplus"
gAndromedaPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Ace 3"
gAndromedaPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"MP"
gAndromedaPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"1"
gAndromedaPkgTokenSpaceGuid.PcdABLProduct|"Oneplus Ace 3"

# Display Caller
gAndromedaPkgTokenSpaceGuid.PcdDisplayCallerExitDisableDisplay|FALSE
gAndromedaPkgTokenSpaceGuid.PcdDisplayCallerStallBeforeEnable|2000

[PcdsDynamicDefault.common]
gEfiMdeModulePkgTokenSpaceGuid.PcdVideoHorizontalResolution|1264
gEfiMdeModulePkgTokenSpaceGuid.PcdVideoVerticalResolution|2780
gEfiMdeModulePkgTokenSpaceGuid.PcdSetupVideoHorizontalResolution|1264
gEfiMdeModulePkgTokenSpaceGuid.PcdSetupVideoVerticalResolution|2780
gEfiMdeModulePkgTokenSpaceGuid.PcdSetupConOutColumn|158     # = 1264 / EFI_GLYPH_WIDTH(8)
gEfiMdeModulePkgTokenSpaceGuid.PcdSetupConOutRow|146        # = 2780 / EFI_GLYPH_HEIGHT(19)
gEfiMdeModulePkgTokenSpaceGuid.PcdConOutColumn|158          # = 1264 / EFI_GLYPH_WIDTH(8)
gEfiMdeModulePkgTokenSpaceGuid.PcdConOutRow|146             # = 2780 / EFI_GLYPH_HEIGHT(19)
