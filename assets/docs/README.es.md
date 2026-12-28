# MSXCore Modern — Guia de usuario

MSXCore Modern es un sistema **Debian 13 (trixie) amd64** live e instalable
para emulacion de MSX en PC de 64 bits. Usa un escritorio ligero LXDE, arranca
directamente en una sesion lista para usar e incluye **openMSX 22.0**, el
instalador **Calamares**, una comparticion Samba y un gestor web local para
los archivos de `MSXMEDIA`.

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
| Sin escritorio (consola) | 512 MiB | 1 GiB | 4 GiB |
| Con escritorio (LXDE + openMSX) | 1 GiB | 2 GiB | 10 GiB |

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

## Iniciar MSXCore Modern

- **Sesion live:** arranca la ISO o la IMG desde CD/DVD o USB (BIOS y UEFI).
  El menu de arranque espera 5 segundos y elige *MSXCore Modern* por defecto.
  Tambien tiene la entrada **Install MSXCore Modern (Calamares)**, que
  arranca el sistema live y abre el instalador automaticamente. El sistema y
  el instalador usan ingles por defecto; el espanol esta disponible en la
  lista de idiomas del instalador.
- Al iniciar sesion (automaticamente como usuario `msx`), **solo openMSX 22
  arranca automaticamente a pantalla completa** si no habia ya una instancia;
  PCManFM/`MSXMEDIA` no se abre solo. Pulsa `F11` o `Alt+Enter` para salir o
  volver a pantalla completa; cierra openMSX para usar el escritorio con
  normalidad.
- El acceso directo `MSXMEDIA` abre solo la carpeta `MSXMEDIA` en PCManFM; el
  acceso directo `openMSX 22` arranca solo openMSX.
- Iconos del escritorio: `MSXMEDIA`, `openMSX`, `Install MSXCore`, `Firefox`
  (Firefox ESR) y la carpeta **Docs** con esta guia en ingles (`README.md`) y
  espanol (`README.es.md`).
- **Persistencia opcional:** si usas una memoria USB con la particion opcional
  `msxpersistence`, se recomienda preferentemente un dispositivo de alta
  velocidad (USB 3 o superior) para un uso eficiente. Sin persistencia se
  puede usar cualquier tipo de dispositivo USB.
- Botones del panel inferior: `MSXMEDIA`, `openMSX 22`, `Install MSXCore`,
  PCManFM, Firefox ESR, Synaptic Package Manager y Network Connections.
- El fondo se estira para llenar toda la pantalla y el panel usa el **tema
  del sistema** del escritorio (sin color solido superpuesto).

## openMSX 22

- Binario oficial Linux x86_64 de openMSX 22.0 en `/opt/openmsx22`, lanzado
  mediante `/usr/bin/openmsx`.
- Maquinas integradas (C-BIOS 0.38, variantes internacionales oficiales a
  60 Hz): `C-BIOS_MSX1` (por defecto), `C-BIOS_MSX2`, `C-BIOS_MSX2+`
  (MSX-MUSIC y ROM Kanji) y `C-BIOS_MSXturboR` (R800, PCM, MSX-MUSIC,
  MSX-MIDI, ROM Kanji, WD2793 con MSX-DOS 2 / Disk BASIC 2, BASIC 4.0).
- Extensiones C-BIOS 0.38 instaladas: `C-BIOS_Disk` y `C-BIOS_Disk_2drives`
  (controladora WD2793 con una o dos disqueteras), `C-BIOS_MSX-DOS2`
  (cartucho MSX-DOS 2 para maquinas con disquetera y al menos 128 kB de RAM) y
  `C-BIOS_MSX-MUSIC` (cartucho MSX-MUSIC compatible FM-PAC). `C-BIOS_Disk`
  gestiona imagenes `.dsk`, `.dmk` y `.fdi`; el turbo R ya incluye la
  disquetera, MSX-DOS 2 y MSX-MUSIC.
- Al pulsar el icono `MSXMEDIA` se abre solo la carpeta en PCManFM y no se
  lanza openMSX. El icono `openMSX 22` (o el autostart de la sesion) lanza
  openMSX 22 a pantalla completa. Abrir un archivo MSX compatible desde
  PCManFM tambien lo lanza a pantalla completa.
- openMSX 22 arranca sin ningun panel desplegado: la ventana *Quick Setup
  Editor* se desactiva en el `imgui.ini` inicial y la barra de menu superior
  se desvanece sola, dejando limpia la pantalla MSX.
- **F8** abre el menu de MSXCore: *MSX1*, *MSX2*, *MSX2+*, *MSX turbo R*,
  *More machines* y *More extensions* (si hay entradas extra), *Default: ...*
  (selector de maquina predeterminada), *Reset MSX* y *Close menu*. La maquina
  predeterminada activa se marca como `[default]`. No hay entrada *General
  Menu*; la tecla Windows/Inicio conserva su funcion normal del escritorio. El
  menu OSD estandar de openMSX sigue disponible.
- *Default: ...* abre el submenu *Default machine* con todas las maquinas que
  aparecen en F8 (las integradas MSX1, MSX2, MSX2+ y MSX turbo R, y las de
  SYSBIOS) y la actual marcada `[default]`. Al elegir una se guarda
  `MSXMEDIA/SYSBIOS/default-machine.txt` y se actualizan las marcas; *MSX1*
  ahi restaura `C-BIOS_MSX1`. La eleccion se usa en el siguiente arranque de
  openMSX. En un live volatil el menu muestra `Default: <id> (session)` y
  *Default machine (not persistent)*. El fichero contiene un ID
  de maquina (por ejemplo `RainBIOS_MSX1`); consulta `SYSBIOS/README.TXT`
  para su formato, respaldo y persistencia.

### Asociaciones de archivos

| Extensiones | Comportamiento |
| --- | --- |
| `.rom`, `.mx1`, `.mx2`, `.ri` | Cartucho (`-cart`); `.mx2` usa `C-BIOS_MSX2` |
| `.cas`, `.tsx` | Cinta (`-cassetteplayer`) |
| `.dsk`, `.dmk`, `.fdi` | Imagen de disco con `C-BIOS_Disk` (`-diska`) |
| `.hda`, `.hdd` | Disco duro (`-hda`) |

## Cursor de espera

El cursor de espera/ocupado usa el icono aprobado **MSX Pixel + Live Cursor**
de MSXCore. Su cursor naranja parpadea como indicador de actividad: despacio
en una espera generica (`wait`/`watch`, espera en segundo plano) y mas rapido
mientras una aplicacion trabaja (`progress`/`left_ptr_watch`/`half-busy`). El
resto de cursores se heredan de Adwaita.

## MSXMEDIA, SYSBIOS, Samba y gestor web

`MSXMEDIA` es una particion FAT32 de la IMG montada en
`/home/msx/msx-media` en live (o la carpeta propia `/home/<usuario>/msx-media`
del usuario instalado tras la instalacion). Contiene `ROM/`, `CAS/`, `DSK/`,
`UTILES/`, `SYSBIOS/` (`machines/`, `extensions/`, `systemroms/` para openMSX;
ver `SYSBIOS/README.TXT` bilingue) y `LOCALDISK/` (particiones de discos
HDD/SSD locales montadas automaticamente). Copia archivos desde cualquier
sistema, o conecta otra memoria USB: aparece como una subcarpeta con el nombre
de su etiqueta. El ejemplo RainBIOS MSX1 esta incluido en `SYSBIOS/machines` y
`SYSBIOS/systemroms`. `SYSBIOS/default-machine.txt` (una linea como
`RainBIOS_MSX1`, escrito por el submenu F8 *Default: ...*) selecciona la
maquina que arranca automaticamente; una eleccion invalida o no disponible se
anota en el log y cae a `C-BIOS_MSX1`. En un live volatil la seleccion se
marca como `(session)`.

- **Samba:** `\\MSXCORE\MSXMEDIA` o `smb://msxcore.local/MSXMEDIA`. En live
  permite invitado lectura/escritura (red local). En el sistema instalado
  exige el usuario creado por el instalador y su contrasena (sin invitado) y
  muestra la carpeta `msx-media` de ese usuario.
- **Gestor web:** `http://msxcore.local/` o `http://<IP-del-equipo>/`. En live
  se entra con `msx` / `msxcore`; en el sistema instalado usa el usuario creado
  por el instalador y su contrasena de sistema. Lista, sube, descarga,
  renombra, borra y edita archivos dentro de la carpeta `MSXMEDIA` activa.
- **Navegador:** Firefox ESR esta instalado y se puede iniciar desde el icono
  del escritorio, el panel inferior o el menu de aplicaciones.
- **Aplicaciones:** Synaptic (`synaptic`) es el gestor grafico de paquetes
  (disponible en el panel y en el menu de aplicaciones; pide autenticacion de
  administrador para instalar o quitar software).
- **Red:** el applet de NetworkManager se inicia en la bandeja del sistema y
  *Network Connections* (`nm-connection-editor`, boton del panel) permite
  editar tarjetas de red cableada y adaptadores/perfiles Wi-Fi. Usalos para
  conectar el equipo a la red local y que Samba y el gestor web sean
  accesibles desde otros dispositivos.
- **Memorias USB y discos locales:** las memorias USB se montan
  automaticamente; NTFS usa el driver `ntfs3` del kernel, con reintento en
  solo lectura si el volumen esta sucio. Las particiones de discos HDD/SSD
  locales (excepto el disco del sistema) se montan automaticamente dentro de
  `MSXMEDIA/LOCALDISK`.

## Instalador integrado (Calamares)

MSXCore Modern incluye **Calamares** como instalador integrado. A diferencia de
las variantes kiosco minimalistas (MSXCore amd64 y MSXCore x86), que copian la
imagen live con un script en modo texto desde el menu de arranque, Calamares
instala un sistema MSXCore Modern completo en un disco interno, con la cuenta de
usuario, el escritorio, Samba y el gestor web configurados.

### Como iniciarlo

- Desde el escritorio o el panel inferior: pulsa *Install MSXCore*.
- Desde el menu de arranque de la ISO: elige *Install MSXCore Modern
  (Calamares)*.
- Desde una terminal o la consola tty2: ejecuta `sudo calamares`.

El lanzador del escritorio ejecuta Calamares como root con `sudo -n` (sin
peticion de polkit).

### Pasos

1. Sigue los pasos de Calamares: bienvenida, idioma, teclado, disco (una sola
   particion raiz ext4, BIOS o UEFI), usuario y resumen. El idioma por defecto
   es ingles; el espanol esta disponible en la lista de idiomas.
2. **Se borra el disco seleccionado.** Haz copia de seguridad antes. El nombre
   de usuario `msx` esta reservado para la cuenta live/servicios y el
   instalador lo rechaza; elige otro nombre.
3. Al terminar, Calamares copia el sistema live, instala GRUB, quita los
   paquetes live/Calamares y ejecuta `/usr/local/bin/msxcore-postinstall.sh`.
   El usuario instalado obtiene inicio automatico en LXDE y `sudo`; el control
   del sistema pasa a ese usuario, mientras la cuenta live `msx` queda
   bloqueada, sin sudo y sin grupos privilegiados. El usuario instalado tiene
   carpetas reales `/home/<usuario>/msx-media` y `/home/<usuario>/.openMSX` (no
   enlaces simbolicos) y conserva la carpeta `Docs` en el escritorio. En el
   sistema instalado Samba y el gestor web usan ese usuario y su contrasena y
   muestran su carpeta. El acceso directo *Install MSXCore* se elimina.
   Firefox ESR, Synaptic y las herramientas de red siguen instalados.

## Credenciales y consola

| Uso | Sistema live | Sistema instalado |
| --- | --- | --- |
| Escritorio y consola de mantenimiento (`Ctrl+Alt+F2`, tty2) | `msx` / `msxcore` | usuario creado por el instalador / su contrasena |
| Gestor web | `msx` / `msxcore` | usuario creado por el instalador / su contrasena de sistema |
| Comparticion Samba `MSXMEDIA` | invitado (lectura/escritura en red local) | usuario creado por el instalador / su contrasena |

La cuenta live tiene `sudo` sin contrasena; en el sistema instalado la cuenta
`msx` queda bloqueada, no puede iniciar sesion y no tiene sudo. Guarda copias
de seguridad de los archivos que pongas en `MSXMEDIA`: el sistema raiz live es
volatil.

## Notas y licencias

MSXCore Modern no redistribuye BIOS/ROMs propietarias de MSX. Consulta
`SYSBIOS/README.TXT` y los archivos de licencia incluidos en la imagen
(C-BIOS 0.38 BSD 2-Clause para las maquinas, extensiones y ROMs, incluidos los
datos de fuente Kanji: Shinonome 0.9.11 de dominio publico y glifos propios
bajo BSD 2-Clause; ejemplo RainBIOS BSD 3-Clause; openMSX 22.0 se distribuye
bajo GNU GPL; los paquetes Debian y el firmware mantienen sus propias
licencias). En el sistema live la comparticion
Samba y el gestor web usan credenciales por defecto sencillas y estan pensados
solo para redes locales de confianza; en el sistema instalado usan el usuario
creado durante la instalacion.
