"""writing-training-doc 觸發測試。

用法（於任一目錄執行）：
    python writing-training-doc/evals/run_trigger_eval.py [--runs 3] [--workers 6] [--model claude-opus-5-5]

為什麼自己寫而不用 skill-creator 的 run_eval.py：
- run_eval.py 以 select.select 讀 pipe，Windows 不支援。
- run_eval.py 會另建暫時 command 複本，與全域已安裝的正式 skill 互搶觸發，
  造成誤判；這裡直接偵測正式 skill 是否被載入，測的就是實際生效的 description。

判定方式：每個 query 以 claude -p 執行，只看第一個 tool call 是否為
Skill 且載入本 skill；觸發率 >= 0.5 視為觸發，再與 should_trigger 比對。
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile
import threading
from concurrent.futures import ThreadPoolExecutor

SKILL = "writing-training-doc"
HERE = os.path.dirname(os.path.abspath(__file__))


def parse_args():
    parser = argparse.ArgumentParser(description=f"{SKILL} 觸發測試")
    parser.add_argument("--eval-set", default=os.path.join(HERE, "trigger_eval.json"))
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--workers", type=int, default=6)
    parser.add_argument("--timeout", type=int, default=180)
    parser.add_argument("--model", default=None, help="未指定時使用 claude 預設模型")
    return parser.parse_args()


def run_once(query, workdir, args):
    # 移除 CLAUDECODE 才能在 Claude Code session 內巢狀執行 claude -p
    env = {k: v for k, v in os.environ.items() if k != "CLAUDECODE"}
    cmd = ["claude", "-p", query, "--output-format", "stream-json", "--verbose"]
    if args.model:
        cmd += ["--model", args.model]
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                            stdin=subprocess.DEVNULL, cwd=workdir, env=env)
    timer = threading.Timer(args.timeout, proc.kill)
    timer.start()
    try:
        for raw in proc.stdout:
            try:
                event = json.loads(raw.decode("utf-8", "replace"))
            except json.JSONDecodeError:
                continue
            if event.get("type") != "assistant":
                continue
            # 只看第一個 tool call：判斷模型是否一開始就決定載入 skill，
            # 取得後立即結束，避免子程序繼續執行任務或改動檔案
            for item in event["message"].get("content", []):
                if item.get("type") == "tool_use":
                    return item.get("name", ""), item.get("input", {}).get("skill", "")
        return "none", ""
    finally:
        timer.cancel()
        if proc.poll() is None:
            proc.kill()
        proc.wait()


def main():
    args = parse_args()
    with open(args.eval_set, encoding="utf-8") as f:
        queries = json.load(f)

    # 在空的暫存目錄執行，避免受 repo 內 AGENTS.md 等專案設定影響
    workdir = tempfile.mkdtemp(prefix="wtd-trigger-")
    jobs = [(i, q["query"]) for i, q in enumerate(queries) for _ in range(args.runs)]
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        results = list(pool.map(lambda job: (job[0], run_once(job[1], workdir, args)), jobs))

    summary = []
    for i, q in enumerate(queries):
        runs = [r for idx, r in results if idx == i]
        hits = sum(1 for name, skill in runs if name == "Skill" and skill.endswith(SKILL))
        rate = hits / len(runs)
        summary.append({
            "query": q["query"],
            "should_trigger": q["should_trigger"],
            "trigger_rate": rate,
            "pass": (rate >= 0.5) == q["should_trigger"],
            "first_tools": [f"{n}:{s}" if s else n for n, s in runs],
        })

    result_path = os.path.join(workdir, "result.json")
    with open(result_path, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    passed = sum(s["pass"] for s in summary)
    print(f"PASS {passed}/{len(summary)}")
    for s in summary:
        mark = "OK  " if s["pass"] else "FAIL"
        expect = "應觸發" if s["should_trigger"] else "不觸發"
        print(f"{mark} [{expect}] rate={s['trigger_rate']:.2f} {s['first_tools']} | {s['query'][:40]}")
    print(f"詳細結果：{result_path}")
    sys.exit(0 if passed == len(summary) else 1)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
