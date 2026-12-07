Scope (\_SB) {

Device (SPMI) {
    Name (_HID, "QCOM0C0B")
    Alias (\_SB.PSUB, _SUB)
    Name (_CID, "PNP0CA2")
    Name (_UID, One)
    Name (_CCA, Zero)

    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () { Memory32Fixed (ReadWrite, 0x0C400000, 0x00500000) })
    }

    Method (CONF, 0, NotSerialized) {
        Return (Buffer (0x34) {
            0x00, 0x01, 0x01, 0x02, 0x80, 0x00, 0x02, 0x80, 0x07, 0x04, 0x08, 0x0A, 0x02, 0xFF, 0x18, 0x01,
            0x00, 0x02, 0x0C, 0x40, 0x00, 0x00, 0x00, 0x50, 0x00, 0x00, 0x00, 0x01, 0x01, 0x00, 0x00, 0x00,
            0x00, 0x00, 0x03, 0x00, 0x00, 0x0A, 0x00, 0xFF, 0x08, 0x01, 0x00, 0x02, 0x0C, 0x40, 0x00, 0x00,
            0x00, 0x50, 0x00, 0x00
        })
    }
}

Device (PMIC) {
    Name (_DEP, Package (One) { \_SB.SPMI })
    Name (_HID, "QCOM0C2B")
    Name (_CID, "PNP0CA3")
    Alias (\_SB.PSUB, _SUB)
    // Aston SPMI0 PMIC map per stock DTS: SID 0..7, 0x0A (PMR735D@a), 0x0B (PMR735D@b), 0x0C (PM8010@c), 0x0D (PM8010@d)
    Method (PMCF, 0, NotSerialized) {
        Return (Package (0x0F) {
            0x0E,
            Package (0x02) { Zero, 0x10 },
            Package (0x02) { One,  0x10 },
            Package (0x02) { 0x02, 0x10 },
            Package (0x02) { 0x03, 0x10 },
            Package (0x02) { 0x04, 0x10 },
            Package (0x02) { 0x05, 0x10 },
            Package (0x02) { 0x06, 0x10 },
            Package (0x02) { 0x07, 0x10 },
            Package (0x02) { 0x10, 0x10 },
            Package (0x02) { 0x10, 0x10 },
            Package (0x02) { 0x0A, 0x10 },
            Package (0x02) { 0x0B, 0x10 },
            Package (0x02) { 0x0C, 0x16 },
            Package (0x02) { 0x0D, 0x16 }
        })
    }
}

Device (PM01) {
    Name (_HID, "QCOM0C2D")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, One)
    Name (_DEP, Package (One) { \_SB.PMIC })
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x00000201 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x00000203 }
        })
    }
    Method (_DSM, 4, Serialized) {
        If (LEqual (ToBuffer (Arg0), ToUUID ("4f248f40-d5e2-499f-834c-27758ea1cd3f"))) {
            Local0 = ToInteger (Arg2)
            If (LEqual (Local0, Zero)) {
                Return (Buffer (One) { 0x03 })
            } ElseIf (LEqual (Local0, One)) {
                Return (Package (0x02) { 0x07, 0x06 })
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}

Device (ABD) {
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_HID, "QCOM0427")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    OperationRegion (ROP1, GenericSerialBus, Zero, 0x0100)
    Name (AVBL, Zero)
    Method (_REG, 2, NotSerialized) {
        If (LEqual (Arg0, 0x09)) { AVBL = Arg1 }
    }
}

Device (PEP0) {
    Name (_HID, "QCOM0C17")
    Method (THTZ, 4, NotSerialized) {
        Return (0xFFFF)
    }

    Name (_DEP, Package (One) { \_SB.IPCC })

    Method (_SUB, 0, NotSerialized) {
        If (LEqual (\_SB.PSUB, "CDP08550")) { Return ("CDP08550") }
        ElseIf (LEqual (\_SB.PSUB, "MTP08550")) { Return ("MTP08550") }
        ElseIf (LEqual (\_SB.PSUB, "QRD08550")) { Return ("QRD08550") }
        ElseIf (LEqual (\_SB.PSUB, "HDK08550")) { Return ("HDK08550") }
        ElseIf (LEqual (\_SB.PSUB, "ATP08550")) { Return ("ATP08550") }
        Return (\_SB.PSUB)
    }

    Name (SUBI, Package (0x04) {
        Package (0x03) { "adsp",  One,  0x02 },
        Package (0x03) { "cdsp",  One,  0x03 },
        Package (0x03) { "spss",  Zero, 0x04 },
        Package (0x03) { "modem", One,  0x05 }
    })

    Method (_DSM, 4, Serialized) {
        If (LEqual (ToBuffer (Arg0), ToUUID ("8d5ca34c-ae83-4a2a-9dd1-a74ffead548b"))) {
            Local0 = ToInteger (Arg2)
            If (LEqual (Local0, Zero)) {
                If (LEqual (ToInteger (Arg1), Zero)) {
                    Return (0x7E)
                }
                Return (Zero)
            } ElseIf (LEqual (Local0, One)) {
                Return (SUBI)
            } ElseIf (LEqual (Local0, 0x02)) {
                If (CondRefOf (\_SB.ADSP)) {
                    If (CondRefOf (\_SB.ADSP._STA)) { Return (\_SB.ADSP._STA ()) }
                    Return (0x0F)
                }
                Return (Zero)
            } ElseIf (LEqual (Local0, 0x03)) {
                If (CondRefOf (\_SB.NSP0)) {
                    If (CondRefOf (\_SB.NSP0._STA)) { Return (\_SB.NSP0._STA ()) }
                    Return (0x0F)
                }
                Return (Zero)
            } ElseIf (LEqual (Local0, 0x04)) {
                If (CondRefOf (\_SB.SPSS)) {
                    If (CondRefOf (\_SB.SPSS._STA)) { Return (\_SB.SPSS._STA ()) }
                    Return (0x0F)
                }
                Return (Zero)
            } ElseIf (LEqual (Local0, 0x05)) {
                If (CondRefOf (\_SB.AMSS)) {
                    If (CondRefOf (\_SB.AMSS._STA)) { Return (\_SB.AMSS._STA ()) }
                    Return (0x0F)
                }
                Return (Zero)
            } ElseIf (LEqual (Local0, 0x06)) {
                \_SB.PEPI = One
                Return (\_SB.PEPI)
            }
        }
        Return (Zero)
    }

    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x0000021A }
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x000002A0 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x0000021B }
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x000002A1 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x0000021C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, ExclusiveAndWake, ,, ) { 0x000002A2 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000025 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000265 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000071 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000042 }
        })
    }

    Field (\_SB.ABD.ROP1, BufferAcc, NoLock, Preserve) {
        Connection (I2cSerialBusV2 (0x0001, ControllerInitiated, 0x00000000, AddressingMode7Bit, "\\_SB.ABD", 0x00, ResourceConsumer, , Exclusive, )),
        AccessAs (BufferAcc, AttribRawBytes (0x1A)),
        FLD0, 168,
        FLD1, 40
    }

    Method (GEPT, 0, NotSerialized) {
        Return (One)
    }

    Name (ROST, Zero)

    Method (NPUR, 1, NotSerialized) {
        \_SB.AGR0._PUR [One] = Arg0
        Notify (\_SB.AGR0, 0x80)
    }

    // Aligned with Aston stock DTS smem_region@81d00000 (0x00200000);
    // UEFI memory map must preserve all DTS no-map reserved-memory regions from Windows SystemMemory.
    Name (INTP, Package (0x18) {
        0x02, One, 0x03, One, 0x06, 0x17911008, One, Zero,
        0x81D00000, 0x00200000, Zero, Zero, 0x0C300000, 0x1000, Zero, Zero,
        0x01FD4000, 0x08, Zero, Zero, 0x17C0000C, Zero, Zero, Zero
    })

    Method (INTR, 0, NotSerialized) {
        Return (INTP)
    }

    Method (STND, 0, NotSerialized) {
        Return (STNX)
    }

    Name (STNX, Package (0x0B) {
        "DMPO", "DMSB", "DMPA", "DMPB", "DMDS", "DMPL", "DMPR", "DMPS", "XMPL", "DMEP", "DMRS"
    })

    Name (CTPN, Package (0x02) { "CORE_TOPOLOGY", 0x08 })
    Method (CTPM, 0, NotSerialized) {
        Return (CTPN)
    }

    Name (DCVS, Zero)
    Method (PGDS, 0, NotSerialized) {
        Return (DCVS)
    }

    // Removed non-existent LDO2_C (Aston DTS only has ldoc1 and ldoc3)
    Name (PPPP, Package (0x35) {
        Package (0x01) { "PPP_RESOURCE_ID_SMPS4_E" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS5_E" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS4_F" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS1_G" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS2_G" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS3_G" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS4_G" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS5_G" },
        Package (0x01) { "PPP_RESOURCE_ID_SMPS6_G" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO2_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO4_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO5_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO6_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO7_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO8_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO9_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO10_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO11_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO12_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO13_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO14_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO15_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO16_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO17_B" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_C" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO3_C" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_D" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_E" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO2_E" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO3_E" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_F" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO2_F" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO3_F" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_G" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO2_G" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO3_G" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO1_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO2_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO3_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO4_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO5_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO6_M" },
        Package (0x01) { "PPP_RESOURCE_ID_LDO7_M" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK1_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK2_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK3_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK4_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK6_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK7_A" },
        Package (0x01) { "PPP_RESOURCE_ID_CLK8_A" },
        Package (0x01) { "PPP_RESOURCE_ID_BUCK_BOOST1_B" },
        Package (0x01) { "PPP_RESOURCE_ID_BUCK_BOOST2_B" }
    })

    Method (PPPM, 0, NotSerialized) {
        Return (PPPP)
    }

    Name (PRRP, Package (0x00){})
    Method (PPRR, 0, NotSerialized) {
        Return (PRRP)
    }

    Name (FPDP, Zero)
    Method (FPMD, 0, NotSerialized) {
        Return (FPDP)
    }

    Name (PREX, Package (0x03) { "DM0G", "DM6G", "DM7G" })
    Method (PREL, 0, NotSerialized) {
        Return (PREX)
    }

    Method (PEPH, 0, NotSerialized) {
        Return (Package (0x01) { "ACPI\\VEN_QCOM&DEV_0C17" })
    }

    Name (OPCC, Package (0x00){})
    Method (OPMD, 0, NotSerialized) {
        Return (OPCC)
    }
}

Device (PMAP) {
    Name (_HID, "QCOM0C2C")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x03) { \_SB.PMIC, \_SB.ABD, \_SB.SCM0 })
    Method (GEPT, 0, NotSerialized) {
        Return (0x02)
    }
    Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }
}

Device (PRTC) {
    Name (_HID, "ACPI000E")
    Name (_DEP, Package (0x02) { \_SB.PMAP, \_SB.ABD })
    Method (_GCP, 0, NotSerialized) { Return (0x04) }

    Field (\_SB.ABD.ROP1, BufferAcc, NoLock, Preserve) {
        Connection (I2cSerialBusV2 (0x0002, ControllerInitiated, 0x00000000, AddressingMode7Bit, "\\_SB.ABD", 0x00, ResourceConsumer, , Exclusive, )),
        AccessAs (BufferAcc, AttribRawBytes (0x18)),
        FLD0, 192
    }

    Name (GRTB, Buffer (0x1A){})
    CreateByteField (GRTB, Zero, GSTA)
    CreateField (GRTB, 0x10, 0x80, GTME)

    // Matches FLD0 BufferAcc exchange length: 2-byte header + 24-byte payload = 0x1A
    Name (SRTB, Buffer (0x1A){})
    CreateByteField (SRTB, Zero, SSTA)
    CreateField (SRTB, 0x10, 0x80, STME)
    CreateField (SRTB, 0x90, 0x20, SACT)
    CreateField (SRTB, 0xB0, 0x20, SACW)

    Method (_GRT, 0, Serialized) {
        If (\_SB.ABD.AVBL) {
            GSTA = 0xFF
            GRTB = FLD0
            If (LEqual (GSTA, Zero)) {
                Return (GTME)
            }
        }
        Return (Buffer (0x10){})
    }

    Method (_SRT, 1, Serialized) {
        If (LEqual (\_SB.ABD.AVBL, Zero)) { Return (One) }
        SSTA = 0xFF
        SACT = Zero
        STME = Arg0
        SACW = Zero
        SRTB = FLD0 = SRTB
        If (LNotEqual (SSTA, Zero)) { Return (One) }
        Return (Zero)
    }
}

// Disabled to avoid dual-battery conflict with \_SB.I2C8.BAT0 (TI BQ28Z610 on Aston).
// Re-enable (Return (0x0F)) only if ADSP PMIC-GLINK reports valid battery telemetry on Aston and BAT0 is disabled.
Device (PMBM) {
    Name (_HID, "QCOM0C2A")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (One) { \_SB.PMGK })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }
}

Device (BCL1) {
    Name (_HID, "QCOM0C77")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x02) { \_SB.PMIC, \_SB.PM01 })
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            GpioInt (Edge, ActiveLow, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x00C8 }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x00C9 }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x00CA }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x00CB }
            GpioInt (Edge, ActiveLow, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0250 }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0251 }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0252 }
            GpioInt (Edge, ActiveHigh, Shared, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0253 }
        })
    }
    Method (BCLQ, 0, NotSerialized) {
        Return (Package (0x08) {
            "PM2_BCLBIG_LVL0",
            "PM2_BCLBIG_LVL1",
            "PM2_BCLBIG_LVL2",
            "PM2_BCLBIG_BAN",
            "PM22_BCLBIG_LVL0",
            "PM22_BCLBIG_LVL1",
            "PM22_BCLBIG_LVL2",
            "PM22_BCLBIG_BAN"
        })
    }
}

Device (ADC1) {
    Name (_DEP, Package (0x03) { \_SB.SPMI, \_SB.PMIC, \_SB.PM01 })
    Name (_HID, "QCOM0C11")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Name (INTB, ResourceTemplate () {
        GpioInt (Edge, ActiveHigh, ExclusiveAndWake, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , RawDataBuffer (0x01) { 0x02 }) { 0x009F }
        GpioInt (Edge, ActiveHigh, ExclusiveAndWake, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , RawDataBuffer (0x01) { 0x02 }) { 0x00A0 }
    })
    Name (NAM, Buffer (0x0A) { "\\_SB.SPMI" })
    Name (VUSR, Buffer (0x0C) {
        0x8E, 0x13, 0x00, 0x01, 0x00, 0xC1, 0x02, 0x00,
        0x90, 0x01, 0x00, 0x00
    })
    Name (VBTM, Buffer (0x0C) {
        0x8E, 0x13, 0x00, 0x01, 0x00, 0xC1, 0x02, 0x00,
        0x91, 0x01, 0x00, 0x00
    })
    Method (_CRS, 0, Serialized) {
        Concatenate (VUSR, NAM, Local1)
        Concatenate (VBTM, NAM, Local2)
        Concatenate (Local1, Local2, Local3)
        Concatenate (Local3, INTB, Local0)
        Return (Local0)
    }
}

Device (AGR0) {
    Name (_HID, "ACPI000C")
    Name (_PUR, Package (0x02) { One, Zero })
    Method (_OST, 3, NotSerialized) {
        \_SB.PEP0.ROST = Arg2
    }
}

Device (SYSM) {
    Name (_HID, "ACPI0010")
    Name (_UID, 0x03)
    Method (_LPI, 0, NotSerialized) {
        If (\_SB.PEPI) {
            Return (Package (0x06) {
                Zero,
                0x02000000,
                0x03,
                Package (0x0A) {
                    0x1D4C, 0x01F4, One, Zero, Zero, Zero, 0x0100,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "platform.SS1"
                },
                Package (0x0A) {
                    0x1F40, 0x0BB8, One, Zero, Zero, Zero, 0x0200,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "platform.SS2"
                },
                Package (0x0A) {
                    0x2328, 0x1388, One, 0x20, Zero, Zero, 0xC300,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "platform.DRIPS"
                }
            })
        }
        Return (Package (0x04) {
            Zero,
            0x02000000,
            One,
            Package (0x0A) {
                Zero, Zero, Zero, Zero, Zero, Zero, 0x0100,
                ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                "platform.SS1"
            }
        })
    }

    Device (CLS0) {
        Name (_HID, "ACPI0010")
        Name (_UID, Zero)
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
        Method (_LPI, 0, NotSerialized) {
            If (\_SB.PEPI) {
                Return (Package (0x05) {
                    Zero,
                    0x01000000,
                    0x02,
                    Package (0x0A) {
                        0x09C4, 0x01F4, One, Zero, Zero, Zero, 0x40,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster0.CL4"
                    },
                    Package (0x0A) {
                        0x1B58, 0x0FA0, One, Zero, Zero, 0x03, 0x50,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster0.CL5"
                    }
                })
            }
            Return (Package (0x04) {
                Zero,
                0x01000000,
                One,
                Package (0x0A) {
                    Zero, Zero, Zero, Zero, Zero, Zero, 0x40,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "Cluster0.CL4"
                }
            })
        }

        Device (CPU0) {
            Name (_HID, "ACPI0007")
            Name (_UID, Zero)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1A2C, 0x02EE, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }

        Device (CPU1) {
            Name (_HID, "ACPI0007")
            Name (_UID, One)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1A2C, 0x02EE, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }

        Device (CPU2) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x02)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1A2C, 0x02EE, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }
    }

    Device (CLS1) {
        Name (_HID, "ACPI0010")
        Name (_UID, One)
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
        Method (_LPI, 0, NotSerialized) {
            If (\_SB.PEPI) {
                Return (Package (0x05) {
                    Zero,
                    0x01000000,
                    0x02,
                    Package (0x0A) {
                        0x09C4, 0x01F4, One, Zero, Zero, Zero, 0x40,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster1.CL4"
                    },
                    Package (0x0A) {
                        0x1B58, 0x0FA0, One, Zero, Zero, 0x03, 0x50,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster1.CL5"
                    }
                })
            }
            Return (Package (0x04) {
                Zero,
                0x01000000,
                One,
                Package (0x0A) {
                    Zero, Zero, Zero, Zero, Zero, Zero, 0x40,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "Cluster1.CL4"
                }
            })
        }

        Device (CPU0) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x03)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1FC8, 0x0514, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }

        Device (CPU1) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x04)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1FC8, 0x0514, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }

        Device (CPU2) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x05)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1FC8, 0x0514, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }

        Device (CPU3) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x06)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1FC8, 0x0514, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }
    }

    Device (CLS2) {
        Name (_HID, "ACPI0010")
        Name (_UID, 0x02)
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
        Method (_LPI, 0, NotSerialized) {
            If (\_SB.PEPI) {
                Return (Package (0x05) {
                    Zero,
                    0x01000000,
                    0x02,
                    Package (0x0A) {
                        0x09C4, 0x01F4, One, Zero, Zero, Zero, 0x40,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster2.CL4"
                    },
                    Package (0x0A) {
                        0x1B58, 0x0FA0, One, Zero, Zero, 0x03, 0x50,
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                        "Cluster2.CL5"
                    }
                })
            }
            Return (Package (0x04) {
                Zero,
                0x01000000,
                One,
                Package (0x0A) {
                    Zero, Zero, Zero, Zero, Zero, Zero, 0x40,
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "Cluster2.CL4"
                }
            })
        }

        Device (CPU0) {
            Name (_HID, "ACPI0007")
            Name (_UID, 0x07)
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_LPI, Package (0x05) {
                Zero, Zero, 0x02,
                Package (0x0A) {
                    Zero, Zero, One, Zero, Zero, Zero,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C1"
                },
                Package (0x0A) {
                    0x1D38, 0x0546, One, Zero, Zero, 0x02,
                    ResourceTemplate () { Register (FFixedHW, 0x20, 0x00, 0x00000000FFFFFFFF, 0x03, ) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    ResourceTemplate () { Register (SystemMemory, 0x00, 0x00, 0x0000000000000000, ,) },
                    "NCC.C4"
                }
            })
        }
    }
}

}