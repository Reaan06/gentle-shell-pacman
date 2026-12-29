# Gentle Shell para pacman

Repo de pacman para Arch Linux (x86_64) con [Gentle Shell](https://github.com/Gentleman-Programming/gentle-shell-gpui). Se actualiza solo con cada release estable.

> **Paquete de la comunidad, no oficial.** Lo mantiene [@Reaan06](https://github.com/Reaan06). Gentleman Programming no lo respalda ni lo revisa. Los fallos de la instalación van en este repo y los de la app en el [repo original](https://github.com/Gentleman-Programming/gentle-shell-gpui/issues).

## Instalar

1. Agrega la llave con la que se firman los paquetes:

   ```bash
   curl -fsSLO https://raw.githubusercontent.com/Reaan06/gentle-shell-pacman/main/gentle-shell.asc
   sudo pacman-key --add gentle-shell.asc
   sudo pacman-key --finger 9558AE104BDBC718B747C872B6E67D8D13716F7B
   sudo pacman-key --lsign-key 9558AE104BDBC718B747C872B6E67D8D13716F7B
   ```

2. Agrega el repo al final de `/etc/pacman.conf`:

   ```ini
   [gentle-shell]
   SigLevel = Required DatabaseOptional
   Server = https://github.com/Reaan06/gentle-shell-pacman/releases/download/x86_64
   ```

3. Instala:

   ```bash
   sudo pacman -Syu gentle-shell-gpui
   ```

Desde ahí se actualiza con `sudo pacman -Syu`, como el resto del sistema. Si tenías `gentle-shell-gpui-bin` o `gentle-shell-gpui-git` de AUR, pacman te pregunta si lo quita: responde que sí. Tu configuración no se toca.

El botón **Actualizar** de la app no puede escribir en `/usr/bin`. Usa pacman.

## En qué confías

- **Los binarios** son los que publica Gentle Shell. Aquí no se compilan: se comprueba su SHA-256 contra el `SHA256SUMS` de la release y se empaquetan.
- **La firma** dice que el paquete salió de este repo y que nadie lo cambió en el camino. No dice que Gentleman Programming lo haya revisado.
- **La llave** está en un secreto de GitHub Actions, sin contraseña, para poder firmar sin nadie delante. Quien controle la cuenta de GitHub de este repo podría firmar otra cosa. Si no quieres confiar en eso, usa la descarga oficial.
- **La lista de paquetes** (`gentle-shell.db`) no va firmada, igual que en los repos oficiales de Arch.

## Quitar

```bash
sudo pacman -Rs gentle-shell-gpui
sudo pacman-key --delete 9558AE104BDBC718B747C872B6E67D8D13716F7B
```

Borra también las tres líneas `[gentle-shell]` de `/etc/pacman.conf`.

## Mantenerlo

- [`publicar.yml`](.github/workflows/publicar.yml) busca releases nuevas varias veces al día. GitHub se salta muchas corridas programadas, así que puede tardar horas. Para no esperar: **Actions → Publicar → Run workflow**.
- [`aur.yml`](.github/workflows/aur.yml) hace lo mismo con el paquete de AUR, cuya receta está en [`aur/PKGBUILD`](aur/PKGBUILD) y compila el código de la release. Necesita el secreto `AUR_SSH_PRIVATE_KEY`.
- Antes de publicar instala el paquete en un Arch al día y comprueba que no falten bibliotecas. Si algo falla, no publica y GitHub te avisa por correo.
- Para cambiar la receta sin que haya versión nueva, edita `PKGBUILD` y sube `pkgrel`.
- GitHub apaga las tareas programadas de un repo público tras 60 días sin actividad. Cada versión nueva deja un commit. Si Gentle Shell pasa más de 60 días sin release, vuelve a encenderla en **Actions → Publicar → Enable workflow**.
- Si la llave se filtra: borra `~/.local/share/gentle-shell-pacman`, pon `9558AE104BDBC718B747C872B6E67D8D13716F7B` en este README donde está la huella, corre `crear-llave.sh`, sube `pkgrel` y avisa a quienes lo usan, porque tendrán que agregar la llave nueva.

La app y su licencia MIT son de Gentleman Programming y sus colaboradores.
