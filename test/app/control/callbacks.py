# 인증 성공 시
async def notify_verified(item_id, user_name, device_id, score, captured_url):
    import httpx, os
    url = "https://www.yo9i.store/verify/callback"
    headers = {}
    if os.getenv("INTERNAL_KEY"):
        headers["X-Internal-Key"] = os.getenv("INTERNAL_KEY")
    payload = {
        "status": "verified",
        "item_id": item_id,
        "user_name": user_name,
        "device_id": device_id,
        "score": float(score) if score is not None else None,
        "captured_url": captured_url,
    }
    print(f"[notify_verified] → {url}")
    print(f"[notify_verified] payload={payload}, headers={headers}")
    async with httpx.AsyncClient(timeout=10.0) as c:
        r = await c.post(url, json=payload, headers=headers)
        print(f"[notify_verified] status_code={r.status_code}, resp={r.text}")


# 인증 실패 시
async def notify_failed(item_id, user_name, device_id):
    import httpx, os
    url = "https://www.yo9i.store/verify/callback"
    headers = {}
    if os.getenv("INTERNAL_KEY"):
        headers["X-Internal-Key"] = os.getenv("INTERNAL_KEY")
    payload = {
        "status": "failed",
        "item_id": item_id,
        "user_name": user_name,
        "device_id": device_id,
    }
    print(f"[notify_failed] → {url}")
    print(f"[notify_failed] payload={payload}, headers={headers}")
    async with httpx.AsyncClient(timeout=10.0) as c:
        r = await c.post(url, json=payload, headers=headers)
        print(f"[notify_failed] status_code={r.status_code}, resp={r.text}")



