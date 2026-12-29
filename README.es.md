# MSXCore Modern

[English](README.md) | **Español**

MSXCore Modern es un sistema live e instalador basado en Debian 13 (`trixie`)
para emulacion de MSX en PC de 64 bits. Sustituye al antiguo kiosco con
openbox por un escritorio ligero LXDE, incluye **openMSX 22.0**, arranca
directamente en una sesion lista para usar y anade un instalador Calamares
sencillo, comparticion Samba y un gestor web local para los archivos de
`MSXMEDIA`.

No incluye ROMs propietarias de MSX: las maquinas integradas y las
extensiones usan firmware libre C-BIOS 0.38.

## Otras variantes de MSXCore

MSXCore tiene tres variantes segun la arquitectura y el tipo de equipo:

- **MSXCore amd64** ([msxcorelive/MSXCore](https://github.com/msxcorelive/MSXCore)):
  kiosco minimalista de 64 bits basado en Debian 13 con **openMSX 19.1**, pensado
  para PC de 64 bits a partir de 2012 y compatible con equipos sin OpenGL 2 (Mesa
  llvmpipe). Es un sistema live sin escritorio; su instalador integrado en modo
  texto del menu de arranque graba la imagen en una memoria USB o un disco
  interno. Arranca en BIOS legacy y UEFI x64.
- **MSXCore x86** ([msxcorelive/MSXCore_x86](https://github.com/msxcorelive/MSXCore_x86)):
  kiosco minimalista de 32 bits basado en Debian 12 con **openMSX 19.1**, pensado
  para hardware muy antiguo (desde Socket 478 / Pentium 4) y compatible con
  equipos sin OpenGL 2 (Mesa llvmpipe). Es un sistema live sin escritorio; su
  instalador integrado en modo texto del menu de arranque graba la imagen en una
  memoria USB o un disco interno. Arranca en BIOS legacy y UEFI de 32 bits
  (IA32).

## Requisitos de hardware

Requisitos orientativos basados en Debian 13 (amd64); las necesidades reales
pueden variar segun el uso de openMSX, LXDE y los servicios activos:

| Uso | RAM minima | RAM recomendada | Disco |
| --- | --- | --- | --- |
| Con escritorio (LXDE + openMSX) | 2 GiB | 4 GiB | 10 GiB |

- **CPU**: procesador x86_64 (amd64/Intel 64) de 64 bits; Debian 13 recomienda
  un Pentium 4 a 1 GHz como minimo para un sistema de escritorio.
- **Graficos**: adaptador compatible con Xorg/VGA; se recomienda OpenGL 2 para
  openMSX 22 (si no hay GLX funcional se usa renderizado por software). Se
  admiten monitores 4:3 y panoramicos.
- **Arranque**: BIOS legacy o UEFI x64 (Secure Boot debe estar desactivado).
- **Almacenamiento**: 10 GiB para instalar el sistema con escritorio; la imagen
  USB live necesita una memoria de al menos 4 GB (ISO mas la particion
  `MSXMEDIA` de 1.024 MiB por defecto). Para usar `msxpersistence` de forma
  eficiente se recomienda preferentemente un dispositivo USB 3 o superior; sin
  persistencia sirve cualquier USB.
- **Entrada y sonido**: teclado y raton PS/2 o USB; tarjeta de sonido compatible
  con ALSA.
- **Red** (opcional): adaptador Ethernet o Wi-Fi para Samba, el gestor web y
  Synaptic/Firefox; no es necesario para el uso basico de openMSX.

## Caracteristicas principales

| Componente | Que aporta |
| --- | --- |
| Sistema base | Imagen live Debian 13 `trixie` amd64, arranque BIOS y UEFI, `systemd` |
| Emulador | Binario oficial Linux x86_64 de openMSX **22.0** en `/opt/openmsx22` con envoltorio `/usr/bin/openmsx` |
| Maquinas integradas | `C-BIOS_MSX1` (por defecto), `C-BIOS_MSX2`, `C-BIOS_MSX2+` y `C-BIOS_MSXturboR` (C-BIOS 0.38, 60 Hz) |
| Soporte de disco y ampliaciones | Extensiones C-BIOS 0.38 `C-BIOS_Disk`, `C-BIOS_Disk_2drives`, `C-BIOS_MSX-DOS2` y `C-BIOS_MSX-MUSIC`; `.dsk`, `.dmk` y `.fdi` se abren con `C-BIOS_Disk` |
| Escritorio | LXDE + autologin de LightDM, LXPanel (tema del sistema), PCManFM, LXTerminal, Mousepad, LXPolkit |
| Fondo | Fondo de MSXCore estirado para llenar toda la pantalla |
| Explorador | El acceso directo `MSXMEDIA` abre la carpeta MSXMEDIA en PCManFM; al iniciar sesion solo arranca openMSX 22 a pantalla completa |
| Cursor de espera | Tema de cursores MSXCore: icono aprobado con el cursor naranja parpadeando (lento en espera, rapido mientras trabaja) |
| Carpeta Docs | `Docs/` en el escritorio con guia de usuario en ingles (`README.md`) y espanol (`README.es.md`) |
| Asociaciones | Doble clic en archivos MSX desde PCManFM para abrirlos con openMSX 22 (`msx-open`) |
| Instalador | Calamares con pocos pasos: bienvenida, idioma, teclado, disco, usuario, resumen, instalar, fin; en ingles por defecto (`en_US.UTF-8`); entrada *Install MSXCore Modern (Calamares)* en el menu de arranque |
| Navegador | Firefox ESR (`firefox-esr`) con icono en el escritorio y boton en el panel |
| Gestor de aplicaciones | Synaptic (`synaptic`) con boton en el panel |
| Herramientas de red | Applet de NetworkManager (`nm-applet`) y Conexiones de red (`nm-connection-editor`) para configurar tarjetas de red y Wi-Fi, con boton en el panel |
| Idioma | La interfaz del sistema y del instalador usa ingles por defecto (`en_US.UTF-8`); el espanol (`es_ES.UTF-8`) esta disponible en la lista de idiomas del instalador |
| Carpeta compartida | Particion FAT32 `MSXMEDIA` en la `.img` de USB; en live Samba es invitado lectura/escritura como `msx`, en el sistema instalado exige el usuario creado por el instalador |
| Gestor web | `http://msxcore.local/` para gestionar `MSXMEDIA`; en live `msx` / `msxcore`, en el sistema instalado usa el usuario creado por el instalador |
| USB y discos locales | Montaje automatico con udev de `MSXMEDIA` y otras memorias USB como subcarpetas; NTFS con `ntfs3`; las particiones HDD/SSD locales se montan en `MSXMEDIA/LOCALDISK` |
| Carpeta de medios | `ROM/`, `CAS/`, `DSK/`, `UTILES/`, `SYSBIOS/` (`machines/`, `extensions/`, `systemroms/` para openMSX) y `LOCALDISK/` (particiones HDD/SSD locales) |

## Descargas

Las compilaciones se publican en los Releases de GitHub de
[`msxcorelive/MSXCore_Modern`](https://github.com/msxcorelive/MSXCore_Modern/releases):

| Archivo | Descripcion |
| --- | --- |
| `msxcore-modern-amd64.iso` | ISO live hibrida (CD/DVD o USB, BIOS y UEFI) con el instalador |
| `msxcore-modern-amd64.img` | Imagen de USB arrancable: la ISO mas una particion FAT32 `MSXMEDIA` |
| `msxcore-modern-amd64.img.sha256` | Suma SHA-256 de la `.img` |
| `build.log` | Log de compilacion adjunto en los releases de CI |
| `MSXCore-WinStaller-modern-amd64.exe` | Instalador Windows para MSXCore Modern (sincronizado desde MSXCoreInstalers cuando existe) |
| `MSXCore-LinuxStaller-modern-amd64.AppImage` | Instalador Linux para MSXCore Modern (sincronizado desde MSXCoreInstalers cuando existe) |

Las etiquetas de release usan el formato `modern-AAAAMMDD-HHMMSS`. Las
variantes WinStaller y LinuxStaller para MSXCore Modern se compilan en
[`msxcorelive/MSXCoreInstalers`](https://github.com/msxcorelive/MSXCoreInstalers);
los workflows de sincronizacion diaria copian sus assets a cada Release
`modern-*` correspondiente de este repositorio solo si el asset no existe ya.
Tambien se puede grabar la `.iso` o la `.img` directamente como se explica
abajo.

## Inicio rapido

- **Instalador Windows/Linux:** si esta disponible en el Release, usa
  `MSXCore-WinStaller-modern-amd64.exe` o
  `MSXCore-LinuxStaller-modern-amd64.AppImage` para grabar MSXCore Modern en
  una memoria USB o disco interno; regeneran `MSXMEDIA` con el arbol nuevo
  (`ROM/CAS/DSK/UTILES/SYSBIOS/LOCALDISK`, `README.TXT`/`LEEME.TXT`,
  `SYSBIOS/extensions`, `SYSBIOS/README.TXT` bilingue y el ejemplo RainBIOS) y
  pueden anadir persistencia ext2 opcional (particion `msxpersistence`).
- **Persistencia opcional:** los instaladores pueden crear una particion ext2
  `msxpersistence`. Para usar la persistencia de forma eficiente se recomienda
  preferentemente un dispositivo de alta velocidad (USB 3 o superior); sin
  persistencia se puede usar cualquier tipo de dispositivo USB.
- **Disco interno:** graba `msxcore-modern-amd64.iso` en una memoria USB,
  arranca desde ella y elige *Install MSXCore Modern (Calamares)* en el menu
  de arranque (o usa el lanzador del escritorio/panel, o ejecuta
  `sudo calamares`). El instalador borra el disco seleccionado e instala
  MSXCore Modern en el (ver
  [Instalador integrado (Calamares)](#instalador-integrado-calamares)).
- **Sesion live:** arranca la `.iso` o la `.img` y espera al escritorio LXDE.
  Al iniciar sesion solo arranca openMSX 22 a pantalla completa
  (F11/Alt+Enter lo alterna); pulsa F8 para el menu de MSXCore. El acceso
  directo `MSXMEDIA` solo abre la carpeta MSXMEDIA en PCManFM y el acceso
  `openMSX 22` solo arranca openMSX. El panel inferior usa el tema del sistema
  del escritorio y tiene botones para `MSXMEDIA`, `openMSX 22`,
  `Install MSXCore`, PCManFM, Firefox ESR, Synaptic Package Manager y Network
  Connections.
- **Memoria USB con datos:** usa `msxcore-modern-amd64.img`. Incluye la
  particion FAT32 `MSXMEDIA`, montada en `/home/msx/msx-media`, para copiar
  ROMs/CAS/DSK desde cualquier equipo (Windows, macOS, Linux) y usarlas
  directamente en openMSX.

### Grabar la imagen

- Linux/macOS: `sudo dd if=msxcore-modern-amd64.img of=/dev/sdX bs=4M status=progress conv=fsync`
  (o usa la `.iso` para un CD/DVD o una memoria USB live sencilla).
- Windows: Rufus en modo **DD** (o Win32DiskImager) con
  `msxcore-modern-amd64.img`; Ventoy/Rufus en modo ISO tambien funciona con la `.iso`.
- Verifica la descarga primero: `sha256sum -c msxcore-modern-amd64.img.sha256`
  en Linux/macOS, o compara el SHA-256 del release con
  `certutil -hashfile msxcore-modern-amd64.img SHA256` en Windows.

## Escritorio live

La imagen live entra automaticamente como `msx` en una sesion LXDE (sesion
`LXDE` de LightDM). El fondo de MSXCore Modern se estira para llenar toda la
pantalla y el escritorio incluye:

- Botones del panel: `MSXMEDIA`, `openMSX 22`, `Install MSXCore`, `pcmanfm`,
  Firefox ESR, Synaptic Package Manager y Network Connections. El panel usa el
  *tema del sistema* del escritorio (sin color solido con opacidad). El applet
  de NetworkManager arranca automaticamente en la bandeja del sistema (red
  cableada y Wi-Fi); *Network Connections* abre el editor completo de tarjetas
  de red y perfiles Wi-Fi.
- Software y red: Synaptic (`synaptic`) es el gestor grafico de aplicaciones y
  `network-manager-gnome` aporta el applet de bandeja y `nm-connection-editor`
  para adaptadores Ethernet y Wi-Fi; ambos siguen instalados en el sistema
  instalado.
- Iconos del escritorio: `MSXMEDIA`, `openMSX`, `Install MSXCore`, Firefox y la
  carpeta `Docs` con la guia de usuario en ingles y espanol.
- El sistema live y el instalador usan ingles por defecto
  (`LANG=en_US.UTF-8`); el espanol sigue generado para la lista de idiomas del
  instalador.
- Cursor de espera: el tema Xcursor `MSXCore` usa el icono aprobado MSX Pixel +
  Live Cursor como cursor de espera/ocupado; su cursor naranja parpadea
  despacio en una espera generica (`wait`/`watch`) y mas rapido mientras una
  aplicacion trabaja (`progress`/`left_ptr_watch`/`half-busy`). El resto de
  cursores se heredan de Adwaita.
- Icono de MSXCore: el icono aprobado *MSX Pixel + Live Cursor*
  (`msxcore-live`, instalado en el tema `hicolor`) se usa en el acceso directo
  de escritorio de openMSX, en los lanzadores de openMSX y en Calamares, y una
  variante horizontal mas baja (`msxcore-menu.png`) se usa en el boton del
  menu inicio de LXDE. El gestor web usa el mismo icono como favicon.
- Los lanzadores del escritorio se ejecutan directamente con doble clic (sin
  dialogo de ejecutar/terminal): `quick_exec=1` esta en `libfm.conf` para el
  usuario live, los usuarios nuevos y el fichero global
  `/etc/xdg/libfm/libfm.conf`.
- Multimonitor: al iniciar sesion todos los monitores conectados se duplican
  (muestran la misma imagen) en la mejor resolucion comun; con un solo
  monitor no se cambia nada. `lxrandr` permite ajustarlo despues.
- Consola de mantenimiento en **tty2** (`Ctrl+Alt+F2`): usuario `msx`,
  contrasena `msxcore`. La cuenta live tiene `sudo` sin contrasena.
- Comportamiento normal de una imagen live Debian: el sistema raiz es
  volatil y los datos persistentes estan en la particion FAT32 `MSXMEDIA`.

### openMSX 22

- Binario: `/opt/openmsx22/bin/openmsx`; envoltorio `/usr/bin/openmsx` que
  exporta `OPENMSX_SYSTEM_DATA=/opt/openmsx22/share`.
- Datos de usuario: `/home/msx/.openMSX/share` (valor por defecto en Linux).
- Al iniciar sesion, `/usr/local/bin/msx-session-autostart` lanza solo openMSX
  22 a pantalla completa (no abre PCManFM/MSXMEDIA). El acceso directo
  `MSXMEDIA` (`/usr/local/bin/msx-open-media`) solo abre la carpeta MSXMEDIA
  en PCManFM, y el acceso `openMSX 22` (`/usr/local/bin/start-openmsx.sh`) solo
  arranca openMSX.
- El acceso directo *openMSX 22* del escritorio ejecuta
  `/usr/local/bin/start-openmsx.sh` directamente con doble clic (sin
  dialogo de confirmacion): sube el volumen ALSA al 100%
  (openMSX mantiene luego su propio nivel), sincroniza `MSXMEDIA/SYSBIOS` y
  arranca la maquina predeterminada de `MSXMEDIA/SYSBIOS/default-machine.txt`
  (o `C-BIOS_MSX1` si no hay una eleccion valida) con el menu F8, pasando
  automaticamente a pantalla completa a los 5 s (F11/Alt+Enter lo alterna).
  Si esa maquina falla al arrancar, cae a `C-BIOS_MSX1`. Usa GL por software
  si el equipo no tiene GLX funcional.
- Al abrir `MSXMEDIA` (desde el icono del escritorio/panel) se abre la carpeta
  en PCManFM y no se lanza openMSX; usa el acceso `openMSX 22` o el autostart
  de la sesion para el emulador.
- **Solo F8** abre el menu de MSXCore (sin entrada *General Menu*): *MSX1*,
  *MSX2*, *MSX2+*, *MSX turbo R*, *More machines* y *More extensions* si
  `MSXMEDIA/SYSBIOS` tiene entradas extra, *Default: ...* (selector de
  maquina predeterminada), *Reset MSX* y *Close menu*. La maquina
  predeterminada activa aparece marcada como `[default]`. *Default: ...* abre
  el submenu *Default machine* con todas las maquinas listadas en F8 y la
  actual marcada `[default]`; al elegir una se guarda
  `MSXMEDIA/SYSBIOS/default-machine.txt` (se usa en el siguiente arranque) y
  se actualizan las marcas. Elegir *MSX1* ahi restaura `C-BIOS_MSX1`.
  En un live volatil el menu muestra `Default: <id> (session)` y *Default
  machine (not persistent)* porque los cambios se perderan al reiniciar. La
  tecla Windows/Inicio conserva su funcion normal del escritorio.
- Para cambiar de maquina o de dispositivos usa el menu OSD de openMSX o el
  menu F8. El menu OSD completo de openMSX 22 sigue disponible.

### Asociaciones de archivos

`assets/associations/msxcore-msx.xml` registra tipos MIME propios y
`mimeapps.list` los asocia con `msx-open.desktop`:

| Extensiones | Tipo MIME | Accion por defecto |
| --- | --- | --- |
| `.rom`, `.mx1`, `.mx2`, `.ri` | `application/x-msx-rom` | `-cart` con `C-BIOS_MSX1` (`.mx2` usa `C-BIOS_MSX2`) |
| `.cas`, `.tsx` | `application/x-msx-cas` | `-cassetteplayer` |
| `.dsk`, `.dmk`, `.fdi` | `application/x-msx-disk` | `-ext C-BIOS_Disk -diska` |
| `.hda`, `.hdd` | `application/x-msx-hdd` | `-hda` |

Tambien puedes ejecutar `/usr/local/bin/msx-open /ruta/archivo` a mano;
acepta `.hd`, `.gam`, `.bin` y otras extensiones de openMSX mediante
deteccion automatica. Al abrir un archivo openMSX tambien pasa
automaticamente a pantalla completa a los 5 s. El tipo de disco funciona
gracias a `C-BIOS_Disk`, que anade un controlador WD2793 con la ROM de disco
de C-BIOS 0.38 sobre `C-BIOS_MSX1`.

### MSXMEDIA y SYSBIOS

La particion FAT32 `MSXMEDIA` (o, en un sistema instalado, la carpeta
`/home/<usuario>/msx-media` del usuario creado por Calamares) contiene:

- `ROM/` - ROMs de cartucho
- `CAS/` - cintas
- `DSK/` - imagenes de disco
- `UTILES/` - otros archivos (tambien carpeta Documents/Downloads por defecto)
- `SYSBIOS/` - datos de usuario de openMSX: `machines/` (`*.xml` y
  subcarpetas opcionales), `extensions/` (`*.xml` y subcarpetas opcionales) y
  `systemroms/` (ROMs de maquinas y extensiones; se permiten subcarpetas). Un
  unico `SYSBIOS/README.TXT` bilingue explica como anadir maquinas y
  extensiones. Incluye el ejemplo libre RainBIOS MSX1. `msx-sysbios` enlaza
  maquinas y extensiones en `~/.openMSX/share/machines` y
  `~/.openMSX/share/extensions`, y `SYSBIOS/systemroms` en
  `~/.openMSX/share/systemroms/SYSBIOS` al arrancar openMSX o el escritorio.
  En el sistema instalado tambien se lee `USB-MSXMEDIA/SYSBIOS` como respaldo
  de menor prioridad. Tras anadir archivos, usa los submenus *More machines* y
  *More extensions* del menu F8.
- `SYSBIOS/default-machine.txt` guarda la maquina predeterminada opcional: una
  linea con su ID exacto, por ejemplo `RainBIOS_MSX1` (sufijo `.xml`
  opcional, se ignoran lineas vacias y comentarios `#`; maximo 64 caracteres,
  letras y digitos ASCII, `+`, `_`, `.` y `-`, nunca una ruta ni codigo). Se lee
  primero el fichero local y `USB-MSXMEDIA/SYSBIOS/default-machine.txt` es el
  respaldo del sistema instalado. Si falta, es invalido o la maquina no esta
  disponible se anota en el log y se usa `C-BIOS_MSX1`; si la maquina
  predeterminada elegida falla al arrancar, openMSX cae a `C-BIOS_MSX1`. El
  submenu F8 *Default: ...* crea o reemplaza este fichero. En instalado es persistente; en live solo lo es con persistencia
  de live-boot o con la particion USB `MSXMEDIA` escribible (si no, el menu lo
  marca como `(session)`).
- `LOCALDISK/` - particiones de discos HDD/SSD locales (SATA, NVMe, virtio...)
  montadas automaticamente como subcarpetas con el nombre de su etiqueta o
  dispositivo, excluyendo el disco del sistema, la ESP, la swap y la particion
  `msxpersistence` (o la antigua `persistence`) de live-boot. Al desconectar un disco se elimina su carpeta
  vacia de montaje.

Al arrancar en live, udev monta la particion USB etiquetada `MSXMEDIA` en
`/home/msx/msx-media`. Cualquier otra particion o memoria USB sin tabla de
particiones se monta como subcarpeta de `/home/msx/msx-media` con el nombre de
su etiqueta (por ejemplo `/home/msx/msx-media/JUEGOS`). En el sistema
instalado la carpeta activa es la del usuario instalado,
`/home/<usuario>/msx-media`; una memoria USB etiquetada `MSXMEDIA` se monta
ahi como `USB-MSXMEDIA` para no ocultar la carpeta local. NTFS usa el driver
`ntfs3` del kernel en lectura/escritura; si el volumen esta sucio (por
ejemplo por Inicio rapido de Windows), se reintenta en solo lectura. Al
desenchufar se quita el montaje y se limpia la carpeta vacia;
`msx-media-cleanup.service` elimina carpetas vacias residuales al arrancar.

### Comparticion Samba

`smbd`, `nmbd` y `avahi-daemon` estan habilitados. En la imagen live
`smb.conf` comparte `MSXMEDIA` como invitado con escritura (los archivos se
escriben como el usuario `msx`). En el sistema instalado la comparticion usa
`security = user` sin acceso de invitado: entra con el usuario creado en la
instalacion y su contrasena, y muestra la carpeta
`/home/<usuario>/msx-media` de ese usuario.

- Windows: `\\MSXCORE\MSXMEDIA` o `\\msxcore.local\MSXMEDIA`
- Linux/macOS: `smb://msxcore.local/MSXMEDIA`

La comparticion esta pensada solo para la red local.

### Gestor web

`msxweb.service` ejecuta `msxweb.py` (Flask + Waitress) en el puerto 80. En
la imagen live se ejecuta como el usuario `msx` y usa autenticacion basica
HTTP con `msx` / `msxcore`. En el sistema instalado se ejecuta como el usuario
creado por el instalador, sirve su carpeta `/home/<usuario>/msx-media` y valida
la contrasena de sistema de ese usuario con PAM (sin la contrasena fija
`msxcore`). Abre una de estas direcciones desde cualquier equipo de la misma
red:

- `http://msxcore.local/` (mDNS/Avahi)
- `http://<IP-del-equipo-MSXCore>/`

El gestor web lista, sube, descarga, renombra, borra y crea carpetas, y edita
archivos de texto pequenos dentro de la carpeta `msx-media` activa. Rechaza
rutas fuera de esa carpeta y bloquea escapes por enlaces simbolicos. Solo
esta protegido por autenticacion basica sobre HTTP sin cifrar; usalo en una red
local de confianza y cambia la contrasena del sistema con `passwd` si hace
falta (en la imagen live, usa un drop-in de systemd para `MSXWEB_PASSWORD` en
`msxweb.service`).

## Instalador integrado (Calamares)

MSXCore Modern incluye **Calamares** como instalador integrado. A diferencia de
las variantes kiosco minimalistas (MSXCore amd64 y MSXCore x86), que copian la
imagen live con un script en modo texto desde el menu de arranque, Calamares
instala un sistema MSXCore Modern completo en un disco interno, con la cuenta de
usuario, el escritorio, Samba y el gestor web configurados.

### Como iniciarlo

- Desde el escritorio o el panel inferior: pulsa *Install MSXCore* (el lanzador
  `/usr/local/bin/msxcore-installer` ejecuta Calamares como root con `sudo -n`,
  sin peticion de polkit; LXPolkit tambien se inicia en la sesion).
- Desde el menu de arranque: elige *Install MSXCore Modern (Calamares)* en el
  menu GRUB/syslinux de la ISO.
- Desde la consola tty2 (`Ctrl+Alt+F2`): ejecuta `sudo calamares`.

### Pasos

El instalador es intencionadamente corto:

1. **Bienvenida**
2. **Idioma** y **teclado**
3. **Disco**: por defecto *Borrar disco* con una sola particion raiz `ext4`;
   soporta instalacion BIOS y UEFI (Secure Boot desactivado)
4. **Usuario**: nombre completo, nombre de usuario y contrasena. Se acepta
   cualquier contrasena no vacia (sin comprobacion de diccionario ni
   fortaleza). El nombre de usuario `msx` esta reservado para la cuenta
   live/servicios y el instalador lo rechaza; elige otro nombre.
5. **Resumen**
6. **Instalacion**: copia el sistema live, configura GRUB, quita los paquetes
   live/Calamares y ejecuta `/usr/local/bin/msxcore-postinstall.sh`
7. **Fin** (reiniciar).

> **AVISO — destructivo:** el instalador borra el disco seleccionado e instala
> MSXCore Modern en el. Haz copia de seguridad de los datos de ese disco antes;
> usa un disco interno solo cuando todo el disco sea prescindible.

### Sistema instalado

En el sistema instalado:

- El usuario creado en el paso 4 tiene `sudo` y entra automaticamente en LXDE
  mediante LightDM. La cuenta live `msx` queda con la contrasena bloqueada,
  shell `nologin`, sin entrada en sudoers y sin grupos suplementarios ni
  privilegiados: el control del sistema pasa al usuario instalado.
- `/home/<usuario>/msx-media` y `/home/<usuario>/.openMSX` son carpetas reales
  propiedad del usuario instalado (copiadas de los datos live, no enlaces
  simbolicos). El montaje udev, Samba y el gestor web usan
  `/etc/msxcore/user` y `/etc/msxcore/media-dir`, que apuntan al usuario
  instalado y a su carpeta. Las particiones HDD/SSD locales aparecen en
  `/home/<usuario>/msx-media/LOCALDISK`.
- Samba en el sistema instalado exige el nombre y la contrasena del usuario
  instalado (sin acceso de invitado) y muestra su carpeta `msx-media`. El
  modulo de Calamares `msxcore-network` registra esa contrasena en la base de
  datos de Samba (passdb) durante la instalacion (la contrasena no se guarda
  en ningun archivo).
- El gestor web en el sistema instalado se ejecuta como el usuario instalado,
  sirve su carpeta `msx-media` y se autentica con su contrasena de sistema
  mediante PAM (`/etc/pam.d/msxweb`, `python3-pam`).
- Se eliminan Calamares, `live-boot`, `live-config` y el resto de paquetes
  exclusivos del sistema live; el acceso directo *Install MSXCore* se quita
  del escritorio, del panel y de las aplicaciones. La carpeta `Docs` del
  escritorio, el tema de cursores `MSXCore` y la configuracion del escritorio
  se conservan para el usuario instalado. Firefox ESR, Synaptic y las
  herramientas de red (applet de NetworkManager y Network Connections) siguen
  instalados.
- La consola de mantenimiento en tty2 usa la cuenta del usuario instalado.

La configuracion de Calamares esta en `assets/calamares/` y se copia a
`/etc/calamares/` en la imagen live.

## Compilar desde el codigo fuente

Requisitos: Debian 13 (`trixie`) o un sistema basado en Debian con permisos
de root (una VM o el runner Ubuntu de GitHub Actions). `setup-msx.sh` instala
las dependencias de compilacion y el paquete `live-build` de Debian (el de
Ubuntu no soporta UEFI), genera `config/` desde `assets/` y ejecuta
`lb config`.

```bash
sudo ./setup-msx.sh                # dependencias, assets, config, lb config
sudo ./build-msx.sh                # genera msxcore-modern-amd64.iso
sudo ./tools/make-usb-img.sh       # genera msxcore-modern-amd64.img + .sha256
./tools/ver-iso.sh                 # comprueba componentes clave en el squashfs
```

`tools/make-usb-img.sh` crea la particion FAT32 `MSXMEDIA` con
`ROM/CAS/DSK/UTILES/SYSBIOS/LOCALDISK`, `SYSBIOS/machines` (ejemplo RainBIOS),
`SYSBIOS/extensions`, `SYSBIOS/systemroms`, el `SYSBIOS/README.TXT` bilingue y
el README/LEEME superiores. Ajusta `DATA_MB` para
cambiar su tamano (1024 MiB por defecto):

```bash
sudo env DATA_MB=2048 ./tools/make-usb-img.sh
```

La compilacion usa directamente los espejos de Debian (`deb.debian.org`). Si
`apt-cacher-ng` escucha en `127.0.0.1:3142`, `setup-msx.sh` y
`build-msx.sh` lo usan automaticamente. Durante la compilacion local ambos
scripts muestran barras de progreso de descarga e instalacion de paquetes:
`setup-msx.sh` para las dependencias del host y `build-msx.sh` para la etapa
de live-build y los paquetes del chroot. La salida completa de live-build se
sigue guardando en `build.log` (con `MSXCORE_VERBOSE=1 ./build-msx.sh` se
muestra completa en consola).

### Compilacion local en Windows (WSL2)

`tools/wsl-build.ps1` compila dentro de una distribucion WSL2 Debian `trixie` y
copia los artefactos a `download/`, de modo que no hay que descargar la ISO/IMG
de GitHub para cada prueba en hardware real:

```powershell
powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1 -Setup   # primera vez
powershell -ExecutionPolicy Bypass -File tools\wsl-build.ps1          # recompilar
```

El script sincroniza el repositorio en `/root/MSXCore_Modern` sobre ext4
(conservando `cache/`, `chroot/` y la cache de `apt-cacher-ng` entre
compilaciones), ejecuta `build-msx.sh` y `tools/make-usb-img.sh`, y copia
`msxcore-modern-amd64.iso`, `.img` y `.img.sha256` a `download/`.
Con `-NoImg` se omite la IMG, con `-DataMB 2048` se amplia `MSXMEDIA` y con
`-SkipBuild` solo se sincronizan las fuentes.

### Pruebas

- `./tools/ver-iso.sh` - revisa la ISO/squashfs en busca de openMSX 22,
  LXDE/LightDM, Calamares (incluida la purga segura sin indices apt), Synaptic,
  el applet/editor de NetworkManager, gestor web, Samba, asociaciones, ROMs
  libres y la ausencia del antiguo kiosco y de ROMs propietarias.
- `./tools/test-iso.sh bios|uefi|stop` - arranca la ISO en QEMU y captura/OCR
  de la pantalla.
- `./tools/test-usb.sh bios|uefi|stop` - arranca la `.img` como disco USB y
  espera al escritorio LXDE (`MSXCORE_LXDE_READY` por el puerto serie).
- `./tools/test-usb-hotplug.sh plug|unplug` - prueba de conexion en caliente
  con una memoria USB de prueba (`FSTYPE=ntfs` para probar NTFS).
- `sudo -E ./tools/ci-ntfs-test.sh` - prueba completa de QEMU usada en CI:
  arranca la `.img`, entra en tty2, conecta una memoria NTFS, lee/escribe/
  sincroniza, la desconecta y verifica desde el host el archivo escrito.
- `./tools/flash-usb.sh /dev/sdX` - escribe la `.img` en una memoria USB
  (destructivo).
- `TAG=modern-AAAAMMDD-HHMMSS ./tools/publish-release.sh` - crea un Release
  de GitHub con la ISO, la `.img`, la `.sha256` y `build.log` (requiere `gh`).

### GitHub Actions

El workflow `.github/workflows/build-iso.yml` (`Build ISO`) se ejecuta a mano
con estas entradas:

- `data_mb` - tamano de la particion `MSXMEDIA` en la `.img` (1024 por defecto)
- `publish` - crea un Release con etiqueta `modern-AAAAMMDD-HHMMSS` (true por defecto)
- `ntfs_test` - ejecuta la prueba QEMU de conexion NTFS antes de publicar (true por defecto)

El runner compila la ISO y la `.img`, verifica la ISO, sube artefactos y
publica el Release. Otros dos workflows mantienen este repositorio alineado
con los repositorios clasicos de MSXCore:

- `.github/workflows/sync-winstaller.yml` se ejecuta a diario a las 05:00 UTC y
  copia `MSXCore-WinStaller-modern-amd64.exe` y su `.sha256` desde los releases
  publicos correspondientes de `msxcorelive/MSXCoreInstalers` al Release
  `modern-*` resuelto desde los metadatos del release, solo si el asset no
  existe ya.
- `.github/workflows/sync-linuxstaller.yml` se ejecuta a diario a las 05:15 UTC
  y copia `MSXCore-LinuxStaller-modern-amd64.AppImage` y su `.AppImage.sha256`
  de la misma forma.

Los archivos `BUILD-INFO-*.txt` no se publican ni se sincronizan.

Ambos se pueden lanzar a mano desde la pestana Actions y usan solo el
`GITHUB_TOKEN` de este repositorio (no hace falta PAT).

## Estructura del proyecto

```text
.github/workflows/             build-iso.yml, sync-winstaller.yml, sync-linuxstaller.yml
setup-msx.sh                 genera config/ y configura live-build
build-msx.sh                 ejecuta lb build y renombra la ISO
assets/
  applications/              lanzadores .desktop (MSXMEDIA, openMSX, Instalar)
  associations/              XML de tipos MIME y msx-open.desktop
  bootloaders/               entradas de menu syslinux/grub (entrada instalador, menus de texto)
  branding/                  fondo de escritorio
  cursors/                   tema Xcursor MSXCore (cursores de espera/ocupado)
  docs/                      guia de la carpeta Docs del escritorio (README.md / README.es.md)
  icons/                     icono MSXCore Live (juego completo + variante menu LXPanel)
  calamares/                 ajustes, branding y modulos de Calamares
  extensions/                C-BIOS_Disk.xml, C-BIOS_Disk_2drives.xml,
                             C-BIOS_MSX-DOS2.xml, C-BIOS_MSX-MUSIC.xml
  licenses/                  licencias y procedencia del firmware
  lxde/                      LXPanel, PCManFM, LXSession (autostart + tema de cursores), marcadores
  machines/                  C-BIOS_MSX1.xml, C-BIOS_MSX2.xml,
                             C-BIOS_MSX2+.xml, C-BIOS_MSXturboR.xml
  msxmedia/                  README.TXT y LEEME.TXT superiores de MSXMEDIA
  samba/                     smb.conf
  scripts/                   msx-open.sh, msx-sysbios.sh, msx-open-media.sh,
                             msx-session-autostart.sh, start-openmsx.sh,
                             msx-mirror-displays.sh, msxcore-postinstall.sh,
                             msxcore-installer.sh, msx_menu.tcl
  sysbios/                   README de SYSBIOS (bilingue) y ejemplo RainBIOS MSX1
  systemroms/                ROMs libres (C-BIOS 0.38)
  udev/                      reglas de montaje automatico de USB y discos HDD/SSD locales
  usb/                       utilidades de montaje/desmontaje/limpieza USB y locales
  web/                       msxweb.py
vendor/openmsx22/            zip oficial de openMSX 22.0 Linux x86_64
vendor/usbutils/             .deb de usbutils para lsusb
config/                      configuracion de live-build (generada por setup-msx.sh)
tools/                       generador de imagenes, verificador, pruebas QEMU, release,
                             asistente WSL2 y generador del tema de cursores
```

## Servicios y credenciales (imagen live)

| Elemento | Valor |
| --- | --- |
| Cuenta del escritorio | `msx` / `msxcore` (autologin, sudo sin contrasena) |
| Consola tty2 | `msx` / `msxcore` |
| Gestor web | `http://msxcore.local/`, `msx` / `msxcore` |
| Comparticion SMB | `\\MSXCORE\MSXMEDIA`, invitado lectura/escritura, `force user = msx` |
| Carpeta de medios | `/home/msx/msx-media` |
| Datos de usuario openMSX | `/home/msx/.openMSX/share` |
| Perfiles openMSX | `C-BIOS_MSX1`, `C-BIOS_MSX2`, `C-BIOS_MSX2+`, `C-BIOS_MSXturboR` |
| Menus de arranque | syslinux (BIOS) y GRUB (UEFI), espera de 5 s |

En un sistema instalado el escritorio, la consola, el gestor web y Samba usan
el usuario creado en Calamares y su contrasena, y la carpeta de medios es
`/home/<usuario>/msx-media`; la cuenta live `msx` queda bloqueada y sin sudo.

## Licencias

MSXCore Modern no incluye archivos BIOS/ROM propietarios de MSX. Consulta
`assets/licenses/README.txt` para los hashes SHA-1 exactos y los archivos de
licencia: C-BIOS 0.38 (BSD 2-Clause) para los perfiles de maquina, las
extensiones y las ROMs, incluidos los datos de fuente Kanji (Shinonome 0.9.11
de dominio publico y glifos propios bajo BSD 2-Clause), y RainBIOS
(BSD 3-Clause) como ejemplo de `SYSBIOS`. openMSX 22.0 se distribuye bajo la
GNU GPL (ver la distribucion de openMSX y `/opt/openmsx22` en la imagen);
Debian y sus paquetes de firmware mantienen sus propias licencias.
