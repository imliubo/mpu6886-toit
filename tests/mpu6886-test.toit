// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be found
// in the LICENSE file.

import expect show *
import serial

import ..src.mpu6886

class FakeSensor extends serial.Registers implements serial.Device:
  values_/Map

  constructor .values_:

  registers -> serial.Registers: return this
  read amount/int -> ByteArray: throw "UNIMPLEMENTED"
  write bytes/ByteArray -> none: throw "UNIMPLEMENTED"

  read-bytes register/int count/int -> ByteArray:
    return ByteArray count: values_.get (register + it) --if-absent=: 0

  write-bytes register/int data/ByteArray -> none:
    // Do nothing.

main:
  // The raw value is signed. 0 is 25 degrees, and one degree is 326.8.
  test-temperature #[0x00, 0x00] 25.0
  test-temperature #[0x0c, 0xc4] 35.0
  test-temperature #[0xf3, 0x3c] 15.0
  test-temperature #[0xe6, 0x78] 5.0
  test-temperature #[0xd2, 0xf0] -10.3

test-temperature bytes/ByteArray expected/float:
  driver := Driver (FakeSensor { 0x75: 0x19, 0x41: bytes[0], 0x42: bytes[1] })
  temperature := driver.temperature
  expect (temperature - expected).abs < 0.1 --message="expected $expected, got $temperature"
