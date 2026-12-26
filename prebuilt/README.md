# Cartella Prebuilt per Samsung Galaxy A13 (SM-A137F / a13ve)

Questa directory contiene i file binari estratti dal firmware stock Samsung o compilati da sorgenti kernel:

1. `Image.gz` (o `kernel`):
   - Immagine compressa del kernel Linux 4.19 (64-bit arm64).
   - Può essere estratta da `boot.img` o `recovery.img` stock usando:
     ```bash
     magiskboot unpack boot.img
     # oppure
     unpackbootimg -i boot.img -o output/
     ```

2. `dtb.img`:
   - Il Device Tree Blob MediaTek mt6769 estratto da `boot.img` stock.

3. `dtbo.img`:
   - L'immagine DTBO (Device Tree Blob Overlay) estratta dal firmware stock Samsung (`dtbo.img.lz4`).

Se si compila il kernel direttamente da sorgente (ad esempio con `TARGET_KERNEL_SOURCE := kernel/samsung/a13ve`), impostare in `BoardConfig.mk`:
```make
TARGET_FORCE_PREBUILT_KERNEL := false
```
