# LyndonAS

从 Lyndon 闭集构造多重次数齐次代数，通过超级字母三元重叠和原关系兼容条件计算 Gröbner 条件，再进行系数理想饱和与参数求解。

## 运行

需要 Wolfram Language / Mathematica，已在 15.0.1 验证。无需 NCAlgebra 或其他外部包。下载或克隆仓库后，在新内核中运行：

```wolfram
Get["/path/to/LyndonAS/RunConstructionSuper.wl"]
```

将 `/path/to/LyndonAS` 替换为仓库所在目录。入口会自动从自身所在目录加载依赖。只需编辑入口顶部配置：

```wolfram
alphabetSize = 2;
U = {{1}, {2, 1}, {2, 2, 1}, {2}};
letterDegrees = ConstantArray[1, alphabetSize];
braidingMatrix = Automatic;
tailMode = "Kharchenko";
extraConditions = True;
```

字母编号从小到大排列；词采用大于所有真后缀的 Lyndon 约定。U 必须包含所有单字母且对 Lyndon 因子闭合。改变字母数时同步修改 U 和次数。Automatic 生成 q11、q12 等符号参数，所有辫子系数要求非零。使用精确数，避免机器小数。

`extraConditions` 可加入参数等式。`tailMode = "None"` 会改变所研究的代数族。`runSaturation`、`runReduce` 控制饱和与求解；各阶段的 `*TimeLimit` 以秒计，`maxReductions` 限制约化次数。

## 文件与结果

- `RunConstructionSuper.wl`：单算例运行入口、配置及结果保存。
- `LyndonASSuper.wl`：超级字母转换、三元重叠与原关系兼容性检查。
- `LyndonAS.wl`：词运算、原始关系构造、系数饱和、求解及条件性不变量。
- `dim5/`：5 维全部 3 个闭集（`D5_1`–`D5_3`）的批量验算脚本 `RunDim5All.wl`、汇总表及完整计算结果。
- `dim6/`：6 维全部 8 个闭集（`N1`–`N8`）的批量验算脚本 `RunDim6All.wl`、汇总表及完整计算结果。
- `downup/`：广义 down-up 代数族（论文 Proposition 5.4 充分性，$2\leq n\leq 5$ 全部重叠组合精确符号约化为零）的 Mathematica 验证脚本 `VerifyGeneralizedDownUp.wl` 及汇总结果。

批量复现 5 维、6 维或广义 down-up 代数族结果：

```wolfram
Get["/path/to/LyndonAS/dim5/RunDim5All.wl"]
Get["/path/to/LyndonAS/dim6/RunDim6All.wl"]
Get["/path/to/LyndonAS/downup/VerifyGeneralizedDownUp.wl"]
```

运行单算例会在入口所在目录生成 `construction-result-super.wl` 和两个 `super-*-checkpoint.wl` 文件。完整结果可用 `Get` 读取。输出包含交换关系、方程数、解和完成状态。`Solution: False` 表示无解；超时或失败不代表无解，须查看状态。临时检查点文件已加入 Git 忽略列表。

约化使用首一关系，不除以参数表达式；超级字母检查同时保留原关系兼容条件。参数求解在复数域进行。全局维数、GK 维数及 Hilbert 级数的结论以 Gröbner 条件及相应 Kharchenko 定理假设成立为前提。

算法依据：Zhou–Lu, [Lyndon words for Artin-Schelter regular algebras](https://arxiv.org/abs/1403.0385), Lemma 3.3。

## Contributors

- **W. Liu** ([@liuwei1029](https://github.com/liuwei1029)) — 作者与维护者，负责数学设计、代码审校与全部结果的独立验证。
- **ChatGPT (OpenAI)** & **Gemini (Google)** — AI 协作助手，辅助参与 Wolfram Language 代码实现、测试、验证脚本编写与文档整理。
