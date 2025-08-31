# Hybrid CEX/DEX Arbitrage System (Skeleton)

本仓库根据 `design.md` 设计文档，搭建了一个“链上治理 + 链下执行”的混合套利系统的基础骨架，便于后续逐步实现与审计。

## 目录结构（初始）
- `contracts/`：Solidity 合约源码（ParameterStore、StrategyRouter、Vault 等）。
- `offchain/`：链下服务（MarketGateway、OpportunityEngine、Planner、RiskGuard、Executors、Inventory、Settlement、Observability、Persistence）。
- `scripts/`：脚本与运维辅助（预留）。
- `.gitignore`：忽略规则。
- `design.md`：详细的系统设计说明。

## 快速开始（骨架）
- 合约：当前仅提供接口/占位实现，用于约束外部交互语义与事件；后续可接入 Foundry/Hardhat 编译与测试。
- 链下：`offchain/main.py` 提供基础 CLI，模块均为占位实现，可逐步替换为真实逻辑。

### 运行链下骨架
1) 可选：复制配置模板并按需填写
   - `cp .env.example .env`
2) 运行演示流水线（无需外部依赖）
   - `python3 -m offchain.main --service all`
   - 或分别运行某个子模块：`python3 -m offchain.main --service market|planner|executor`

### 运行合约测试（Foundry）
1) 安装 Foundry（本地一次性）
   - macOS/Linux：`curl -L https://foundry.paradigm.xyz | bash`，然后 `foundryup`
2) 在项目根目录运行
   - `forge test -vv`
3) 说明
   - 本仓库已提供 `foundry.toml`，测试位于 `contracts/test/`，不依赖外部库，可离线运行。

## 后续路线
1) 完善合约安全约束（Timelock、事件、白名单、限额、暂停开关）。
2) 接入聚合器/DEX 的接口与防滑点保护；引入库后进行单元测试。
3) 链下完善数据采集、机会识别、执行与风控闭环；逐步引入 AI 预测与优化模块。
4) 增加监控、告警与对账工具，打通 CI。

详见 `design.md`。

## 工作总结与技术选型（V0 骨架）

### 工作总结
- 初始化仓库与基础结构：`.gitignore`、`README`、`scripts/`。
- 搭建链上合约最小骨架：
  - `AccessRoles.sol` 极简角色控制（OWNER/PAUSER/EXECUTOR）。
  - `ParameterStore.sol` 风控参数与白名单（滑点、单笔/单日限额、聚合器/交易对白名单、暂停）。
  - `StrategyRouter.sol` 限价保护的 DEX 执行入口占位（仅做参数校验与事件记录）。
  - `Vault.sol` 基础资金库（ETH/ERC20 存取）。
- 搭建链下服务骨架与 CLI：`MarketGateway` → `OpportunityEngine` → `Planner` → `RiskGuard` → `Executor`；提供 `.env.example` 与轻量日志。

### 技术选型（当前与规划）
- 合约语言与版本：Solidity `^0.8.20`（内置安全检查、简化示例）。
- 访问控制：当前为自研极简 `AccessRoles` 便于骨架演示；后续将切换至 OpenZeppelin `AccessControl` + `TimelockController`，并采用 UUPS/Proxy 升级模式（升级权受 Timelock + 多签约束）。
- DEX 聚合器接入：V0 未接入真实调用；V1 计划支持 0x/1inch 等，强制最小到手量（`minAmountOut`）与交易对白名单校验。
- 工具链（规划）：
  - 合约优先使用 Foundry（快速编译/测试/模糊测试），备选 Hardhat（如需 TypeChain）。
  - 链下使用 Python 3.10+，骨架零第三方依赖；后续可加入 `pytest`、`mypy`、`ruff`、`pydantic` 等。
- 配置与密钥：开发态使用 `.env`；生产态建议迁移到 Secrets Manager（1Password/Vault/KMS），避免平面文件明文。
- 数据持久化：骨架仅日志打印；迭代建议以 `JSONL → DuckDB/Parquet` 起步，必要时接入时序库（Influx/Timescale）。
- 可观测性：当前轻量 stdout 日志；后续引入结构化日志 + OpenTelemetry/Prometheus 指标与告警。

### 实现思路与整体架构
- 链上承担“安全内核 + 风控参数 + 可审计事件”，严格白名单与限价保护；不直接调用 CEX。
- 链下负责“行情采集 → 机会识别 → 计划与优化 → 风控校验 → 执行与回滚 → 对账/监控”，支持 CEX↔CEX 与 DEX↔CEX 场景。
- 优先“无转账对冲套利”，周期性再平衡库存，降低链上转账与跨链的延迟与成本风险。

## 下一步计划（里程碑）
1) 合约工具链接入
   - 采用 Foundry，新增 `foundry.toml`、基础构建与测试脚手架。
   - 最小测试覆盖 `ParameterStore`（角色/白名单/暂停）与 `StrategyRouter`（参数校验/事件）。
2) 治理与安全强化
   - 引入 OpenZeppelin `AccessControl` + `TimelockController`；规划 UUPS 代理升级路径。
   - `Vault` 与 `StrategyRouter` 的安全授权边界清晰化，增加事件与限额防护。
3) DEX 聚合器适配
   - 增加 0x/1inch 适配占位接口与严格滑点保护；对失败/回滚路径进行事件化记录。
4) 链下模块细化
   - 定义统一的类型模型（`dataclasses`/`pydantic`），完善 Planner 输入输出契约。
   - 增加 `Executors` 幂等键、重试/撤单策略；`Inventory` 再平衡触发器。
5) 数据与观测
   - 引入最小数据存储（本地 `JSONL/DuckDB`），沉淀行情/成交/事件。
   - 增加结构化日志与基础指标（延迟、滑点、胜率、PNL）。
6) CI 与质量
   - 配置 `pytest`/Foundry 测试与代码规范（`ruff`/`mypy`），添加 GitHub Actions。

## 测试策略与约定（供后续自动化编码参考）

### 测试金字塔
- 单元测试：覆盖纯函数/小模块（风控校验、参数设置、边界条件）。
- 集成测试：打通链下管线（机会→计划→风控→执行）与合约交互（Anvil 上的 Router 调用）。
- 端到端/回测：基于录制的行情/成交数据，重放评估胜率、滑点与延迟；不依赖真实交易所。

### 目录与工具
- Solidity：Foundry（`forge test`），目录建议 `contracts/test/`。
- Python：`pytest` + `coverage`，目录 `tests/offchain/`；类型检查使用 `mypy`，风格检查使用 `ruff`。
- 数据夹具：`tests/fixtures/` 下存放 `*.jsonl`（ticks/fills）与示例机会列表。

### 合约测试清单（最小集）
- `ParameterStore`
  - 仅 OWNER 可修改参数与白名单；`PAUSER` 可 `pause/unpause`。
  - `setMaxSlippageBps` 边界：`<=10000`；`pairKey` 一致性。
- `StrategyRouter`
  - 未授权/未在白名单/已暂停/过期截止/金额为 0 时严格 Revert。
  - 合法输入时发出 `SwapExecuted` 事件；Fuzz `deadline`、`amountIn/minAmountOut` 边界。
- `Vault`
  - ETH/ERC20 存取与事件；余额不足/0 值时 Revert。

### 链下测试清单（最小集）
- `config.env` 加载与默认值；
- `OpportunityEngine.scan` 返回结构与字段校验；
- `Planner.plan` 规则：从机会生成对冲计划（字段完整性/阈值）；
- `RiskGuard.check` 限额判定；
- `Executor.execute` 幂等接口占位；
- 端到端：模拟一个机会，验证产出计划数量、通过风控数量与执行调用次数；日志包含关键字段。

### Mock/回放与覆盖率
- 通过 `monkeypatch`/自定义 stub 替代真实 CEX/DEX 连接器。
- EVM 交互在 Anvil 上进行，聚合器调用以回执/事件假数据回放。
- 覆盖率门槛（建议初始）：合约 ≥ 80%，链下 ≥ 70%，逐步提高。

### 安全/鲁棒性测试
- 合约：Fuzz 参数边界与权限绕过，确保暂停态全局阻断；白名单外拒绝。
- 链下：对网络/超时/部分成交/撤单失败进行回放与降级路径验证；保证无死循环与资源泄露。

### AI 协作约定
- 代码生成遵循上述契约（输入/输出结构、异常/事件语义）；遇到不确定处优先补充测试再实现。
- 提交规范：`type(scope): subject`（如 `feat(offchain): ...`、`test(contracts): ...`）。
- 对外部依赖新增需在 PR 中说明用途与风险，并补充相应测试。

## 什么是 Foundry？
- 工具集：Foundry 是一套针对 Solidity 的高性能开发工具链，包含：
  - `forge`：编译、测试、覆盖率与模糊测试；
  - `cast`：与链交互的命令行工具（读写 RPC、签名、编码等）；
  - `anvil`：本地以太坊节点，便于调试与模拟；
- 特点：
  - 编译/测试速度快，原生支持 Fuzz/Invariant 测试与丰富的 Cheatcodes；
  - 与主流库（OpenZeppelin、forge-std）生态兼容；
  - 配置简洁，适合安全与性能要求高的合约工程；
- 本项目集成：
  - 已配置 `foundry.toml`（src/test 路径、编译器、优化参数）；
  - 提供最小可运行的合约测试（不依赖外部库，便于离线环境快速验证）。
