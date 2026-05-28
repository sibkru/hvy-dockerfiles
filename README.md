# hvy-dockerfiles

Public build images for the Hopper team's [`hvy`](https://git.intern.spaceteamaachen.de) build system.
These are published so team members can **pull** prebuilt images instead of building them
locally (the ARM toolchain image in particular is slow to build from scratch).

All images are multi-arch (`linux/amd64` + `linux/arm64`).

| Image | Docker Hub | Contents | Size (per arch) |
|-------|------------|----------|------|
| embedded | [`sibkru/hopper-hvy-embedded`](https://hub.docker.com/r/sibkru/hopper-hvy-embedded) | Ubuntu 24.04 + Arm GNU Toolchain (`arm-none-eabi` GCC 14.3) + cmake/ninja/make/git/python3/sccache | ~1.19 GB |
| nanopb | [`sibkru/hopper-hvy-nanopb`](https://hub.docker.com/r/sibkru/hopper-hvy-nanopb) | python:3.12-slim + nanopb + protobuf compiler + grpcio-tools | ~425 MB |
| linux-cpp | [`sibkru/hopper-hvy-linux-cpp`](https://hub.docker.com/r/sibkru/hopper-hvy-linux-cpp) | Ubuntu 22.04 + build-essential + cmake/git/python3 (native C/C++ host builds) | ~450 MB |

---

## sibkru/hopper-hvy-embedded

ARM Cortex-M (`arm-none-eabi`, GCC 14.3.Rel1) cross-build image for the Hopper `hvy` build system.

**Contains:** Ubuntu 24.04, the Arm GNU Toolchain 14.3.Rel1 (GCC, binutils, newlib, gdb),
plus `cmake`, `ninja`, `make`, `git`, `python3`, `sccache`. Only the Cortex-M multilibs are
kept (`v6-m`/`v7-m`/`v7e-m`/`v8-m`); the Cortex-A/R-profile and ARM-state variants are removed
to cut image size, since Hopper targets Cortex-M only.

**Tags:** `14.3.rel1` (pinned, preferred), `latest`.

**Licensing:** contains GPLv3 / LGPL / BSD / permissive-licensed components.
Full notices ship inside the image at `/opt/arm-gnu-toolchain/license.txt` and
`/usr/share/doc/*/copyright`. Corresponding source for the GPL components:

- Arm GNU Toolchain 14.3.Rel1 — <https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads>
- Ubuntu packages — the standard Ubuntu source archives.

The Dockerfile in this repo documents the exact upstream URLs and versions.
This image is **not affiliated with or endorsed by Arm Ltd.**; "Arm" is a trademark of Arm Ltd.
and is used here only to describe the toolchain contained in the image.

## sibkru/hopper-hvy-nanopb

nanopb + protobuf code-generation image for the Hopper `hvy` build system, used to generate
`.pb.c` / `.pb.h` from `.proto` definitions.

**Contains:** python:3.12-slim, nanopb (pinned to commit `fc7d53c`), the protobuf compiler,
and `grpcio-tools`.

**Tags:** `fc7d53c` (pinned to the nanopb commit, preferred), `latest`.

**Licensing:** nanopb is zlib-licensed (`/nanopb/LICENSE.txt`); protobuf is BSD-3-Clause,
`grpcio-tools` is Apache-2.0, and the Debian base is a GPL/LGPL/BSD/MIT mix with notices under
`/usr/share/doc/*/copyright` and the Python packages' `dist-info`. Corresponding source for the
GPL components is available from the standard Debian source archives. nanopb upstream:
<https://github.com/nanopb/nanopb>.

## sibkru/hopper-hvy-linux-cpp

Native Linux C/C++ build image for the Hopper `hvy` build system, used for the Connect3 plugins,
the desktop unit tests (DCM / TCB / sequence validator), and the host-side protobuf build.

**Contains:** Ubuntu 22.04 + `build-essential` (GCC, g++, make, libc6-dev), `cmake`, `git`,
`python3`, `ca-certificates`. protobuf is **not** installed from apt — every `protoc` call uses
the statically-built protobuf produced from source by the `build-protobuf` task.

**Tags:** `22.04` (pinned to the Ubuntu base, preferred), `latest`.

**Licensing:** GPLv3 / LGPL / BSD / permissive components, all unmodified from the Ubuntu 22.04
archive (`build-essential`, glibc, `git`, `cmake`, `python3`), with notices under
`/usr/share/doc/*/copyright`. Corresponding source for the GPL components is available from the
standard Ubuntu source archives. Not affiliated with or endorsed by Canonical Ltd.

---

## Building & publishing (maintainers)

Images are published as native multi-arch manifests using two native builders — `arm64` on an
Apple-Silicon Mac, `amd64` on a Linux host — so neither arch is QEMU-emulated.

```sh
# One-time: a docker context for the amd64 build host, then a two-node buildx builder.
docker context create home-amd64 --docker "host=ssh://sib@<amd64-host>"
docker buildx create --name hvy-native --platform linux/arm64 default
docker buildx create --append --name hvy-native --platform linux/amd64 home-amd64

docker login   # Docker Hub (sibkru); push uses these creds for both nodes

# embedded
docker buildx build --builder hvy-native --platform linux/amd64,linux/arm64 \
  -t sibkru/hopper-hvy-embedded:14.3.rel1 -t sibkru/hopper-hvy-embedded:latest \
  --push embedded/

# nanopb
docker buildx build --builder hvy-native --platform linux/amd64,linux/arm64 \
  -t sibkru/hopper-hvy-nanopb:fc7d53c -t sibkru/hopper-hvy-nanopb:latest \
  --push nanopb/

# linux-cpp
docker buildx build --builder hvy-native --platform linux/amd64,linux/arm64 \
  -t sibkru/hopper-hvy-linux-cpp:22.04 -t sibkru/hopper-hvy-linux-cpp:latest \
  --push linux-cpp/
```

Verify a published manifest has both arches:

```sh
docker buildx imagetools inspect sibkru/hopper-hvy-embedded:14.3.rel1
```
