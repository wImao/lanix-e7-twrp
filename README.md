# TWRP 8.1 para Lanix Ilium Pad E7 (ILIUM_PADE7V11)

> ⚠️ **Requisito previo y descargo de responsabilidad**
>
> - **Bootloader desbloqueado:** para flashear imágenes de arranque (`boot`) o recuperación (`recovery`) necesitas tener el **bootloader desbloqueado** (o acceso de flasheo en modo Loader/Maskrom) y un respaldo previo de tus particiones originales.
> - **Descargo de responsabilidad:** este proyecto se entrega tal cual, con fines experimentales y educativos. **No nos hacemos responsables** de *hardbricks*, tarjetas microSD muertas, corrupción de archivos, particiones perdidas, pérdida de datos, dispositivos explosivos, guerras termonucleares ni de que te quedes sin alarma para ir al trabajo. Si decides usarlo, lo haces **bajo tu propio riesgo**.

Port de **TWRP** (manifest mínimo `twrp-8.1`, base Omni 8.1) para la **Lanix Ilium Pad E7** (`ILIUM_PADE7V11`, Rockchip **RK3126C**, ARM 32 bits Cortex-A7, Android 8.1.0 Go, almacenamiento NAND). La versión **v5** fue **verificada en hardware** en la tablet.

- **Licencia:** MIT (`LICENSE`)
- **Versión estable:** [v5](https://github.com/wImao/lanix-e7-twrp/releases/tag/v5)

## Qué funciona (v5)

- Arranque estable de TWRP.
- Pantalla táctil (`gslX680-d708`).
- **El táctil sigue respondiendo después de apagar y volver a encender la pantalla** (`TW_NO_SCREEN_BLANK := true`: al bloquear se apaga el brillo sin suspender el controlador táctil).
- **MTP automático al arrancar** hacia la PC (USB `configfs`, `mtp,adb`, VID `0x2207`).
- **Botón `Montar todo`** en **Montar**, junto a *Almacenamiento*: monta en lectura/escritura y expone por MTP todas las particiones montables (`System`, `Vendor`, `OEM`, `Cache`, `Metadata`, `Data`, además de *Memoria Interna* y *Tarjeta Micro SD*), reiniciando MTP para que la PC las vuelva a enumerar.
- **Brillo real calibrado** (`max=128`, inicial `48`).
- **Ahorro de energía inteligente** (`/sbin/powersave.sh`): CPU con gobernador `interactive` entre 216 y 816 MHz, `cpu0`+`cpu1` activos y `cpu2`+`cpu3` apagados, GPU fija en 200 MHz y DDR en `simple_ondemand`. La **carga por USB sigue activa**.
- **Textos en español ajustados** en *Montar* (`Montar USB`, `Almacenamiento`) y en los botones de ordenar (`Nombre`, `Fecha`, `Tamaño`).
- **5 iconos personalizados** en el menú *Reiniciar* (Sistema, Apagar, Recovery, Bootloader y Descarga).
- **Indicador de batería** con `+` cuando está cargando y `-` cuando se está descargando.
- Idiomas (español por defecto), lectura y montaje de particiones, almacenamiento interno, microSD y terminal integrada.

## Contenido

```
device/lanix/ILIUM_PADE7V11/
├── Android.mk
├── AndroidProducts.mk
├── omni_ILIUM_PADE7V11.mk
├── BoardConfig.mk
├── recovery.fstab
├── system.prop
└── recovery/root/
    ├── init.recovery.rk30board.rc
    ├── init.rk30board.usb.rc
    ├── init.usb.configfs.rc
    ├── ueventd.rk30board.rc
    └── sbin/powersave.sh
patches/
├── twrp-v5-bootable-recovery.patch   parches sobre bootable/recovery (TWRP)
└── icons/rb_*.png                    iconos del menú Reiniciar (van en landscape_hdpi y landscape_mdpi)
docs/build-twrp.yml                   workflow de GitHub Actions (cópialo a .github/workflows/ para usarlo)
```

> **No se incluyen** los archivos de fábrica. Para compilar, `BoardConfig.mk` espera:
>
> ```
> device/lanix/ILIUM_PADE7V11/prebuilt/kernel       kernel 4.4.103 de fábrica (zImage)
> device/lanix/ILIUM_PADE7V11/prebuilt/second.bin   recurso RSCE de fábrica (rk-kernel.dtb + logos)
> ```
>
> Extráelos de **tu propio** `recovery.img` de fábrica (sin `--second` la imagen no arranca). Si solo quieres usar TWRP, descarga la imagen ya compilada de [Releases](https://github.com/wImao/lanix-e7-twrp/releases/tag/v5).

## Instalación

1. **Respalda tu partición `recovery` original antes de flashear.**
   - Desde Android con root, o desde un recovery que ya funcione:
     ```sh
     dd if=/dev/block/rknand_recovery of=/sdcard/recovery_original.img
     ```
   - O con RKDevTool en la PC (modo Loader): lee la partición `recovery` y guárdala.
   - Copia el respaldo a tu PC.

2. **Descarga `twrp_lanix_ILIUM_PADE7V11_v5.img`** desde [Releases v5](https://github.com/wImao/lanix-e7-twrp/releases/tag/v5) y verifica su SHA-256:
   ```
   f1e32f29f722b0b17f37bcee2eac5a40072b94ef0073286c74eef41268686c78  twrp_lanix_ILIUM_PADE7V11_v5.img
   ```

3. **Flashea la imagen en la partición `recovery`:**
   - **RKDevTool / upgrade_tool** (tablet en modo Loader): la partición `recovery` empieza en el offset **`0x00030000`** y mide 64 MiB.
     ```sh
     upgrade_tool wl 0x30000 twrp_lanix_ILIUM_PADE7V11_v5.img
     ```
     En RKDevTool, carga la imagen en la fila **recovery** y pulsa *Run*.
   - **Desde un recovery o Android con root (`dd`):**
     ```sh
     dd if=/external_sd/twrp_lanix_ILIUM_PADE7V11_v5.img of=/dev/block/rknand_recovery
     ```

4. **Entrar al recovery:** usa la combinación de teclas de recovery de la tablet (o `adb reboot recovery` desde Android si ADB funciona ahí), o desde Debian `lanix-shell` → `Power` → `Recovery (TWRP)`. Dentro de TWRP también puedes usar *Reboot → Recovery*.

5. **Volver al recovery original:** flashea tu respaldo `recovery_original.img` en la partición `recovery` de la misma forma.

## Compilar

Con **GitHub Actions**: copia `docs/build-twrp.yml` a `.github/workflows/build-twrp.yml`, sube este árbol (con los `prebuilt/` de tu recovery de fábrica), aplica los parches de `patches/` como se indica abajo, entra a **Actions → Build TWRP for Lanix ILIUM_PADE7V11 → Run workflow** y descarga el artefacto `twrp-ILIUM_PADE7V11-recovery`.

En local (unos 40 GB libres):

```sh
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_omni.git -b twrp-8.1
repo sync -c -j$(nproc)
cp -a device/lanix <raíz_del_código>/device/
# Parches de TWRP v5 sobre bootable/recovery e iconos del menú Reiniciar
cd <raíz_del_código>/bootable/recovery
patch -p1 < <ruta_de_este_repo>/patches/twrp-v5-bootable-recovery.patch
cp <ruta_de_este_repo>/patches/icons/rb_*.png gui/theme/landscape_hdpi/images/
cp <ruta_de_este_repo>/patches/icons/rb_*.png gui/theme/landscape_mdpi/images/
cd <raíz_del_código>
export ALLOW_MISSING_DEPENDENCIES=true
. build/envsetup.sh
lunch omni_ILIUM_PADE7V11-eng
mka recoveryimage
```

## ⚠️ Advertencias y errores conocidos / por corregir

- **ADB no detectado en recovery:** `adbd` no responde por USB en esta compilación. MTP, la microSD y la **terminal integrada** de TWRP funcionan para transferir o editar archivos.
- **Indicador `+`/`-` de la batería:** puede tardar unos ~10 s en actualizarse al conectar o desconectar el cargador.
- **Leve bajón de FPS al despertar la pantalla:** después de apagar y volver a encender la pantalla puede notarse un mínimo bajón de FPS, casi imperceptible. El táctil sigue respondiendo.
- **`boot`, `recovery` y `resource` no aparecen por MTP:** son particiones crudas (imágenes binarias sin sistema de archivos), así que no se pueden montar. Para respaldarlas o flashearlas usa **Instalar → Instalar imagen** o un respaldo de particiones.
- **Logo de arranque de Rockchip:** `logo.bmp` vive dentro de la partición cruda `resource`, por lo que no se puede editar por MTP.
- **Respalda tu `recovery` original** antes de flashear.

## Historial

- **v1 – v3:** iteraciones internas de puesta en marcha (no publicadas).
- **v4:** primera versión estable publicada, probada en hardware.
- **v5:** versión estable actual, probada en hardware: táctil activo tras apagar la pantalla, MTP automático, botón *Montar todo* con todas las particiones por MTP, brillo calibrado, ahorro de energía, textos ajustados, iconos en *Reiniciar* e indicador `+`/`-` de batería.

## Proyectos relacionados

- [lanix-e7-hybrid-boot](https://github.com/wImao/lanix-e7-hybrid-boot) — arranque híbrido Linux/Android desde microSD
- [lanix-e7-debian](https://github.com/wImao/lanix-e7-debian) — Debian 12 para Lanix Ilium Pad E7 (SD)
- [lanix-shell](https://github.com/wImao/lanix-shell) — launcher táctil para Debian en la Lanix E7
