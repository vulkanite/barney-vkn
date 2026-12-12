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

The same goes for changes to C++ device code that are made in this repository.
