import os

print("export FAKE_PKG_HELPERS=1")
print(f"export FAKE_CU_VERSION={os.environ.get('CU_VERSION', '')}")
