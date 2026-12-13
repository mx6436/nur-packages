# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 仓库

个人 NUR 仓库（`mx6436`），flake 输入为 `nixos-unstable`。除本文件说明的仓库结构外，构建、打包与代码风格遵循 nixpkgs 规范，不在此重复；某个包特有的处理方式记录在该包的源码注释中。

## 常用命令

```bash
nix fmt                                                           # nixfmt-tree 格式化
nix build --no-link --print-out-paths .#<包名>                    # 构建单个包
nix flake show                                                    # 查看 flake 输出
nix run nixpkgs#nix-update -- --flake --use-update-script <包名>  # 与 CI 相同的更新命令
./pkgs/<包名>/update.fish                                         # 直接运行包的更新脚本
nix build --no-link --print-out-paths -f ci.nix cacheOutputs      # 复现 CI 构建（NIX_PATH 需提供 nixpkgs）
```

## 架构

- **包自动发现**：`default.nix` 用 `pkgs.lib.makeScope` + `builtins.readDir` 扫描 `pkgs/*/package.nix`，无需注册；同一 scope 内的包按目录名互相引用。
- **flake 输出**：`legacyPackages`（`default.nix` 全部内容）、`packages`（仅 derivation）、`nixosModules`、`formatter`（nixfmt-tree）。
- **CI 包集合**：`ci.nix` 的 `buildPkgs` 排除 `meta.broken` 和非 free 许可的包，`cachePkgs` 在 `buildPkgs` 基础上再排除 `preferLocalBuild`；CI 构建的是 `cacheOutputs`。
- **NixOS 模块**：`nixos-modules/default.nix` 自动发现目录内除 `default.nix` 外的 `.nix`，文件名即模块属性名；模块通过 `pkgs.callPackage ../pkgs/<name>/package.nix { }` 直接取包。

## 自动更新与 CI

更新与构建由 `.github/workflows/` 下的工作流驱动。包的自动更新逻辑写在 `pkgs/<包名>/update.fish`，通过 `passthru.updateScript` 暴露；触发条件和具体流程直接看对应的 workflow 文件。

## 提交信息

- `nix-update` 生成的标题形如 `<包名>: <旧版本> -> <新版本>`（如 `reliquary-archiver: 0.19.0 -> 0.20.0`）。
- 其他常用前缀：`ci:`、`chore:`、`build(deps):`。
