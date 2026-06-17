# Windows Proxy Notes

Windows notes and scripts for using a local mixed proxy port without enabling TUN mode.

Start here:

- [Windows No-TUN Proxy Setup](docs/windows-no-tun-proxy.md)

Quick commands:

```cmd
scripts\setup-no-tun-proxy.cmd 10808
```

Script options:

- `scripts\setup-no-tun-proxy.cmd`: one-click CMD setup, works on fresh Windows.
- `scripts\setup-no-tun-proxy.ps1`: PowerShell setup version.
- `scripts\allow-powershell-scripts.cmd`: permanently allows local PowerShell scripts for the current user.
