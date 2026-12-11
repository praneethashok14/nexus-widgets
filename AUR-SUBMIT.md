# Publishing NEXUS Widgets

The widgets need `nexus --ask`, which is new in **NEXUS 0.1.1**. Publish NEXUS 0.1.1
first (step 0), then the widgets. The PKGBUILD builds from the `v1.0.0` git tag, so it
has no checksum to update.

## 0. NEXUS 0.1.1 first

`NEXUS-0.1.1-update.zip` holds the 12 NEXUS files that change for 0.1.1 (`--ask`,
version bumps, CHANGELOG, README, PKGBUILD and .SRCINFO), in the same folders as the
repo. Send it to your PC with LocalSend and unzip it, then copy its contents over your
`nexus-hub` git clone: `cp -r NEXUS-0.1.1-update/. ~/path/to/nexus-hub/`. In the clone:

```sh
git status                 # should show the 0.1.1 changes only
git add -A
git commit -m "NEXUS 0.1.1: nexus --ask"
git push
git tag -a v0.1.1 -m "NEXUS 0.1.1"
git push origin v0.1.1
```

Wait for the Actions tab to go green, then update the AUR (from your `nexus-hub` AUR clone):

```sh
cp ~/path/to/NEXUS-0.1.1-update/aur/PKGBUILD ~/path/to/NEXUS-0.1.1-update/aur/.SRCINFO .
git add PKGBUILD .SRCINFO
git commit -m "Update to 0.1.1"
git push
```

## 1. GitHub

1. Create a **public** repo named `nexus-widgets` under `praneethashok14` (leave it empty: no README).
2. From the `nexus-widgets` folder:

   ```sh
   git init -b main
   git add .
   git commit -m "NEXUS Widgets 1.0.0"
   git remote add origin git@github.com:praneethashok14/nexus-widgets.git
   git push -u origin main
   git tag -a v1.0.0 -m "NEXUS Widgets 1.0.0"
   git push origin v1.0.0
   ```

3. Optional: **Releases → Draft a new release**, pick `v1.0.0`, paste the 1.0.0 section of `CHANGELOG.md`.
4. Check the **Actions** tab goes green. It checks the widgets and builds the Arch package.

## 2. Try it on your PC first

Quick try without packaging (installs for your user only):

```sh
make install && make reload
```

Then right-click the desktop → **Add Widgets…** → search "NEXUS". Try each one on the
desktop and in a panel. When you're done, `make uninstall` so the AUR package's copy
is the one Plasma uses.

Full package test:

```sh
cd aur
makepkg -si                           # downloads the tag, runs the checks, builds and installs
namcap PKGBUILD *.pkg.tar.zst         # optional lint (pacman -S namcap)
makepkg --printsrcinfo > .SRCINFO     # regenerate whenever PKGBUILD changes
```

## 3. Publish to the AUR

The name `plasma6-applets-nexus-widgets` was free on 2026-12-11. Use the same AUR account
and SSH key as for `nexus-hub`.

```sh
git clone ssh://aur@aur.archlinux.org/plasma6-applets-nexus-widgets.git aur-repo
cp aur/PKGBUILD aur/.SRCINFO aur-repo/
cd aur-repo
git add PKGBUILD .SRCINFO
git commit -m "Initial upload: plasma6-applets-nexus-widgets 1.0.0"
git push
```

Check <https://aur.archlinux.org/packages/plasma6-applets-nexus-widgets>.

## Updating later

1. Change the version in each `plasmoids/*/metadata.json`, in `aur/PKGBUILD` (`pkgver`,
   and reset `pkgrel=1`), and add a CHANGELOG entry.
2. Commit, tag `vX.Y.Z`, push the tag.
3. `makepkg --printsrcinfo > aur/.SRCINFO`, copy both files to `aur-repo`, commit, push.
