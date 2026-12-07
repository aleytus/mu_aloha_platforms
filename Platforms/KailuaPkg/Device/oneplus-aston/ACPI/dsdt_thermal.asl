Scope (\_SB) {

// Omit _HID ("QCOM0C5A") / _UID so Windows inbox ACPI\ThermalZone (thermal.sys) binds and polls _TMP/_PSV/_CRT.
// Re-add Name (_HID, "QCOM0C5A") and Name (_UID, 0x64) only if your QCOM driver pack explicitly provides a QCOM0C5A driver.
ThermalZone (TZ99) {
    Name (_PSL, Package (0x08) {
        \_SB.SYSM.CLS0.CPU0,
        \_SB.SYSM.CLS0.CPU1,
        \_SB.SYSM.CLS0.CPU2,
        \_SB.SYSM.CLS1.CPU0,
        \_SB.SYSM.CLS1.CPU1,
        \_SB.SYSM.CLS1.CPU2,
        \_SB.SYSM.CLS1.CPU3,
        \_SB.SYSM.CLS2.CPU0
    })
    Name (_TZD, Package (0x0C) {
        \_SB.SYSM.CLS0.CPU0,
        \_SB.SYSM.CLS0.CPU1,
        \_SB.SYSM.CLS0.CPU2,
        \_SB.SYSM.CLS1.CPU0,
        \_SB.SYSM.CLS1.CPU1,
        \_SB.SYSM.CLS1.CPU2,
        \_SB.SYSM.CLS1.CPU3,
        \_SB.SYSM.CLS2.CPU0,
        \_SB.PEP0,
        \_SB.GPU0,
        \_SB.CSW0,
        \_SB.GPU0.MON0
    })

    // TSENS0 TM status registers (tsens0@c271000: reg[0] = TM base 0x0C271000 + 0xA0; reg[1] 0x0C222000 is SROT):
    // sensor 0 = aoss-0, sensors 1..15 = cpuss-0..3 + cpu-1-0..10 (Gold/Prime CPUs)
    OperationRegion (TS0M, SystemMemory, 0x0C2710A0, 0x40)
    Field (TS0M, DWordAcc, NoLock, Preserve) {
        S000, 32,
        S001, 32,
        S002, 32,
        S003, 32,
        S004, 32,
        S005, 32,
        S006, 32,
        S007, 32,
        S008, 32,
        S009, 32,
        S010, 32,
        S011, 32,
        S012, 32,
        S013, 32,
        S014, 32,
        S015, 32
    }

    // TSENS1 TM status registers (tsens1@c272000: reg[0] = TM base 0x0C272000 + 0xA0; reg[1] 0x0C223000 is SROT):
    // 0 = aoss-1, 1..3 = cpu-0-0..2 (Silver), 4..7 = nspss-0..3 (CDSP), 8 = video, 9 = ddr, 10..13 = mdmss-0..3, 14..15 = camera-0..1
    OperationRegion (TS1M, SystemMemory, 0x0C2720A0, 0x40)
    Field (TS1M, DWordAcc, NoLock, Preserve) {
        S100, 32,
        S101, 32,
        S102, 32,
        S103, 32,
        S104, 32,
        S105, 32,
        S106, 32,
        S107, 32,
        S108, 32,
        S109, 32,
        S110, 32,
        S111, 32,
        S112, 32,
        S113, 32,
        S114, 32,
        S115, 32
    }

    // TSENS2 TM status registers (tsens2@c273000: reg[0] = TM base 0x0C273000 + 0xA0; reg[1] 0x0C224000 is SROT):
    // 0 = aoss-2, sensors 1..8 = gpuss-0..7 (GPU)
    OperationRegion (TS2M, SystemMemory, 0x0C2730A0, 0x24)
    Field (TS2M, DWordAcc, NoLock, Preserve) {
        S200, 32,
        S201, 32,
        S202, 32,
        S203, 32,
        S204, 32,
        S205, 32,
        S206, 32,
        S207, 32,
        S208, 32
    }

    Method (CNVT, 1, NotSerialized) {
        Local0 = ToInteger (Arg0)
        If (LOr (LEqual (Local0, 0xFFFFFFFF), LEqual (And (Local0, 0x00200000), Zero))) {
            Return (Zero)
        }
        Local1 = And (Local0, 0x0FFF)
        If (LNotEqual (And (Local1, 0x0800), Zero)) {
            Local2 = (0x1000 - Local1)
            If (LGreater (Local2, 400)) {
                Return (Zero)
            }
            Return ((2732 - Local2))
        }
        If (LGreater (Local1, 1500)) {
            Return (Zero)
        }
        Return ((2732 + Local1))
    }

    // Returns max valid SoC temperature across all TSENS0/1/2 TM sensors in deci-Kelvin; fallback ~36.85 C
    Method (_TMP, 0, Serialized) {
        Local0 = Zero

        Local1 = CNVT (S000)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S001)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S002)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S003)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S004)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S005)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S006)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S007)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S008)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S009)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S010)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S011)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S012)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S013)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S014)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S015)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }

        Local1 = CNVT (S100)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S101)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S102)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S103)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S104)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S105)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S106)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S107)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S108)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S109)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S110)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S111)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S112)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S113)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S114)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S115)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }

        Local1 = CNVT (S200)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S201)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S202)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S203)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S204)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S205)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S206)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S207)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }
        Local1 = CNVT (S208)
        If (LGreater (Local1, Local0)) { Local0 = Local1 }

        If (LEqual (Local0, Zero)) {
            Return (0x0C1C)
        }
        Return (Local0)
    }

    // Passive trip 90.0 C (3632 dK), Critical trip 110.0 C (3832 dK; below DTS 115 C hardware reset)
    Name (TPSV, 0x0E30)
    Method (_PSV, 0, NotSerialized) { Return (\_SB.TZ99.TPSV) }

    Name (TCRT, 0x0EF8)
    Method (_CRT, 0, NotSerialized) { Return (\_SB.TZ99.TCRT) }

    Name (TTC1, 0x04)
    Method (_TC1, 0, NotSerialized) { Return (\_SB.TZ99.TTC1) }

    Name (TTC2, 0x03)
    Method (_TC2, 0, NotSerialized) { Return (\_SB.TZ99.TTC2) }

    Name (TTSP, 0x0A)
    Method (_TSP, 0, NotSerialized) { Return (\_SB.TZ99.TTSP) }

    // Poll every 5 seconds (50 * 0.1 s)
    Name (_TZP, 0x32)
    Method (_DEP, 0, NotSerialized) {
        Return (Package (0x01) { \_SB.PEP0 })
    }
}

}