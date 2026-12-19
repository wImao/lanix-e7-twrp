# TWRP 8.1 para Lanix Ilium Pad E7 (ILIUM_PADE7V11)

Port de **TWRP** (manifest mínimo `twrp-8.1`, base Omni 8.1) para la **Lanix Ilium Pad E7** (`ILIUM_PADE7V11`, Rockchip **RK3126C**, ARM 32 bits Cortex-A7, Android 8.1.0 Go, almacenamiento NAND). La versión **v4** fue **verificada en hardware** en la tablet.

- **Licencia:** MIT (`LICENSE`)
- **Versión estable:** [v4](https://github.com/wImao/lanix-e7-twrp/releases/tag/v4)

## Qué funciona (v4)

- Arranque estable de TWRP.
- Pantalla táctil (`gslX680-d708`).
- Control de brillo (el máximo real se alcanza cerca del 50 % del deslizador).
- Idiomas (español por defecto).
- Lectura y montaje de particiones.
- Almacenamiento interno y microSD.
- Terminal integrada.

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
    └── ueventd.rk30board.rc
.github/workflows/build-twrp.yml
docs/build-twrp.yml   workflow de GitHub Actions (cópialo a .github/workflows/ para usarlo)
```

> **No se incluyen** los archivos de fábrica. Para compilar, `BoardConfig.mk` espera:
>
> ```
> device/lanix/ILIUM_PADE7V11/prebuilt/kernel       kernel 4.4.103 de fábrica (zImage)
> device/lanix/ILIUM_PADE7V11/prebuilt/second.bin   recurso RSCE de fábrica (rk-kernel.dtb + logos)
> ```
>
> Extráelos de **tu propio** `recovery.img` de fábrica (sin `--second` la imagen no arranca). Si solo quieres usar TWRP, descarga la imagen ya compilada de [Releases](https://github.com/wImao/lanix-e7-twrp/releases/tag/v4).

## Instalación

1. **Respalda tu partición `recovery` original antes de flashear.**
   - Desde Android con root, o desde un recovery que ya funcione:
     ```sh
     dd if=/dev/block/rknand_recovery of=/sdcard/recovery_original.img
     ```
   - O con RKDevTool en la PC (modo Loader): lee la partición `recovery` y guárdala.
   - Copia el respaldo a tu PC.

2. **Descarga `twrp_lanix_ILIUM_PADE7V11_v4.img`** desde [Releases v4](https://github.com/wImao/lanix-e7-twrp/releases/tag/v4) y verifica su SHA-256:
   ```
   734a0bce1904e494090d8faf4ffb6947dead8e9fe926c9ae1a0cc250528f3e64  twrp_lanix_ILIUM_PADE7V11_v4.img
   ```

3. **Flashea la imagen en la partición `recovery`:**
   - **RKDevTool / upgrade_tool** (tablet en modo Loader): la partición `recovery` empieza en el offset **`0x00030000`** y mide 64 MiB.
     ```sh
     upgrade_tool wl 0x30000 twrp_lanix_ILIUM_PADE7V11_v4.img
     ```
     En RKDevTool, carga la imagen en la fila **recovery** y pulsa *Run*.
   - **Desde un recovery o Android con root (`dd`):**
     ```sh
     dd if=/external_sd/twrp_lanix_ILIUM_PADE7V11_v4.img of=/dev/block/rknand_recovery
     ```

4. **Entrar al recovery:** apaga la tablet y enciéndela manteniendo presionados **Encendido + Subir volumen** (o usa `adb reboot recovery` desde Android si ADB funciona ahí). Dentro de TWRP también puedes usar *Reboot → Recovery*.

5. **Volver al recovery original:** flashea tu respaldo `recovery_original.img` en la partición `recovery` de la misma forma.

## Compilar

Con **GitHub Actions**: copia `docs/build-twrp.yml` a `.github/workflows/build-twrp.yml` (el workflow está en `docs/` porque el token usado para publicar no tiene permiso para subir archivos de workflow), sube este árbol (con los `prebuilt/` de tu recovery de fábrica), entra a **Actions → Build TWRP for Lanix ILIUM_PADE7V11 → Run workflow** y descarga el artefacto `twrp-ILIUM_PADE7V11-recovery`.

En local (unos 40 GB libres):

```sh
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_omni.git -b twrp-8.1
repo sync -c -j$(nproc)
cp -a device/lanix <raíz_del_código>/device/
cd <raíz_del_código>
export ALLOW_MISSING_DEPENDENCIES=true
. build/envsetup.sh
lunch omni_ILIUM_PADE7V11-eng
mka recoveryimage
```

## ⚠️ Advertencias y errores conocidos / por corregir

- **El touch deja de responder si se apaga la pantalla:** si la pantalla entra en suspensión por tiempo de espera y se apaga, el táctil `gslX680-d708` **deja de responder** al volver a encenderla. **Solución temporal:** desactiva el tiempo de espera de pantalla en los ajustes de TWRP (o reinicia el recovery si ya ocurrió).
- **ADB no detectado por USB:** `adbd` no responde en esta compilación. Usa la **microSD** y la **terminal integrada** de TWRP para transferir o flashear archivos.
- **Brillo máximo real al 50 %:** el backlight alcanza su máximo físico alrededor del 50 % del control deslizante.
- **Respalda tu `recovery` original** antes de flashear.

## Historial

- **v1 – v3:** iteraciones internas de puesta en marcha (no publicadas).
- **v4:** versión probada en hardware. Es la **única publicada en Releases**.

## Proyectos relacionados

- [lanix-e7-hybrid-boot](https://github.com/wImao/lanix-e7-hybrid-boot) — arranque híbrido Linux/Android desde microSD
- [lanix-e7-debian](https://github.com/wImao/lanix-e7-debian) — Debian 12 para Lanix Ilium Pad E7 (SD)
- [lanix-shell](https://github.com/wImao/lanix-shell) — launcher táctil para Debian en la Lanix E7
