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

## Also keep in sync with upstream's `iw/vulkan` branch

Changes on the `iw/vulkan` branch of https://github.com/ingowald/barney have to
come into this repository as well. All of them, not only device code. The script
above also lists what is not merged yet. Merge following "Merging `iw/vulkan`" in
`doc/VulkanBackend.md`. Its slang code comes with the merge, but still check that
no C++ device code changed without its slang counterpart.

## Device code changes made here

Porting to slang, as above, is also needed for changes to C++ device code that are made in this repository.
