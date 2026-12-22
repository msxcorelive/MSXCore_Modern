#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MSXCore Modern: crea la cuenta Samba del usuario instalado.

Calamares guarda la contrasena elegida para el usuario en globalStorage
("password", ofuscada con el mismo esquema reversible de Calamares::obscure).
Este modulo se ejecuta justo despues del modulo users y registra esa misma
contrasena en la base de datos de Samba (passdb tdbsam) del sistema destino,
para que Samba en el sistema instalado autentique al usuario creado en la
instalacion. La contrasena no se escribe en ningun archivo ni se registra en
el log.
"""

import os
import subprocess

import libcalamares


def pretty_name():
    return "Configure network account"


def pretty_status_message():
    return "Configuring network account for the installed user..."


def unobscure(text):
    """Revierte Calamares::obscure (KStringHandler::obscure).

    Calamares recorre la cadena como unidades UTF-16 (QChar); por eso se
    reconstruyen las unidades y se decodifican como UTF-16LE para recuperar
    tambien caracteres fuera del plano basico.
    """
    units = []
    for ch in text:
        code = ord(ch)
        mapped = code if code <= 0x21 else (0x1001F - code)
        if mapped < 0 or mapped > 0xFFFF:
            # Formato inesperado: vuelta directa caracter a caracter.
            return "".join(c if ord(c) <= 0x21 else chr(0x1001F - ord(c))
                           for c in text)
        units.append(mapped)
    raw = b"".join(unit.to_bytes(2, "little") for unit in units)
    try:
        return raw.decode("utf-16-le")
    except UnicodeDecodeError:
        return "".join(chr(unit) for unit in units)


def run():
    gs = libcalamares.globalstorage
    user = gs.value("username")
    target = gs.value("rootMountPoint")
    obscured = gs.value("password")

    if not user or not target:
        return ("Network account setup failed",
                "Missing installed user name or target root mount point")
    if not obscured:
        return ("Network account setup failed",
                "No password available for the installed user")

    password = unobscure(str(obscured))
    if not password:
        return ("Network account setup failed",
                "Empty password for the installed user")

    try:
        os.makedirs(os.path.join(target, "var/lib/samba/private"), exist_ok=True)
    except Exception as exc:
        return ("Network account setup failed", "Cannot prepare Samba data: %s" % exc)

    chroot_cmd = "/usr/sbin/chroot" if os.path.exists("/usr/sbin/chroot") else "chroot"
    data = (password + "\n" + password + "\n").encode("utf-8")
    try:
        proc = subprocess.run(
            [chroot_cmd, target, "/usr/bin/smbpasswd", "-a", "-s", user],
            input=data,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=60,
        )
    except Exception as exc:
        return ("Network account setup failed", "smbpasswd could not run: %s" % exc)

    if proc.returncode != 0:
        detail = (proc.stdout + proc.stderr).decode("utf-8", "replace")
        return ("Network account setup failed",
                "smbpasswd returned %d: %s" % (proc.returncode, detail[-800:]))

    libcalamares.utils.debug("msxcore-network: Samba user %s created" % user)
    return None
