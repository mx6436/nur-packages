#!/usr/bin/env -S nix shell nixpkgs#fish nixpkgs#git nixpkgs#nix nixpkgs#nix-update --command fish

set pkg_name maa-debugger
set repo MaaXYZ/MaaDebugger
set branch v2
set pkg_file (pwd)/pkgs/$pkg_name/package.nix

set tmpdir (mktemp -d)

function cleanup_tmpdir --on-event fish_exit --on-signal INT --on-signal TERM
    rm -rf $tmpdir
end

echo "--- Fetching $repo ($branch) ---"
git clone --quiet --filter=blob:none --no-checkout --single-branch --branch $branch \
    "https://github.com/$repo.git" $tmpdir/repo
or begin
    echo "ERROR: Failed to clone $repo"
    exit 1
end

set tag (git -C $tmpdir/repo describe --tags --abbrev=0 2>/dev/null | string replace -r '^v' '')
if test -z "$tag"; or not string match -qr '^[0-9]' -- "$tag"
    set tag 0
end

cp $pkg_file $tmpdir/package.nix.orig
if not nix-update --flake --version="branch=$branch" --version-regex="v?($tag-unstable-.*)" $pkg_name
    cp $tmpdir/package.nix.orig $pkg_file
    echo "ERROR: Failed to update $pkg_name"
    exit 1
end
