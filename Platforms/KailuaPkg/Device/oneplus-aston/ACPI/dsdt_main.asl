DefinitionBlock ("", "DSDT", 2, "QCOMM ", "SM8550  ", 0x00000006) {

Scope (\_SB) {
    // Global variables and configurations
    Name (PSUB, "MTP08550")
    Name (PEPI, Zero)
    Name (SOID, 0x00000207)
    Name (STOR, One) // 1 = UFS (used by SOCP and QCSP)
    Name (SIDS, "899800000000000")
    Name (SIDV, 0x00020000)
    Name (SVMJ, 0x0002)
    Name (SVMI, Zero)
    Name (SDFE, 0xFFFF)
    Name (SFES, "899800000000000")
    Name (SIDM, 0x0000000FFFFFFFFF)
    Name (SUFS, 0xFFFFFFFF)
    Name (PUS4, 0xFFFFFFFF)
    Name (SUS4, 0xFFFFFFFF)
    Name (SIDT, 0xFFFFFFFF)
    Name (SOSN, 0xAAAAAAAABBBBBBBB)
    Name (PLST, 0xFFFFFFFF)
    Name (EMUL, Zero) // 0 = real silicon (UFS0 aliases EMUL)
    Name (SJTG, 0xFFFFFFFF)

    // Aston 16GB RMTFS region; UEFI must reserve RMTB/RFMB/RFAB and patch RFMB/RFAB (and RMTB if relocated)
    Name (RMTB, 0xE8100000)
    Name (RMTX, 0x00280000)
    Name (RFMB, 0xCCCCCCCC)
    Name (RFMS, 0xDDDDDDDD)
    Name (RFAB, 0xEEEEEEEE)
    Name (RFAS, 0x77777777)

    // Placeholder for UEFI-patched TA memory (do not hardcode qtee_mem 0xD8300000)
    Name (TCMA, 0xDEADBEEF)
    Name (TCML, 0xBEEFDEAD)

    Name (SOSI, 0xDEADBEEFFFFFFFFF)
    // Keep PRP0 = 0xFFFFFFFF at boot; QPPX._HPE enables PCI0 after PHY/clocks/link init
    Name (PRP0, 0xFFFFFFFF)
    Name (PRP1, 0xFFFFFFFF)
    Name (FPID, Zero)

    Name (PCF1, Buffer (One) { 0x00 })
    Name (ONOT, Zero)
    Name (CCST, Buffer (One) { 0x02 })
    // Aston has ssphy@88e8000 disabled (dwc3 maximum-speed = "high-speed"); force USB 2.0 HS mode
    Name (HSFL, Buffer (One) { 0x01 })
    Name (DPP0, Buffer (One) { 0x00 })
    Name (DPP1, Buffer (One) { 0x00 })
    Name (QUFN, Zero)
    Name (MPP0, Buffer (One) { 0x00 })
    Name (MPP1, Buffer (One) { 0x00 })
    Name (HPDB, Zero)
    Name (HPDS, Buffer (One) { 0x00 })
    Name (PINA, Zero)
    Name (DPPN, 0x0D)
    Name (PORT, Buffer (One) { 0x02 })
    Name (HIRQ, Buffer (One) { 0x00 })
    Name (USBC, Buffer (One) { 0x0B })
    Name (MUXC, Buffer (One) { 0x00 })
    Name (ESNL, 0x14)
    Name (DBFL, 0x1E)

    Method (PHRV, 0, Serialized)
    {
        Return (FPID)
    }
}

// Includes modules
Include ("dsdt_core.asl")
Include ("dsdt_power.asl")
Include ("dsdt_multimedia.asl")
Include ("dsdt_connectivity.asl")
Include ("dsdt_peripherals.asl")
Include ("dsdt_thermal.asl")

}