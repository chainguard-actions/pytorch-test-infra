import os


def main() -> None:
    print("export FAKE_PKG_HELPERS=1")
    print(f"export CU_VERSION={os.environ.get('CU_VERSION', 'cpu')}")


if __name__ == "__main__":
    main()
