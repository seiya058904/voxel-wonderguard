# 体素奇境塔防 · 资源与授权说明

- 游戏代码、体素几何配方、关节动画、着色器、界面图形和游戏内图标由本项目制作。单位头像用 Godot 对游戏里的三维模型离屏渲染得到。游戏内场景和角色不依赖在线图片服务。
- Godot Engine 4.8 使用 MIT 许可。发行目录附有 Godot-LICENSE.txt 与 Godot-ThirdParty.txt，包含引擎及其第三方组件的声明。请在分发副本时保留。
- 简体中文字体为 Noto Sans SC，随附 NotoSansSC-OFL.txt。Windows 版保留完整原字体，网页版用 FontTools 从同一字体离线生成仅包含游戏用字的 Wonderguard UI 可变字重子集。保留字体原始版权与 SIL Open Font License 1.1 声明。
- 项目使用 Sound 生成的器乐和部分环境声录音，经过选段、循环衔接和电平调整。程序合成的音效与环境层见 tools 中的 master.py、resonance.py、carnival.py 和 frontier_cues.py。全套包含 23 个 Vorbis 循环与 135 个 WAV 音效。2.0 为新单位、替换单位和岛屿合成了 52 段音效，新地图沿用已有的长音乐并搭配新的短音效。网页版按需加载长循环。原始生成会话与私有数据文件没有放进运行包。
- 设计阶段使用过 AI 概念图和用户提供的方向参考。参考集、原始生成记录和测试存档均不随源码与游戏分发。README 的图片取自游戏实机，演示录像由 Godot 按预设镜头和战斗流程录制。
- 《体素奇境塔防》 / Voxel Wonderguard 的原创部分由 seiya058904 保留所有权利，公开源码供查阅，授权范围见 LICENSE。引擎、字体等仍适用各自的许可。本文依据工程记录列明来源，未独立鉴定生成素材的独占性，也不代表商标审查结论。

引擎声明可查阅 [Godot 许可说明](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)，字体许可可查阅 [Google Fonts 的 Noto Sans SC 声明](https://github.com/google/fonts/blob/main/ofl/notosanssc/OFL.txt)。离线副本放在 licenses 文件夹。
