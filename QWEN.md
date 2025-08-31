# Hybrid CEX/DEX Arbitrage System (搬运/套利系统)

## 项目概述

这是一个"链上治理 + 链下执行"的混合套利系统基础骨架，用于在不同交易所之间利用价格差异进行套利（即"搬运"）。项目分为两个主要部分：

1. **链上合约** (Solidity): 提供安全内核、风控参数存储、资金管理和限价保护的 DEX 执行路由
2. **链下服务** (Python): 负责行情采集、机会识别、执行规划、风险控制和交易执行

系统支持多种套利类型：
- CEX↔CEX 无转账对冲（最高优先级）
- CEX↔永续/期货 对冲
- DEX↔CEX 套利
- DEX↔DEX（纯链上）套利
- 库存再平衡/搬运

## 技术栈

- **Solidity**: ^0.8.20
- **Python**: 3.10+
- **合约开发工具**: Foundry (forge, cast, anvil)
- **链下服务**: 零第三方依赖的骨架实现

## 目录结构

```
├── contracts/
│   ├── src/           # Solidity 合约源码
│   └── test/          # 合约测试
├── offchain/          # 链下服务
├── scripts/           # 脚本与运维辅助
├── design.md          # 详细的系统设计说明
└── README.md          # 项目说明文档
```

## 核心合约组件

### 1. ParameterStore.sol
- 存储风控参数（最大滑点、单笔/单日限额）
- 管理白名单（聚合器、交易对）
- 提供暂停/恢复功能

### 2. StrategyRouter.sol
- 限价保护的 DEX 执行入口
- 验证参数和白名单
- 触发事件记录

### 3. Vault.sol
- ETH/ERC20 资金存取
- 多签控制访问

### 4. AccessRoles.sol
- 极简角色控制（OWNER/PAUSER/EXECUTOR）

## 链下服务组件

### 1. Market Gateway
- 统一驱动各 CEX/DEX 的行情与账户信息
- 做归一化处理（tick、订单、余额）

### 2. Opportunity Engine
- 实时计算跨所价差
- 结合成本模型进行初步筛选，产出"潜在机会"

### 3. Planner
- 预测成交概率
- 规划最优执行计划（拆单、限价）

### 4. Risk Guard
- 根据链上参数和链下动态规则校验执行计划

### 5. Executors
- 各交易所/桥的下单与转账实现
- 带幂等与回滚逻辑

### 6. Inventory Manager
- 跟踪两边库存、保证金、借贷
- 触发再平衡或归还借币

## 构建和运行

### 合约测试（Foundry）

1. 安装 Foundry:
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. 运行合约测试:
   ```bash
   forge test -vv
   ```

### 链下服务运行

1. 复制配置模板（可选）:
   ```bash
   cp .env.example .env
   ```

2. 运行演示流水线:
   ```bash
   python3 -m offchain.main --service all
   ```

3. 或分别运行某个子模块:
   ```bash
   python3 -m offchain.main --service market
   python3 -m offchain.main --service planner
   python3 -m offchain.main --service executor
   ```

## 开发约定

### 合约开发
- 使用 Solidity ^0.8.20
- 遵循 Foundry 项目结构
- 所有关键参数应可链上治理
- 事件日志用于审计跟踪

### 链下开发
- 使用 Python 3.10+
- 零第三方依赖（骨架阶段）
- 后续可引入 pytest、mypy、ruff、pydantic 等

### 测试策略
- **单元测试**: 覆盖纯函数/小模块（风控校验、参数设置、边界条件）
- **集成测试**: 打通链下管线与合约交互
- **端到端/回测**: 基于录制数据重放评估

### AI 协作
- 代码生成遵循契约（输入/输出结构、异常/事件语义）
- 提交规范: `type(scope): subject`
- 外部依赖新增需在 PR 中说明用途与风险

## 后续路线

1. 完善合约安全约束（Timelock、事件、白名单、限额、暂停开关）
2. 接入聚合器/DEX 的接口与防滑点保护
3. 链下完善数据采集、机会识别、执行与风控闭环
4. 增加监控、告警与对账工具，打通 CI