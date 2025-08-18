import os
import sys

mode = os.environ.get("RUN_MODE", "server")
if len(sys.argv) > 1:
    mode = sys.argv[1]

if mode == "server":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000)
elif mode == "worker":
    from scripts import s3_worker
    s3_worker.main_loop()
else:
    raise SystemExit(f"Unknown RUN_MODE: {mode}")

