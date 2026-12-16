# 电子木鱼 ElectronicMuyu

点木鱼, 功德 +1, 带合成敲击声, 震动反馈, 上飘动画, 自动敲和功德清零, 功德数本地保存。

## 云编译出 IPA

1. 在 GitHub 新建一个空仓库, 把本文件夹所有文件传上去, 包括隐藏的 .github 文件夹
2. 传完后打开仓库的 Actions 页面, Build IPA 会自动跑, 也可以点 Run workflow 手动跑
3. 跑完后在该次运行页面底部的 Artifacts 里下载 ElectronicMuyu-IPA, 解压得到 ElectronicMuyu.ipa
4. 这是未签名 IPA, 用自己的证书, 侧载工具或巨魔签名安装

改代码后重新 push, 会自动重新编译一版。
