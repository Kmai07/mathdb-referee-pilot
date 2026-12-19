# usage: python referee.py <hf_model_id> <short_name> <paper> [paper ...]
# Same referee prompt as the Claude runs; writes results/<short_name>_<paper>.json
import json, os, re, sys, time
from vllm import LLM, SamplingParams

model_id, name, papers = sys.argv[1], sys.argv[2], sys.argv[3:]
system = open("system.txt").read()

def user_msg(p):
    return f"Submitted paper (extracted text):\n<paper>\n{open(f'papers/{p}.txt').read()}\n</paper>"

def final_json(text):
    # drop any reasoning block, then parse the last JSON object that has a verdict
    text = re.sub(r"<think>.*?</think>", "", text, flags=re.S)
    start = text.rfind('{"main_claim"')
    if start < 0:
        start = text.find("{")
    try:
        return json.JSONDecoder().raw_decode(text[start:])[0]
    except Exception:
        return None

def main():
    llm = LLM(model=model_id, max_model_len=int(os.environ.get("MAX_LEN", 65536)), gpu_memory_utilization=0.92,
              limit_mm_per_prompt={"image": 0, "video": 0}, max_num_seqs=16,
              kv_cache_dtype=os.environ.get("KV_DTYPE", "auto"))  # fp8 halves KV cache when memory is tight
    # temperature/top_p/top_k come from the model's own generation_config (vLLM default)
    params = SamplingParams(max_tokens=int(os.environ.get("MAX_TOKENS", 24000)), seed=0)
    convs = [[{"role": "system", "content": system}, {"role": "user", "content": user_msg(p)}] for p in papers]

    t0 = time.time()
    outs = llm.chat(convs, params)
    for p, o in zip(papers, outs):
        c = o.outputs[0]
        rec = {"model": model_id, "paper": p, "finish_reason": c.finish_reason,
               "prompt_tokens": len(o.prompt_token_ids), "output_tokens": len(c.token_ids),
               "parsed": final_json(c.text), "raw": c.text}
        json.dump(rec, open(f"results/{name}_{p}.json", "w"), ensure_ascii=False, indent=1)
        v = rec["parsed"] or {}
        print(f"{name} {p}: {v.get('verdict')} ({v.get('confidence')}) finish={c.finish_reason} out={len(c.token_ids)}", flush=True)
    print(f"done in {time.time() - t0:.0f}s")


if __name__ == "__main__":  # required: vLLM spawns worker processes
    main()
