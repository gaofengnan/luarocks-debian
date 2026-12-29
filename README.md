![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/luarocks-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/luarocks-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/luarocks-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/luarocks-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/luarocks-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>LuaRocks for Debian
   </p>
</h1>
<p align="center">
 The package manager for the Lua programming language.
</p>

# LuaRocks for Debian

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [LuaRocks](https://github.com/luarocks/luarocks/)
hosted at [deb.griffo.io](https://deb.griffo.io)

**The package is called `luarocks` and the commands are `luarocks` and
`luarocks-admin`**, the same as the package in the official Debian and Ubuntu
archives. This package carries the latest upstream release, so it replaces the
archive's older `luarocks` on a normal `apt upgrade`.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

LuaRocks is written in Lua, so there is a single `Architecture: all` package
(`luarocks_<version>-<build>~griffo_all.deb`) for every suite and every
architecture.

The package is built from upstream's source with the same recipe as Debian's
own `luarocks` package, so files, paths and configuration match it:

- `luarocks` and `luarocks-admin` run on the first installed interpreter among
  Lua 5.1, 5.2, 5.3, 5.4 and 5.5 (through `lua-any`).
- `luarocks-5.1` … `luarocks-5.5` (and `luarocks-admin-5.x`) run LuaRocks for
  that Lua version, when its interpreter is installed.
- The configuration lives in `/etc/luarocks/config.lua` and
  `/etc/luarocks/config-5.x.lua`; rocks go to `/usr/local` when run as root and
  to `~/.luarocks` otherwise.

Differences from the archive package:

- Lua 5.2 is kept (Debian dropped it in 3.11.1, but Bookworm, Trixie and Ubuntu
  up to Resolute ship `luarocks-5.2`), so upgrading never removes a command you
  had. `luarocks-5.5` is included on every suite and works wherever a Lua 5.5
  interpreter is installed.
- It depends on `lua-compat53`: since 3.12 LuaRocks is written in Teal and needs
  compat53 when it runs on Lua 5.1 or 5.2.
- One small patch makes LuaRocks convert strings with `tonumber()` before
  `math.tointeger()`, which compat53 does not do; without it building any C rock
  with Lua 5.1 fails ([luarocks#1802](https://github.com/luarocks/luarocks/issues/1802)).

To build rocks for another Lua version, install its interpreter and headers
(`lua5.4 liblua5.4-dev`, for example) and use `luarocks-5.4`.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the LuaRocks source code, see
[LuaRocks](https://github.com/luarocks/luarocks/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-luarocks-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-luarocks-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/luarocks-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y luarocks
```

### Manual Installation

1. Download the .deb package from
   the [Releases](https://github.com/dariogriffo/luarocks-debian/releases) page.
2. Install it with apt, so the dependencies are pulled in.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

```sh
./build.sh <luarocks_version> <build_version>
# Example: ./build.sh 3.13.0 1
```

The binary package is built by `dpkg-buildpackage` from `debian/` inside a
Debian Bookworm container, the same way as the source package.

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates

## Disclaimer

- This repo is not open for issues related to LuaRocks. This repo is only for _unofficial_ Debian packaging.
