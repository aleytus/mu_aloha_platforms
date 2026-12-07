Scope (\_SB) {

Device (UFS0) {
    Method (_STA, 0, NotSerialized) {
        If (LEqual (\_SB.STOR, One)) { Return (0x0F) }
        Return (Zero)
    }
    Name (_HID, "QCOM24A5")
    Alias (\_SB.PSUB, _SUB)
    Alias (\_SB.EMUL, EMUL)
    Name (_UID, Zero)
    Name (_CCA, One)
    Name (_DEP, Package (One) { \_SB.PEP0 })

    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x01D84000, 0x0001C000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000129 }
        })
    }

    Device (DEV0) {
        Method (_ADR, 0, NotSerialized) { Return (0x08) }
        Method (_RMV, 0, NotSerialized) { Return (Zero) }
    }
}

Device (SPI4) {
    Name (_HID, "QCOM0C0E")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 5)
    Name (_CCA, Zero)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.QGP1, \_SB.MMU0 })
    Name (_STR, Unicode ("QUP_1_SE_4"))
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00A90000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000185 }
        })
    }

    // Note: SYNA3706 uses Synaptics TouchCom V1 protocol ("synaptics,tcm-spi-hbp"), not HID-over-SPI;
    // requires a custom Windows driver (inbox HIDSPICX will not bind).
    Device (TS0) {
        Name (_HID, "SYNA3706")
        Name (_UID, Zero)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.SPI4, \_SB.ABD })

        Name (_DSD, Package (0x02) {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "spb-device-type", "touchscreen" },
                Package () { "compatible", "synaptics,tcm-spi-hbp" },
                Package () { "touchpanel,panel-coords", Package() { 20224, 44480 } },
                Package () { "touchpanel,tx-rx-num", Package() { 17, 38 } },
                Package () { "touchpanel,tp_ic_type", 0x02 }
            }
        })

        Field (\_SB.GIO0.TPIR, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 24 }),
            TRST, 1
        }
        Field (\_SB.GIO0.TPIA, ByteAcc, NoLock, Preserve) {
            Connection (GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 10 }),
            TAVD, 1
        }

        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                SpiSerialBusV2 (0x0000, PolarityLow, FourWireMode, 0x08, ControllerInitiated, 19000000, ClockPolarityLow, ClockPhaseFirst, "\\_SB.SPI4", 0x00, ResourceConsumer, , Exclusive, )
                // Use Exclusive (not ExclusiveAndWake): _PS3 + PEP0.LPXC cut LDO4_B/TAVD/TRST, so ActiveLow wake risks ESD clamp interrupt storms in D3.
                GpioInt (Level, ActiveLow, Exclusive, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 25 }
            })
        }

        Name (PGID, Buffer (0x0E) { "\\_SB.SPI4.TS0" })
        Name (DBUF, Buffer (\_SB.DBFL) {})
        CreateByteField (DBUF, Zero, STAT)
        CreateByteField (DBUF, One, LEN)
        CreateByteField (DBUF, 0x02, DVAL)
        CreateField (DBUF, 0x18, 0xA0, DEID)

        Method (_STA, 0, NotSerialized) { Return (0x0F) }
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
                TRST = Zero
                TAVD = One
                Sleep (200)
                TRST = One
                Sleep (100)
            }
        }

        Method (_PS3, 0, Serialized) {
            If (\_SB.GIO0.AVBL) {
                TRST = Zero
                TAVD = Zero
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
    }
}

// Disabled by default while its only child HAL0 (AKM09970) has no inbox Windows driver.
// PEP0.BSRC (I2C9) and PEP0.LPXC (HAL0 LDO1_B 1.8V, kept in LPM in D3 for wake) are ready when both _STA methods are set to 0x0F.
Device (I2C9) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 10)
    Name (_CCA, Zero)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_2_SE_1"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00884000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000267 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    // Disabled by default until a native Windows KMDF driver for AKM09970 is present
    Device (HAL0) {
        Name (_HID, "AKM09970")
        Name (_UID, Zero)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C9, \_SB.ABD })
        Name (_DSD, Package (0x02) {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "oplus,dhall-ak09970" },
                Package () { "threeaxis_hall_support", One }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0010, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C9", 0x00, ResourceConsumer, , Exclusive, )
                GpioInt (Level, ActiveLow, ExclusiveAndWake, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 17 }
            })
        }
        Name (PGID, Buffer (0x0F) { "\\_SB.I2C9.HAL0" })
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
                Sleep (5)
            }
        }
        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
    }
}

// Disabled by default: QUP_2_SE_2 (i2c@888000, Pixelworks Iris 7P @ 0x26 / 0x22 in stock DTS).
// Kept disabled so UEFI ABYP bypass configuration is not disturbed; PEP0.BSRC (IC10) is ready when enabled.
Device (IC10) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 11)
    Name (_CCA, Zero)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_2_SE_2"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00888000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000268 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    Device (IRS0) {
        Name (_HID, "PXLW0007")
        Name (_UID, Zero)
        Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.IC10 })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0026, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.IC10", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }

    Device (IRS1) {
        Name (_HID, "PXLW0008")
        Name (_UID, Zero)
        Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.IC10 })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0022, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.IC10", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }
}

// Disabled by default: QUP_2_SE_4 (i2c@890000, OPLUS sc8517 SVOOC charge pump @ 0x69 in stock DTS, IRQ GPIO 9).
// PEP0.BSRC (IC12) and GIO0.CIPR (GPIO 9 -> 0x243) are ready when enabled.
Device (IC12) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 13)
    Name (_CCA, Zero)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_2_SE_4"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00890000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x0000026A }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    Device (CHG0) {
        Name (_HID, "OPLS8517")
        Name (_UID, Zero)
        Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.GIO0, \_SB.IC12 })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0069, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.IC12", 0x00, ResourceConsumer, , Exclusive, )
                GpioInt (Edge, ActiveLow, Exclusive, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 9 }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }
}

// Disabled by default while its only child NFC0 (NXP1001) has no inbox Windows NCI driver.
// PEP0.BSRC (I2C0) and PEP0.LPXC (NFC0 LDO15_B 1.8V) are ready when both _STA methods are set to 0x0F.
Device (I2C0) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 1)
    Name (_CCA, Zero)
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_1_SE_0"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00A80000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000181 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    // Disabled by default: NXP1001 requires an OEM/NXP Windows NCI driver (no inbox driver)
    Device (NFC0) {
        Name (_HID, "NXP1001")
        Name (_UID, Zero)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C0, \_SB.ABD })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0028, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C0", 0x00, ResourceConsumer, , Exclusive, )
                // GPIO 55 (0x37) is mapped in GIO0.CIPR { 0x5F, 0x37, 0x0282 }; SN220T NCI IRQ is Level ActiveHigh (PullDown when idle/off).
                GpioInt (Level, ActiveHigh, Exclusive, PullDown, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 55 }
                // GpioIo #0 = VEN (GPIO 30, enable-gpios) for compatibility with Windows NXP1001 NCI drivers; GpioIo #1 = CLK_REQ (GPIO 31)
                GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 30 }
                GpioIo (Exclusive, PullUp, 0x0000, 0x0000, IoRestrictionInputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 31 }
            })
        }

        Name (PGID, Buffer (0x0F) { "\\_SB.I2C0.NFC0" })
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
        }

        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }

        Method (_DSM, 4, Serialized) {
            If (LEqual (ToBuffer (Arg0), ToUUID ("26257549-9271-4ca4-bb43-c4899d5a483c"))) {
                Switch (ToInteger (Arg2)) {
                    Case (Zero) { Return (Buffer () { 0x03 }) }
                    Case (One) { Return (One) }
                }
            }
            Return (Buffer () { 0x00 })
        }
    }
}

// Disabled by default: i2c_master_hub_0 (0x00988000) is not a QUPv3 wrap SE (no GPI DMA, uses gcc_qupv3_i2c_core_clk / s2_clk
// and GPIO 20/21; omitted from PEP0.BSRC because DSDT_MTP qcpep does not define i2c_hub clocks).
// PEP0.LPXC rails are wired for MUX0 (BOB1) and FM0 (L15B/L16B); BYB0 is managed by ADSP.
Device (I2C2) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 0x13)
    Name (_CCA, Zero)
    Name (_DEP, Package (0x01) { \_SB.PEP0 })
    Name (_STR, Unicode ("I2C_HUB_SE_2"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00988000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000001F2 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    Device (MUX0) {
        Name (_HID, "FSA4480")
        Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.I2C2, \_SB.ABD })
        Name (_DSD, Package (0x02) {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "fcs,fsa4480" },
                Package () { "mode-switch", One },
                Package () { "orientation-switch", One }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x42, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C2", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Name (PGID, Buffer (0x0F) { "\\_SB.I2C2.MUX0" })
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
        }
        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
    }

    Device (FM0) {
        Name (_HID, "RTC6226")
        Name (_UID, Zero)
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C2, \_SB.ABD })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0064, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C2", 0x00, ResourceConsumer, , Exclusive, )
                GpioInt (Edge, ActiveLow, Exclusive, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 15 }
            })
        }
        Name (PGID, Buffer (0x0E) { "\\_SB.I2C2.FM0" })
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
        }
        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
    }

    Device (BYB0) {
        Name (_HID, "TPS61280")
        Name (_UID, Zero)
        Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.GIO0, \_SB.I2C2 })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0075, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.I2C2", 0x00, ResourceConsumer, , Exclusive, )
                // GPIO 63 is oplus,id-gpio (input-enable in Aston stock DTS)
                GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionInputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 63 }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }
}

// Disabled by default: i2c_master_hub_0 SE5 (0x00994000, IRQ 0x1F5, GPIO 6/7) hosting OPLUS sc2201 UFCS IC (@ 0x72 in pure stock DTS).
// Omitted from PEP0.BSRC because DSDT_MTP qcpep does not define i2c_hub clocks (requires UEFI/clock init if enabled).
Device (IC15) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 0x16)
    Name (_CCA, Zero)
    Name (_DEP, Package (0x01) { \_SB.PEP0 })
    Name (_STR, Unicode ("I2C_HUB_SE_5"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00994000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000001F5 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    Device (UFC0) {
        Name (_HID, "OPLS2201")
        Name (_UID, Zero)
        Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.GIO0, \_SB.IC15 })
        Name (_DSD, Package (0x02) {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "oplus,sc2201-ufcs" }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                I2cSerialBusV2 (0x0072, ControllerInitiated, 400000, AddressingMode7Bit, "\\_SB.IC15", 0x00, ResourceConsumer, , Exclusive, )
                // GPIO 18 (0x12) is mapped in GIO0.CIPR { 0x47, 0x12, 0x0247 }; GPIO 66 is ufcs_en-gpio.
                GpioInt (Edge, ActiveLow, Exclusive, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 18 }
                GpioIo (Exclusive, PullDown, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 66 }
            })
        }
        Method (_STA, 0, NotSerialized) { Return (Zero) }
    }
}

Device (SPI1) {
    Name (_HID, "QCOM0C0E")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 2)
    Name (_CCA, Zero)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.QGP1, \_SB.MMU0 })
    Name (_STR, Unicode ("QUP_1_SE_1"))
    // Disabled: GPIO 32..39 (qup1_se1) are TrustZone XPU-locked per DTS gpio-reserved-ranges = <32 8>
    // (PEP0.BSRC for \_SB.SPI1 and PEP0.LPXC for FP0 are ready once TZ unlocks qup1_se1).
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00A84000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000182 }
        })
    }

    // Aston DTS fingerprint_dev uses GPIO 40 (uff,gpio_irq), GPIO 42 (uff,gpio_reset), and L14B 3.008V
    Device (FP0) {
        Name (_HID, "GXFP5187")
        Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.GIO0, \_SB.SPI1, \_SB.ABD })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                SpiSerialBusV2 (0x0000, PolarityLow, FourWireMode, 0x08, ControllerInitiated, 9600000, ClockPolarityLow, ClockPhaseFirst, "\\_SB.SPI1", 0x00, ResourceConsumer, , Exclusive, )
                GpioInt (Edge, ActiveHigh, ExclusiveAndWake, PullDown, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 40 }
                GpioIo (Exclusive, PullNone, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 42 }
            })
        }
        Name (PGID, Buffer (0x0E) { "\\_SB.SPI1.FP0" })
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
        }
        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
    }
}

// Disabled by default: Consumer IR Blaster (oplus,kookong_ir_spi on spi@88c000 / QUP_2_SE_3, L9B 3.0V).
// PEP0.BSRC (SP11) and PEP0.LPXC (IR0 LDO9_B) are ready when both _STA methods are set to 0x0F.
Device (SP11) {
    Name (_HID, "QCOM0C0E")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 12)
    Name (_CCA, Zero)
    Name (_DEP, Package () { \_SB.PEP0, \_SB.QGP2, \_SB.MMU0 })
    Name (_STR, Unicode ("QUP_2_SE_3"))
    Method (_STA, 0, NotSerialized) { Return (Zero) }
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x0088C000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000269 }
        })
    }

    Device (IR0) {
        Name (_HID, "KOIR0001")
        Name (_UID, Zero)
        Name (_DEP, Package (0x03) { \_SB.PEP0, \_SB.SP11, \_SB.ABD })
        Name (_DSD, Package (0x02) {
            ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
            Package () {
                Package () { "compatible", "oplus,kookong_ir_spi" }
            }
        })
        Method (_CRS, 0, NotSerialized) {
            Return (ResourceTemplate () {
                SpiSerialBusV2 (0x0000, PolarityLow, FourWireMode, 0x08, ControllerInitiated, 5000000, ClockPolarityLow, ClockPhaseFirst, "\\_SB.SP11", 0x00, ResourceConsumer, , Exclusive, )
            })
        }
        Name (PGID, Buffer (0x0E) { "\\_SB.SP11.IR0" })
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
        }
        Method (_PS3, 0, Serialized) {
            STAT = Zero
            LEN = 0x15
            DEID = Buffer (\_SB.ESNL) {}
            DVAL = 0x03
            DEID = PGID
            If (\_SB.ABD.AVBL) {
                \_SB.PEP0.FLD0 = DBUF
            }
        }
    }
}

Device (UR15) {
    Name (_HID, "QCOM0C16")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 15)
    Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.GIO0 })
    Name (_CCA, Zero)
    Name (_STR, Unicode ("QUP_2_SE_6,4W,BT"))
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00898000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x000001ED }
            // UART14 RX (GPIO 79) idles high; use PullUp + ExclusiveAndWake to match BTH0._PRW and sm8550.dtsi
            GpioInt (Edge, ActiveLow, ExclusiveAndWake, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 0x004F }
        })
    }
    Method (_STA, 0, NotSerialized) { Return (0x0B) }
}

Device (BTH0) {
    Name (_HID, "QCOM0C6B")
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package (0x04) { \_SB.PEP0, \_SB.PMIC, \_SB.GIO0, \_SB.UR15 })
    Name (_PRW, Package (0x02) { Zero, Zero })
    Name (_S4W, 0x02)
    Name (_S0W, 0x02)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            UartSerialBusV2 (0x0001C200, DataBitsEight, StopBitsOne, 0xC0, LittleEndian, ParityTypeNone, FlowControlHardware, 0x20, 0x20, "\\_SB.UR15", 0x00, ResourceConsumer, , Exclusive, )
            GpioIo (Exclusive, PullDown, 0x0000, 0x0000, IoRestrictionNone, "\\_SB.GIO0", 0x00, ResourceConsumer, , ) { 81 }
        })
    }
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
}

Device (I2C8) {
    Name (_HID, "QCOM0C10")
    Name (_CID, "QCOMFFEA")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, 9)
    Name (_CCA, Zero)
    // Match DSDT_MTP.dsl I2C controllers: only depend on PEP0 so QGP2/MMU0 issues cannot block BAT0/ADP1
    Name (_DEP, Package (One) { \_SB.PEP0 })
    Name (_STR, Unicode ("QUP_2_SE_0"))
    Mutex (BMTX, 0)
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            Memory32Fixed (ReadWrite, 0x00880000, 0x00004000)
            Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x00000195 }
        })
    }
    Name (CLKD, Package (0x04) {
        Package (0x07) { Zero, 0x4B00, 0x64,   0x07, 0x1A, 0x0A, 0x0B },
        Package (0x07) { Zero, 0x4B00, 0x0190, 0x02, 0x18, 0x05, 0x0C },
        Package (0x07) { Zero, 0x4B00, 0x03E8, One,  0x12, 0x03, 0x09 },
        Package (0x07) { Zero, Zero,   Zero,   Zero, Zero, Zero, Zero }
    })

    // OperationRegion resides in I2C8 scope so _REG(9, Arg1) updates \_SB.I2C8.AVBL
    // Note: relies on UEFI configuring GPIO 0/1 to qup2_se0_mirb pinmux.
    OperationRegion (BTRG, GenericSerialBus, Zero, 0x100)
    Name (AVBL, Zero)
    Method (_REG, 2, NotSerialized) {
        If (LEqual (Arg0, 0x09)) {
            AVBL = Arg1
            If (LEqual (Arg1, One)) {
                Notify (\_SB.I2C8.BAT0, 0x81)
                Notify (\_SB.I2C8.BAT0, 0x80)
                Notify (\_SB.ADP1, 0x80)
            }
        }
    }

    Device (BAT0) {
        Name (_HID, EisaId ("PNP0C0A"))
        Name (_UID, Zero)
        Name (_DEP, Package (0x02) { \_SB.PEP0, \_SB.I2C8 })
        Name (LSTS, 0xFF)
        Name (LSTB, Zero)
        Name (LDCP, 2750)
        Name (LVOL, 0xFFFFFFFF)
        Name (LRMC, 0xFFFFFFFF)

        Name (FBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (DBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (BBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (CBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (RBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (SBUF, Buffer (4) { 0, 0, 0, 0 })
        Name (BIFP, Package (0x0D) { One, 2750, 2750, One, 7740, 275, 137, One, One, "BQ28Z610", "1234", "Li-Po", "OnePlus" })
        Name (BSTP, Package (0x04) { Zero, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF })

        // cmbatt.sys uses GenericSerialBus OpRegion; do not claim Exclusive I2C in _CRS
        Method (_CRS, 0, NotSerialized) {
            Return (Buffer (0x02) { 0x79, 0x00 })
        }

        // TI BQ28Z610 standard registers: 0x08=Voltage, 0x0A=BatteryStatus, 0x0C=Current, 0x10=RemainingCapacity, 0x12=FullChargeCapacity, 0x3C=DesignCapacity
        Field (\_SB.I2C8.BTRG, BufferAcc, NoLock, Preserve) {
            Connection (I2cSerialBusV2 (0x0055, ControllerInitiated, 100000, AddressingMode7Bit, "\\_SB.I2C8", 0x00, ResourceConsumer, , Exclusive, )),
            AccessAs (BufferAcc, AttribBytes (2)),
            Offset (0x08), BVOL, 16,
            Offset (0x0A), BSTS, 16,
            Offset (0x0C), BCUR, 16,
            Offset (0x10), BRC, 16,
            Offset (0x12), FCC, 16,
            Offset (0x3C), DCAP, 16
        }

        Method (_STA, 0, NotSerialized) { Return (0x1F) }
        Method (_PCL, 0, NotSerialized) { Return (Package () { \_SB }) }

        Method (_BIF, 0, Serialized) {
            Local1 = 2750 // Fallback 2S1P 2750 mAh @ 7.74V (~21.3 Wh)
            Local0 = 2750
            Local6 = 7740
            Local5 = Zero
            If (\_SB.I2C8.AVBL) {
                If (LEqual (Acquire (\_SB.I2C8.BMTX, 0x03E8), Zero)) {
                    Store (0xFF, Index (DBUF, Zero))
                    Store (0xFF, Index (FBUF, Zero))
                    DBUF = DCAP
                    FBUF = FCC
                    Local5 = One
                    Release (\_SB.I2C8.BMTX)
                }
                If (Local5) {
                    If (LAnd (LGreaterEqual (SizeOf (DBUF), 4), LAnd (LEqual (DerefOf (DBUF [0]), Zero), LGreaterEqual (DerefOf (DBUF [1]), 0x02)))) {
                        Local7 = (DerefOf (DBUF [2]) | (DerefOf (DBUF [3]) << 8))
                        If (LAnd (LGreater (Local7, 100), LNotEqual (Local7, 0xFFFF))) {
                            Local1 = Local7
                            LDCP = Local7
                        }
                    }
                    If (LGreater (Local1, 4000)) {
                        Local6 = 3870
                    }
                    Local0 = Local1
                    If (LAnd (LGreaterEqual (SizeOf (FBUF), 4), LAnd (LEqual (DerefOf (FBUF [0]), Zero), LGreaterEqual (DerefOf (FBUF [1]), 0x02)))) {
                        Local7 = (DerefOf (FBUF [2]) | (DerefOf (FBUF [3]) << 8))
                        If (LAnd (LGreater (Local7, 100), LNotEqual (Local7, 0xFFFF))) {
                            Local0 = Local7
                        }
                    }
                }
            }
            Divide (Local1, 10, , Local2)
            Divide (Local1, 20, , Local3)
            BIFP [One]  = Local1
            BIFP [0x02] = Local0
            BIFP [0x04] = Local6
            BIFP [0x05] = Local2
            BIFP [0x06] = Local3
            Return (BIFP)
        }

        Method (_BST, 0, Serialized) {
            Local0 = LVOL
            Local1 = 0xFFFFFFFF
            Local2 = LRMC
            Local3 = LSTB
            Local6 = Zero
            Local7 = Zero

            If (\_SB.I2C8.AVBL) {
                If (LEqual (Acquire (\_SB.I2C8.BMTX, 0x03E8), Zero)) {
                    Store (0xFF, Index (BBUF, Zero))
                    Store (0xFF, Index (CBUF, Zero))
                    Store (0xFF, Index (RBUF, Zero))
                    BBUF = BVOL
                    CBUF = BCUR
                    RBUF = BRC

                    If (LAnd (LGreaterEqual (SizeOf (BBUF), 4), LAnd (LEqual (DerefOf (BBUF [0]), Zero), LGreaterEqual (DerefOf (BBUF [1]), 0x02)))) {
                        Local5 = (DerefOf (BBUF [2]) | (DerefOf (BBUF [3]) << 8))
                        If (LAnd (LNotEqual (Local5, Zero), LNotEqual (Local5, 0xFFFF))) {
                            Local0 = Local5
                            LVOL = Local5
                        }
                    }

                    If (LAnd (LGreaterEqual (SizeOf (RBUF), 4), LAnd (LEqual (DerefOf (RBUF [0]), Zero), LGreaterEqual (DerefOf (RBUF [1]), 0x02)))) {
                        Local5 = (DerefOf (RBUF [2]) | (DerefOf (RBUF [3]) << 8))
                        If (LNotEqual (Local5, 0xFFFF)) {
                            Local2 = Local5
                            LRMC = Local5
                        }
                    }

                    If (LAnd (LGreaterEqual (SizeOf (CBUF), 4), LAnd (LEqual (DerefOf (CBUF [0]), Zero), LGreaterEqual (DerefOf (CBUF [1]), 0x02)))) {
                        Local4 = (DerefOf (CBUF [2]) | (DerefOf (CBUF [3]) << 8))
                        If (LEqual (Local4, 0x8000)) {
                            Local1 = 0xFFFFFFFF
                        } ElseIf (LGreater (Local4, 0x7FFF)) {
                            Local1 = (0x10000 - Local4)
                            Local3 = One
                            Local6 = One
                            Local7 = One
                        } ElseIf (LGreater (Local4, Zero)) {
                            Local1 = Local4
                            Local3 = 0x02
                            Local6 = One
                            Local7 = One
                        } Else {
                            Local1 = Zero
                        }
                    }

                    If (LEqual (Local7, Zero)) {
                        Store (0xFF, Index (SBUF, Zero))
                        SBUF = BSTS
                        If (LAnd (LGreaterEqual (SizeOf (SBUF), 4), LAnd (LEqual (DerefOf (SBUF [0]), Zero), LGreaterEqual (DerefOf (SBUF [1]), 0x02)))) {
                            Local5 = (DerefOf (SBUF [2]) | (DerefOf (SBUF [3]) << 8))
                            If (LNotEqual (Local5, 0xFFFF)) {
                                If (LEqual (And (Local5, 0x0040), Zero)) {
                                    Local3 = 0x02
                                } ElseIf (LOr (LNotEqual (And (Local5, 0x0020), Zero), LEqual (Local1, Zero))) {
                                    Local3 = Zero
                                } Else {
                                    Local3 = One
                                }
                                Local6 = One
                            }
                        }
                    }

                    Release (\_SB.I2C8.BMTX)

                    If (LAnd (LEqual (Local6, Zero), LEqual (Local1, Zero))) {
                        Local3 = Zero
                        Local6 = One
                    }
                }
            }

            If (Local6) {
                Divide (LDCP, 20, , Local4)
                If (LAnd (LEqual (Local3, One), LAnd (LNotEqual (Local2, 0xFFFFFFFF), LLessEqual (Local2, Local4)))) {
                    Local3 |= 0x04
                }
                LSTB = Local3
                If (LNotEqual (Local3, LSTS)) {
                    LSTS = Local3
                    Notify (\_SB.ADP1, 0x80)
                }
            }

            BSTP [Zero] = Local3
            BSTP [One]  = Local1
            BSTP [0x02] = Local2
            BSTP [0x03] = Local0
            Return (BSTP)
        }
    }
}

Device (BTNS) {
    Name (_HID, "ACPI0011")
    Alias (\_SB.PSUB, _SUB)
    Name (_UID, Zero)
    Name (_DEP, Package () { \_SB.PM01 })
    Method (_CRS, 0, NotSerialized) {
        Return (ResourceTemplate () {
            // Pin 0: KPDPWR (Power)
            GpioInt (Edge, ActiveBoth, ExclusiveAndWake, PullDown, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0007 }
            // Pin 1: PM8550 GPIO 6 (Volume Down on Aston)
            GpioInt (Edge, ActiveBoth, Exclusive, PullUp, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x00D5 }
            // Pin 2: PON RESIN (Volume Up on Aston)
            GpioInt (Edge, ActiveBoth, Exclusive, PullDown, 0x0000, "\\_SB.PM01", 0x00, ResourceConsumer, , ) { 0x0006 }
        })
    }
    Name (_DSD, Package (0x02) {
        ToUUID ("fa6bd625-9ce8-470d-a2c7-b3ca36c4282e"),
        Package (0x04) {
            Package (0x05) { Zero, One, Zero, One, 0x0D },
            Package (0x05) { One, Zero, One, One, 0x81 },
            Package (0x05) { One, One, One, 0x0C, 0xEA },
            Package (0x05) { One, 0x02, One, 0x0C, 0xE9 }
        }
    })
}

Device (ADP1) {
    Name (_HID, "ACPI0003")
    Name (_DEP, Package (0x02) { \_SB.I2C8, \_SB.I2C8.BAT0 })
    Name (LPSA, Zero)
    Name (CBUF, Buffer (4) { 0, 0, 0, 0 })
    Name (SBUF, Buffer (4) { 0, 0, 0, 0 })
    Method (_STA, 0, NotSerialized) { Return (0x0F) }
    Method (_PCL, 0, NotSerialized) { Return (Package () { \_SB }) }
    Method (_PSR, 0, Serialized) {
        If (\_SB.I2C8.AVBL) {
            Local1 = Zero
            Local2 = Zero
            Local3 = Zero // 1 only when BCUR read succeeded and Current == 0 mA
            Local4 = Zero // 1 when CBUF read succeeded with a valid non-0x8000 integer
            Local5 = Zero // 1 when SBUF read succeeded
            If (LEqual (Acquire (\_SB.I2C8.BMTX, 0x03E8), Zero)) {
                Store (0xFF, Index (CBUF, Zero))
                CBUF = \_SB.I2C8.BAT0.BCUR
                If (LAnd (LGreaterEqual (SizeOf (CBUF), 4), LAnd (LEqual (DerefOf (CBUF [0]), Zero), LGreaterEqual (DerefOf (CBUF [1]), 0x02)))) {
                    Local1 = (DerefOf (CBUF [2]) | (DerefOf (CBUF [3]) << 8))
                    If (LNotEqual (Local1, 0x8000)) {
                        Local4 = One
                    }
                }
                If (LOr (LEqual (Local4, Zero), LEqual (Local1, Zero))) {
                    Store (0xFF, Index (SBUF, Zero))
                    SBUF = \_SB.I2C8.BAT0.BSTS
                    Local5 = One
                }
                Release (\_SB.I2C8.BMTX)
            }
            If (Local4) {
                If (LAnd (LGreater (Local1, Zero), LLessEqual (Local1, 0x7FFF))) {
                    LPSA = One
                    Return (One)
                }
                If (LGreater (Local1, 0x8000)) {
                    LPSA = Zero
                    Return (Zero)
                }
                If (LEqual (Local1, Zero)) {
                    Local3 = One
                }
            }
            If (Local5) {
                If (LAnd (LGreaterEqual (SizeOf (SBUF), 4), LAnd (LEqual (DerefOf (SBUF [0]), Zero), LGreaterEqual (DerefOf (SBUF [1]), 0x02)))) {
                    Local2 = (DerefOf (SBUF [2]) | (DerefOf (SBUF [3]) << 8))
                    If (LNotEqual (Local2, 0xFFFF)) {
                        // BQ28Z610 BatteryStatus: bit 6 (0x0040) = DSG (0 = charging),
                        // bit 5 (0x0020) = FC (1 = full; RELAX sets DSG=1 at 0 mA when full on AC).
                        // Only treat FC=1 with DSG=1 as AC Online if Current was confirmed 0 mA.
                        If (LEqual (And (Local2, 0x0040), Zero)) {
                            LPSA = One
                            Return (One)
                        }
                        If (LAnd (LEqual (Local3, One), LNotEqual (And (Local2, 0x0020), Zero))) {
                            LPSA = One
                            Return (One)
                        }
                        LPSA = Zero
                        Return (Zero)
                    }
                }
            }
        }
        Return (LPSA)
    }
}

Device (PWRB) {
    Name (_HID, EisaId ("PNP0C0C"))
    Name (_UID, Zero)
    // Disabled: Power Button is already exposed via BTNS (ACPI0011)
    Method (_STA, 0, NotSerialized) { Return (Zero) }
}

// Disabled by default: QCOM0D82 (Android CHRE) is not present in DSDT_MTP.dsl and has no Windows driver
Device (CHRE) {
    Name (_HID, "QCOM0D82")
    Name (_UID, Zero)
    Alias (\_SB.PSUB, _SUB)
    Name (_DEP, Package () { \_SB.GLNK, \_SB.PEP0 })
    Method (_STA, 0, NotSerialized) { Return (Zero) }
}

} // End Scope (\_SB)

Scope (\_SB.PEP0) {
    Method (BSMD, 0, NotSerialized) {
        Return (BSRC)
    }

    // Includes active buses (I2C8, SPI4, UR15) plus disabled Aston QUP SEs (I2C0, I2C6, I2C9, IC10, SP11, IC12, SPI1)
    // so enabling their _STA works immediately (SPI1 still requires TZ XPU unlock of GPIO 32..39).
    // I2C2/IC15 (I2C_HUB) are omitted as DSDT_MTP qcpep does not define i2c_hub clocks.
    Name (BSRC, Package (0x0A) {
        Package (0x07) {
            "DEVICE", "\\_SB.I2C8",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            // GPIO 0/1 use qup2_se0_mirb (not func 1); keep UEFI pinmux by omitting TLMMGPIO override
            Package (0x0A) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s0_clk", 0x08, 0x0124F800, 0x04 } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0A) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s0_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.SPI4",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            // TLMMGPIO tuple: { Pin, Dir/Active, FuncSel (1=qup1_se4), DriveStrength (2=6mA), Pull (0=no-pull), OutVal (0) }
            Package (0x0E) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap1_s4_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 44, Zero, One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 45, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 46, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 47, One,  One, 0x02, Zero, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0E) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_s4_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 44, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 45, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 46, Zero, Zero, Zero, Zero, Zero } },
                // Keep SPI4 CS (GPIO 47) output-high in D3 matching DTS qupv3_se4_spi_cs_sleep
                Package (0x02) { "TLMMGPIO", Package (0x06) { 47, One, Zero, 0x02, Zero, One } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.UR15",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            // GPIO 76..79: qup2_se6_l0..l3 (CTS=PD, RTS=PD, TX=PU, RX=PU per sm8550.dtsi qup_uart14_default)
            Package (0x0E) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s6_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 76, Zero, One, Zero, One,  Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 77, One,  One, Zero, One,  Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 78, One,  One, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 79, Zero, One, Zero, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0E) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s6_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } },
                // CTS=PD, RTS=PU (deassert flow control in sleep), TX=PU, RX=PU (idle high for ActiveLow wake)
                Package (0x02) { "TLMMGPIO", Package (0x06) { 76, Zero, Zero, Zero, One,  Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 77, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 78, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 79, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.I2C0",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            Package (0x0C) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap1_s0_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 28, One, One, One, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 29, One, One, One, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0C) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_s0_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 28, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 29, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.I2C6",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            Package (0x0C) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap1_s6_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 48, One, One, One, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 49, One, One, One, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0C) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_s6_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 48, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 49, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.I2C9",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            Package (0x0C) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s1_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 60, One, One, One, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 61, One, One, One, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0C) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s1_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 60, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 61, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.IC10",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            Package (0x0C) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s2_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x40, One, One, One, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x41, One, One, One, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0C) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s2_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x40, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x41, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.SP11",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            // GPIO 68..71: qup2_se3_l0..l3 (MISO, MOSI, CLK, CS)
            Package (0x0E) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s3_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 68, Zero, One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 69, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 70, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 71, One,  One, 0x02, Zero, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0E) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s3_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 68, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 69, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 70, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 71, One,  Zero, 0x02, Zero, One  } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.IC12",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            Package (0x0C) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap2_s4_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x02, One, One, One, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x03, One, One, One, 0x03, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0C) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_s4_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_2_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap2_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_2", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_2", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_2", "ICBID_SLAVE_QUP_CORE_2", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x02, Zero, Zero, Zero, 0x03, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 0x03, Zero, Zero, Zero, 0x03, Zero } }
            }
        },
        Package (0x07) {
            "DEVICE", "\\_SB.SPI1",
            Package (0x03) { "COMPONENT", Zero, Package (0x02) { "FSTATE", Zero } },
            // GPIO 32..35: qup1_se1_l0..l3 (MISO, MOSI, CLK, CS; TZ XPU-locked by default)
            Package (0x0E) {
                "DSTATE", Zero,
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", 0x0927C000, 0x0682 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", 0x05F5E100, 0x02FAF080 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", 0x1388, 0x0BB8 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", One } },
                Package (0x02) { "CLOCK", Package (0x04) { "gcc_qupv3_wrap1_s1_clk", 0x08, 0x0124F800, 0x04 } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 32, Zero, One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 33, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 34, One,  One, 0x02, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 35, One,  One, 0x02, Zero, Zero } }
            },
            Package (0x02) { "DSTATE", One },
            Package (0x02) { "DSTATE", 0x02 },
            Package (0x0E) {
                "DSTATE", 0x03,
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_s1_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_s_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap_1_m_ahb_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_clk", 0x02 } },
                Package (0x02) { "CLOCK", Package (0x02) { "gcc_qupv3_wrap1_core_2x_clk", 0x02 } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_QUP_1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_1", "ICBID_SLAVE_EBI1", Zero, Zero } },
                Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_QUP_CORE_1", "ICBID_SLAVE_QUP_CORE_1", Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 32, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 33, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 34, Zero, Zero, Zero, Zero, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 35, One,  Zero, 0x02, Zero, One  } }
            }
        }
    })

    Method (LPMX, 0, NotSerialized) { Return (LPXC) }
    Name (LPXC, Package (0x0B) {
        Package (0x04) {
            "DEVICE", "\\_SB.SPI4.TS0",
            Package (0x04) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO4_B", One, 1800000, One, 0x07, Zero } },
                Package (0x02) { "TLMMGPIO", Package (0x06) { 25, Zero, Zero, Zero, 0x03, Zero } }
            },
            Package (0x04) {
                "DSTATE", 0x03,
                // Match DTS ts_int_suspend (bias-pull-down) when LDO4_B/TAVD are off in D3 to avoid ESD clamp leakage
                Package (0x02) { "TLMMGPIO", Package (0x06) { 25, Zero, Zero, Zero, One, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO4_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        // WCN7850 BT PMU rails aligned with Aston DTS bt_kiwi (S4E, S4G, S6G, L15B).
        Package (0x04) {
            "DEVICE", "\\_SB.BTH0",
            Package (0x06) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_E", One, 950000,  One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, 1350000, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS6_G", One, 1900000, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000, One, 0x07, Zero } }
            },
            Package (0x06) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_E", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS6_G", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        // eUSB2 PHY (L1E 0.88V, L3E 1.2V) + PM8550B eUSB2 repeater (L15B 1.8V, L5B 3.1V) rails per Aston DTS;
        // keep all 4 rails in LPM (0x04) during D3 so both eUSB2 PHY and eusb2-repeater retain UEFI initialization/SPMI tuning.
        Package (0x04) {
            "DEVICE", "\\_SB.URS0",
            Package (0x06) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, 0x000D6D80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, 0x00124F80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 0x001B7740, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO5_B",  One, 0x002F5D00, One, 0x07, Zero } }
            },
            Package (0x06) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, 0x000D6D80, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, 0x00124F80, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 0x001B7740, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO5_B",  One, 0x002F5D00, One, 0x04, Zero } }
            }
        },
        // Keep LDO1_B in LPM (0x04) during D3 so AK09970 stays powered for ExclusiveAndWake on GPIO 17 (matches ak09970.c).
        Package (0x04) {
            "DEVICE", "\\_SB.I2C9.HAL0",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_B", One, 1800000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_B", One, 1800000, One, 0x04, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.I2C0.NFC0",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.I2C6.SPK1",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.I2C6.SPK2",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.SPI1.FP0",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO14_B", One, 0x002DE600, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO14_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.SP11.IR0",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO9_B", One, 3000000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO9_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.I2C2.MUX0",
            Package (0x03) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_BUCK_BOOST1_B", One, 3304000, One, 0x07, Zero } }
            },
            Package (0x03) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_BUCK_BOOST1_B", One, Zero, Zero, Zero, Zero } }
            }
        },
        Package (0x04) {
            "DEVICE", "\\_SB.I2C2.FM0",
            Package (0x04) {
                "DSTATE", Zero,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, 1800000, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO16_B", One, 2800000, One, 0x07, Zero } }
            },
            Package (0x04) {
                "DSTATE", 0x03,
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO15_B", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO16_B", One, Zero, Zero, Zero, Zero } }
            }
        }
    })

    Method (BPMD, 0, NotSerialized) {
        Return (CPCC)
    }

    // Added LDO1_E vote per Aston DTS ufsphy_mem@1d80000 vdda-qref-supply.
    // Added SMPS4_G vote (L1G/L3G parent supply per Aston DTS) to prevent PCI0/BTH0 D3 from cutting UFS VCCQ.
    // Added LDO11_B/LDO12_B/LDO13_B LPM (0x04) keep-alive in D0/D3 so display F1 (screen off) never resets
    // Iris 7P out of ABYP or power-cycles the AA551 panel without a GPIO 133 hardware reset pulse.
    Name (CPCC, Package (0x01) {
        Package (0x06) {
            "DEVICE", "\\_SB.UFS0",
            Package (0x07) {
                "COMPONENT", Zero,
                Package (0x05) {
                    "FSTATE", Zero,
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { Zero, Zero } },
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { One, Zero } },
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { 0x02, Zero } }
                },
                Package (0x05) {
                    "FSTATE", One,
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { 0x02, One } },
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { One, One } },
                    Package (0x02) { "PSTATE_ADJUST", Package (0x02) { Zero, One } }
                },
                Package (0x04) {
                    "PSTATE_SET", Zero,
                    Package (0x03) {
                        "PSTATE", Zero,
                        Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_ufs_phy_gdsc", One } }
                    },
                    Package (0x03) {
                        "PSTATE", One,
                        Package (0x02) { "FOOTSWITCH", Package (0x02) { "gcc_ufs_phy_gdsc", 0x02 } }
                    }
                },
                Package (0x04) {
                    "PSTATE_SET", One,
                    Package (0x0E) {
                        "PSTATE", Zero,
                        Package (0x02) { "CLOCK", Package (0x04) { "gcc_ufs_phy_axi_clk", 0x08, 0x11E1A300, 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x04) { "gcc_ufs_phy_unipro_core_clk", 0x08, 0x11E1A300, 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_ice_core_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x03) { "gcc_ufs_phy_ice_core_clk", 0x09, 0x12 } },
                        Package (0x02) { "CLOCK", Package (0x04) { "gcc_ufs_phy_ice_core_clk", 0x03, 0x18054AC0, 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_aggre_ufs_phy_axi_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_ahb_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_phy_aux_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_tx_symbol_0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_rx_symbol_0_clk", One } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_rx_symbol_1_clk", One } },
                        Package (0x02) { "PMICVREGVOTE", Package (0x03) { "PPP_RESOURCE_ID_CLK8_A", 0x06, One } }
                    },
                    Package (0x0C) {
                        "PSTATE", One,
                        Package (0x02) { "PMICVREGVOTE", Package (0x03) { "PPP_RESOURCE_ID_CLK8_A", 0x06, Zero } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_aggre_ufs_phy_axi_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_ahb_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_phy_aux_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_tx_symbol_0_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_rx_symbol_0_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_rx_symbol_1_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_ice_core_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_unipro_core_clk", 0x02 } },
                        Package (0x02) { "CLOCK", Package (0x02) { "gcc_ufs_phy_axi_clk", 0x02 } }
                    }
                },
                Package (0x04) {
                    "PSTATE_SET", 0x02,
                    Package (0x04) {
                        "PSTATE", Zero,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_UFS_MEM", "ICBID_SLAVE_EBI1", 0x000000011E1A3000, 0x000000011E1A3000 } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_UFS_MEM_CFG", 0x11D260C0, Zero } }
                    },
                    Package (0x04) {
                        "PSTATE", One,
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_APPSS_PROC", "ICBID_SLAVE_UFS_MEM_CFG", Zero, Zero } },
                        Package (0x02) { "BUSARB", Package (0x05) { 0x03, "ICBID_MASTER_UFS_MEM", "ICBID_SLAVE_EBI1", Zero, Zero } }
                    }
                }
            },
            Package (0x10) {
                "DSTATE", Zero,
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { 0x02, Zero } },
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO17_B", One, 0x00263540, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, 0x0013E5C0, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_G",  One, 0x00124F80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_G",  One, 0x00124F80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, 0x00124F80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_D",  One, 0x000D6D80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, 0x000D6D80, One, 0x07, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO11_B", One, 0x00124F80, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO12_B", One, 0x001B7740, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO13_B", One, 0x002DC6C0, One, 0x04, Zero } },
                Package (0x02) { "DELAY", Package (0x01) { 0x23 } },
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { One, Zero } }
            },
            Package (0x0F) {
                "DSTATE", 0x03,
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { One, One } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_D",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_E",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_E",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO3_G",  One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO1_G",  One, 0x00124F80, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_SMPS4_G", One, 0x0013E5C0, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO11_B", One, 0x00124F80, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO12_B", One, 0x001B7740, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO13_B", One, 0x002DC6C0, One, 0x04, Zero } },
                Package (0x02) { "PMICVREGVOTE", Package (0x06) { "PPP_RESOURCE_ID_LDO17_B", One, Zero, Zero, Zero, Zero } },
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { Zero, One } },
                Package (0x02) { "PSTATE_ADJUST", Package (0x02) { 0x02, One } }
            },
            Package (0x02) { "CRASHDUMP_DSTATE", Zero }
        }
    })
}