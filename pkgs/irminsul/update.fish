#!/usr/bin/env -S nix shell nixpkgs#fish nixpkgs#nix nixpkgs#nix-update nixpkgs#jq nixpkgs#curl --command fish

set package_name irminsul
set package_dir pkgs/$package_name
set manifest_file $package_dir/manifest.json
set game_data_repo Dimbreath/animegamedata2

echo "--- Updating $package_name ---"
nix-update --flake $package_name
if test $status -ne 0
    echo "ERROR: Failed to update $package_name"
    exit 1
end

echo "--- Fetching latest game data revision ---"
set game_data_rev (curl -fsS "https://gitlab.com/api/v4/projects/"(string replace '/' '%2F' $game_data_repo)"/repository/branches/main" | jq -er .commit.id)
if test $status -ne 0 -o -z "$game_data_rev"
    echo "ERROR: Failed to fetch game data revision"
    exit 1
end

set base_url "https://gitlab.com/$game_data_repo/-/raw/$game_data_rev"

set files TextMap_MediumEN.json \
    AvatarExcelConfigData.json AvatarSkillDepotExcelConfigData.json \
    AvatarSkillExcelConfigData.json ConstValueExcelConfigData.json \
    EquipAffixExcelConfigData.json MaterialExcelConfigData.json \
    ReliquaryAffixExcelConfigData.json ReliquaryExcelConfigData.json \
    ReliquaryMainPropExcelConfigData.json ReliquarySetExcelConfigData.json \
    WeaponExcelConfigData.json

set manifest_data (jq -n --arg rev "$game_data_rev" '{gameDataRev: $rev, files: {}}')

echo "--- Calculating hashes ---"

for file in $files
    if test "$file" = TextMap_MediumEN.json
        set subdir TextMap
    else
        set subdir ExcelBinOutput
    end

    echo "Processing: $file"
    set hash (nix store prefetch-file --json "$base_url/$subdir/$file" | jq -er .hash)
    if test $status -ne 0 -o -z "$hash"
        echo "ERROR: Failed to prefetch $file"
        exit 1
    end

    set manifest_data (echo $manifest_data | jq --arg f "$file" --arg h "$hash" '.files += {($f): $h}')
    if test $status -ne 0
        echo "ERROR: Failed to update manifest data for $file"
        exit 1
    end
end

# Only rewrite the manifest when the file contents change, since the revision
# alone may advance without any data change.
echo "--- Checking for meaningful changes ---"
set has_changes 1
if test -f $manifest_file
    set old_files (jq -eS '.files' $manifest_file)
    if test $status -ne 0
        echo "ERROR: Failed to parse files from $manifest_file"
        exit 1
    end

    set new_files (echo $manifest_data | jq -S '.files')
    if test $status -ne 0
        echo "ERROR: Failed to extract files from generated manifest data"
        exit 1
    end

    if test "$old_files" = "$new_files"
        set has_changes 0
    end
end

if test $has_changes -eq 1
    echo $manifest_data | jq . >$manifest_file
    echo "--- Game data hashes have been updated ---"
else
    echo "--- No meaningful changes in game data ---"
end
