# barney-vkn

Vulkan port of [NVIDIA barney](https://github.com/NVIDIA/barney). Host code is
shared with upstream. Device code is not: upstream's is C++/CUDA, the Vulkan
backend has its own slang copy in `barney/native/slang/` and
`barney/rtcore/vulkan/slang/`. See `doc/VulkanBackend.md`.

## Always check upstream changes for device code

Whenever changes from upstream are pulled, merged, cherry-picked, or looked at
in this repository, find out which of them affect device code, because **these
have to be ported to slang by hand, and mostly nothing fails if that is
forgotten**:

1. Run `scripts/check-upstream-device-code.sh` before merging. It lists all
   upstream commits since the last ported one that touch files with device code.
2. Read the diff of each commit it lists. The script matches whole files, so
   some will turn out to be host-only. It can also miss things: look at structs,
   enums, and constants that the device reads, even in files it does not list.
3. Tell the user, for each commit: does it need porting, which slang files are
   affected (file map in `doc/VulkanBackend.md`), and why not if it does not.
   Say so explicitly if there is nothing to port.
4. Port following "Porting new upstream changes" in `doc/VulkanBackend.md`, and
   compare `barney_vulkan` to `barney_cuda`. Only update the sync commit in that
   document once everything up to that commit is ported or known not to need it.
   Commits after it that need no port go into the same table, so that nobody
   has to check them again.

## Follow `iw/pynari-wheels`

The upstream branch that `main` follows is **`iw/pynari-wheels`** of
https://github.com/ingowald/barney. It replaces `iw/kill-multi-rtc`, which it was
created from at `1f728a9c`. The regular linux and windows pynari wheels get built
from it, and this repository and barney-metal have to get whatever is added there:

| Called | Is |
|---|---|
| wheel branch | `iw/pynari-wheels` of https://github.com/ingowald/barney, created from `iw/kill-multi-rtc` at `1f728a9c` |
| barney-vulkan | https://github.com/vulkanite/barney-vkn, branch `main` |
| barney-metal | branch `iw/metal` of https://github.com/ingowald/barney (its main branch; there is no separate repository) |
| pynari | https://github.com/ingowald/pynari, branch `main` |

- When working in this repository, check for new commits there with
  `scripts/check-upstream-device-code.sh`, and tell the user if there are any.
  Nothing does this automatically.
- Commits on `iw/kill-multi-rtc` only matter once they are on `iw/pynari-wheels`.
- `pynari-vulkan` wheels get built from `main` here, and pynari refers to
  `barney_vulkan::` by name. With `BARNEY_ANARI_LIBRARY_NAME=barney_vkn` that
  namespace is `barney_vkn_vulkan`, and pynari does not link. Resolve that before
  such a commit gets to `main`.

## Also keep in sync with upstream's `iw/vulkan` branch

Changes on the `iw/vulkan` branch of https://github.com/ingowald/barney have to
come into this repository as well. All of them, not only device code. The script
above also lists what is not merged yet. Merge following "Merging `iw/vulkan`" in
`doc/VulkanBackend.md`. Its slang code comes with the merge, but still check that
no C++ device code changed without its slang counterpart.

## Device code changes made here

Porting to slang, as above, is also needed for changes to C++ device code that are made in this repository.
