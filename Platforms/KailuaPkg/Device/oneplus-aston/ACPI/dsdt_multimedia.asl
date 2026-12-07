Scope (\_SB) {

Device (GPU0) {
    Name (_HID, "QCOM0C36")
    Alias (\_SB.PSUB, _SUB)
    Method (_HRV, 0, NotSerialized) { Return (\_SB.PHRV ()) }
    Name (_UID, Zero)
    Name (_CLS, Package (0x03) { 0x03, Zero, Zero })

    Device (MON0) { Method (_ADR, 0, NotSerialized) { Return (Zero) } }

    Method (_DEP, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.TCMA, 0xDEADBEEF), LEqual (\_SB.TCML, 0xBEEFDEAD)),
            LOr (
                LOr (LEqual (\_SB.TCMA, Zero), LEqual (\_SB.TCML, Zero)),
                LGreaterEqual (\_SB.TCMA, 0x0000000100000000)
            )
        )) {
            Return (Package () {
                \_SB.MMU0, \_SB.MMU1, \_SB.IMM0, \_SB.IMM1,
                \_SB.PEP0, \_SB.PMIC, \_SB.PILC, \_SB.RPEN, \_SB.SCM0
            })
        }
        Return (Package () {
            \_SB.MMU0, \_SB.MMU1, \_SB.IMM0, \_SB.IMM1,
            \_SB.PEP0, \_SB.PMIC, \_SB.PILC, \_SB.RPEN, \_SB.TREE, \_SB.SCM0
        })
    }

    // Removed non-existent DP_PHY (0x00FD0000) and USB4_HR IRQs that collided with Aston camera IRQs (0x1CA/0x1CB/0x1E0/0x27A/0x27B)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0AE00000, 0x00200000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000073 }
            Memory32Fixed (ReadWrite, 0x03D00000, 0x0009F000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000014C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000014D }
            Memory32Fixed (ReadWrite, 0x0B280000, 0x00010000)
            Memory32Fixed (ReadWrite, 0x0AA00000, 0x00100000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000CE }
        })
    }

    Method (RESI, 0, NotSerialized) {
        Return (Package (0x0A) {
            0x03, Zero,
            Package (0x03) { "RESOURCE", "MDP_REGS", "DISPLAY" },
            Package (0x03) { "RESOURCE", "VSYNC_INTERRUPT", "DISPLAY" },
            Package (0x03) { "RESOURCE", "GFX_REGS", "GRAPHICS" },
            Package (0x03) { "RESOURCE", "GFX_INTERRUPT", "GRAPHICS" },
            Package (0x03) { "RESOURCE", "GFX_LPAC_INTERRUPT", "GRAPHICS" },
            Package (0x03) { "RESOURCE", "GPU_PDC_REGS", "GRAPHICS" },
            Package (0x03) { "RESOURCE", "VIDEO_REGS", "VIDEO" },
            Package (0x03) { "RESOURCE", "VIDC_INTERRUPT", "VIDEO" }
        })
    }

    Name (ROMB, Buffer (One) { 0x00 })
    Name (DPCF, Buffer (0x45) {
        "<?xml version='1.0' encoding='utf-8'?>\n<DPEnableSSC>1</DPEnableSSC>\n"
    })

    // Aligned with Aston stock DTS qcom,mdss_dsi_panel_AA551_P_3_A0004_dsc_cmd (timing@sdc_fhd_120)
    // and panel-aa551-p-3-a0004-dsc.c (1433 / 0x0599 brightness init + D4/D1/C2 sequences).
    // Note: Pixelworks Iris 7P (pxlw,iris) shares DSI0 path; UEFI must keep Iris in ABYP mode with power/pxlw_clk active,
    // while PEP0.CPCC holds LDO12_B (px_v18r) at >= LPM (0x04) so display F1->F0 wake does not reset Iris out of ABYP.
    // Note: Keeps 3-arg signature for qcdxkm Arg2=0x8000 PCF1 override while guarding 2-arg ACPI callers via ObjectType(Arg2).
    Method (_ROM, 3, Serialized) {
        Local5 = Zero
        If (LEqual (ObjectType (Arg2), One)) {
            If (LAnd (LEqual (ToInteger (Arg2), 0x8000), LGreater (SizeOf (\_SB.PCF1), One))) {
                Local2 = \_SB.PCF1
                Local5 = One
            }
        }
        If (LEqual (Local5, Zero)) {
            If (LEqual (SizeOf (ROMB), One)) {
                Local3 = "<?xml version='1.0' encoding='utf-8'?>\n<Group id='Main Panel'>\n<PanelName>AA551_P_3</PanelName>\n<PanelDescription>BOE AMOLED</PanelDescription>\n"
                Concatenate (Local3, "<Group id='EDID Configuration'>\n    <ManufactureID>0x104D</ManufactureID>\n    <ProductCode>850</ProductCode>\n    <SerialNumber>0x000001</SerialNumber>\n    <WeekofManufacture>0x01</WeekofManufacture>\n    <YearofManufacture>0x1B</YearofManufacture>\n    <EDIDVersion>1</EDIDVersion>\n    <EDIDRevision>3</EDIDRevision>\n    <VideoInputDefinition>0x80</VideoInputDefinition>\n    <HorizontalScreenSize>0x07</HorizontalScreenSize>\n    <VerticalScreenSize>0x10</VerticalScreenSize>\n    <DisplayTransferCharacteristics>0x78</DisplayTransferCharacteristics>\n    <FeatureSupport>0x2</FeatureSupport>\n    <Red.GreenBits>0xA5</Red.GreenBits>\n    <Blue.WhiteBits>0x58</Blue.WhiteBits>\n    <RedX>0xA6</RedX>\n    <RedY>0x54</RedY>\n    <GreenX>0x33</GreenX>\n    <GreenY>0xB3</GreenY>\n    <BlueX>0x26</BlueX>\n    <BlueY>0x12</BlueY>\n    <WhiteX>0x4F</WhiteX>\n    <WhiteY>0x54</WhiteY>\n", Local4)
                Concatenate (Local4, "    <EstablishedTimingsI>0x0</EstablishedTimingsI>\n    <EstablishedTimingsII>0x0</EstablishedTimingsII>\n    <ManufacturesTiming>0x0</ManufacturesTiming>\n    <StandardTimings1/>\n    <StandardTimings2/>\n    <StandardTimings3/>\n    <StandardTimings4/>\n    <StandardTimings5/>\n    <StandardTimings6/>\n    <StandardTimings7/>\n    <SignalTimingInterface/>\n</Group>\n", Local3)
                Concatenate (Local3, "<Group id='Detailed Timing'>\n    <HorizontalScreenSizeMM>0x47</HorizontalScreenSizeMM>\n    <VerticalScreenSizeMM>0x9D</VerticalScreenSizeMM>\n    <HorizontalVerticalScreenSizeMM>0x00</HorizontalVerticalScreenSizeMM>\n</Group>\n", Local4)
                Concatenate (Local4, "<Group id='Active Timing'>\n    <HorizontalActive>1264</HorizontalActive>\n    <HorizontalFrontPorch>26</HorizontalFrontPorch>\n    <HorizontalBackPorch>26</HorizontalBackPorch>\n    <HorizontalSyncPulse>2</HorizontalSyncPulse>\n    <HorizontalSyncSkew>0</HorizontalSyncSkew>\n    <HorizontalLeftBorder>0</HorizontalLeftBorder>\n    <HorizontalRightBorder>0</HorizontalRightBorder>\n", Local3)
                Concatenate (Local3, "    <VerticalActive>2780</VerticalActive>\n    <VerticalFrontPorch>22</VerticalFrontPorch>\n    <VerticalBackPorch>42</VerticalBackPorch>\n    <VerticalSyncPulse>2</VerticalSyncPulse>\n    <VerticalSyncSkew>0</VerticalSyncSkew>\n    <VerticalTopBorder>0</VerticalTopBorder>\n    <VerticalBottomBorder>0</VerticalBottomBorder>\n    <RefreshRate>120</RefreshRate>\n    <PixelClock>450123360</PixelClock>\n    <InvertDataPolarity>False</InvertDataPolarity>\n    <InvertVsyncPolarity>False</InvertVsyncPolarity>\n    <InvertHsyncPolarity>False</InvertHsyncPolarity>\n    <BorderColor>0x0</BorderColor>\n</Group>\n", Local4)
                Concatenate (Local4, "<Group id='Display Interface'>\n    <InterfaceType>9</InterfaceType>\n    <InterfaceColorFormat>3</InterfaceColorFormat>\n</Group>\n<Group id='MIPI DSI Interface'>\n    <DataLaneMap>0 1 2 3</DataLaneMap>\n    <DataLaneCount>4</DataLaneCount>\n</Group>\n", Local3)
                Concatenate (Local3, "<Group id='DSC Configuration'>\n    <DSCEnable>1</DSCEnable>\n    <DSCMajor>1</DSCMajor>\n    <DSCMinor>2</DSCMinor>\n    <DSCSliceHeight>20</DSCSliceHeight>\n    <DSCSliceWidth>632</DSCSliceWidth>\n    <DSCSliceCount>2</DSCSliceCount>\n    <DSCBPP>128</DSCBPP>\n    <DSCBPC>10</DSCBPC>\n</Group>\n", Local4)
                Concatenate (Local4, "<Group id='Init Sequence'>\n    <InitSeq>\n      39 FF 08 38 00\n      15 35 00\n      15 53 20\n      39 FF 08 38 06\n      15 C6 01\n      39 FF 08 38 08\n      39 ED FF FF FF F7 FF FF BF FF\n      39 EE FE EF C1 E0 00 C0 01 00\n      15 D2 05\n      15 D3 01\n      39 FF 08 38 02\n      15 F8 01\n      39 FF 08 38 20\n      15 B3 50\n      15 B5 03\n      39 FF 08 38 08\n      15 C8 62\n      39 FF 08 38 00\n      39 FF 08 38 31\n      15 A0 F3\n", Local3)
                Concatenate (Local3, "      39 FF 08 38 07\n      39 8A 01\n      39 8B 11 E0\n      39 81 00 00 00 00 00 12 00 00 AB 30 80 0A DC 04 F0 00 14 02 78 02 78 02 00 02 57 00 20 01 F8 00 08 00 0D 05 7A 04 4F 18 00 10 E0 07 10 20 00 06 0F 0F 33 0E 1C 2A 38 46 54 62 69 70 77 79 7B 7D 7E 02 02 22 00 2A 40 2A BE 3A FC 3A FA 3A F8 3B 38 3B 78 3B B6 4B B6 4B F4 4B F4 6C 34 84 74 74 00 00 00 00 00\n      39 FF 08 38 20\n      15 F2 00\n      15 F5 33\n      15 F6 B7\n      15 F7 98\n      15 F2 01\n      39 FF 08 38 22\n      39 D0 00 D6 11 10 32 14 14\n      39 D3 00 D6 11 10 32 14 14\n      39 D6 00 D6 11 10 32 14 14\n      39 D9 00 D6 11 10 32 14 14\n      39 DC 84 94 BB 00 20 C4 A1 CC 10\n      15 DD 01\n      15 DE F1\n      15 DF 80\n      39 E0 02 00 5F 21 00 3C 28 00\n", Local4)
                Concatenate (Local4, "      39 FF 08 38 1F\n      39 83 DB 7F\n      39 84 2D 7F\n      39 85 5F 79 07\n      39 FF 08 38 08\n      15 D2 05\n      15 D3 01\n      39 FF 08 38 24\n      15 92 8E\n      39 FF 08 38 23\n      15 CB 01\n      39 FF 08 38 64\n      39 80 00 00 4E 05\n      39 81 00 00 4E 05\n      39 82 00 00 4E 05\n      39 83 00 00 4E 05\n      39 84 00 00 4E 05\n      39 85 00 00 4E 05\n      39 86 00 00 CB 05\n      39 87 00 02 D7 1E\n      39 88 00 03 31 1E\n      39 89 00 03 B8 1E\n      39 8A 00 04 03 1E\n      39 8B 00 04 36 1E\n", Local3)
                Concatenate (Local3, "      39 8C 00 04 B0 1E\n      39 8D 00 04 B0 1E\n      39 8E 00 04 B0 1E\n      39 8F 00 04 B0 1E\n      39 90 00 04 B0 1E\n      39 91 00 04 B0 1E\n      39 92 00 04 B0 1E\n      39 93 00 04 B0 1E\n      39 94 00 04 B0 1E\n      39 95 00 04 B0 1E\n      39 96 00 04 B0 1E\n      39 97 00 04 B0 1E\n      39 98 00 04 B0 1E\n      39 FF 08 38 23\n      15 CB 00\n      39 FF 08 38 08\n      15 C8 62\n      39 FF 08 38 01\n      39 82 00 00 40 0A 00 11 08 04 00 0F 00 00 3E FC\n      39 83 00 00 C0 00 10 18 08 18 00 00 00 00 3E FC\n      15 94 09\n      15 98 08\n      39 FF 08 38 09\n      39 8E 08 10\n      15 B4 04\n      15 EE 40\n      39 FF 08 38 0A\n", Local4)
                Concatenate (Local4, "      39 82 08 08 00 40\n      39 83 08 18 00 C0\n      39 90 08 08 00 40\n      39 91 08 18 00 C0\n      39 9E 20 20 00 C0\n      39 9F 20 20 00 C0\n      39 FF 08 38 0B\n      39 80 00 00 00 00 00 00 00 00\n      39 82 00 00 00 00 00 00 00 00\n      39 84 00 00 00 00 00 00 00 00\n      15 86 00\n      15 87 00\n      15 88 00\n      39 89 00 00 00 00 00 00 00 00\n      39 8A 00 00 00 00 00 00 00 00\n      39 8B 00 00 00 00 00 00 00 00\n      39 81 08 08 08 08 18 18 18 18\n      39 83 08 08 08 08 18 18 18 18\n      39 85 20 20 20 20 20 20 20 20\n      15 8C 10\n      15 8D 03\n      15 8E BF\n      39 8F 33 BF BF 33 BF BF 03 BF\n", Local3)
                Concatenate (Local3, "      39 90 00 05 05 00 05 05 00 05\n      39 91 08 08 08 08 18 18 18 18\n      39 93 08 00 00 00 10\n      39 FF 08 38 0D\n      15 CF 84\n      15 D0 40\n      15 D1 00\n      15 D2 00\n      15 D3 00\n      15 D4 00\n      15 D5 17\n      15 D6 17\n      15 D7 00\n      15 D8 00\n      39 FF 08 38 02\n      15 A6 00\n      15 A7 40\n      15 A2 20\n      39 A0 07 0B 63 00 00\n      39 B0 00 00 80 00 00 00 00\n      39 B1 01 01 01 00 00 00 00 00\n      15 B6 80\n      39 FF 08 38 20\n      15 BC 32\n      15 BD 34\n      15 BE 56\n      39 FF 08 38 4F\n      15 81 02\n      15 80 01\n", Local4)
                Concatenate (Local4, "      39 FF 08 38 2D\n      15 81 02\n      15 CE 52\n      39 FF 08 38 1F\n      15 AA 04\n      39 FF 08 38 4E\n      39 D4 00 06 06 06 06 06 00 80\n      39 D1 00 00 00 00 00 00 80\n      39 FF 08 38 2D\n      15 80 00\n      15 D0 01\n      39 FF 08 38 4E\n      15 B1 04\n      39 FF 08 38 63\n      15 A0 81\n      39 FF 08 38 00\n      39 FF 08 38 49\n      39 98 08 00 8C 02\n      39 A0 04 04 04 04 04 04 04 04 04 00 04 05 04 04 03 04\n      39 A4 04 01 01 00 01 00 04 04 00 04 04 04 05 04 04 04 04\n      39 A5 04 04 04 04 03 08 06 03 04 00 04 09 05 04 03 04\n      39 A9 00 01 01 00 01 00 04 04 00 03 04 04 05 04 04 04 04\n", Local3)
                Concatenate (Local3, "      39 AA 04 04 04 04 04 06 06 04 04 00 04 05 04 04 04 04\n      39 AE 02 01 01 00 01 00 04 04 00 03 04 04 05 04 04 04 04\n      39 B0 01 01 01 01 0B 01 16 00 05 03 35 03 15 0F 05 20 10 23\n      39 B1 00 00 00 01 05 FE FE 05 01 01 69 FE 37 30 24 16 08 03\n      39 B4 03 06 06 06 06 06 14 06 05 01 24 02 13 0E 06 20 0F 22\n      39 B5 1D 13 04 FF 10 0F 0F 0C 02 03 74 3C 38 2F 26 15 0A 04\n      39 B8 04 04 02 08 02 01 18 07 05 03 34 16 13 0F 08 55 28 24\n      39 B9 1D 13 07 04 30 2B 24 05 02 01 70 3B 33 2B 1F 10 05 01\n      39 FF 08 38 49\n      15 DC 03\n      39 FF 08 38 05\n      15 95 66\n      39 FF 08 38 1E\n      15 C0 94\n      15 C1 20\n", Local4)
                Concatenate (Local4, "      39 C4 04 40\n      15 C9 40\n      39 C2 FF FF ED 61 00 62\n      39 C5 44 00 00 44 00 00 44 00 00 43 07 73 21 75 A7 00 C3 00 44 00 00 44 00 00 44 00 00 44 00 00 44 00 00 44 00 00 04 00\n      39 FF 08 38 13\n      15 D1 88\n      39 FF 08 38 17\n      15 A0 CC\n      15 AE 00\n      39 FF 08 38 24\n      15 80 04\n      15 81 40\n      39 FF 08 38 10\n      15 83 2B\n      39 FF 08 38 1F\n      15 80 08\n      39 FF 08 38 00\n      15 96 07\n      15 97 E9\n      15 98 02\n      15 99 78\n      39 FF 08 38 08\n      15 C8 62\n      39 FF 08 38 00\n", Local3)
                Concatenate (Local3, "      39 FF 03 08 38 02\n      39 88 02 C0 00\n      05 11\n      FF 78\n      39 FF 08 38 4E\n      39 D4 00 00 00 00 00 00 00 80\n      39 D1 00 00 00 00 00 00 80\n      39 FF 08 38 00\n      39 51 05 99\n      39 FF 08 38 1E\n      39 C2 FF FF E5 61 00 62\n      39 FF 08 38 00\n      05 29\n    </InitSeq>\n    <OffSeq>\n      05 28\n      FF 14\n      05 10\n      FF 78\n    </OffSeq>\n</Group>\n<Group id='Backlight Configuration'>\n    <BacklightType>2</BacklightType>\n    <BrightnessRangeLevel0>4000 400000 4000 2</BrightnessRangeLevel0>\n    <AdaptiveBrightnessFeature>0</AdaptiveBrightnessFeature>\n    <CABLEnable>False</CABLEnable>\n</Group>\n</Group>\n", Local4)
                CopyObject (ToBuffer (Local4), ROMB)
            }
            Local2 = ROMB
        }

        Local0 = ToInteger (Arg0)
        Local1 = ToInteger (Arg1)

        If (LOr (LGreaterEqual (Local0, SizeOf (Local2)), LEqual (Local1, Zero))) {
            Return (Buffer (One) { 0x00 })
        }

        If (LGreater (Local1, 0x1000)) {
            Local1 = 0x1000
        }

        If (LGreater ((Local0 + Local1), SizeOf (Local2))) {
            Local1 = (SizeOf (Local2) - Local0)
        }

        If (LEqual (Local1, Zero)) {
            Return (Buffer (One) { 0x00 })
        }

        Return (Mid (Local2, Local0, Local1))
    }

    Method (PGRT, 2, NotSerialized) { Return (Buffer (One) { 0x00 }) }
    Method (PBRT, 2, NotSerialized) { Return (Buffer (One) { 0x00 }) }

    Method (ROE1, 3, Serialized) {
        Local2 = DPCF
        Local0 = ToInteger (Arg0)
        Local1 = ToInteger (Arg1)
        If (LOr (LGreaterEqual (Local0, SizeOf (Local2)), LEqual (Local1, Zero))) {
            Return (Buffer (One) { 0x00 })
        }
        If (LGreater (Local1, 0x1000)) {
            Local1 = 0x1000
        }
        If (LGreater ((Local0 + Local1), SizeOf (Local2))) {
            Local1 = (SizeOf (Local2) - Local0)
        }
        If (LEqual (Local1, Zero)) {
            Return (Buffer (One) { 0x00 })
        }
        Return (Mid (Local2, Local0, Local1))
    }

    Method (ROE2, 3, Serialized) { Return (ROE1 (Arg0, Arg1, Arg2)) }
    Method (ROE3, 3, Serialized) { Return (ROE1 (Arg0, Arg1, Arg2)) }
    Method (ROE4, 3, Serialized) { Return (ROE1 (Arg0, Arg1, Arg2)) }
    Method (ROE5, 3, Serialized) { Return (ROE1 (Arg0, Arg1, Arg2)) }
    Method (ROE6, 3, Serialized) { Return (ROE1 (Arg0, Arg1, Arg2)) }

    Name (_DOD, Package (0x01) { 0x00024321 })

    Device (AVS0) {
        Name (_ADR, 0x00024321)
        Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }
        Name (_DEP, Package () { \_SB.MMU0, \_SB.IMM0, \_SB.VFE0 })
    }

    Method (_STA, 0, NotSerialized) { Return (0x0F) }

    Method (_DSM, 4, Serialized) {
        If (LEqual (ToBuffer (Arg0), ToUUID ("67ea40b8-8062-4448-968e-46ba873119ba"))) {
            Local0 = ToInteger (Arg2)
            If (LEqual (Local0, Zero)) {
                If (LEqual (ToInteger (Arg1), Zero)) { Return (Buffer (One) { 0x03 }) }
                Return (Buffer (One) { 0x00 })
            }
            If (LEqual (Local0, One)) {
                If (LEqual (ObjectType (Arg3), 0x04)) {
                    If (LGreater (SizeOf (Arg3), Zero)) { Notify (\_SB.GPU0, ToInteger (DerefOf (Arg3 [Zero]))) }
                }
                Return (One)
            }
        }
        Return (Buffer (One) { 0x00 })
    }

    Method (CHDV, 0, NotSerialized) {
        Return (Package (0x02) {
            One,
            Package (0x07) {
                "CHILDDEV", Zero, 0x00024321, "QCOM_AVStream_8380", Zero,
                "Qualcomm Camera AVStream Mini Driver",
                Package (0x04) { "COMPATIBLEIDS", 0x02, "VEN_QCOM&DEV__AVSTREAM", "QCOM_AVSTREAM" }
            }
        })
    }

    Method (_LID, 0, NotSerialized) { Return (One) }
}

// Disabled by default: SM8550 Windows ARM uses ADSP.ADCM.AUCD; LPAS/SWR/WCD9 conflict with AUCD on IRQs 0xBB/0x210 and GPIO 108.
// Note: Aston hardware disables wsa-macro/wsa2-macro (SWR0/SWR3) and uses I2C6 SmartPAs (TFA9874) over I2S1 (GPIO 121..124).
Device (LPAS) {
    Name (_HID, "QCOM0243")
    Name (_UID, Zero)
    Method (_STA, 0, NotSerialized) { Return (Zero) }

    Device (SWR0) {
        Name (_HID, "QCOM0244")
        Name (_UID, Zero)
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Memory32Fixed (ReadWrite, 0x06B10000, 0x00010000)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000CA }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }

    Device (SWR1) {
        Name (_HID, "QCOM0244")
        Name (_UID, One)
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Memory32Fixed (ReadWrite, 0x06AD0000, 0x00010000)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000BB }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }

        // WCD9380 RX SoundWire MIPI DisCo _ADR: Ver=2, Mfg=0x0217, Part=0x010D, Class=0, UID=0
        Device (WCD0) {
            Name (_ADR, 0x000020217010D000)
        }
    }

    Device (SWR2) {
        Name (_HID, "QCOM0244")
        Name (_UID, 0x02)
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Memory32Fixed (ReadWrite, 0x06D30000, 0x00010000)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x00000210 }
                Interrupt (ResourceConsumer, Level, ActiveHigh, SharedAndWake, ,, ) { 0x00000228 }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }

        // WCD9380 TX SoundWire MIPI DisCo _ADR: Ver=2, Mfg=0x0217, Part=0x010D, Class=0, UID=1
        Device (WCD1) {
            Name (_ADR, 0x000020217010D010)
        }
    }

    Device (SWR3) {
        Name (_HID, "QCOM0244")
        Name (_UID, 0x03)
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Memory32Fixed (ReadWrite, 0x06AB0000, 0x00010000)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000CB }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }

    Device (WCD9) {
        Name (_HID, "QCOM0245")
        Name (_UID, Zero)
        Name (_DEP, Package (One) { \_SB.GIO0 })
        Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }

        Field (\_SB.GIO0.AWCD, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Shared, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 108 }),
            WRST, 1
        }

        Method (_PS0, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                WRST = Zero
                Sleep (10)
                WRST = One
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                WRST = Zero
            }
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }
}

Device (AUDD) {
    Name (_HID, "QCOM028A")
    Name (_UID, Zero)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.ADSP, \_SB.ADSP.ADCM.AUCD, \_SB.I2C6.SPK1, \_SB.I2C6.SPK2 })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Name (_DSD, Package () {
        ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
        Package () {
            Package () { "qcom,model", "astonsnd" },
            Package () { "qcom,audio-routing", Package () { "Speaker", "SPK1 OUT", "Speaker", "SPK2 OUT" } }
        }
    })
}

// Disabled by default: without a Windows TFA9874/TFA98xx driver, speaker audio requires an external KMDF/I2C driver
// plus I2S1 pinmux (GPIO 121..124) and ADSP ACDB routing to SEC_MI2S_RX.
// PEP0.BSRC (I2C6) and PEP0.LPXC (SPK1/2 LDO15_B) are ready when enabled.
Device (I2C6) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 7)
    Name (_CCA, Zero)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_1_SE_6"))
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00A98000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000018B }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })
    Method (_STA, 0, NotSerialized) { Return (Zero) }

    Field (\_SB.GIO0.SAU1, ByteAcc, NoLock, Preserve) {
        Connection (GpioIo (Shared, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 56 }),
        TFA1, 1
    }
    Field (\_SB.GIO0.SAU2, ByteAcc, NoLock, Preserve) {
        Connection (GpioIo (Shared, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 173 }),
        TFA2, 1
    }

    Device (SPK1) {
        Name (_HID, "NXP9873")
        Name (_CID, "NXP9874")
        Name (_UID, One)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C6, \_SB.ABD })
        // Note: reset GPIO 56 is toggled in _PS0/_PS3 via SAU1 (GPIO_ACTIVE_HIGH per stock DTS).
        // If an external Windows NXP9874 driver expects reset-gpio as GpioIo #0 in _CRS, move GPIO 56 here and remove \_SB.I2C6.TFA1.
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0034, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C6", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Name (PGID, Buffer (0x0F) { "\\_SB.I2C6.SPK1" })
        Name (DBUF, Buffer (\_SB.DBFL) {})
        CreateByteField (DBUF, Zero, STAT)
        CreateByteField (DBUF, One, LEN)
        CreateByteField (DBUF, 0x02, DVAL)
        CreateField (DBUF, 0x18, 0xA0, DEID)

        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Method (_S1D, 0, NotSerialized) { Return (0x03) }
        Method (_S2D, 0, NotSerialized) { Return (0x03) }
        Method (_S3D, 0, NotSerialized) { Return (0x03) }

        Method (_PS0, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = Zero
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
            If (\_SB.GIO0.AVBL) {
                \_SB.I2C6.TFA1 = One
                Sleep (5)
                \_SB.I2C6.TFA1 = Zero
                Sleep (10)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                \_SB.I2C6.TFA1 = One
            }
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
        // Omit "is_second_channel" on SPK1 (only SPK2 has is_second_channel per DTS and tfa9872.c boolean property check)
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "nxp,tfa98xx" },
                Package () { "tfa_min_range", 5000 },
                Package () { "tfa_max_range", 8000 },
                Package () { "tfa_default_mohm", 6000 }
            }
        })
    }

    Device (SPK2) {
        Name (_HID, "NXP9873")
        Name (_CID, "NXP9874")
        Name (_UID, 0x02)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C6, \_SB.ABD })
        // Note: reset GPIO 173 is toggled in _PS0/_PS3 via SAU2 (GPIO_ACTIVE_HIGH per stock DTS).
        // If an external Windows NXP9874 driver expects reset-gpio as GpioIo #0 in _CRS, move GPIO 173 here and remove \_SB.I2C6.TFA2.
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0035, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C6", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Name (PGID, Buffer (0x0F) { "\\_SB.I2C6.SPK2" })
        Name (DBUF, Buffer (\_SB.DBFL) {})
        CreateByteField (DBUF, Zero, STAT)
        CreateByteField (DBUF, One, LEN)
        CreateByteField (DBUF, 0x02, DVAL)
        CreateField (DBUF, 0x18, 0xA0, DEID)

        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Method (_S1D, 0, NotSerialized) { Return (0x03) }
        Method (_S2D, 0, NotSerialized) { Return (0x03) }
        Method (_S3D, 0, NotSerialized) { Return (0x03) }

        Method (_PS0, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = Zero
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
            If (\_SB.GIO0.AVBL) {
                \_SB.I2C6.TFA2 = One
                Sleep (5)
                \_SB.I2C6.TFA2 = Zero
                Sleep (10)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                \_SB.I2C6.TFA2 = One
            }
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "nxp,tfa98xx" },
                Package () { "is_second_channel", One },
                Package () { "tfa_min_range", 5000 },
                Package () { "tfa_max_range", 8000 },
                Package () { "tfa_default_mohm", 6000 }
            }
        })
    }
}

Device (CAMP) {
    Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.PMIC })
    Name (_HID, "QCOM0C32")
    Name (_UID, 0x1B)
    Alias (\_SB.PSUB, _SUB)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0AC13000, 0x00001000)
            Memory32Fixed (ReadWrite, 0x0AC19000, 0x0000C000)
            Memory32Fixed (ReadWrite, 0x0AC15000, 0x00001000)
            Memory32Fixed (ReadWrite, 0x0AC16000, 0x00001000)
            // DTS qcom,cam-cpas interrupt: 0x1cb + 0x20 = 0x1EB
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001EB }
        })
    }
}

Device (CAMS) {
    Name (_DEP, Package (One) { \_SB.MPCS })
    Name (_HID, "QCOM0C26")
    Name (_UID, 0x15)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (CAMF) {
    Name (_DEP, Package (One) { \_SB.MPCS })
    Name (_HID, "QCOM0C06")
    Name (_UID, 0x1A)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (CAMI) {
    Name (_DEP, Package (One) { \_SB.MPCS })
    Name (_HID, "QCOM0C99")
    Name (_UID, 0x1C)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (CAMT) {
    Name (_DEP, Package (One) { \_SB.MPCS })
    Name (_HID, "QCOM0CCE")
    Name (_UID, 0x1D)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (Zero) }
}

Device (CAMU) {
    Name (_DEP, Package (One) { \_SB.MPCS })
    Name (_HID, "QCOM0CCF")
    Name (_UID, 0x1E)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (Zero) }
}

Device (FLSH) {
    Name (_DEP, Package (One) { \_SB.CAMP })
    Name (_HID, "QCOM0C27")
    Name (_UID, 0x19)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }
}

Device (MPCS) {
    Name (_DEP, Package (One) { \_SB.CAMP })
    Name (_HID, "QCOM0C98")
    Name (_UID, 0x18)
    Alias (\_SB.PSUB, _SUB)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0ACE4000, 0x00002000)
            Memory32Fixed (ReadWrite, 0x0ACE6000, 0x00002000)
            Memory32Fixed (ReadWrite, 0x0ACE8000, 0x00002000)
            Memory32Fixed (ReadWrite, 0x0ACEA000, 0x00002000)
            Memory32Fixed (ReadWrite, 0x0ACEC000, 0x00002000)
            Memory32Fixed (ReadWrite, 0x0ACF6000, 0x00000400)
            Memory32Fixed (ReadWrite, 0x0ACF7000, 0x00000400)
            Memory32Fixed (ReadWrite, 0x0ACF8000, 0x00000400)
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001FD }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001FE }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001FF }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001E0 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000009A }
        })
    }
}

Device (JPGE) {
    Name (_DEP, Package () { \_SB.CAMP, \_SB.MMU0 })
    Name (_HID, "QCOM0C33")
    Name (_UID, 0x17)
    Alias (\_SB.PSUB, _SUB)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0AC2A000, 0x00001000)
            Memory32Fixed (ReadWrite, 0x0AC2B000, 0x00001000)
            // DTS jpegenc0 = 0x174 + 0x20 = 0x194; jpegdma0 = 0x1db + 0x20 = 0x1FB
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000194 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001FB }
        })
    }
}

Device (VFE0) {
    Method (_DEP, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.TCMA, 0xDEADBEEF), LEqual (\_SB.TCML, 0xBEEFDEAD)),
            LOr (
                LOr (LEqual (\_SB.TCMA, Zero), LEqual (\_SB.TCML, Zero)),
                LGreaterEqual (\_SB.TCMA, 0x0000000100000000)
            )
        )) {
            Return (Package () { \_SB.MMU0, \_SB.PEP0, \_SB.PILC, \_SB.SCM0, \_SB.CAMP })
        }
        Return (Package () { \_SB.MMU0, \_SB.PEP0, \_SB.PILC, \_SB.TREE, \_SB.SCM0, \_SB.CAMP })
    }
    Name (_HID, "QCOM0C25")
    Name (_UID, 0x16)
    Alias (\_SB.PSUB, _SUB)
    // Aligned with Kalama/Aston DTS camera IRQs (rt-cdm0..4, icp, csid0..2, ife0..2, csid-lite0..1, ife-lite0..1, sfe0..1)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001E8 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000002B7 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000002DD }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000017C }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000017D }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001EF }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000279 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000027A }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000027B }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000027C }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001CF }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000002D0 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000027D }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000027E }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000198 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000199 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001D4 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x000001D1 }
        })
    }
}

Device (AONC) {
    Name (_HID, "QCOM0D06")
    Name (_UID, 0x1F)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

// Disabled by default: 0x0AC15000/16000 belong to CAMP and CCI0/1 drivers are absent.
// If enabling CCI0/1 for external sensor drivers:
//   1) Remove 0x0AC15000/0x0AC16000 from CAMP._CRS first.
//   2) Add cam_cc_cci_0/1_clk, cam_cc_titan_top_gdsc, CCI I2C pins (110..115, 208..209),
//      and sensor regulators/MCLKs (L1M..L7M, L10B, L2G, MCLK0/1/2/4; CAM3 VAF GPIO 52 is already wired via CMVA).
//   3) Note: CAM0 (SONY355A, cci-master=1) and CAM3 (SONY890A, cci-master=0) both sit at I2C 0x1A on separate CCI0 masters;
//      a single Windows SPB controller (\_SB.CCI0) cannot disambiguate 0x1A unless the CCI driver parses qcom,cci-master.
Device (CCI0) {
    Name (_HID, "QCOM0C2E")
    Name (_UID, Zero)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.CAMP })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0AC15000, 0x00001000)
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Shared, ,, ) { 0x000001CA }
        })
    }

    Device (CAM0) {
        Name (_HID, "SONY355A")
        Name (_UID, Zero)
        Name (_DEP, Package () { \_SB.PEP0, \_SB.GIO0, \_SB.MMU0, \_SB.VFE0, \_SB.CAMP, \_SB.CCI0 })
        Name (_PLD, Package (0x01) {
            ToPLD (PLD_Revision = 0x2, PLD_IgnoreColor = 0x1, PLD_UserVisible = 0x1, PLD_Panel = "BACK", PLD_VerticalPosition = "UPPER", PLD_HorizontalPosition = "LEFT", PLD_Shape = "UNKNOWN")
        })
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "qcom,csiphy-port", 3 },
                Package () { "qcom,cci-master", 1 },
                Package () { "clock-frequency", 19200000 },
                Package () { "orientation", 1 },
                Package () { "rotation", 90 }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x1A, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.CCI0", 0x00, ResourceConsumer, , Shared, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Field (\_SB.GIO0.CMI0, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 118 }),
            CRST, 1
        }
        Method (_PS0, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
                Sleep (1)
                CRST = One
                Sleep (15)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
            }
        }
        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("14EE4A71-5129-450F-A1AD-7E15462D4A1F"))) {
                Local0 = ToInteger (Arg2)
                If (LEqual (Local0, Zero)) { Return (Buffer () { 0x03 }) }
                If (LEqual (Local0, One)) {
                    Return (Package () { "MipiDataLanes", 4, "MipiClockFrequency", 360000000, "ExternalClockFrequency", 19200000 })
                }
            }
            Return (Buffer () { 0x00 })
        }
    }

    Device (CAM3) {
        Name (_HID, "SONY890A")
        Name (_UID, 3)
        Name (_DEP, Package () { \_SB.PEP0, \_SB.GIO0, \_SB.MMU0, \_SB.VFE0, \_SB.CAMP, \_SB.CCI0 })
        Name (_PLD, Package (0x01) {
            ToPLD (PLD_Revision = 0x2, PLD_IgnoreColor = 0x1, PLD_UserVisible = 0x1, PLD_Panel = "BACK", PLD_VerticalPosition = "CENTER", PLD_HorizontalPosition = "CENTER", PLD_Shape = "UNKNOWN")
        })
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "qcom,csiphy-port", 2 },
                Package () { "qcom,cci-master", 0 },
                Package () { "clock-frequency", 19200000 },
                Package () { "orientation", 1 },
                Package () { "rotation", 90 }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x1A, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.CCI0", 0x00, ResourceConsumer, , Shared, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Field (\_SB.GIO0.CMI3, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 117 }),
            CRST, 1
        }
        Field (\_SB.GIO0.CMVA, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 52 }),
            CVAF, 1
        }
        Method (_PS0, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CVAF = One
                CRST = Zero
                Sleep (1)
                CRST = One
                Sleep (15)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
                CVAF = Zero
            }
        }
        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("14EE4A71-5129-450F-A1AD-7E15462D4A1F"))) {
                Local0 = ToInteger (Arg2)
                If (LEqual (Local0, Zero)) { Return (Buffer () { 0x03 }) }
                If (LEqual (Local0, One)) {
                    Return (Package () { "MipiDataLanes", 4, "MipiClockFrequency", 600000000, "ExternalClockFrequency", 19200000 })
                }
            }
            Return (Buffer () { 0x00 })
        }
    }
}

Device (CCI1) {
    Name (_HID, "QCOM0C2E")
    Name (_UID, One)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.CAMP })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0AC16000, 0x00001000)
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Shared, ,, ) { 0x000001CB }
        })
    }

    Device (CAM1) {
        Name (_HID, "OVTI02B1")
        Name (_UID, Zero)
        Name (_DEP, Package () { \_SB.PEP0, \_SB.GIO0, \_SB.MMU0, \_SB.VFE0, \_SB.CAMP, \_SB.CCI1 })
        Name (_PLD, Package (0x01) {
            ToPLD (PLD_Revision = 0x2, PLD_IgnoreColor = 0x1, PLD_UserVisible = 0x1, PLD_Panel = "BACK", PLD_VerticalPosition = "CENTER", PLD_HorizontalPosition = "LEFT", PLD_Shape = "UNKNOWN")
        })
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "qcom,csiphy-port", 4 },
                Package () { "qcom,cci-master", 0 },
                Package () { "clock-frequency", 19200000 },
                Package () { "orientation", 1 },
                Package () { "rotation", 90 }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x3D, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.CCI1", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Field (\_SB.GIO0.CMI1, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 119 }),
            CRST, 1
        }
        Method (_PS0, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
                Sleep (1)
                CRST = One
                Sleep (12)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
            }
        }
        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("14EE4A71-5129-450F-A1AD-7E15462D4A1F"))) {
                Local0 = ToInteger (Arg2)
                If (LEqual (Local0, Zero)) { Return (Buffer () { 0x03 }) }
                If (LEqual (Local0, One)) {
                    Return (Package () { "MipiDataLanes", 1, "MipiClockFrequency", 332800000, "ExternalClockFrequency", 19200000 })
                }
            }
            Return (Buffer () { 0x00 })
        }
    }

    Device (CAM2) {
        Name (_HID, "SAMS0309")
        Name (_UID, One)
        Name (_DEP, Package () { \_SB.PEP0, \_SB.GIO0, \_SB.MMU0, \_SB.VFE0, \_SB.CAMP, \_SB.CCI1 })
        Name (_PLD, Package (0x01) {
            ToPLD (PLD_Revision = 0x2, PLD_IgnoreColor = 0x1, PLD_UserVisible = 0x1, PLD_Panel = "FRONT", PLD_VerticalPosition = "UPPER", PLD_HorizontalPosition = "CENTER", PLD_Shape = "UNKNOWN")
        })
        Name (_DSD, Package () {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "qcom,csiphy-port", 1 },
                Package () { "qcom,cci-master", 1 },
                Package () { "clock-frequency", 19200000 },
                Package () { "orientation", 0 },
                Package () { "rotation", 270 }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x10, ControllerInitiated, 1000000, AddressingMode7Bit, "\\_SB.CCI1", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
        Field (\_SB.GIO0.CMI2, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 120 }),
            CRST, 1
        }
        Method (_PS0, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
                Sleep (1)
                CRST = One
                Sleep (12)
            }
        }
        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                CRST = Zero
            }
        }
        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("14EE4A71-5129-450F-A1AD-7E15462D4A1F"))) {
                Local0 = ToInteger (Arg2)
                If (LEqual (Local0, Zero)) { Return (Buffer () { 0x03 }) }
                If (LEqual (Local0, One)) {
                    Return (Package () { "MipiDataLanes", 4, "MipiClockFrequency", 600000000, "ExternalClockFrequency", 19200000 })
                }
            }
            Return (Buffer () { 0x00 })
        }
    }
}

} // End Scope (\_SB)

Scope (\_SB.PEP0) {
    Method (G0MD, 0, NotSerialized) {
        Return (G0CC)
    }

    // LDO12_B is also pinned at >= LPM (0x04) in PEP0.CPCC (UFS0) so display F0->F1 does not reset Iris 7P out of ABYP.
    Name (G0CC, Package (0x01) {
        Package (0x04) {
            "DEVICE", 0x82, "\\_SB.GPU0",
            Package (0x0C) {
                "COMPONENT", Zero,
                Package (0x03) {
                    "FSTATE", Zero,
                    Package (0x19) {
                        "EXIT",
                        Package (0x02) { "NPARESOURCE", Package (0x03) { One, "/arc/client/rail_mmcx", 0x40 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_xo_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_xo_clk", One } },
                        Package (0x02) { "FOOTSWITCH", Package (0x03) { "disp_cc_mdss_core_gdsc", One, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_EBI1", 0x2FAF0800, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_hf_axi_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_mdp_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_pclk0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_esc0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_byte0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_byte0_intf_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_E", One, 0x00124F80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO1_E", One, 0x000D6D80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO12_B", One, 0x001B7740, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO13_B", One, 0x002DC6C0, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO11_B", One, 0x00124F80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "TLMMGPIO", Package (0x06) { 0x56, Zero, One, Zero, One, Zero } }
                    }
                },
                Package (0x02) { "FSTATE", One },
                Package (0x02) { "INIT_FSTATE", Zero },
                Package (0x02) { "PRELOAD_FSTATE", One },
                Package (0x04) {
                    "PSTATE_SET", Zero,
                    Package (0x02) { "PSTATE", Zero },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", One,
                    Package (0x0D) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_EBI1", 0x2FAF0800, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_hf_axi_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_mdp_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_pclk0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_esc0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_byte0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_byte0_intf_clk", One } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x02,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x03,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, 0x77359400 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", Zero, 0x77359400 } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x04,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, Zero } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", 0x35A4E900, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x05,
                    Package (0x02) { "PSTATE", Zero },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                }
            }
        }
    })

    // Note: G6CC/G7CC (DisplayPort) are unused on USB 2.0-only Aston (ssphy@88e8000 disabled),
    // kept to satisfy PEP0.PREL ("DM6G", "DM7G") lookups if queried by qcpep.sys.
    Method (G6MD, 0, NotSerialized) {
        Return (G6CC)
    }

    Name (G6CC, Package (0x01) {
        Package (0x04) {
            "DEVICE", 0x82, "\\_SB.GPU0",
            Package (0x0D) {
                "COMPONENT", 0x06,
                Package (0x03) {
                    "FSTATE", Zero,
                    Package (0x1D) {
                        "EXIT",
                        Package (0x02) { "NPARESOURCE", Package (0x03) { One, "/arc/client/rail_mmcx", 0x40 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_xo_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_xo_clk", One } },
                        Package (0x02) { "FOOTSWITCH", Package (0x03) { "disp_cc_mdss_core_gdsc", One, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_EBI1", 0x2FAF0800, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_hf_axi_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_pipe_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb30_prim_sleep_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_com_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_mdp_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_pixel0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_intf_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_E", One, 0x00124F80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO15_B", One, 0x001B7740, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_F", One, 0x000DEA80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO1_E", One, 0x000D6D80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO5_B", One, 0x002F5D00, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } }
                    }
                },
                Package (0x02) { "FSTATE", One },
                Package (0x02) { "INIT_FSTATE", Zero },
                Package (0x02) { "PRELOAD_FSTATE", One },
                Package (0x04) {
                    "PSTATE_SET", Zero,
                    Package (0x02) { "PSTATE", Zero },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", One,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x02,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, 0x77359400 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", Zero, 0x77359400 } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x03,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, Zero } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", 0x35A4E900, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x04,
                    Package (0x06) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_pixel0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_intf_clk", One } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x05,
                    Package (0x03) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_usb_router_link_intf_clk", 0x02 } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x06,
                    Package (0x07) {
                        "PSTATE", Zero,
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO1_E", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_E", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_F", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO5_B", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "FOOTSWITCH", Package (0x03) { "gcc_usb3_phy_gdsc", 0x02, One } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                }
            }
        }
    })

    Method (G7MD, 0, NotSerialized) {
        Return (G7CC)
    }

    Name (G7CC, Package (0x01) {
        Package (0x04) {
            "DEVICE", 0x82, "\\_SB.GPU0",
            Package (0x0D) {
                "COMPONENT", 0x07,
                Package (0x03) {
                    "FSTATE", Zero,
                    Package (0x1D) {
                        "EXIT",
                        Package (0x02) { "NPARESOURCE", Package (0x03) { One, "/arc/client/rail_mmcx", 0x40 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_xo_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_xo_clk", One } },
                        Package (0x02) { "FOOTSWITCH", Package (0x03) { "disp_cc_mdss_core_gdsc", One, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_EBI1", 0x2FAF0800, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_disp_hf_axi_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_pipe_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb30_prim_sleep_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_usb3_prim_phy_com_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_rscc_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_vsync_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_mdp_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_pixel1_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_intf_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_E", One, 0x00124F80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO15_B", One, 0x001B7740, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_F", One, 0x000DEA80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO1_E", One, 0x000D6D80, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO5_B", One, 0x002F5D00, One, 0x07, Zero, "HLOS_DRV", "REQUIRED" } }
                    }
                },
                Package (0x02) { "FSTATE", One },
                Package (0x02) { "INIT_FSTATE", Zero },
                Package (0x02) { "PRELOAD_FSTATE", One },
                Package (0x04) {
                    "PSTATE_SET", Zero,
                    Package (0x02) { "PSTATE", Zero },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", One,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x04) { "disp_cc_mdss_mdp_clk", 0x03, 0x165A0BC0, One } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_DISPLAY_CFG", 0x023C3460, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x02,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, 0x77359400 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", Zero, 0x77359400 } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x03,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MDP", "ICBID_SLAVE_MNOC_HF_MEM_NOC", Zero, Zero } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_MNOC_HF_MEM_NOC", "ICBID_SLAVE_EBI1", 0x35A4E900, Zero } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x04,
                    Package (0x06) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_pixel1_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_link_intf_clk", One } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x05,
                    Package (0x03) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x02) { "disp_cc_mdss_dptx0_usb_router_link_intf_clk", 0x02 } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x06,
                    Package (0x07) {
                        "PSTATE", Zero,
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO1_E", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_E", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO3_F", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x08) { "PPP_RESOURCE_ID_LDO5_B", One, Zero, Zero, Zero, Zero, "HLOS_DRV", "REQUIRED" } },
                        Package (0x02) { "FOOTSWITCH", Package (0x03) { "gcc_usb3_phy_gdsc", 0x02, One } }
                    },
                    Package (0x02) { "PRELOAD_PSTATE", Zero }
                }
            }
        }
    })
}