Scope (\_SB) {

Device (IPCC) {
    Name (_HID, "QCOM06C2")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000105 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000106 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000107 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002EA }
        })
    }
}

Device (GLNK) {
    Name (_DEP, Package () { \_SB.IPCC, \_SB.RPEN })
    Name (_HID, "QCOM0C84")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
}

Device (IPC0) {
    Name (_DEP, Package (One) { \_SB.GLNK })
    Name (_HID, "QCOM0C0D")
    Alias (\_SB.PSUB, _SUB)
}

Device (TFTP) {
    Name (_HID, "QCOM06DC")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (One) { \_SB.IPC0 })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (GPS) {
    Name (_DEP, Package (0x02) { \_SB.GLNK, \_SB.AMSS })
    Name (_HID, "QCOM0C6C")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Method (_STA, 0, NotSerialized) {
        If (CondRefOf (\_SB.AMSS._STA)) { Return (\_SB.AMSS._STA ()) }
        Return (Zero)
    }
}

Device (RFS0) {
    Name (_DEP, Package (One) { \_SB.IPC0 })
    Name (_HID, "QCOM0C15")
    Alias (\_SB.PSUB, _SUB)
    Name (RBUF, ResourceTemplate () {
        Memory32Fixed (ReadWrite, 0x88888888, 0x99999999, RMT0)
        Memory32Fixed (ReadWrite, 0x11111111, 0x22222222, RFM0)
        Memory32Fixed (ReadWrite, 0x33333333, 0x44444444, RFA0)
    })
    Method (_CRS, 0, Serialized) {
        CreateDWordField (RBUF, \_SB.RFS0.RMT0._BAS, RMTA)
        CreateDWordField (RBUF, \_SB.RFS0.RMT0._LEN, RMTL)
        CreateDWordField (RBUF, \_SB.RFS0.RFM0._BAS, RFMA)
        CreateDWordField (RBUF, \_SB.RFS0.RFM0._LEN, RFML)
        CreateDWordField (RBUF, \_SB.RFS0.RFA0._BAS, RFAA)
        CreateDWordField (RBUF, \_SB.RFS0.RFA0._LEN, RFAL)
        RMTA = \_SB.RMTB
        RMTL = \_SB.RMTX
        RFMA = \_SB.RFMB
        RFML = \_SB.RFMS
        RFAA = \_SB.RFAB
        RFAL = \_SB.RFAS
        Return (RBUF)
    }
    Method (_STA, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.RFMB, 0xCCCCCCCC), LEqual (\_SB.RFMS, 0xDDDDDDDD)),
            LOr (LEqual (\_SB.RFAB, 0xEEEEEEEE), LEqual (\_SB.RFAS, 0x77777777))
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LEqual (\_SB.RMTB, Zero), LEqual (\_SB.RFMB, Zero)),
            LEqual (\_SB.RFAB, Zero)
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LGreaterEqual (\_SB.RMTB, 0x0000000100000000), LGreaterEqual (\_SB.RFMB, 0x0000000100000000)),
            LGreaterEqual (\_SB.RFAB, 0x0000000100000000)
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LEqual (\_SB.RMTX, Zero), LEqual (\_SB.RFMS, Zero)),
            LEqual (\_SB.RFAS, Zero)
        )) {
            Return (Zero)
        }
        Return (0x0F)
    }
}

Device (QDIG) {
    Name (_DEP, Package (One) { \_SB.GLNK })
    Name (_HID, "QCOM0C13")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (PILC) {
    Name (_HID, "QCOM06E0")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (SCM0) {
    Name (_DEP, Package (0x01) { \_SB.PEP0 })
    Name (_HID, "QCOM04DD")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
}

Device (TLOG) {
    Name (_HID, "QCOM0CE4")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
}

Device (CSEC) {
    Name (_HID, "QCOM0CA8")
    Name (_UID, Zero)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (SOCP) {
    Name (_HID, "QCOM06DD")
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.STOR, STOR)
}

Device (QDSS) {
    Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.MMU0 })
    Name (_HID, "QCOM0C56")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Method (_STA, 0, NotSerialized) { Return (0x0B) }
    // IRQ 0x42 omitted to avoid Exclusive resource conflict with \_SB.PEP0
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000012E }
            Memory32Fixed (ReadWrite, 0x10000000, 0x00050000)
            Memory32Fixed (ReadWrite, 0x16000000, 0x01000000)
            Memory32Fixed (ReadWrite, 0x12000000, 0x02000000)
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000044 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000041 }
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x0000012D }
            Memory32Fixed (ReadWrite, 0x1C000000, 0x002D1000)
        })
    }
}

Device (QCSP) {
    Name (_DEP, Package (0x03) { \_SB.GLNK, \_SB.SOCP, \_SB.SPSS })
    Name (_HID, "QCOM0C87")
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.STOR, STOR)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (QCDB) {
    Name (_HID, "QCOM06DE")
    Method (_SUB, 0, NotSerialized) { Return ("AGN00000") }
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (QCSK) {
    Name (_HID, "QCOM0CAC")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0B) }
}

Device (HPS0) {
    Name (_HID, "QCOM06D9")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (DCF) {
    Name (_DEP, Package (0x03) { \_SB.IPC0, \_SB.ADSP, \_SB.ARPC })
    Name (_HID, "QCOM06E7")
    Alias (\_SB.PSUB, _SUB)
    Name (_CID, "QCOM06E7")
}

Device (LLC) {
    Name (_HID, "QCOM0C83")
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.SVMJ, _HRV)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x25800000, 0x00200000)
            // DTS cache-controller@25000000 interrupt 0x10A + 0x20 = 0x12A
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000012A }
        })
    }
}

// Disabled: MMIO split (0x03E00000 ipa-base + 0x03E04000 gsi-base) and Level IRQs per Aston DTS.
Device (IPA) {
    Method (_DEP, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.TCMA, 0xDEADBEEF), LEqual (\_SB.TCML, 0xBEEFDEAD)),
            LOr (
                LOr (LEqual (\_SB.TCMA, Zero), LEqual (\_SB.TCML, Zero)),
                LGreaterEqual (\_SB.TCMA, 0x0000000100000000)
            )
        )) {
            Return (Package (0x05) { \_SB.PEP0, \_SB.RPEN, \_SB.MMU0, \_SB.GLNK, \_SB.IPC0 })
        }
        Return (Package (0x06) { \_SB.PEP0, \_SB.RPEN, \_SB.TREE, \_SB.MMU0, \_SB.GLNK, \_SB.IPC0 })
    }
    Name (_HID, "QCOM0C6A")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x03E00000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002AE }
            Memory32Fixed (ReadWrite, 0x03E04000, 0x000FC000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000001D0 }
        })
    }
    Device (NTAD) { Name (_ADR, One) }
}

Device (MMU0) {
    Name (_HID, "QCOM0C09")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.SVMJ, _HRV)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    // Context bank IRQs per DTS apps-smmu@15000000 (0x04 = Level, ActiveHigh)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x15000000, 0x00100000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000081 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000082 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000083 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000084 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000085 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000086 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000087 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000088 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000089 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008A }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008B }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008D }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008E }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000008F }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000090 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000091 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000092 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000093 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000094 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000095 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000096 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000D5 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000D6 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000D7 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000D8 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000D9 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DA }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DB }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DC }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DD }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DE }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000DF }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000E0 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000015B }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000015C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000015D }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000015E }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000015F }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000160 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000161 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000162 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000163 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000164 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000165 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000166 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000167 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000168 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000169 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016A }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016B }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016D }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016E }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000016F }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000170 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000171 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000172 }
        })
    }
}

Device (MMU1) {
    Name (_HID, "QCOM0C09")
    Name (_UID, One)
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.SVMJ, _HRV)
    Name (_DEP, Package (0x01) { \_SB.PEP0 })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    // Context bank IRQs per DTS kgsl-smmu@3da0000 (0x04 = Level, ActiveHigh)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x03DA0000, 0x00040000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002C6 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002C7 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002C8 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002C9 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002CA }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002CB }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000002CC }
        })
    }
}

Device (CDI) {
    Name (_DEP, Package (0x02) { \_SB.PILC, \_SB.RPEN })
    Name (_HID, "QCOM0C2F")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (QSM) {
    Name (_HID, "QCOM0C1E")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x04) { \_SB.GLNK, \_SB.IPC0, \_SB.PILC, \_SB.RPEN })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (SSDD) {
    Name (_HID, "QCOM0C20")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x03) { \_SB.GLNK, \_SB.PDSR, \_SB.TFTP })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (PDSR) {
    Name (_HID, "QCOM06DF")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.GLNK, \_SB.IPC0 })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (ARPC) {
    Name (_DEP, Package (0x04) { \_SB.MMU0, \_SB.GLNK, \_SB.SCM0, \_SB.IMM0 })
    Name (_HID, "QCOM0C5C")
    Alias (\_SB.PSUB, _SUB)
}

Device (NSPM) {
    Name (_DEP, Package (0x05) { \_SB.MMU0, \_SB.GLNK, \_SB.SCM0, \_SB.IMM0, \_SB.NSP0 })
    Name (_HID, "QCOM0D0A")
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (IMM0) {
    Name (_HID, "QCOM068F")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
}

Device (IMM1) {
    Name (_HID, "QCOM068F")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, One)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (RPEN) {
    Name (_HID, "QCOM06E1")
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (TREE) {
    Name (_HID, "QCOM04DE")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Name (RBUF, ResourceTemplate () {
        Memory32Fixed (ReadWrite, 0xDEADBEEF, 0xBEEFDEAD, TGC0)
    })
    // Disable TREE unless UEFI patched both TCMA and TCML (<4GB); GPIO 35 omitted (TZ XPU-locked <32 8> on Aston)
    Method (_STA, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.TCMA, 0xDEADBEEF), LEqual (\_SB.TCML, 0xBEEFDEAD)),
            LOr (
                LOr (LEqual (\_SB.TCMA, Zero), LEqual (\_SB.TCML, Zero)),
                LGreaterEqual (\_SB.TCMA, 0x0000000100000000)
            )
        )) {
            Return (Zero)
        }
        Return (0x0F)
    }
    Method (_CRS, 0, Serialized) {
        CreateDWordField (RBUF, \_SB.TREE.TGC0._BAS, TGCA)
        CreateDWordField (RBUF, \_SB.TREE.TGC0._LEN, TGCL)
        TGCA = \_SB.TCMA
        TGCL = \_SB.TCML
        Return (RBUF)
    }
}

Device (EVA0) {
    Method (_DEP, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.TCMA, 0xDEADBEEF), LEqual (\_SB.TCML, 0xBEEFDEAD)),
            LOr (
                LOr (LEqual (\_SB.TCMA, Zero), LEqual (\_SB.TCML, Zero)),
                LGreaterEqual (\_SB.TCMA, 0x0000000100000000)
            )
        )) {
            Return (Package (0x05) { \_SB.IMM0, \_SB.MMU0, \_SB.PEP0, \_SB.PILC, \_SB.PMIC })
        }
        Return (Package (0x06) { \_SB.IMM0, \_SB.MMU0, \_SB.PEP0, \_SB.PILC, \_SB.TREE, \_SB.PMIC })
    }
    Name (_HID, "QCOM0CF1")
    Name (_UID, 0x1E)
    Alias (\_SB.PSUB, _SUB)
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    // Removed bogus zero-length 0x000B0088 Memory32Fixed (was DTS reg-presets offset)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000010A }
            Memory32Fixed (ReadWrite, 0x0AB00000, 0x00100000)
            Memory32Fixed (ReadWrite, 0x00400000, 0x00100000)
            Memory32Fixed (ReadWrite, 0x00110000, 0x00040000)
        })
    }
}

Device (ADSP) {
    Name (_HID, "QCOM0C1B")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x07) { \_SB.PEP0, \_SB.PILC, \_SB.GLNK, \_SB.IPC0, \_SB.RPEN, \_SB.SSDD, \_SB.ARPC })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000206 }
        })
    }

    Device (SLM1) {
        Name (_ADR, Zero)
        Name (_CCA, Zero)
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                Memory32Fixed (ReadWrite, 0x06C40000, 0x0002C000)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000C3 }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
    }

    Device (ADCM) {
        Alias (\_SB.PSUB, _SUB)
        Name (_ADR, One)
        Name (_DEP, Package (0x02) { \_SB.MMU0, \_SB.IMM0 })
        Method (_STA, 0, NotSerialized) { Return (0x0F) }
        Method (CHLD, 0, NotSerialized) {
            Return (Package (0x02) { "ADCM\\QCOM0CC1", "ADCM\\QCOM0CE6" })
        }

        Device (AUCD) {
            Name (_ADR, Zero)
            Alias (\_SB.PSUB, _SUB)
            Name (_DEP, Package (One) { \_SB.GIO0 })
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            // GPIO 108 (wcd_default reset) + SoundWire IRQs in DSDT_MTP.dsl positional order ([0]=0x210 va/tx_swr, [1]=0xBB rx_swr).
            // wsa_swr (0xCA) omitted (wsa-macro disabled on Aston); 0x228 (swr2 wakeup) omitted to preserve IRQ[1]=rx_swr; GPIO 209/210 and 0x1C0 omitted.
            Method (_CRS, 0, NotSerialized) {
                Return (ResourceTemplate () {
                    GpioIo (Exclusive, PullNone, 0x0000, 0x0640, IoRestrictionNone, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 0x006C }
                    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000210 }
                    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000BB }
                })
            }
            Method (CHLD, 0, NotSerialized) { Return (Package (0x01) { "AUCD\\QCOM0C29" }) }

            Device (QCRT) {
                Method (_STA, 0, NotSerialized) { Return (0x0F) }
                Name (_ADR, Zero)
            }
        }

        Device (ACXS) {
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
            Name (_ADR, One)
        }
    }
}

Device (ARPD) {
    Name (_DEP, Package (0x02) { \_SB.ADSP, \_SB.ARPC })
    Name (_HID, "QCOM0C82")
    Alias (\_SB.PSUB, _SUB)
}

Device (SEN2) {
    Name (_DEP, Package (0x03) { \_SB.IPC0, \_SB.ADSP, \_SB.ARPC })
    Name (_HID, "QCOM0693")
    Alias (\_SB.PSUB, _SUB)
    Name (_CID, "QCOM0CE7")
    Name (_PLD, Package (0x01) {
        ToPLD (
            PLD_Revision           = 0x2,
            PLD_IgnoreColor        = 0x1,
            PLD_Red                = 0x0,
            PLD_Green              = 0x0,
            PLD_Blue               = 0x0,
            PLD_Width              = 0x0,
            PLD_Height             = 0x0,
            PLD_UserVisible        = 0x0,
            PLD_Dock               = 0x0,
            PLD_Lid                = 0x1,
            PLD_Panel              = "TOP",
            PLD_VerticalPosition   = "UPPER",
            PLD_HorizontalPosition = "LEFT",
            PLD_Shape              = "UNKNOWN",
            PLD_GroupOrientation   = 0x0,
            PLD_GroupToken         = 0x0,
            PLD_GroupPosition      = 0x0,
            PLD_Bay                = 0x0,
            PLD_Ejectable          = 0x0,
            PLD_EjectRequired      = 0x0,
            PLD_CabinetNumber      = 0x0,
            PLD_CardCageNumber     = 0x0,
            PLD_Reference          = 0x0,
            PLD_Rotation           = 0x0,
            PLD_Order              = 0x0,
            PLD_VerticalOffset     = 0xFFFF,
            PLD_HorizontalOffset   = 0xFFFF)
    })
}

Device (NSP0) {
    Name (_HID, "QCOM0CB0")
    Name (_CID, "QCOMFFE9")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x06) { \_SB.PEP0, \_SB.PILC, \_SB.GLNK, \_SB.IPC0, \_SB.RPEN, \_SB.SSDD })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000262 }
        })
    }
}

Device (CSW0) {
    Name (_HID, "QCOM0CC3")
    Name (_CID, "QCOMFFE0")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x02) { \_SB.NSP0, \_SB.SBTD })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (SBTD) {
    Name (_HID, "QCOM06E5")
    Alias (\_SB.PSUB, _SUB)
}

Device (AMSS) {
    Name (_HID, "QCOM0C1C")
    Name (_CCA, Zero)
    Name (_DEP, Package (0x09) {
        \_SB.PEP0, \_SB.GLNK, \_SB.PILC, \_SB.RFS0,
        \_SB.RPEN, \_SB.SSDD, \_SB.IPC0, \_SB.TFTP, \_SB.PDSR
    })
    Method (_STA, 0, NotSerialized) {
        If (LOr (
            LOr (LEqual (\_SB.RFMB, 0xCCCCCCCC), LEqual (\_SB.RFMS, 0xDDDDDDDD)),
            LOr (LEqual (\_SB.RFAB, 0xEEEEEEEE), LEqual (\_SB.RFAS, 0x77777777))
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LEqual (\_SB.RMTB, Zero), LEqual (\_SB.RFMB, Zero)),
            LEqual (\_SB.RFAB, Zero)
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LGreaterEqual (\_SB.RMTB, 0x0000000100000000), LGreaterEqual (\_SB.RFMB, 0x0000000100000000)),
            LGreaterEqual (\_SB.RFAB, 0x0000000100000000)
        )) {
            Return (Zero)
        }
        If (LOr (
            LOr (LEqual (\_SB.RMTX, Zero), LEqual (\_SB.RFMS, Zero)),
            LEqual (\_SB.RFAS, Zero)
        )) {
            Return (Zero)
        }
        Return (0x0F)
    }
    Method (_SUB, 0, NotSerialized) { Return (\_SB.PSUB) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000128 }
        })
    }
}

Device (SPSS) {
    Name (_HID, "QCOM0C8D")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.PILC, \_SB.RPEN, \_SB.GLNK })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            // DTS remoteproc-spss@1880000: <0x00 0x160 0x01> -> Edge, ActiveHigh
            Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, ) { 0x00000180 }
            Memory32Fixed (ReadWrite, 0x01881028, 0x00000004)
            Memory32Fixed (ReadWrite, 0x01881024, 0x00000004)
            Memory32Fixed (ReadWrite, 0x0188101C, 0x00000004)
            Memory32Fixed (ReadWrite, 0x0188103C, 0x00000004)
            Memory32Fixed (ReadWrite, 0x0188200C, 0x00000004)
        })
    }
}

Device (QGP1) {
    Name (_HID, "QCOM0C88")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, One)
    Name (_CCA, Zero)
    Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.MMU0 })
    Method (_CRS, 0, Serialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00A04000, 0x00058000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000137 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000138 }
        })
    }
}

Device (QGP2) {
    Name (_HID, "QCOM0C88")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 0x02)
    Name (_CCA, Zero)
    Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.MMU0 })
    Method (_CRS, 0, Serialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00804000, 0x00058000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000026C }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000026D }
        })
    }
}

Device (BAM1) {
    Name (_HID, "QCOM0C0A")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, One)
    Name (_CCA, Zero)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x01DC4000, 0x00028000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000130 }
        })
    }
}

Device (BAM5) {
    Name (_HID, "QCOM0C0A")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 0x05)
    Name (_CCA, Zero)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x06C04000, 0x00020000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000000C4 }
        })
    }
}

Device (GIO0) {
    Name (_HID, "QCOM0C0C")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Name (AVBL, Zero)
    OperationRegion (AWCD, GeneralPurposeIo, Zero, One)
    OperationRegion (SAU1, GeneralPurposeIo, Zero, One)
    OperationRegion (SAU2, GeneralPurposeIo, Zero, One)
    OperationRegion (CMI0, GeneralPurposeIo, Zero, One)
    OperationRegion (CMI1, GeneralPurposeIo, Zero, One)
    OperationRegion (CMI2, GeneralPurposeIo, Zero, One)
    OperationRegion (CMI3, GeneralPurposeIo, Zero, One)
    OperationRegion (CMVA, GeneralPurposeIo, Zero, One)
    OperationRegion (TPIR, GeneralPurposeIo, Zero, One)
    OperationRegion (TPIA, GeneralPurposeIo, Zero, One)
    OperationRegion (WFIO, GeneralPurposeIo, Zero, One)
    Method (_REG, 2, NotSerialized) {
        If (LEqual (Arg0, 0x08)) {
            AVBL = Arg1
        }
    }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0F100000, 0x00300000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000F0 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000F0 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000F0 }
            Interrupt (ResourceConsumer, Level, ActiveHigh, Shared, ,, ) { 0x000000F0 }
        })
    }
    Name (GPIV, Zero)
    Name (GPIC, 0xEE)
    Name (GPIW, 0x1000)
    Name (GPIB, Package (0x26) {
        Zero, 0x04, 0x08, 0x0C, 0x03, Zero, 0x3C, 0x02,
        0x01C0, 0x06, 0x0200, 0x09, 0x0400, 0x0A, 0x0800, 0x0B,
        0x1000, 0x0C, 0x2000, 0x0D, One, Zero, 0x02, One,
        One, Zero, 0x02, One, 0x0C, 0x02, 0x10, 0x04,
        0xE0, 0x05, 0x0100, 0x08, One, Zero
    })
    // Matches reference SM8550 DSDT_MTP.dsl expected by qcgpio.sys
    Name (GICB, 0x17000000)
    Name (GICS, 0x00290000)
    Name (GIC0, 0x0100)
    Name (GIC1, 0x0180)
    Name (GIC2, 0x0280)
    Name (GIC3, 0x0380)
    Name (PDCE, 0x0B220010)
    Name (PDCC, 0x0B220110)
    Name (PDCM, 0x4330)
    Name (PDCV, One)
    // TZ XPU-locked GPIOs 32..39 (0x20..0x27) omitted per Aston qcom,gpios-reserved
    Name (CIPR, Package (0x5A) {
        Package (0x03) { 0x76, Zero, 0x0299 },
        Package (0x03) { 0x5A, 0x02, 0x025A },
        Package (0x03) { 0x65, 0x03, 0x0288 },
        Package (0x03) { 0x3C, 0x08, 0x023C },
        Package (0x03) { 0x43, 0x09, 0x0243 },
        Package (0x03) { 0x67, 0x0B, 0x028A },
        Package (0x03) { 0x88, 0x0E, 0x02F6 },
        Package (0x03) { 0x4E, 0x0F, 0x024E },
        Package (0x03) { 0x8A, 0x10, 0x011B },
        Package (0x03) { 0x50, 0x11, 0x0250 },
        Package (0x03) { 0x47, 0x12, 0x0247 },
        Package (0x03) { 0x3B, 0x13, 0x023B },
        Package (0x03) { 0x39, 0x19, 0x0239 },
        Package (0x03) { 0x4A, 0x1A, 0x024A },
        Package (0x03) { 0x4C, 0x1B, 0x024C },
        Package (0x03) { 0x3E, 0x1C, 0x023E },
        Package (0x03) { 0x58, 0x1F, 0x0258 },
        Package (0x03) { 0x4D, 0x28, 0x024D },
        Package (0x03) { 0x53, 0x29, 0x0253 },
        Package (0x03) { 0x56, 0x2B, 0x0256 },
        Package (0x03) { 0x4B, 0x2C, 0x024B },
        Package (0x03) { 0x5D, 0x2D, 0x025D },
        Package (0x03) { 0x60, 0x2E, 0x0283 },
        Package (0x03) { 0x40, 0x2F, 0x0240 },
        Package (0x03) { 0x6E, 0x30, 0x0291 },
        Package (0x03) { 0x59, 0x33, 0x0259 },
        Package (0x03) { 0x5F, 0x37, 0x0282 },
        Package (0x03) { 0x44, 0x38, 0x0244 },
        Package (0x03) { 0x57, 0x3B, 0x0257 },
        Package (0x03) { 0x41, 0x3C, 0x0241 },
        Package (0x03) { 0x64, 0x3E, 0x0287 },
        Package (0x03) { 0x51, 0x3F, 0x0251 },
        Package (0x03) { 0x4F, 0x43, 0x024F },
        Package (0x03) { 0x66, 0x47, 0x0289 },
        Package (0x03) { 0x52, 0x49, 0x0252 },
        Package (0x03) { 0x48, 0x4B, 0x0248 },
        Package (0x03) { 0x8C, 0x4F, 0x011D },
        Package (0x03) { 0x69, 0x52, 0x028C },
        Package (0x03) { 0x68, 0x53, 0x028B },
        Package (0x03) { 0x7E, 0x54, 0x02EC },
        Package (0x03) { 0x8E, 0x55, 0x011F },
        Package (0x03) { 0x6A, 0x56, 0x028D },
        Package (0x03) { 0x6B, 0x57, 0x028E },
        Package (0x03) { 0x3D, 0x58, 0x023D },
        Package (0x03) { 0x6F, 0x59, 0x0292 },
        Package (0x03) { 0x6C, 0x5F, 0x028F },
        Package (0x03) { 0x6D, 0x60, 0x0290 },
        Package (0x03) { 0x61, 0x62, 0x0284 },
        Package (0x03) { 0x3A, 0x63, 0x023A },
        Package (0x03) { 0x8B, 0x6B, 0x011C },
        Package (0x03) { 0x5E, 0x77, 0x0281 },
        Package (0x03) { 0x87, 0x78, 0x02F5 },
        Package (0x03) { 0x34, 0x85, 0x0234 },
        Package (0x03) { 0x54, 0x89, 0x0254 },
        Package (0x03) { 0x42, 0x94, 0x0242 },
        Package (0x03) { 0x49, 0x96, 0x0249 },
        Package (0x03) { 0x46, 0x99, 0x0246 },
        Package (0x03) { 0x35, 0x9A, 0x0235 },
        Package (0x03) { 0x45, 0x9B, 0x0245 },
        Package (0x03) { 0x36, 0x9C, 0x0236 },
        Package (0x03) { 0x37, 0x9F, 0x0237 },
        Package (0x03) { 0x38, 0xA2, 0x0238 },
        Package (0x03) { 0x74, 0xA6, 0x0297 },
        Package (0x03) { 0x77, 0xA9, 0x029A },
        Package (0x03) { 0x78, 0xAB, 0x029B },
        Package (0x03) { 0x55, 0xAC, 0x0255 },
        Package (0x03) { 0x62, 0xAE, 0x0285 },
        Package (0x03) { 0x70, 0xB0, 0x0293 },
        Package (0x03) { 0x33, 0xB1, 0x0233 },
        Package (0x03) { 0x72, 0xB5, 0x0295 },
        Package (0x03) { 0x73, 0xB6, 0x0296 },
        Package (0x03) { 0x75, 0xB9, 0x0298 },
        Package (0x03) { 0x5B, 0xBB, 0x025B },
        Package (0x03) { 0x7B, 0xBC, 0x029E },
        Package (0x03) { 0x7F, 0xBE, 0x02ED },
        Package (0x03) { 0x71, 0xBF, 0x0294 },
        Package (0x03) { 0x80, 0xC0, 0x02EE },
        Package (0x03) { 0x81, 0xC1, 0x02EF },
        Package (0x03) { 0x85, 0xC4, 0x02F3 },
        Package (0x03) { 0x86, 0xC5, 0x02F4 },
        Package (0x03) { 0x32, 0xC6, 0x0232 },
        Package (0x03) { 0x63, 0xC7, 0x0286 },
        Package (0x03) { 0x31, 0xC8, 0x0231 },
        Package (0x03) { 0x30, 0xC9, 0x0230 },
        Package (0x03) { 0x7D, 0xCB, 0x5F },
        Package (0x03) { 0x8D, 0xCD, 0x011E },
        Package (0x03) { 0x89, 0xCE, 0x02F7 },
        Package (0x03) { 0x2F, 0xCF, 0x022F },
        Package (0x03) { 0x79, 0xD0, 0x029C },
        Package (0x03) { 0x7A, 0xD1, 0x029D }
    })

    Method (_DSM, 4, Serialized) {
        Local0 = ToBuffer (Arg0)
        If (LEqual (Local0, ToUUID ("4f248f40-d5e2-499f-834c-27758ea1cd3f"))) {
            If (LEqual (ToInteger (Arg2), Zero)) {
                Return (Buffer (One) { 0x01 })
            }
        }
        If (LEqual (Local0, ToUUID ("98b9b2a4-1663-4a5f-82f2-c6c99a394726"))) {
            Switch (ToInteger (Arg2)) {
                Case (Zero) {
                    If (LEqual (ToInteger (Arg1), Zero)) { Return (Buffer (One) { 0x1F }) }
                    Return (Buffer (One) { 0x00 })
                }
                Case (One) { Return (GPIV) }
                Case (0x02) { Return (GPIC) }
                Case (0x03) { Return (GPIW) }
                Case (0x04) { Return (GPIB) }
            }
        }
        If (LEqual (Local0, ToUUID ("921b0fd4-567c-43a0-bb14-2648f7b2a18c"))) {
            Switch (ToInteger (Arg2)) {
                Case (Zero) {
                    If (LEqual (ToInteger (Arg1), Zero)) { Return (Buffer (0x02) { 0xFF, 0x0F }) }
                    Return (Buffer (One) { 0x00 })
                }
                Case (One) { Return (PDCV) }
                Case (0x02) { Return (CIPR) }
                Case (0x03) { Return (PDCE) }
                Case (0x04) { Return (PDCC) }
                Case (0x05) { Return (PDCM) }
                Case (0x06) { Return (GICB) }
                Case (0x07) { Return (GICS) }
                Case (0x08) { Return (GIC0) }
                Case (0x09) { Return (GIC1) }
                Case (0x0A) { Return (GIC2) }
                Case (0x0B) { Return (GIC3) }
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}

}