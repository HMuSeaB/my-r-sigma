# 仓库独立备份与敏感词隐蔽改名实施计划

为了彻底防止 GitHub 的 DMCA 扫荡和封禁风波波及您的项目，我们将为您提供一套**全方位的安全防封与双重独立备份方案**。本方案将把包含敏感词 `legado` 的仓库全部重命名为高度隐蔽的日常普通名称，清空或重写敏感描述，并专门为 `Luoyacheng/legado` (阅读Sigma) 新建一个独立的非 Fork 隐蔽仓库。

## 用户审核项

> [!IMPORTANT]
> 1. **隐蔽命名方案**：为了避免被 GitHub 的敏感词扫描算法关联，建议将以下三个仓库全部改名。我们为您设计了一套高度隐蔽的方案：
>    - **新设的独立 Sigma 版备份仓**：命名为 `my-r-sigma`，专门备份 Luoyacheng 的代码，主分支为 `main`。
>    - **之前重建的独立官方版仓 (现 `legado-origin`)**：改名为 `my-r-base`。
>    - **最初的原始 Fork 备份仓 (现 `legado-origin-fork`)**：改名为 `my-r-legacy`。
> 2. **敏感描述清空/重写**：我们将把所有新旧仓库在 GitHub 上的 Description 描述文字清空或改成非常低调的非敏感词（如 `Personal study and research project.`），彻底抹除任何“开源阅读”、“legado”、“3.0书源”等敏感中文和英文，保护您的账户安全。

## 开放性问题

> [!NOTE]
> 1. 您对上面的隐蔽命名方案（`my-r-sigma`、`my-r-base`、`my-r-legacy`）是否满意？如果您有更喜欢或者更低调的代号（例如某些普通单词或水果名），请告诉我。
> 2. 新建的 `my-r-sigma` 仓库，我们是否直接将 Luoyacheng 的主分支（`luo/main`）作为它的默认 `main` 分支进行初始化和推送？（推荐，这样仓库会极其纯净）。

## 拟定变更步骤

我们将通过本地终端使用 `gh` 客户端和 `git` 自动分步骤执行以下操作：

---

### 第一阶段：对现有仓库实施隐蔽改名与描述脱敏

1. **重命名官方独立版仓 (`legado-origin` -> `my-r-base`)**：
   - 运行：`gh repo rename my-r-base -R HMuSeaB/legado-origin --yes`
   - 脱敏描述：`gh repo edit HMuSeaB/my-r-base --description "Personal backup repository." --homepage ""`
   - 本地更新：将本地 Git 仓库的远程源 `origin` 的 URL 更新为新的隐蔽地址。

2. **重命名原始 Fork 备份仓 (`legado-origin-fork` -> `my-r-legacy`)**：
   - 运行：`gh repo rename my-r-legacy -R HMuSeaB/legado-origin-fork --yes`
   - 脱敏描述：`gh repo edit HMuSeaB/my-r-legacy --description "Personal archive repository." --homepage ""`

---

### 第二阶段：新建专门备份 Luoyacheng 版本的独立隐蔽仓库

1. **在 GitHub 上新建独立的隐蔽仓库 `my-r-sigma`**：
   - 创建命令：
     ```bash
     gh repo create HMuSeaB/my-r-sigma --public --description "Personal study project."
     ```

2. **本地推送 Luoyacheng 版本的核心分支**：
   - 在本地新建一个临时的 remote 比如叫 `sigma-remote` 关联至新仓库。
   - 将本地已有的 `luo-main`（已追随 Luoyacheng 的最新 main 分支）推送到新仓库作为默认主分支 `main`：
     ```bash
     git push -u sigma-remote luo-main:main --force
     ```
   - 推送 Luoyacheng 的其他关键分支如 `luo/cronet` 到新仓库中：
     ```bash
     git push sigma-remote luo/cronet:cronet
     git push sigma-remote luo/record2025:record2025
     ```
   - 推送所有的标签 (Tags)：
     ```bash
     git push sigma-remote --tags --force
     ```

---

## 验证计划

### 自动化与终端验证
- 执行 `gh repo list HMuSeaB` 查看您的公开仓库列表，确认所有含有 `legado` 的仓库名字和描述均已安全脱敏。
- 验证新备份仓库 `my-r-sigma` 是否包含了 Luoyacheng 的全部 Commits 和 Tags。

### 手动验证
- 您可以直接登录 GitHub 网页版，检查您的仓库列表。所有仓库都将变成极度低调、且与 `legado` 毫无表面关联的代号仓库。
