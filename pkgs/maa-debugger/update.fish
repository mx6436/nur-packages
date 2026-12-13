#!/usr/bin/env -S nix shell nixpkgs#fish nixpkgs#git nixpkgs#gnused nixpkgs#nix nixpkgs#nix-update --command fish

set pkg_name maa-debugger
set repo MaaXYZ/MaaDebugger
set branch rft/nodejs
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

set rev (git -C $tmpdir/repo rev-parse HEAD)
set date (git -C $tmpdir/repo show -s --pretty=format:%cs HEAD)
set tag (git -C $tmpdir/repo describe --tags --abbrev=0 2>/dev/null | string replace -r '^v' '')
if test -z "$tag"; or not string match -qr '^[0-9]' -- "$tag"
    set tag 0
end
set pkg_version "$tag-unstable-$date"

set current_version (string match -rg '^  version = "(.*)";$' <$pkg_file)
set current_rev (string match -rg '^    rev = "(.*)";$' <$pkg_file)

if test "$current_version" = "$pkg_version"; and test "$current_rev" = "$rev"
    echo "Already up to date: $pkg_version ($rev)"
    exit 0
end

echo "Updating $pkg_name: $current_version -> $pkg_version ($rev)"

cp $pkg_file $tmpdir/package.nix.orig
cp $pkg_file $tmpdir/package.nix
sed -i -E \
    -e "s|^  version = \".*\";\$|  version = \"$pkg_version\";|" \
    -e "/^  src = fetchFromGitHub [{]\$/,/^  [}];\$/ s|^    rev = \".*\";\$|    rev = \"$rev\";|" \
    $tmpdir/package.nix

if not string match -q -- "*  version = \"$pkg_version\";*" (cat $tmpdir/package.nix)
    echo "ERROR: Failed to write the version to $pkg_file"
    exit 1
end
if not string match -q -- "*    rev = \"$rev\";*" (cat $tmpdir/package.nix)
    echo "ERROR: Failed to write the revision to $pkg_file"
    exit 1
end

cp $tmpdir/package.nix $pkg_file
if not nix-update --flake --version=skip $pkg_name
    cp $tmpdir/package.nix.orig $pkg_file
    echo "ERROR: Failed to update the source and dependency hashes"
    exit 1
end

echo "--- Updated $pkg_name to $pkg_version ---"
