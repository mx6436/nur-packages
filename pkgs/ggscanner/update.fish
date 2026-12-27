#!/usr/bin/env -S nix shell nixpkgs#fish nixpkgs#git nixpkgs#gnused nixpkgs#nix nixpkgs#nix-update --command fish

set pkg_name ggscanner
set repo mx6436/GGScanner
set branch main
set pkg_file (pwd)/pkgs/$pkg_name/package.nix

set lfs_files \
    genshin/src/scanner/common/models/ch_PP-OCRv4_rec_infer.onnx \
    genshin/src/scanner/common/models/PP-OCRv5_mobile_rec.onnx \
    genshin/src/scanner/common/models/PP-OCRv6_tiny_rec.onnx \
    yas/src/ocr/paddle_paddle_model/ch_PP-OCRv4_rec_infer.onnx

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

for lfs_path in $lfs_files
    set oid (git -C $tmpdir/repo show "$rev:$lfs_path" | string match -rg '^oid sha256:([0-9a-f]{64})$')
    if test -z "$oid"
        echo "ERROR: Failed to read LFS pointer for $lfs_path"
        exit 1
    end
    set hash (nix hash convert --hash-algo sha256 --to sri $oid)
    if test $status -ne 0 -o -z "$hash"
        echo "ERROR: Failed to convert LFS hash for $lfs_path"
        exit 1
    end
    set escaped_path (string replace -a '/' '\/' -- $lfs_path)
    sed -i -E \
        -e "/^    \"$escaped_path\" =\$/{n;s|^      \".*\";\$|      \"$hash\";|}" \
        $tmpdir/package.nix
    if test $status -ne 0
        echo "ERROR: Failed to update LFS hash for $lfs_path"
        exit 1
    end
end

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
