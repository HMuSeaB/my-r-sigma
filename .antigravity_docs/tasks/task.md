# 仓库改名防封与独立备份任务看板

- [ ] 对现有敏感仓库执行重命名与描述脱敏
  - [ ] 将官方独立版 `legado-origin` 重命名为 `my-r-base` 并修改描述
  - [ ] 将原始 Fork 仓 `legado-origin-fork` 重命名为 `my-r-legacy` 并修改描述
  - [ ] 本地更新原 `origin` 的远程推送 URL 地址
- [ ] 创建并初始化专门备份 Luoyacheng 的独立仓库
  - [ ] 在 GitHub 上新建独立的隐蔽仓库 `my-r-sigma` 并设置脱敏描述
  - [ ] 本地绑定 `sigma-remote` 关联至新仓库
  - [ ] 推送 `luo-main` 代码到新仓库作为默认 `main` 分支
  - [ ] 推送 Luoyacheng 的核心分支（如 `cronet`, `record2025`）至新仓库
  - [ ] 推送所有 Tags 标签至新仓库
- [ ] 验证与清理工作
