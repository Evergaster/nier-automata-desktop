#!/usr/bin/env python3
"""Descarga las fuentes reales de NieR:Automata (FOT-Rodin Pro y FOT-NewCezanne Pro)
desde el archivo Fontworks de archive.org extrayendo solo los OTF necesarios del zip
de 2 GB mediante peticiones HTTP Range (sin bajarse el zip entero).

Uso:  python3 fetch-fonts.py [directorio_destino]
      (por defecto ~/.local/share/fonts/nier-fontworks)

Las fuentes son de Fontworks y tienen licencia comercial: este script solo las
descarga del archivo público; no se redistribuyen en el repositorio.
"""
import os
import struct
import sys
import urllib.request
import zlib

URL = ("https://archive.org/download/fontworks-fonts-collection/"
       "Fontworks%20Fonts%20Collection.zip")
PREFIX = "Fontworks Fonts Collection/"
WANTED = [
    "FOT-RodinPro-L.otf", "FOT-RodinPro-M.otf", "FOT-RodinPro-B.otf",
    "FOT-RodinPro-DB.otf", "FOT-RodinPro-EB.otf",
    "FOT-NewCezannePro-M.otf", "FOT-NewCezannePro-B.otf",
    "FOT-NewCezannePro-EB.otf",
]


def get_range(start, end):
    req = urllib.request.Request(URL, headers={"Range": f"bytes={start}-{end}"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        return resp.read()


def read_central_directory():
    req = urllib.request.Request(URL, method="HEAD")
    with urllib.request.urlopen(req, timeout=30) as resp:
        size = int(resp.headers["Content-Length"])
    tail = get_range(size - 65536, size - 1)
    i = tail.rfind(b"PK\x05\x06")
    if i < 0:
        raise SystemExit("no se encontró el EOCD del zip")
    eocd = tail[i:]
    _disk, _cd_disk, _n_disk, _n_total, cd_size, cd_off = struct.unpack("<HHHHII", eocd[4:20])
    cd = get_range(cd_off, cd_off + cd_size - 1)
    p, entries = 0, {}
    while p + 46 <= len(cd) and cd[p:p + 4] == b"PK\x01\x02":
        (_flag, method, _mt, _md, crc, csize, usize, fnlen, elen, clen) = \
            struct.unpack("<HHHHIIIHHH", cd[p + 8:p + 34])
        name = cd[p + 46:p + 46 + fnlen].decode("utf-8", "replace")
        lho = struct.unpack("<I", cd[p + 42:p + 46])[0]
        entries[name] = (method, crc, csize, usize, lho)
        p += 46 + fnlen + elen + clen
    return entries


def extract(entry, dest_path):
    name, (method, crc, csize, usize, lho) = entry
    head = get_range(lho, lho + 29)
    if head[:4] != b"PK\x03\x04":
        raise SystemExit(f"cabecera local inesperada en {name}")
    fnlen, elen = struct.unpack("<HH", head[26:30])
    data_start = lho + 30 + fnlen + elen
    data = get_range(data_start, data_start + csize - 1)
    if method == 8:
        data = zlib.decompress(data, -15)
    elif method != 0:
        raise SystemExit(f"método de compresión {method} no soportado en {name}")
    if zlib.crc32(data) & 0xFFFFFFFF != crc:
        raise SystemExit(f"CRC incorrecto en {name}")
    if len(data) != usize:
        raise SystemExit(f"tamaño incorrecto en {name}")
    with open(dest_path, "wb") as f:
        f.write(data)


def main():
    dest = os.path.expanduser(sys.argv[1] if len(sys.argv) > 1
                               else "~/.local/share/fonts/nier-fontworks")
    os.makedirs(dest, exist_ok=True)
    entries = read_central_directory()
    for filename in WANTED:
        key = PREFIX + filename
        if key not in entries:
            print(f"· no está en el zip: {filename} (se salta)")
            continue
        out = os.path.join(dest, filename)
        print(f"↓ {filename}")
        extract((key, entries[key]), out)
    print(f"\nListo en {dest}. Recarga las fuentes con:  fc-cache -f")
    print("Comprueba con:  fc-list | grep -i -E 'Rodin|Cezanne'")


if __name__ == "__main__":
    main()
