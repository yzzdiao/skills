#!/usr/bin/env python3
"""检查一个域名是否已正确接入 Cloudflare Email Routing（纯 DNS 层核验，不需要 API Key）。

用法:
    python3 check_email_dns.py <domain> [--dkim-selector cf2024-1] [--json]

核验项:
    1. NS    : 权威 NS 是否已指向 Cloudflare (*.ns.cloudflare.com)
    2. MX    : 是否包含 route1/2/3.mx.cloudflare.net（优先级 3 / 51 / 82），是否混入其它服务商 MX
    3. SPF   : 是否有且仅有一条 SPF 且包含 include:_spf.mx.cloudflare.net
    4. DKIM  : <selector>._domainkey.<domain> 是否含 v=DKIM1 与公钥 p=
    5. DMARC : _dmarc.<domain> 是否存在（没有不算失败，只提示）

DNS 查询走 DoH（DNS over HTTPS）：优先 alidns（中国大陆可达），失败回退 Cloudflare DoH。
退出码: 0 = 核心项全过; 1 = 有 FAIL; 2 = 参数/网络错误
"""
import argparse
import json
import sys
import urllib.parse
import urllib.request

DOH_ENDPOINTS = [
    "https://dns.alidns.com/resolve",           # 阿里 DoH，国内可达
    "https://cloudflare-dns.com/dns-query",     # Cloudflare DoH，海外可达
]
TYPES = {"A": 1, "NS": 2, "TXT": 16, "MX": 15, "CNAME": 5, "AAAA": 28}

PASS, WARN, FAIL, INFO = "PASS", "WARN", "FAIL", "INFO"


def doh_query(name: str, rtype: str, timeout: int = 10) -> dict:
    """返回 DoH JSON（阿里与 Cloudflare 的响应字段基本一致）。"""
    last_err = None
    for ep in DOH_ENDPOINTS:
        q = urllib.parse.urlencode({"name": name, "type": rtype})
        url = f"{ep}?{q}"
        req = urllib.request.Request(
            url, headers={"Accept": "application/dns-json", "User-Agent": "curl/8.0"}
        )
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8", "replace"))
        except Exception as e:  # noqa: BLE001
            last_err = e
            continue
    raise RuntimeError(f"DoH 查询失败 {name} {rtype}: {last_err}")


def answers(dat: dict) -> list:
    """提取 Answer 列表（部分端点把 CNAME 链放在单独字段里，这里只取 Answer）。"""
    return dat.get("Answer") or []


def values(dat: dict, rtype: str) -> list:
    out = []
    for a in answers(dat):
        if a.get("type") in (TYPES[rtype],):  # 仅取同类型，避免 CNAME 链混入
            out.append(str(a.get("data", "")).strip('"').strip())
    return out


def check(domain: str, dkim_selector: str) -> dict:
    res = []

    def add(item, status, detail):
        res.append({"item": item, "status": status, "detail": detail})

    # ---- 1. NS ----
    ns_vals = [v.rstrip(".").lower() for v in values(doh_query(domain, "NS"), "NS")]
    cf_ns = [v for v in ns_vals if v.endswith(".ns.cloudflare.com")]
    if ns_vals and len(cf_ns) == len(ns_vals):
        add("NS", PASS, f"已指向 Cloudflare 权威 NS: {', '.join(sorted(ns_vals))}")
    elif cf_ns:
        add("NS", WARN, f"部分 NS 是 Cloudflare，部分不是: {', '.join(sorted(ns_vals))}")
    else:
        add("NS", FAIL, f"尚未指向 Cloudflare NS，当前: {', '.join(sorted(ns_vals)) or '(空)'}（刚改过 NS 时可能只是递归缓存未过期，稍后重试）")

    # ---- 2. MX ----
    mx_raw = values(doh_query(domain, "MX"), "MX")
    mx = []
    for rec in mx_raw:
        parts = rec.split()
        if len(parts) == 2:
            mx.append((parts[1].rstrip(".").lower(), int(parts[0])))
    cf_mx = {"route1.mx.cloudflare.net": 3, "route2.mx.cloudflare.net": 51, "route3.mx.cloudflare.net": 82}
    found = dict(mx)
    missing = [h for h in cf_mx if h not in found]
    wrong_prio = {h: found[h] for h in cf_mx if h in found and found[h] != cf_mx[h]}
    extra = [h for h in found if h not in cf_mx and h != "."]  # 忽略 RFC 7505 null MX
    if not missing and not wrong_prio and not extra:
        add("MX", PASS, "三条 Cloudflare MX 齐全且优先级正确 (3 / 51 / 82)")
    else:
        detail = []
        if missing:
            detail.append(f"缺少 {', '.join(missing)}")
        if wrong_prio:
            detail.append(f"优先级不符 {wrong_prio}")
        if extra:
            detail.append(f"混入其它服务商 MX（收信会被分流或冲突）: {', '.join(extra)}")
        add("MX", FAIL if (missing or extra) else WARN, "；".join(detail) or "MX 异常")
        add("MX", INFO, f"当前全部 MX: {mx_raw or '(空)'}")

    # ---- 3. SPF ----
    txt_vals = values(doh_query(domain, "TXT"), "TXT")
    spf = [t for t in txt_vals if t.lower().startswith("v=spf1")]
    if len(spf) == 0:
        add("SPF", FAIL, "未找到 SPF（需 TXT: v=spf1 include:_spf.mx.cloudflare.net ~all）")
    elif len(spf) > 1:
        add("SPF", FAIL, f"存在 {len(spf)} 条 SPF（多条会互相抵消，必须合并成一条）: {spf}")
    elif "include:_spf.mx.cloudflare.net" not in spf[0].lower():
        add("SPF", FAIL, f"SPF 存在但缺少 include:_spf.mx.cloudflare.net: {spf[0]}")
    else:
        add("SPF", PASS, spf[0])

    # ---- 4. DKIM ----
    dkim_name = f"{dkim_selector}._domainkey.{domain}"
    dkim_vals = values(doh_query(dkim_name, "TXT"), "TXT")
    dkim = [d for d in dkim_vals if d.lower().startswith("v=dkim1")]
    if dkim and "p=" in dkim[0] and len(dkim[0].split("p=", 1)[1].strip()) > 20:
        key_len = len(dkim[0].split("p=", 1)[1].strip())
        add("DKIM", PASS, f"{dkim_name} 已存在（公钥长度 {key_len} 字符）")
    else:
        add("DKIM", FAIL, f"{dkim_name} 缺失或不是合法 DKIM 公钥: {dkim_vals or '(空)'}")

    # ---- 5. DMARC ----
    dmarc_name = f"_dmarc.{domain}"
    dmarc_vals = [d for d in values(doh_query(dmarc_name, "TXT"), "TXT") if d.lower().startswith("v=dmarc1")]
    if dmarc_vals:
        add("DMARC", PASS, dmarc_vals[0])
    else:
        add("DMARC", WARN, "未配置 _dmarc（不影响收信；做发信/回复前建议补 v=DMARC1; p=none; rua=mailto:你的邮箱）")

    return {"domain": domain, "checks": res}


def main() -> int:
    ap = argparse.ArgumentParser(description="核验 Cloudflare Email Routing 所需 DNS 记录")
    ap.add_argument("domain", help="例如 gatsbyzz.site")
    ap.add_argument("--dkim-selector", default="cf2024-1", help="Cloudflare 默认 selector（cf2024-1）")
    ap.add_argument("--json", action="store_true", help="以 JSON 输出")
    args = ap.parse_args()
    domain = args.domain.strip().lower().lstrip(".")
    try:
        out = check(domain, args.dkim_selector)
    except Exception as e:  # noqa: BLE001
        print(f"[ERROR] {e}", file=sys.stderr)
        return 2

    if args.json:
        print(json.dumps(out, ensure_ascii=False, indent=2))
    else:
        print(f"== Cloudflare Email Routing DNS 核验: {domain} ==")
        for c in out["checks"]:
            print(f"[{c['status']}] {c['item']:<5} {c['detail']}")

    fails = [c for c in out["checks"] if c["status"] == FAIL]
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())