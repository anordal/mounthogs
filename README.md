mounthogs
=========

List processes that are using a filesystem (or path prefix).

Like `lsof` and `fuser`, but doesn't hang when you need it the most
(because it only reads /proc).

Useful to find and kill those zombie processes holding a filesystem open
when you are trying to unmount it.

```
> mounthogs --help
Usage: mounthogs [--kill[=SIGNAL]] /mnt/mountpoint
```

## Output

It shows a flattened process tree from parent process to file.

Below is the resulting spectacle of trying to open a file over sshfs
in an apparently git aware editor only to have to kill it because it was unresponsive,
leaving a spree of zombie processes owned by pid 1:

```
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1324829 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
     ↳ /mnt/work/.git/objects/pack/pack-e599f31775a19af02036158c024fe6340c1381f1.pack
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1324869 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
     ↳ /mnt/work/.git/objects/pack/pack-e599f31775a19af02036158c024fe6340c1381f1.pack
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1324869 /usr/bin/git status -z -u
      ↳ 1325022 git-lfs filter-process
       ↳ /mnt/work/.git/lfs/tmp/1083739146
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1324829 /usr/bin/git status -z -u
      ↳ 1325023 git-lfs filter-process
       ↳ /mnt/work/.git/lfs/tmp/206597384
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1325403 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1325403 mounthogs: line 15: /proc/1325403/cmdline: No such file or directory
      ↳ 1325500 git-lfs filter-process
       ↳ /mnt/work/.git/lfs/tmp/3756370810
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1325949 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326082 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326110 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326140 git-lfs filter-process
     ↳ /mnt/work/.git/lfs/tmp/266177573
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326180 git-lfs filter-process
     ↳ /mnt/work/.git/lfs/tmp/795705282
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326181 git-lfs filter-process
     ↳ /mnt/work/.git/lfs/tmp/3044670479
1 /usr/lib/systemd/systemd --switched-root --system --deserialize=53
  ↳ 2030 /usr/lib/systemd/systemd --user
    ↳ 1326628 /usr/bin/git status -z -u
     ↳ /mnt/work/sdk/test-data/reference_scene_ydd20.zdf
sed: can't read /proc/1326628/status: No such file or directory
1326628 mounthogs: line 15: /proc/1326628/cmdline: No such file or directory
  ↳ 1326982 git-lfs filter-process
   ↳ /mnt/work/.git/lfs/tmp/1677593114
```

As shown, it's not pretty yet, but useful:
It ignores, but doesn't hide, inevitable toctou errors.
And the output isn't a tree simply because it doesn't deduplicate parent processes yet.

## Installation

install -m755 mounthogs.bash ~/.local/bin/mounthogs
