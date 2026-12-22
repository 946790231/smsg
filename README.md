# 神魔三国 · 单机增强版

基于原始单机版 `神魔三国.apk.1.1` 制作的安卓单机增强版，当前版本 **1.4.5 (29)**。

内置服务端 `com.single.gm.LocalServer`（监听 `127.0.0.1:10000`），通过扩展层 `com.single.gm.LocalServerExt` 补齐/修复原单机服务端缺失的协议，无需联网、无需模拟器。

## 目录结构

| 路径 | 说明 |
|---|---|
| `神魔三国.apk.1.1` | 原始 1.1 APK（本地只读参考，因体积较大未纳入 Git） |
| `更新日志.md` | 各版本变更记录 |
| `work/PLAYABLE_NOTES.md` | 开发/测试详细笔记 |
| `work/ext_src/src/com/single/gm/LocalServerExt.java` | 扩展服务端源码（主要改动） |
| `work/ext_src/stub/com/single/gm/LocalServer.java` | 编译期 stub（不要打包进 APK） |
| `work/ext_assets/ext_skills.json` | 扩展数据：技能组/技能书/主动技能/品质进阶/魔化/化神节点/组合技/被动技能 |
| `work/ext_assets/ext_tower.json` | 扩展数据：转生塔 20 个关卡段位（`systemTowerStage`）与 100 张客户端原版地图（`tower_map/1~100`） |
| `work/ext_assets/ext_drops.json` | 扩展数据：`forcesDropTool` 中活动副本/转生塔部队（`forcesId>=30000`）的原版潜在掉落表 |
| `work/apktool_test/` | apktool 解码工程（Manifest、资源、assets；版本号在 `apktool.yml`） |
| `work/smali_out/` | 原 `classes.dex` 反汇编（未纳入 Git；构建时若不存在会自动用 baksmali 从 `work/apktool_test/classes.dex` 生成） |
| `work/patch_smali.py` | 给 `LocalServer` 注入扩展钩子，并把 `simulate` 替换为 `LocalServerExt.simulateBattle` |
| `work/build.sh` | 一键构建脚本 |
| `work/build_apk.py` | 合并 `classes.dex`/`classes2.dex` 与 `base_apktool.apk` |
| `work/tools/` | 构建所需工具（apktool、uber-apk-signer、android.jar、json.jar、dx/smali 最小依赖） |
| `work/dec/` | 解密后的客户端 Lua 代码（查阅逻辑用） |
| `work/static_json/` | 解密后的静态配置（英雄、技能、关卡、VIP 等） |
| `work/jadx_out/` | 反编译的 `LocalServer` Java 参考代码 |
| `work/ui.py` 等 | 平板调试辅助脚本（截图/点击/日志） |

## 环境要求

- macOS / Linux（Windows 建议 WSL 或 Git Bash 运行构建脚本）
- JDK 8 或以上（`javac` / `java` 在 PATH 中）
- Python 3
- zsh（`work/build.sh` 使用 zsh；其他 shell 可逐条执行脚本内命令）
- 可选：adb（安装到真机/平板）

## 构建

```bash
cd work
zsh build.sh
```

产物：

```
work/ext_build/signed/shenmo_ext_unsigned-aligned-debugSigned.apk
```

构建流程简述：

1. `javac` 编译 `LocalServerExt.java`（依赖 `tools/android.jar`、`tools/json.jar`）
2. `dx` 生成 `classes2.dex`
3. `patch_smali.py` 复制 `smali_out` → `smali_patched` 并注入钩子
4. `smali` 汇编得到 `classes.dex`
5. 拷贝 `ext_assets/ext_skills.json`、`ext_assets/ext_tower.json`、`ext_assets/ext_drops.json` 到 `apktool_test/assets/`
6. `apktool b apktool_test` 生成 `base_apktool.apk`
7. `build_apk.py` 替换 `classes.dex` 并加入 `classes2.dex`
8. `uber-apk-signer` 对齐并签名（v1+v2+v3）

## 安装到设备

```bash
adb install -r work/ext_build/signed/shenmo_ext_unsigned-aligned-debugSigned.apk
```

- 同签名可直接覆盖安装，存档保留
- 首次启动若系统弹“风险提示 / 移入管控 / SDK 版本过低”，按提示允许/继续即可
- 存档位置：应用私有目录 `files/gm_save.json`

## 修改版本号

- `work/apktool_test/apktool.yml`：

```yaml
versionInfo:
  versionCode: 29
  versionName: 1.4.5
```

- `work/apktool_test/assets/version`：写入 `1.4.5`

修改后重新执行 `cd work && zsh build.sh`。

## 推送到远程 Git 仓库

本目录已初始化本地 Git 仓库（分支 `main`）。在 GitHub / GitLab / Gitee 等平台新建空仓库后：

```bash
git remote add origin <你的仓库地址>
git push -u origin main
```

另一台电脑：

```bash
git clone <你的仓库地址>
cd smsg/work
zsh build.sh
```

如果仓库托管平台有单文件大小限制：构建必需的 `work/apktool_test/assets/resources.zip`（约 50MB）小于 GitHub 100MB 限制。原始 `神魔三国.apk.1.1`（约 57MB）与 `work/smali_out/`（约 53MB）因体积较大未纳入 Git；`smali_out` 会在构建时自动生成，原始 APK 仅在重新解码 apktool 工程时需要，可另行备份。

## 注意事项

- `work/toggle_test_progress.py`、`toggle_dupe.py`、`toggle_lv.py` 仅用于调试测试注入，最终包必须关闭测试开关（`toggle_test_progress.py off`）后再构建。
- 不要提交 `work/ext_build/`、`work/smali_patched/`、`work/android_sdk/`、`work/venv/` 等生成目录（已在 `.gitignore` 忽略）。
- 构建产物为 debug 签名；如需正式发布可替换签名配置。
