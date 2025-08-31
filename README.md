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

## 后续路线
1) 完善合约安全约束（Timelock、事件、白名单、限额、暂停开关）。
2) 接入聚合器/DEX 的接口与防滑点保护；引入库后进行单元测试。
3) 链下完善数据采集、机会识别、执行与风控闭环；逐步引入 AI 预测与优化模块。
4) 增加监控、告警与对账工具，打通 CI。

详见 `design.md`。
