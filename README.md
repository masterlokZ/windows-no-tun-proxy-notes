# Windows Proxy Notes

Windows notes and scripts for using a local mixed proxy port without enabling TUN mode.

Start here:

- [Windows No-TUN Proxy Setup](docs/windows-no-tun-proxy.md)

Quick commands:

```cmd
scripts\setup-no-tun-proxy.cmd 10808
```

Run it once to enable the proxy config. Run it again with the same port to reset/remove that config.

Script options:

- `scripts\setup-no-tun-proxy.cmd`: one-click CMD toggle, works on fresh Windows.
- `scripts\setup-no-tun-proxy.ps1`: PowerShell toggle version.
- `scripts\allow-powershell-scripts.cmd`: permanently allows local PowerShell scripts for the current user.
