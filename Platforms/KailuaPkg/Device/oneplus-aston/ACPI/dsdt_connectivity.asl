Scope (\_SB) {

Device (PMGK) {
    Name (_HID, "QCOM0C8E")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x02) { \_SB.GLNK, \_SB.ABD })
    Name (LKUP, Zero)
    Mutex (UMTX, 0)

    Method (_STA, 0, NotSerialized) { Return (0x0B) }

    Method (GEPT, 0, NotSerialized) {
        Return (0x03)
    }

    Name (UBUF, Buffer (0x32){})
    CreateField (UBUF, Zero, 0x08, BSTA)
    CreateField (UBUF, 0x08, 0x08, BSIZ)
    CreateField (UBUF, 0x10, 0x10, BVER)
    CreateField (UBUF, 0x30, 0x20, BCCI)
    CreateField (UBUF, 0x50, 0x40, BCTL)
    CreateField (UBUF, 0x90, 0x80, BMGI)
    CreateField (UBUF, 0x0110, 0x80, BMGO)

    Method (USBN, 1, Serialized) {
        Local0 = One
        If (LAnd (\_SB.ABD.AVBL, LAnd (LAnd (LNotEqual (\_SB.UCSI.UCBA, 0xCAFEBEEF), LNotEqual (\_SB.UCSI.UCBA, Zero)), LLess (\_SB.UCSI.UCBA, 0x0000000100000000)))) {
            BSTA = 0xFF
            UBUF = UCSI
            If (LEqual (BSTA, Zero)) {
                If (LEqual (Acquire (\_SB.PMGK.UMTX, 0x03E8), Zero)) {
                    \_SB.UCSI.VERS = BVER
                    \_SB.UCSI.CCI  = BCCI
                    \_SB.UCSI.MSGI = BMGI
                    Local0 = Zero
                    Release (UMTX)
                }
            }
        }
        If (LEqual (Local0, Zero)) {
            Notify (\_SB.UCSI, Arg0)
        }
        Notify (\_SB.I2C8.BAT0, 0x80)
        Notify (\_SB.ADP1, 0x80)
        Return (Zero)
    }

    Name (PBUF, Buffer (0x10){})
    CreateField (PBUF, Zero, 0x08, BPID)
    CreateField (PBUF, 0x08, 0x08, BORI)
    CreateField (PBUF, 0x10, 0x08, BMUX)
    CreateField (PBUF, 0x20, 0x10, BVID)
    CreateField (PBUF, 0x30, 0x10, BSID)
    CreateField (PBUF, 0x40, 0x08, BSSD)

    Method (UPAN, 1, Serialized) {
        PBUF = Arg0
        \_SB.UCS0.EINF = 0x03
        Local0 = BPID
        If (LEqual (Local0, Zero)) {
            \_SB.UCS0.EUPD |= One
            \_SB.UCS0.ECC0 = BORI
            \_SB.UCS0.EMX0 = BMUX
            \_SB.UCS0.EVI0 = BVID
            \_SB.UCS0.ESI0 = BSID
            \_SB.UCS0.ESV0 = BSSD
            \_SB.UCS0.USBR ()
        } ElseIf (LEqual (Local0, One)) {
            \_SB.UCS0.EUPD |= 0x02
            \_SB.UCS0.ECC1 = BORI
            \_SB.UCS0.EMX1 = BMUX
            \_SB.UCS0.EVI1 = BVID
            \_SB.UCS0.ESI1 = BSID
            \_SB.UCS0.ESV1 = BSSD
            \_SB.UCS0.USBR ()
        } ElseIf (LEqual (Local0, 0x02)) {
            \_SB.UCS0.EUPD |= 0x04
            \_SB.UCS0.ECC2 = BORI
            \_SB.UCS0.EMX2 = BMUX
            \_SB.UCS0.EVI2 = BVID
            \_SB.UCS0.ESI2 = BSID
            \_SB.UCS0.ESV2 = BSSD
            \_SB.UCS0.USBR ()
        }
        Return (Zero)
    }

    Method (_CRS, 0, NotSerialized) { Return (Buffer (0x02) { 0x79, 0x00 }) }

    Method (LKST, 1, NotSerialized) {
        LKUP = Arg0
        If (LAnd (LAnd (LNotEqual (\_SB.UCSI.UCBA, 0xCAFEBEEF), LNotEqual (\_SB.UCSI.UCBA, Zero)), LLess (\_SB.UCSI.UCBA, 0x0000000100000000))) {
            Notify (\_SB.UCSI, Zero)
        }
        Return (Zero)
    }

    Name (OBUF, Buffer (0x42){})
    CreateField (OBUF, Zero, 0x08, OSTA)
    CreateField (OBUF, 0x10, 0x08, OCMD)
    CreateField (OBUF, 0x18, 0x08, OSIZ)
    CreateField (OBUF, 0x20, 0x08, ODA1)
    CreateField (OBUF, 0x28, 0x08, ODA2)
    CreateField (OBUF, 0x30, 0x08, ODA3)

    Name (OSBF, Buffer (0x42){})
    CreateWordField (OSBF, Zero, OSHD)
    CreateByteField (OSBF, 0x02, SCMD)
    CreateByteField (OSBF, 0x03, SSIZ)
    CreateByteField (OSBF, 0x04, SDA1)
    CreateByteField (OSBF, 0x05, SDA2)

    Method (OEMN, 1, Serialized) {
        \_SB.ONOT = Arg0
        If (\_SB.ABD.AVBL) {
            OSHD = Zero
            SCMD = 0xFF
            SSIZ = 0x02
            SDA1 = Zero
            SDA2 = 0x03
            OSTA = 0xFF
            GOEM = OSBF
            OBUF = GOEM
        }
        Return (Zero)
    }

    Field (\_SB.ABD.ROP1, BufferAcc, NoLock, Preserve) {
        Connection (I2cSerialBusV2 (0x0003, ControllerInitiated, 0x00000000, AddressingMode7Bit, "\\_SB.ABD", 0x00, ResourceConsumer, , Exclusive, )),
        AccessAs (BufferAcc, AttribRawBytes (0x30)),
        UCSI, 384
    }

    Field (\_SB.ABD.ROP1, BufferAcc, NoLock, Preserve) {
        Connection (I2cSerialBusV2 (0x0004, ControllerInitiated, 0x00000000, AddressingMode7Bit, "\\_SB.ABD", 0x00, ResourceConsumer, , Exclusive, )),
        AccessAs (BufferAcc, AttribRawBytes (0x40)),
        GOEM, 512
    }
}

// Placeholder container matching DSDT_MTP.dsl external UCS0 references (disabled in PnP;
// USBR is a no-op stub because Aston Type-C is USB 2.0-only with ssphy@88e8000 disabled)
Device (UCS0) {
    Name (_HID, EisaId ("PNP0A05"))
    Name (_UID, "USB Mux Container")
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Name (EINF, Zero) Name (EUPD, Zero)
    Name (ECC0, Zero) Name (EMX0, Zero) Name (EVI0, Zero) Name (ESI0, Zero) Name (ESV0, Zero)
    Name (ECC1, Zero) Name (EMX1, Zero) Name (EVI1, Zero) Name (ESI1, Zero) Name (ESV1, Zero)
    Name (ECC2, Zero) Name (EMX2, Zero) Name (EVI2, Zero) Name (ESI2, Zero) Name (ESV2, Zero)
    Method (USBR, 0, NotSerialized) {}
}

Device (UCSI) {
    Name (_HID, EisaId ("PNP0CA0"))
    Name (_UID, Zero)
    Name (_DEP, Package (One) { \_SB.PMGK })
    Name (_PLD, Package (0x01) {
        ToPLD (
            PLD_Revision           = 0x2,
            PLD_IgnoreColor        = 0x1,
            PLD_Width              = 0x0,
            PLD_Height             = 0x0,
            PLD_UserVisible        = 0x1,
            PLD_Dock               = 0x0,
            PLD_Lid                = 0x0,
            PLD_Panel              = "BOTTOM",
            PLD_VerticalPosition   = "CENTER",
            PLD_HorizontalPosition = "CENTER",
            PLD_Shape              = "HORIZONTALRECTANGLE",
            PLD_VerticalOffset     = 0xFFFF,
            PLD_HorizontalOffset   = 0xFFFF)
    })

    // Patched by UEFI with a 48-byte reserved SystemMemory buffer (<4GB) for UcmUcsiAcpiClient.sys
    Name (UCBA, 0xCAFEBEEF)

    OperationRegion (UCSM, SystemMemory, UCBA, 0x30)
    Field (UCSM, ByteAcc, NoLock, Preserve) {
        VERS, 16,
        Offset (0x04),
        CCI,  32,
        CTL,  64,
        MSGI, 128,
        MSGO, 128
    }

    Name (RBUF, ResourceTemplate () {
        Memory32Fixed (ReadWrite, 0x00000000, 0x00000030, MEM0)
    })

    Name (TBUF, Buffer (0x32){})
    CreateField (TBUF, Zero,   0x08, TSTA)
    CreateField (TBUF, 0x08,   0x08, TSIZ)
    CreateField (TBUF, 0x10,   0x10, TVER)
    CreateField (TBUF, 0x30,   0x20, TCCI)
    CreateField (TBUF, 0x50,   0x40, TCTL)
    CreateField (TBUF, 0x90,   0x80, TMGI)
    CreateField (TBUF, 0x0110, 0x80, TMGO)

    Method (_CRS, 0, Serialized) {
        If (LOr (LOr (LEqual (UCBA, 0xCAFEBEEF), LEqual (UCBA, Zero)), LGreaterEqual (UCBA, 0x0000000100000000))) {
            Return (Buffer (0x02) { 0x79, 0x00 })
        }
        CreateDWordField (RBUF, \_SB.UCSI.MEM0._BAS, UADR)
        UADR = UCBA
        Return (RBUF)
    }

    Method (_STA, 0, NotSerialized) {
        If (LOr (LOr (LEqual (UCBA, 0xCAFEBEEF), LEqual (UCBA, Zero)), LGreaterEqual (UCBA, 0x0000000100000000))) { Return (Zero) }
        Return (0x0F)
    }

    Method (_DSM, 4, Serialized) {
        If (LEqual (ToBuffer (Arg0), ToUUID ("6f8398c2-7ca4-11e4-ad36-631042b5008f"))) {
            Switch (ToInteger (Arg2)) {
                Case (Zero) { Return (Buffer (One) { 0x07 }) }
                Case (One) {
                    If (LAnd (\_SB.ABD.AVBL, LAnd (LAnd (LNotEqual (UCBA, 0xCAFEBEEF), LNotEqual (UCBA, Zero)), LLess (UCBA, 0x0000000100000000)))) {
                        If (LEqual (Acquire (\_SB.PMGK.UMTX, 0x03E8), Zero)) {
                            TSTA = Zero
                            TSIZ = 0x30
                            TVER = VERS
                            TCCI = CCI
                            TCTL = CTL
                            TMGI = MSGI
                            TMGO = MSGO
                            Release (\_SB.PMGK.UMTX)
                            \_SB.PMGK.UCSI = TBUF
                        }
                    }
                    Return (Zero)
                }
                Case (0x02) {
                    If (LAnd (\_SB.ABD.AVBL, LAnd (LAnd (LNotEqual (UCBA, 0xCAFEBEEF), LNotEqual (UCBA, Zero)), LLess (UCBA, 0x0000000100000000)))) {
                        TSTA = 0xFF
                        TBUF = \_SB.PMGK.UCSI
                        If (LEqual (TSTA, Zero)) {
                            If (LEqual (Acquire (\_SB.PMGK.UMTX, 0x03E8), Zero)) {
                                VERS = TVER
                                CCI  = TCCI
                                MSGI = TMGI
                                Release (\_SB.PMGK.UMTX)
                            }
                        }
                    }
                    Return (Zero)
                }
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}

Device (PGLK) {
    Name (_HID, "QCOM0E58")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package () { \_SB.GLNK })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
}

Device (UUPC) {
    Name (_HID, EisaId ("PNP0A05"))
    Name (_UID, "USB _UPC Object Container")
    // 0x08 = USB Type-C connector (USB 2.0 only) matching Aston DTS (ssphy@88e8000 disabled, maximum-speed = high-speed)
    Name (UPCC, Package (0x04) { One, 0x08, Zero, Zero })
    Name (UPC2, Package (0x04) { One, Zero, Zero, Zero })
    Name (UPC3, Package (0x04) { One, 0x03, Zero, Zero })
    Name (UPCN, Package (0x04) { Zero, 0xFF, Zero, Zero })
}

Device (URS0) {
    Name (_HID, "QCOM0C8B")
    Name (_CID, Package (0x02) { "PNP0CA1", "QCOMFFE1" })
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Name (_CCA, Zero)
    Name (_DEP, Package (0x01) { \_SB.PEP0 })
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0A600000, 0x00100000)
        })
    }

    Device (USB0) {
        Name (_ADR, Zero)
        Name (_S0W, 0x03)
        Name (_PLD, Package (0x01) {
            ToPLD (
                PLD_Revision           = 0x2,
                PLD_IgnoreColor        = 0x1,
                PLD_Width              = 0x0,
                PLD_Height             = 0x0,
                PLD_UserVisible        = 0x1,
                PLD_Dock               = 0x0,
                PLD_Lid                = 0x0,
                PLD_Panel              = "BOTTOM",
                PLD_VerticalPosition   = "CENTER",
                PLD_HorizontalPosition = "CENTER",
                PLD_Shape              = "HORIZONTALRECTANGLE",
                PLD_VerticalOffset     = 0xFFFF,
                PLD_HorizontalOffset   = 0xFFFF)
        })

        Method (_UPC, 0, NotSerialized) { Return (^^^UUPC.UPCC) }
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000A5 }
                // GIC_SPI 131 + 0x20 = 0xA3 (hs_phy_irq per sm8550.dtsi and DSDT_MTP.dsl)
                Interrupt (ResourceConsumer, Level, ActiveHigh, SharedAndWake, ,, ) { 0x000000A3 }
                Interrupt (ResourceConsumer, Level, ActiveHigh, SharedAndWake, ,, ) { 0x00000211 }
                Interrupt (ResourceConsumer, Edge, ActiveHigh, SharedAndWake, ,, ) { 0x0000020F }
                Interrupt (ResourceConsumer, Edge, ActiveHigh, SharedAndWake, ,, ) { 0x0000020E }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("ce2ee385-00e6-48cb-9f05-2edb927c4899"))) {
                Switch (ToInteger (Arg2)) {
                    Case (Zero) {
                        If (LEqual (ToInteger (Arg1), Zero)) {
                            Return (Buffer (One) { 0x1D })
                        }
                        Return (Buffer (One) { 0x01 })
                    }
                    Case (0x02) { Return (Zero) }
                    Case (0x03) { Return (Zero) }
                    Case (0x04) { Return (0x02) }
                }
            }
            Return (Buffer (One) { 0x00 })
        }
        Method (DPM0, 1, NotSerialized) { \_SB.DPP0 = Arg0 }
        Method (CCVL, 0, NotSerialized) { Return (\_SB.CCST) }
        Method (HSEN, 0, NotSerialized) { Return (\_SB.HSFL) }
        Method (PHYC, 0, NotSerialized) { Return (Package (Zero) {}) }
    }

    Device (UFN0) {
        Name (_ADR, One)
        Name (_S0W, 0x03)
        Name (_PLD, Package (0x01) {
            ToPLD (
                PLD_Revision           = 0x2,
                PLD_IgnoreColor        = 0x1,
                PLD_Width              = 0x0,
                PLD_Height             = 0x0,
                PLD_UserVisible        = 0x1,
                PLD_Dock               = 0x0,
                PLD_Lid                = 0x0,
                PLD_Panel              = "BOTTOM",
                PLD_VerticalPosition   = "CENTER",
                PLD_HorizontalPosition = "CENTER",
                PLD_Shape              = "HORIZONTALRECTANGLE",
                PLD_VerticalOffset     = 0xFFFF,
                PLD_HorizontalOffset   = 0xFFFF)
        })
        Method (_UPC, 0, NotSerialized) { Return (^^^UUPC.UPCC) }
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000A5 }
                Interrupt (ResourceConsumer, Level, ActiveHigh, SharedAndWake, ,, ) { 0x000000A3 }
            })
        }
        Method (CCVL, 0, NotSerialized) { Return (\_SB.CCST) }
        Method (HSEN, 0, NotSerialized) { Return (\_SB.HSFL) }
        Method (_DSM, 4, Serialized) {
            Local0 = ToBuffer (Arg0)
            If (LEqual (Local0, ToUUID ("fe56cfeb-49d5-4378-a8a2-2978dbe54ad2"))) {
                Switch (ToInteger (Arg2)) {
                    Case (Zero) {
                        If (LEqual (ToInteger (Arg1), Zero)) { Return (Buffer (One) { 0x03 }) }
                        Return (Buffer (One) { 0x01 })
                    }
                    Case (One) { Return (0x20) }
                }
            }
            If (LEqual (Local0, ToUUID ("18de299f-9476-4fc9-b43b-8aeb713ed751"))) {
                Switch (ToInteger (Arg2)) {
                    Case (Zero) {
                        If (LEqual (ToInteger (Arg1), Zero)) { Return (Buffer (One) { 0x03 }) }
                        Return (Buffer (One) { 0x01 })
                    }
                    Case (One) { Return (0x39) }
                }
            }
            Return (Buffer (One) { 0x00 })
        }
        Method (PHYC, 0, NotSerialized) { Return (Package (Zero){}) }
    }
}

PowerResource (P0RR, 0x05, 0x0000) {
    Name (STAT, Zero)
    Method (_STA, 0, NotSerialized) { Return (STAT) }
    Method (_ON, 0, NotSerialized) { STAT = One }
    Method (_OFF, 0, NotSerialized) { STAT = Zero }
}

PowerResource (R0RR, 0x05, 0x0000) {
    Name (STAT, Zero)
    Method (_STA, 0, NotSerialized) { Return (STAT) }
    Method (_ON, 0, NotSerialized) { STAT = One }
    Method (_OFF, 0, NotSerialized) { STAT = Zero }
    Method (_RST, 0, NotSerialized) {}
}

Device (PCI0) {
    Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.QPPX, \_SB.GIO0 })
    Name (_HID, EisaId ("PNP0A08"))
    Name (_CID, EisaId ("PNP0A03"))
    Name (_UID, Zero)
    Name (_SEG, Zero)
    Name (_BBN, Zero)
    Name (_PRT, Package () {
        Package () { 0xFFFF, Zero, Zero, 0x00B5 },
        Package () { 0xFFFF, One, Zero, 0x00B6 },
        Package () { 0xFFFF, 0x02, Zero, 0x00B7 },
        Package () { 0xFFFF, 0x03, Zero, 0x00B8 }
    })
    Method (_CCA, 0, NotSerialized) { Return (One) }
    Method (_STA, 0, NotSerialized) {
        If (LEqual (\_SB.PRP0, One)) { Return (0x0F) } Else { Return (Zero) }
    }
    // WARNING: on SM8550 DWC hardware (sm8550.dtsi), 0x60000000 is dbi and 0x60001000 is atu (ECAM Bus 0 Fun 1).
    // Requires QPPX / UEFI Bus 0 config filtering; if using UEFI iATU ECAM remapping, switch _CBA/_CRS accordingly.
    // Also requires UEFI to enable pmk8550_sleep_clk (PMK8550 GPIO 3) for WCN7850.
    Method (_CBA, 0, NotSerialized) { Return (0x0000000060000000) }
    Method (_PSC, 0, NotSerialized) { Return (Zero) }
    Method (_RMV, 0, Serialized) { Return (One) }

    Method (_OST, 3, Serialized) {
        Local0 = ToInteger (Arg0)
        If (LEqual (Local0, 0x0103)) {
            If (LEqual (ToInteger (Arg1), Zero)) {
                Notify (\_SB.PCI0, 0x03)
            }
        } ElseIf (LEqual (Local0, 0x0200)) {
            If (LEqual (ToInteger (Arg1), Zero)) {
                Notify (\_SB.PCI0, Zero)
            }
        }
    }

    // Limit bus range to 0..1 so ECAM (0x60000000..0x601FFFFF) does not overlap DWordMemory (0x60300000..0x63FFFFFF)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            DWordMemory (ResourceProducer, PosDecode, MinFixed, MaxFixed, NonCacheable, ReadWrite,
                0x00000000, 0x60300000, 0x63FFFFFF, 0x00000000, 0x03D00000, ,, , AddressRangeMemory, TypeStatic)
            WordBusNumber (ResourceProducer, MinFixed, MaxFixed, PosDecode,
                0x0000, 0x0000, 0x0001, 0x0000, 0x0002, ,, )
        })
    }

    Name (SUPP, Zero)
    Name (CTRL, Zero)
    Method (_DSW, 3, NotSerialized) { }
    Method (_OSC, 4, Serialized) {
        CreateDWordField (Arg3, Zero, CDW1)
        If (LEqual (ToBuffer (Arg0), ToUUID ("33db4d5b-1ff7-401c-9657-7441c03dd766"))) {
            CreateDWordField (Arg3, 0x04, CDW2)
            CreateDWordField (Arg3, 0x08, CDW3)
            SUPP = CDW2
            CTRL = CDW3
            If (LNotEqual (And (SUPP, 0x16), 0x16)) { CTRL &= 0x1E }
            CTRL &= 0x15
            If (LNotEqual (Arg1, One)) { CDW1 |= 0x08 }
            If (LNotEqual (CDW3, CTRL)) { CDW1 |= 0x10 }
            CDW3 = CTRL
            Return (Arg3)
        } Else {
            CDW1 |= 0x04
            Return (Arg3)
        }
    }

    Method (_DSM, 4, Serialized) {
        If (LEqual (ToBuffer (Arg0), ToUUID ("e5c937d0-3553-4d7a-9117-ea4d19c3434d"))) {
            Local0 = ToInteger (Arg2)
            If (LEqual (Local0, Zero)) { Return (Buffer (0x02) { 0xFF, 0x03 }) }
            ElseIf (LEqual (Local0, One)) {
                Return (Package (0x02) { Package (One) { One }, Package (0x03) { Zero, One, One } })
            } ElseIf (LEqual (Local0, 0x02)) {
                Return (Package (One) { Package (0x04) { One, 0x03, Zero, 0x07 } })
            } ElseIf (LEqual (Local0, 0x03)) {
                Return (Package (One) { Zero })
            } ElseIf (LEqual (Local0, 0x04)) {
                Return (Package (0x02) { Package (One) { Zero }, Package (0x04) { One, 0x03, Zero, 0x07 } })
            } ElseIf (LEqual (Local0, 0x05)) {
                Return (Package (One) { One })
            } ElseIf (LEqual (Local0, 0x06)) {
                Return (Package (0x04) { Package (One) { Zero }, Package (One) { Zero }, Package (One) { Zero }, Package (One) { Zero } })
            } ElseIf (LEqual (Local0, 0x07)) {
                Return (Package (One) { One })
            } ElseIf (LEqual (Local0, 0x08)) {
                Return (Package (One) { One })
            } ElseIf (LEqual (Local0, 0x09)) {
                Return (Package (0x05) { 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, Zero, 0xFFFFFFFF })
            }
        }
        Return (Buffer (One) { 0x00 })
    }

    Name (_S0W, 0x04)
    Name (_PR0, Package (0x01) { \_SB.P0RR })
    Name (_PR3, Package (0x01) { \_SB.P0RR })

    Device (RP1) {
        Method (_ADR, 0, Serialized) { Return (Zero) }
        Name (_PR0, Package (0x01) { \_SB.R0RR })
        Name (_PR3, Package (0x01) { \_SB.R0RR })
        Name (_PRR, Package (0x01) { \_SB.R0RR })
        Name (_S0W, 0x04)
        Name (_DSD, Package (0x04) {
            ToUUID ("6211e2c0-58a3-4af3-90e1-927a4e0c55a4"),
            Package (0x01) {
                Package (0x02) { "HotPlugSupportInD3", One }
            },
            ToUUID ("efcc06cc-73ac-4bc3-bff0-76143807c389"),
            Package (0x02) {
                Package (0x02) { "ExternalFacingPort", Zero },
                Package (0x02) { "UID", Zero }
            }
        })
        Method (_DSW, 3, NotSerialized) { }

        Method (_CRS, 0, NotSerialized) {
            Return (Buffer (0x02) { 0x79, 0x00 })
        }

        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("e5c937d0-3553-4d7a-9117-ea4d19c3434d"))) {
                Local0 = ToInteger (Arg2)
                If (LEqual (Local0, Zero)) { Return (Buffer (0x02) { 0x01, 0x03 }) }
                ElseIf (LEqual (Local0, 0x08)) { Return (Package (One) { One }) }
                ElseIf (LEqual (Local0, 0x09)) {
                    Return (Package (0x05) { 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, Zero, 0xFFFFFFFF })
                }
            }
            Return (Buffer (One) { 0x00 })
        }
    }
}

Device (QPPX) {
    Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.GIO0, \_SB.ABD })
    Name (_HID, "QCOM0C96")
    Name (_CID, "QCOMFFE4")
    Name (_UID, Zero)
    Name (_CCA, Zero)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }

    // Removed non-PCIe/foreign IRQs (0x1F9 qupv3_hub_i2c9, 0x27E camera ife-lite0, 0xC7, 0x316, 0x30B);
    // kept PCIe0 global_int (0x8C + 0x20 = 0xAC) and PCIe0 PERST (GPIO 94 = 0x5E) per Aston DTS.
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000AC }
            GpioIo (Shared, PullNone, 0x0000, 0x0000, IoRestrictionNone, "\\_SB.GIO0", 0x00, ResourceConsumer, , RawDataBuffer (0x01) { 0x01 }) { 0x005E }
        })
    }
    // PCIe1 is disabled in Aston DTS (pcie@1c08000 status = "disabled")
    Method (_QPG, 0, Serialized) { Return (Package (0x02) { One, Zero }) }

    Name (PID0, Buffer (0x0A) { "\\_SB.PCI0" })
    Name (DBUF, Buffer (\_SB.DBFL){})
    CreateByteField (DBUF, Zero, STAT)
    CreateByteField (DBUF, One, LEN)
    CreateByteField (DBUF, 0x02, DVAL)
    CreateField (DBUF, 0x18, 0xA0, DEID)

    Field (\_SB.GIO0.WFIO, ByteAcc, NoLock, Preserve) {
        Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionNone, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 80 }),
        WFEN, 1
    }

    // QCOM0C96 passes (port, dstate); guard Arg0/Arg1 and return Package() for 0-arg ACPI compliance
    Method (_HPX, 2, Serialized) {
        If (LAnd (LEqual (ObjectType (Arg0), One), LEqual (ObjectType (Arg1), One))) {
            Local0 = ToInteger (Arg0)
            Local1 = ToInteger (Arg1)
            If (LEqual (Local0, Zero)) {
                STAT = Zero
                LEN = 0x15
                DEID = Buffer (\_SB.ESNL){}
                DVAL = Local1
                DEID = PID0
                If (LAnd (LEqual (Local1, 0x03), \_SB.GIO0.AVBL)) {
                    \_SB.QPPX.WFEN = Zero
                }
                If (\_SB.ABD.AVBL) { \_SB.PEP0.FLD0 = DBUF }
                If (LAnd (LEqual (Local1, Zero), \_SB.GIO0.AVBL)) {
                    \_SB.QPPX.WFEN = Zero
                    Sleep (0x05)
                    \_SB.QPPX.WFEN = One
                    Sleep (0x0A)
                }
            }
        }
        Return (Package (Zero) {})
    }

    Method (_HPE, 2, Serialized) {
        If (LAnd (LEqual (ObjectType (Arg0), One), LEqual (ObjectType (Arg1), One))) {
            Local0 = ToInteger (Arg0)
            Local1 = ToInteger (Arg1)
            If (LEqual (Local0, Zero)) {
                If (LEqual (Local1, Zero)) {
                    \_SB.PRP0 = One
                    Notify (\_SB.PCI0, Zero)
                } Else {
                    \_SB.PRP0 = 0xFFFFFFFF
                    Notify (\_SB.PCI0, One)
                }
            }
        }
        Return (Zero)
    }

    // QCOM0C96 passes port index in Arg0; guard Arg0 in case ACPI evaluates 0-arg _RST
    Method (_RST, 1, Serialized) {
        If (LEqual (ObjectType (Arg0), One)) {
            Local0 = ToInteger (Arg0)
            If (LOr (LEqual (Local0, Zero), LEqual (Local0, 0x04))) {
                If (\_SB.GIO0.AVBL) {
                    \_SB.QPPX.WFEN = Zero
                    Sleep (0x05)
                    \_SB.QPPX.WFEN = One
                    Sleep (0x0A)
                }
            } ElseIf (LEqual (Local0, One)) {
                Sleep (0x01)
            }
        }
    }
}

} // End Scope (\_SB)

Scope (\_SB.PEP0) {
    Method (PEMD, 0, NotSerialized) {
        Return (PEMC)
    }

    // Updated WCN7850 SMPS voltages to match Aston DTS chip_cfg@1; removed disabled PCI1 / PCI1.RP1;
    // added oplus,wlan-wsa GPIO 98 (0x62), pcie0_clkreq_sleep GPIO 95 (0x5F), and pcie0_wake GPIO 96 (0x60, PullUp).
    // Uses 7-element TLMMGPIO tuples matching DSDT_MTP.dsl PEMC format.
    Name (PEMC, Package (0x02) {
        Package (0x07) {
            "DEVICE", "\\_SB.PCI0",
            Package (0x04) {
                "COMPONENT", Zero,
                Package (0x02) { "FSTATE", Zero },
                Package (0x02) { "FSTATE", One }
            },
            Package (0x1D) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, 0x00124F80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, 0x000D6D80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS5_G", One, 1000000,    One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS2_G", One, 980000,     One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_E", One, 950000,     One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, 1350000,    One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS6_G", One, 1900000,    One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000,    One, 0x07, Zero } },
                Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_pcie_0_phy_gdsc", One } },
                Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_pcie_0_gdsc", One } },
                Package (0x02) { "CLOCK", Package (0x09) { "gcc_pcie_0_pipe_clk", 0x06, Zero, Zero, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_ddrss_pcie_sf_qtb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_aggre_noc_pcie_axi_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_pipe_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_cfg_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_aux_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "tcsr_pcie_0_clkref_en", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_slv_q2a_axi_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_slv_axi_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_mstr_axi_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_pcie_0_aux_clk", 0x08, 0x0124F800, 0x03 } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_pcie_0_phy_rchng_clk", 0x08, 0x05F5E100, 0x03 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_PCIE_0", "ICBID_SLAVE_EBI1", 0x3B9ACA00, 0x3B9ACA00 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_PCIE_0_CFG", 0x047868C0, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x5F, Zero, One, Zero, 0x03, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x60, Zero, Zero, Zero, 0x03, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x62, One, Zero, Zero, 0x03, One, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x1C) {
                "DSTATE", 0x03,
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x62, One, Zero, Zero, One, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x60, Zero, Zero, Zero, 0x03, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x07) { 0x5F, Zero, Zero, Zero, 0x03, Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_PCIE_0_CFG", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_PCIE_0", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_phy_rchng_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_mstr_axi_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_slv_axi_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_slv_q2a_axi_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "tcsr_pcie_0_clkref_en", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_aux_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_cfg_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_pcie_0_pipe_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_aggre_noc_pcie_axi_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_ddrss_pcie_sf_qtb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x09) { "gcc_pcie_0_pipe_clk", 0x06, Zero, Zero, 0x02, Zero, Zero, Zero, Zero } },
                Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_pcie_0_phy_gdsc", 0x02 } },
                Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_pcie_0_gdsc", 0x02 } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS5_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS2_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_E", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS6_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.PCI0.RP1",
            Package (0x04) {
                "COMPONENT", Zero,
                Package (0x02) { "FSTATE", Zero },
                Package (0x02) { "FSTATE", One }
            },
            Package (0x02) { "DSTATE", Zero },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x02) { "DSTATE", 0x03 }
        }
    })
}