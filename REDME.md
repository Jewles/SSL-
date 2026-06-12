# ssl_check.sh — SSL 证书到期检查

> 不用改 hosts，IP + 域名（SNI）直连查证书

## 用法

### 1. 命令行查单个

```bash
./ssl_check.sh <IP> <域名>
```

示例：

```bash
./ssl_check.sh 121.40.97.229 fabu.go2.cn
./ssl_check.sh 192.168.1.10 tapi.ximgs.net
```

### 2. 循环交互模式

直接跑脚本，按提示输入 IP 和域名：

```bash
./ssl_check.sh
```

查完一个后询问是否继续：
- 输入 `y` 或回车 → 继续查下一个
- 输入 `n` → 退出

## 输出说明

| 颜色 | 含义 |
|------|------|
| 🟢 绿色 | ✅ 剩余 > 30 天，正常 |
| 🟡 黄色 | ⚠️ 剩余 7–30 天，快续了 |
| 🔴 红色 | ❌ < 7 天甚至已过期，立刻处理 |

## 依赖

- **openssl** — macOS / Linux 通常自带

## 系统兼容

| 系统 | 状态 |
|------|------|
| macOS | ✅ 原生支持 |
| Linux | ⚠️ 需微调 `date` 参数 |

Linux 上跑如果日期解析报错，把 `date -j -f` 那行改成 `date -d "$not_after" +%s`。
