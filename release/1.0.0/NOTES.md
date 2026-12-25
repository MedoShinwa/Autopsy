The first release. Your new metasearch engine for Windows and Linux, written in Blood.

| System | File |
|---|---|
| Windows 10 or 11 | `Autopsy.exe`: opens your browser and stays in the taskbar |
| Windows, for a terminal or an AI program | `autopsy-cli.exe` |
| Linux, x86-64 | `Autopsy-x86_64.AppImage`: `chmod +x`, then run it |

- Asks 37 search engines without a key, three at a time, and replaces the ones that say "too many requests"
- Goes through your proxies or VPN when an engine limits you
- MCP for llama.cpp and other AI programs at `http://localhost:8866/mcp`, and SearXNG-style JSON
- About 5 MB of memory

The Windows programs are not signed, so SmartScreen may warn the first time. `SHA256SUMS.txt` has the checksums.
