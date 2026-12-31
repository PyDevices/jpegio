# SPDX-FileCopyrightText: 2026 Brad Barnett
#
# SPDX-License-Identifier: MIT

"""Check the C function table jpegio publishes as `jpegio._api`.

Other C modules in the same firmware look the table up with the natmod kit's
module_api.h. It starts with that header's magic, the table's version and its
size in bytes. Run it on a MicroPython with jpegio built in: the native .mpy
has no table.
"""

import struct

import jpegio

VERSION = 1  # JPEGIO_API_VERSION in src/jpegio.h

magic, version, size = struct.unpack_from("<IHH", jpegio._api)
assert magic == 0x4950414D, hex(magic)
assert version == VERSION, version
assert size == len(jpegio._api), (size, len(jpegio._api))
print("jpegio._api: version %d, %d bytes" % (version, size))
