# Windows Proxy Notes

Windows notes and scripts for using a local mixed proxy port without enabling TUN mode.

Start here:

- [Windows No-TUN Proxy Setup](docs/windows-no-tun-proxy.md)

Quick commands:

```cmd
scripts\enable-no-tun-proxy.cmd 10808
scripts\disable-no-tun-proxy.cmd
```

The `.cmd` wrappers use PowerShell with `-ExecutionPolicy Bypass`, so they work even on a fresh Windows install where `.ps1` files are blocked by default.
