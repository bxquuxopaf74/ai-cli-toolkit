from __future__ import annotations

import argparse
import ctypes
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from contextlib import contextmanager
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path

from ctypes import wintypes


DEFAULT_HOME = Path.home() / ".gemini"
ACTIVE_TARGET = "gemini:antigravity"
PROFILE_PREFIX = f"{ACTIVE_TARGET}:account:"
HISTORY_PREFIX = f"{ACTIVE_TARGET}:history:"
ARCHIVE_PREFIX = f"{ACTIVE_TARGET}:archive:"
NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,31}$")
CRED_TYPE_GENERIC = 1
ERROR_NOT_FOUND = 1168


class AccountError(RuntimeError):
    pass


class CREDENTIAL_ATTRIBUTEW(ctypes.Structure):
    _fields_ = [
        ("Keyword", wintypes.LPWSTR),
        ("Flags", wintypes.DWORD),
        ("ValueSize", wintypes.DWORD),
        ("Value", ctypes.POINTER(ctypes.c_ubyte)),
    ]


class CREDENTIALW(ctypes.Structure):
    _fields_ = [
        ("Flags", wintypes.DWORD),
        ("Type", wintypes.DWORD),
        ("TargetName", wintypes.LPWSTR),
        ("Comment", wintypes.LPWSTR),
        ("LastWritten", wintypes.FILETIME),
        ("CredentialBlobSize", wintypes.DWORD),
        ("CredentialBlob", ctypes.POINTER(ctypes.c_ubyte)),
        ("Persist", wintypes.DWORD),
        ("AttributeCount", wintypes.DWORD),
        ("Attributes", ctypes.POINTER(CREDENTIAL_ATTRIBUTEW)),
        ("TargetAlias", wintypes.LPWSTR),
        ("UserName", wintypes.LPWSTR),
    ]


PCREDENTIALW = ctypes.POINTER(CREDENTIALW)


@dataclass(frozen=True)
class CredentialRecord:
    flags: int
    credential_type: int
    comment: str | None
    blob: bytes
    persist: int
    attributes: tuple[tuple[str, int, bytes], ...]
    target_alias: str | None
    username: str | None


if os.name == "nt":
    ADVAPI32 = ctypes.WinDLL("Advapi32.dll", use_last_error=True)
    ADVAPI32.CredReadW.argtypes = [
        wintypes.LPCWSTR,
        wintypes.DWORD,
        wintypes.DWORD,
        ctypes.POINTER(PCREDENTIALW),
    ]
    ADVAPI32.CredReadW.restype = wintypes.BOOL
    ADVAPI32.CredWriteW.argtypes = [ctypes.POINTER(CREDENTIALW), wintypes.DWORD]
    ADVAPI32.CredWriteW.restype = wintypes.BOOL
    ADVAPI32.CredDeleteW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD]
    ADVAPI32.CredDeleteW.restype = wintypes.BOOL
    ADVAPI32.CredEnumerateW.argtypes = [
        wintypes.LPCWSTR,
        wintypes.DWORD,
        ctypes.POINTER(wintypes.DWORD),
        ctypes.POINTER(ctypes.POINTER(PCREDENTIALW)),
    ]
    ADVAPI32.CredEnumerateW.restype = wintypes.BOOL
    ADVAPI32.CredFree.argtypes = [ctypes.c_void_p]
    ADVAPI32.CredFree.restype = None


def require_windows() -> None:
    if os.name != "nt":
        raise AccountError("aga 必须通过 Windows Python 访问 Windows Credential Manager。")


def timestamp() -> str:
    return datetime.now().strftime("%Y%m%d-%H%M%S-%f")


def validate_name(name: str) -> str:
    if not NAME_RE.fullmatch(name):
        raise AccountError(
            "账号别名只能包含字母、数字、下划线和连字符，长度为 1-32。"
        )
    return name


def profile_target(name: str) -> str:
    return PROFILE_PREFIX + validate_name(name)


def read_credential(target: str) -> CredentialRecord | None:
    require_windows()
    pointer = PCREDENTIALW()
    if not ADVAPI32.CredReadW(target, CRED_TYPE_GENERIC, 0, ctypes.byref(pointer)):
        error = ctypes.get_last_error()
        if error == ERROR_NOT_FOUND:
            return None
        raise AccountError(f"读取 Windows 凭证失败：{target}，错误码 {error}")
    try:
        credential = pointer.contents
        blob = (
            ctypes.string_at(credential.CredentialBlob, credential.CredentialBlobSize)
            if credential.CredentialBlobSize
            else b""
        )
        attributes = []
        for index in range(credential.AttributeCount):
            attribute = credential.Attributes[index]
            value = (
                ctypes.string_at(attribute.Value, attribute.ValueSize)
                if attribute.ValueSize
                else b""
            )
            attributes.append((attribute.Keyword, attribute.Flags, value))
        return CredentialRecord(
            flags=credential.Flags,
            credential_type=credential.Type,
            comment=credential.Comment,
            blob=blob,
            persist=credential.Persist,
            attributes=tuple(attributes),
            target_alias=credential.TargetAlias,
            username=credential.UserName,
        )
    finally:
        ADVAPI32.CredFree(pointer)


def write_credential(target: str, record: CredentialRecord) -> None:
    require_windows()
    blob_buffer = (
        (ctypes.c_ubyte * len(record.blob)).from_buffer_copy(record.blob)
        if record.blob
        else None
    )
    attribute_buffers = []
    attribute_array = None
    if record.attributes:
        attribute_array = (CREDENTIAL_ATTRIBUTEW * len(record.attributes))()
        for index, (keyword, flags, value) in enumerate(record.attributes):
            value_buffer = (
                (ctypes.c_ubyte * len(value)).from_buffer_copy(value)
                if value
                else None
            )
            attribute_buffers.append(value_buffer)
            attribute_array[index] = CREDENTIAL_ATTRIBUTEW(
                Keyword=keyword,
                Flags=flags,
                ValueSize=len(value),
                Value=(
                    ctypes.cast(value_buffer, ctypes.POINTER(ctypes.c_ubyte))
                    if value_buffer is not None
                    else None
                ),
            )
    credential = CREDENTIALW(
        Flags=record.flags,
        Type=record.credential_type,
        TargetName=target,
        Comment=record.comment,
        CredentialBlobSize=len(record.blob),
        CredentialBlob=(
            ctypes.cast(blob_buffer, ctypes.POINTER(ctypes.c_ubyte))
            if blob_buffer is not None
            else None
        ),
        Persist=record.persist,
        AttributeCount=len(record.attributes),
        Attributes=(
            ctypes.cast(attribute_array, ctypes.POINTER(CREDENTIAL_ATTRIBUTEW))
            if attribute_array is not None
            else None
        ),
        TargetAlias=record.target_alias,
        UserName=record.username,
    )
    if not ADVAPI32.CredWriteW(ctypes.byref(credential), 0):
        error = ctypes.get_last_error()
        raise AccountError(f"写入 Windows 凭证失败：{target}，错误码 {error}")


def delete_credential(target: str) -> None:
    require_windows()
    if ADVAPI32.CredDeleteW(target, CRED_TYPE_GENERIC, 0):
        return
    error = ctypes.get_last_error()
    if error != ERROR_NOT_FOUND:
        raise AccountError(f"删除 Windows 凭证失败：{target}，错误码 {error}")


def enumerate_targets(prefix: str) -> list[str]:
    require_windows()
    count = wintypes.DWORD()
    credentials = ctypes.POINTER(PCREDENTIALW)()
    if not ADVAPI32.CredEnumerateW(
        prefix + "*", 0, ctypes.byref(count), ctypes.byref(credentials)
    ):
        error = ctypes.get_last_error()
        if error == ERROR_NOT_FOUND:
            return []
        raise AccountError(f"枚举 Windows 凭证失败，错误码 {error}")
    try:
        return [credentials[index].contents.TargetName for index in range(count.value)]
    finally:
        ADVAPI32.CredFree(credentials)


def atomic_write(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor, temporary_name = tempfile.mkstemp(
        prefix=f".{path.name}.", dir=path.parent
    )
    temporary = Path(temporary_name)
    try:
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(data)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, path)
    except Exception:
        temporary.unlink(missing_ok=True)
        raise


def atomic_write_text(path: Path, value: str) -> None:
    atomic_write(path, (value.rstrip() + "\n").encode("utf-8"))


def read_marker(home: Path) -> str | None:
    marker = home / ".current_account"
    if not marker.is_file():
        return None
    value = marker.read_text(encoding="utf-8-sig").strip()
    return value or None


def read_pending(home: Path) -> dict | None:
    path = home / ".account_login_pending.json"
    if not path.is_file():
        return None
    try:
        value = json.loads(path.read_text(encoding="utf-8-sig"))
    except (UnicodeError, json.JSONDecodeError) as exc:
        raise AccountError(f"待登录状态损坏：{path}") from exc
    if not isinstance(value, dict) or not isinstance(value.get("name"), str):
        raise AccountError(f"待登录状态格式错误：{path}")
    return value


@contextmanager
def account_lock(home: Path):
    home.mkdir(parents=True, exist_ok=True)
    try:
        handle = (home / ".account-manager.lock").open("a+b")
    except PermissionError as exc:
        raise AccountError("另一个 aga 操作正在执行，请稍后重试。") from exc
    try:
        import msvcrt

        handle.seek(0)
        if handle.read(1) == b"":
            handle.seek(0)
            handle.write(b"0")
            handle.flush()
        handle.seek(0)
        try:
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        except OSError as exc:
            raise AccountError("另一个 aga 操作正在执行，请稍后重试。") from exc
        yield
    finally:
        handle.seek(0)
        try:
            msvcrt.locking(handle.fileno(), msvcrt.LK_UNLCK, 1)
        except OSError:
            pass
        handle.close()


def active_agy_sessions() -> list[str]:
    result = subprocess.run(
        [
            "powershell.exe",
            "-NoProfile",
            "-Command",
            "Get-CimInstance Win32_Process -Filter \"Name='agy.exe'\" | "
            "ForEach-Object { \"$($_.ProcessId):$($_.CommandLine)\" }",
        ],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=False,
    )
    sessions = [
        f"Windows {line.strip()}" for line in result.stdout.splitlines() if line.strip()
    ]
    if "AGA_WSL_AGY_SESSIONS" in os.environ:
        sessions.extend(
            f"WSL {line.strip()}"
            for line in os.environ["AGA_WSL_AGY_SESSIONS"].splitlines()
            if line.strip()
        )
    elif (wsl := shutil.which("wsl.exe")):
        result = subprocess.run(
            [wsl, "-d", "Ubuntu-24.04", "-e", "sh", "-lc", "pgrep -a -x agy || true"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
        sessions.extend(
            f"WSL {line.strip()}" for line in result.stdout.splitlines() if line.strip()
        )
    return sessions


def ensure_idle(force: bool) -> None:
    sessions = active_agy_sessions()
    if sessions and not force:
        detail = "\n".join(f"- {session}" for session in sessions)
        raise AccountError(
            "检测到活跃 Agy 会话。请先退出全部会话再切换账号：\n" + detail
        )


def save_active(name: str) -> None:
    active = read_credential(ACTIVE_TARGET)
    if active is None:
        raise AccountError(
            f"Windows Credential Manager 中缺少活动凭证：{ACTIVE_TARGET}"
        )
    target = profile_target(name)
    existing = read_credential(target)
    if existing is not None and existing != active:
        write_credential(f"{HISTORY_PREFIX}{name}:{timestamp()}", existing)
    write_credential(target, active)


def auto_capture_pending_if_ready(home: Path, quiet: bool = False) -> str | None:
    pending = read_pending(home)
    if pending is None:
        return None
    expected = validate_name(pending["name"])
    if read_credential(ACTIVE_TARGET) is None:
        return None
    save_active(expected)
    atomic_write_text(home / ".current_account", expected)
    (home / ".account_login_pending.json").unlink(missing_ok=True)
    if not quiet:
        print(f"检测到待登录账号 {expected} 已完成登录，已自动保存为正式账号。")
    return expected


def save_current_before_change(home: Path) -> str:
    auto_capture_pending_if_ready(home, quiet=True)
    marker = read_marker(home)
    if marker is None or marker.startswith("pending:"):
        raise AccountError("活动凭证没有可信账号标记，请先运行 `aga save <实际账号>`。")
    validate_name(marker)
    save_active(marker)
    return marker


def command_list(home: Path) -> int:
    auto_capture_pending_if_ready(home)
    current = read_marker(home) or "未标记"
    pending = read_pending(home)
    names = sorted(target[len(PROFILE_PREFIX) :] for target in enumerate_targets(PROFILE_PREFIX))
    print(f"当前账号：{current}")
    if pending:
        print(f"待完成登录：{pending['name']}")
    print("账号列表：")
    if not names:
        print("- 无")
        return 0
    for name in names:
        print(f"- {name}: 可用" + ("，当前" if current == name else ""))
    return 0


def command_status(home: Path) -> int:
    auto_capture_pending_if_ready(home)
    marker = read_marker(home) or "未标记"
    pending = read_pending(home)
    print(f"当前标记：{marker}")
    print(f"Agy 活动凭证：{'存在' if read_credential(ACTIVE_TARGET) else '缺失'}")
    print(f"待登录账号：{pending['name'] if pending else '无'}")
    return 0


def command_save(home: Path, name: str, force: bool) -> int:
    name = validate_name(name)
    save_active(name)
    atomic_write_text(home / ".current_account", name)
    (home / ".account_login_pending.json").unlink(missing_ok=True)
    print(f"账号 {name} 已保存到 Windows Credential Manager 并设为当前账号。")
    return 0


def command_use(home: Path, name: str, force: bool, verify: bool) -> int:
    name = validate_name(name)
    auto_capture_pending_if_ready(home)
    ensure_idle(force)
    if read_pending(home) is not None:
        pending = read_pending(home)
        expected = pending["name"] if pending else "未知"
        raise AccountError(
            f"账号 {expected} 尚未完成登录（未检测到活动凭证），请先在 Agy 中完成登录并退出，或运行 `aga cancel` 取消。"
        )
    target = read_credential(profile_target(name))
    if target is None:
        raise AccountError(f"账号尚未保存：{name}")
    marker = read_marker(home)
    if marker is None and read_credential(ACTIVE_TARGET) is not None:
        raise AccountError("存在未标记的活动凭证，请先运行 `aga save <实际账号>`。")
    if marker and not marker.startswith("pending:") and marker != name:
        save_current_before_change(home)
    active_snapshot = read_credential(ACTIVE_TARGET)
    marker_path = home / ".current_account"
    marker_snapshot = marker_path.read_bytes() if marker_path.is_file() else None
    try:
        write_credential(ACTIVE_TARGET, target)
        atomic_write_text(marker_path, name)
    except Exception:
        if active_snapshot is None:
            delete_credential(ACTIVE_TARGET)
        else:
            write_credential(ACTIVE_TARGET, active_snapshot)
        if marker_snapshot is None:
            marker_path.unlink(missing_ok=True)
        else:
            atomic_write(marker_path, marker_snapshot)
        raise
    print(f"已切换到账号 {name}。新开的 Windows/WSL Agy 会话将使用该账号。")
    return command_verify() if verify else 0


def command_login(home: Path, name: str, force: bool) -> int:
    name = validate_name(name)
    auto_capture_pending_if_ready(home)
    ensure_idle(force)
    if read_pending(home) is not None:
        pending = read_pending(home)
        expected = pending["name"] if pending else "未知"
        raise AccountError(
            f"已有未完成的待登录账号 {expected}（尚未检测到活动凭证），请先完成登录并退出 Agy，或运行 `aga cancel` 取消。"
        )
    previous = save_current_before_change(home)
    existing = read_credential(profile_target(name))
    if existing is not None:
        write_credential(f"{HISTORY_PREFIX}{name}:{timestamp()}", existing)
    delete_credential(ACTIVE_TARGET)
    pending = {
        "name": name,
        "previous": previous,
        "started_at": datetime.now().astimezone().isoformat(timespec="seconds"),
    }
    atomic_write(
        home / ".account_login_pending.json",
        (json.dumps(pending, ensure_ascii=False, indent=2) + "\n").encode("utf-8"),
    )
    atomic_write_text(home / ".current_account", f"pending:{name}")
    print(f"账号 {previous} 已保存；账号 {name} 已进入待登录状态。")
    print("下一步：启动 agy 并完成登录；成功后退出并运行 `aga capture --verify`（或直接 `aga use` 会自动保存）。")
    return 0


def command_capture(home: Path, name: str | None, force: bool, verify: bool) -> int:
    captured = auto_capture_pending_if_ready(home, quiet=True)
    if captured is not None:
        if name is not None and name != captured:
            raise AccountError(f"待登录账号是 {captured}，不能将凭证保存为 {name}。")
        print(f"账号 {captured} 已保存到 Windows Credential Manager 并设为当前账号。")
        return command_verify() if verify else 0
    pending = read_pending(home)
    if pending is None:
        marker = read_marker(home)
        if marker and not marker.startswith("pending:"):
            print(f"当前没有待登录账号，当前账号已是 {marker}。")
            return 0
        raise AccountError("没有待登录账号，请先运行 `aga login <账号>`。")
    expected = validate_name(pending["name"])
    if name is not None and name != expected:
        raise AccountError(f"待登录账号是 {expected}，不能将凭证保存为 {name}。")
    if read_credential(ACTIVE_TARGET) is None:
        raise AccountError("Agy 活动凭证尚未生成，请先完成登录并退出 Agy。")
    save_active(expected)
    atomic_write_text(home / ".current_account", expected)
    (home / ".account_login_pending.json").unlink(missing_ok=True)
    print(f"账号 {expected} 已保存到 Windows Credential Manager 并设为当前账号。")
    return command_verify() if verify else 0


def command_cancel(home: Path, force: bool) -> int:
    ensure_idle(force)
    pending = read_pending(home)
    if pending is None:
        raise AccountError("当前没有待取消的登录操作。")
    previous = validate_name(str(pending.get("previous", "")))
    record = read_credential(profile_target(previous))
    if record is None:
        raise AccountError(f"无法恢复上一账号，账号槽位不存在：{previous}")
    write_credential(ACTIVE_TARGET, record)
    atomic_write_text(home / ".current_account", previous)
    (home / ".account_login_pending.json").unlink(missing_ok=True)
    print(f"已取消登录并恢复账号 {previous}。")
    return 0


def command_archive(home: Path, name: str, force: bool) -> int:
    name = validate_name(name)
    auto_capture_pending_if_ready(home)
    ensure_idle(force)
    if read_marker(home) == name:
        raise AccountError("不能归档当前账号，请先切换到其他账号。")
    pending = read_pending(home)
    if pending and pending.get("name") == name:
        raise AccountError("不能归档待登录账号，请先完成登录或运行 `aga cancel`。")
    target = profile_target(name)
    record = read_credential(target)
    if record is None:
        raise AccountError(f"账号不存在：{name}")
    archive_target = f"{ARCHIVE_PREFIX}{name}:{timestamp()}"
    write_credential(archive_target, record)
    delete_credential(target)
    print(f"账号 {name} 已可恢复地归档到 Windows Credential Manager。")
    return 0


def command_delete(home: Path, name: str, force: bool, purge: bool = False) -> int:
    name = validate_name(name)
    auto_capture_pending_if_ready(home)
    ensure_idle(force)
    if read_marker(home) == name:
        raise AccountError("不能删除当前正在使用的账号，请先切换到其他账号（如 `aga use <其他账号>`）。")
    pending = read_pending(home)
    if pending and pending.get("name") == name:
        raise AccountError("不能删除待登录账号，请先完成登录或运行 `aga cancel` 取消。")
    target = profile_target(name)
    record = read_credential(target)
    if record is None:
        raise AccountError(f"账号不存在：{name}")
    delete_credential(target)
    if purge:
        for history_target in enumerate_targets(f"{HISTORY_PREFIX}{name}:"):
            delete_credential(history_target)
        for archive_target in enumerate_targets(f"{ARCHIVE_PREFIX}{name}:"):
            delete_credential(archive_target)
        print(f"账号 {name} 及其所有历史/归档凭据已彻底清除。")
    else:
        print(f"账号 {name} 已从可用列表中删除。")
    return 0


def command_verify() -> int:
    executable = shutil.which("agy.exe") or shutil.which("agy")
    if executable is None:
        raise AccountError("找不到 agy 可执行文件。")
    print("正在验证 Agy 账号...")
    result = subprocess.run([executable, "models"], check=False)
    if result.returncode != 0:
        raise AccountError("Agy 账号验证失败，请重新登录。")
    print("Agy 账号验证通过。")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="aga",
        description="通过 Windows Credential Manager 安全管理 Agy CLI 多账号。",
    )
    parser.add_argument("--home", type=Path, default=DEFAULT_HOME, help=argparse.SUPPRESS)
    subparsers = parser.add_subparsers(dest="command")
    subparsers.add_parser("list", aliases=["ls"], help="列出账号")
    subparsers.add_parser("status", help="显示当前状态")

    save = subparsers.add_parser("save", help="保存当前 Agy 登录态")
    save.add_argument("name")
    save.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    use = subparsers.add_parser("use", help="切换到已保存账号")
    use.add_argument("name")
    use.add_argument("--verify", action="store_true")
    use.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    login = subparsers.add_parser("login", help="准备登录新账号或重新授权")
    login.add_argument("name")
    login.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    capture = subparsers.add_parser("capture", help="保存刚完成的 Agy 登录态")
    capture.add_argument("name", nargs="?")
    capture.add_argument("--verify", action="store_true")
    capture.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    cancel = subparsers.add_parser("cancel", help="取消待登录并恢复上一账号")
    cancel.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    archive = subparsers.add_parser("archive", help="可恢复地归档非当前账号")
    archive.add_argument("name")
    archive.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    delete = subparsers.add_parser("delete", aliases=["rm", "del", "remove"], help="删除非当前账号")
    delete.add_argument("name", help="要删除的账号别名")
    delete.add_argument("--purge", action="store_true", help="同时彻底清除该账号的历史版本和归档凭据")
    delete.add_argument("--force", action="store_true", help=argparse.SUPPRESS)

    subparsers.add_parser("verify", help="调用 agy models 验证当前账号")
    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    home = args.home.resolve()
    command = args.command or "list"
    try:
        with account_lock(home):
            if command in {"list", "ls"}:
                return command_list(home)
            if command == "status":
                return command_status(home)
            if command == "save":
                return command_save(home, args.name, args.force)
            if command == "use":
                return command_use(home, args.name, args.force, args.verify)
            if command == "login":
                return command_login(home, args.name, args.force)
            if command == "capture":
                return command_capture(home, args.name, args.force, args.verify)
            if command == "cancel":
                return command_cancel(home, args.force)
            if command == "archive":
                return command_archive(home, args.name, args.force)
            if command in {"delete", "rm", "del", "remove"}:
                return command_delete(home, args.name, args.force, args.purge)
            if command == "verify":
                return command_verify()
    except (AccountError, OSError) as exc:
        print(f"aga 错误：{exc}", file=sys.stderr)
        return 1
    parser.error(f"未知命令：{command}")
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
