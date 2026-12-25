<p align="center">
  <a href="media/autopsy-film.mp4"><img src="media/film-preview.webp" alt="Preview of the film: the name SearXNG falls into a pool of blood, words light up with each heart beat, and the Autopsy logo rises out of the pool" width="800"></a>
</p>

<h1 align="center">Autopsy</h1>

<p align="center">
  Your new metasearch engine for Windows and Linux.<br>
  One small file. No container, no Python. Works with AI programs from the first start.<br>
  Written in <a href="https://github.com/anomalyco/blood">Blood</a>.
</p>

<p align="center">
  <a href="../../releases/latest"><b>Download</b></a> &nbsp;|&nbsp;
  <a href="media/autopsy-film.mp4"><b>Watch the film</b></a> (55 seconds, with sound) &nbsp;|&nbsp;
  <a href="#llamacpp-and-other-ai-programs"><b>Connect an AI</b></a>
</p>

Autopsy asks several search engines at once, merges what they find, and shows it without ads or tracking.
When an engine says "too many requests", another one takes its place in the same search. It serves web pages
for you, SearXNG-style JSON for programs, and MCP tools for AI models.

<p align="center"><img src="media/results.png" alt="Search results in Autopsy" width="800"></p>

## Start it

Get the file for your system from the [latest release](../../releases/latest).

| System | File | What happens |
|---|---|---|
| Windows 10 or 11 | `Autopsy.exe` | Your browser opens. Autopsy sits in the taskbar and next to the clock. Its window opens by itself only the first time; after that, click either icon to see it. Closing the window leaves the server running. |
| Windows, command line | `autopsy-cli.exe` | The same program for a terminal, for example `autopsy-cli.exe doctor`. |
| Linux | `Autopsy-x86_64.AppImage` | `chmod +x` it, then run it. Your browser opens. Stop it on the Settings page or with Ctrl+C. |

The address is <http://127.0.0.1:8866>. If the AppImage says FUSE is missing, add
`--appimage-extract-and-run`.

First, run `doctor`. It asks every engine once from your own connection and shows which ones answer:

    ./Autopsy-x86_64.AppImage doctor
    autopsy-cli.exe doctor

## Next to SearXNG

Both ran on the same computer and answered the same searches with the same results. SearXNG ran the way its own
container runs it.

| | SearXNG | Autopsy |
|---|---:|---:|
| Memory after a few searches | 95 MB | **5 MB** |
| Processor time for one search | 8.6 ms | **1.6 ms** |
| From start to the first page | 540 ms | **5 ms** |
| Size of the program | 161 MB, plus Python | **4 MB** |
| MCP for AI programs | add-on | **built in** |
| JSON for programs | off until you turn it on | **on** |
| Runs on Windows without a container | no | **yes** |
| Search engines ready to use | **over 80**, with about 280 more to turn on | 37, and 2 more with a key |
| Age | **years of use by many people** | new |

How it was measured: Linux x86-64, SearXNG from its source of December 2026 with granian, one worker and four threads,
eight searches of the npm registry with 15 results each, run twice. Memory is the proportional set size of all
processes. Size is SearXNG's code and its Python packages, without Python, pip and caches. Processor time does not
include waiting for the network, so do not expect searches to feel five times faster: most of a search is waiting for the
search engines. `tools/compare/measure.py` repeats it on your computer.

SearXNG is the project that showed how to do this, and it is still the better choice if you want many engines,
plugins, many languages or a public instance.

## How it deals with "too many requests"

1. A search asks 3 engines, not all of them, and picks different ones over time.
2. When an engine answers with "too many requests", a CAPTCHA or "access denied", another engine takes
   its place **in the same search**. You see results, not an error.
3. The engine that refused rests. The rest gets longer each time, and `Retry-After` is followed, so
   the limit can clear instead of being renewed by every search.
4. If you list `proxies`, the engine is asked again through the next one. Each engine and proxy pair has
   its own rest, so a limit on one way out does not block the others.
5. Repeated searches come from memory, and identical searches at the same moment become one.

CAPTCHAs are not solved, only avoided. If every engine refuses every way out at once, there is nothing left
to ask, and Autopsy says when the first one is ready again.

### Adding a VPN or proxy

Open the settings file (its path is on the Connect page; on Windows, right-click the icon next to the
clock) and list one or more ways out, then restart Autopsy:

    proxies = socks5://127.0.0.1:40000, socks5://127.0.0.1:9050

- Cloudflare WARP: set it to proxy mode; it listens on port 40000.
- Tor: port 9050 for the service, 9150 for Tor Browser. Many engines refuse Tor.
- Mullvad: `socks5://10.64.0.1:1080` works while the Mullvad app is connected. Its servers in other cities
  have their own proxies, such as `nl-ams-wg-socks5-001.relays.mullvad.net:1080`, so one account
  gives you several ways out.
- Any other SOCKS5 or HTTP proxy: `socks5://user:password@host:port` or `http://host:port`.

A VPN that covers the whole computer needs no setting. Then that is your own connection.

`brave_key` and `marginalia_key` add engines with an official API. They never show a CAPTCHA.

## llama.cpp and other AI programs

**MCP over HTTP.** In the web interface of `llama-server`, open the MCP servers page and add a Streamable
HTTP server with the address `http://localhost:8866/mcp`.

**MCP started by the program.** Save this as `mcp.json` and start
`llama-server -m model.gguf --jinja --mcp-servers-config mcp.json`. It needs a llama.cpp build from July 2026
or later.

```json
{ "mcpServers": { "autopsy": { "command": "/path/to/Autopsy-x86_64.AppImage", "args": ["mcp"] } } }
```

On Windows use `"C:\\path\\to\\autopsy-cli.exe"`. The Connect page shows this with the right path filled in.

There are two tools: `web_search` returns results, and `read_page` returns the text of a page in parts. `read_page`
refuses addresses inside your own network.

**JSON.** `http://localhost:8866/search?q=blood+types&format=json` has the same shape as SearXNG's, so
programs made for SearXNG, such as Open WebUI, work with it. The parameters are `q`, `categories`, `engines`,
`pageno`, `language`, `time_range` and `safesearch`.

<p align="center"><img src="media/connect.png" alt="The Connect page with the addresses for browsers and AI programs" width="800"></p>

## In your browser

The Connect page has the address to add as a search engine: `http://localhost:8866/search?q=%s`.
Shortcuts work in any search: `!gh` GitHub, `!yt` YouTube, `!w` Wikipedia, `!images`, `!news` and more. They
are listed on the Engines page.

It follows your system's light or dark setting, and works on a phone:

<p align="center">
  <img src="media/home.png" alt="The home page, dark" width="560">
  <img src="media/phone.png" alt="Results on a phone, light" width="165">
</p>

### From other devices

Set `listen = 0.0.0.0` in the settings file. Every device on your network, or on your Tailscale
network, can then use `http://YOUR-ADDRESS:8866`. There is no password, so do not open the port to the
internet. Windows asks once whether to let it through the firewall.

## Command line

    autopsy                 start the server and open the browser
    autopsy serve           start the server only
    autopsy search WORDS    search from the terminal; --json for JSON
    autopsy mcp             MCP on standard input and output
    autopsy doctor          ask every engine once
    autopsy settings        show where the settings file is

`--listen`, `--port` and `--settings` work with all of them.

## Build it

Install Blood 0.0.22 (`tools/install_blood.sh` does it on Linux), then in this folder:

    blood pkg fetch
    blood test
    blood build autopsy.main -o autopsy

- `tools/build_appimage.sh` makes the AppImage. It links against the C library of 2018, so the
  program starts on old systems too.
- `tools/build_windows.sh` makes both Windows programs on Linux. It uses `tools/windows_start.c` in place of
  Microsoft's start-up code, so the programs need nothing but Windows itself.
- `tools/build_all.sh` does both and puts the files where the release workflow looks for them.

Where things are:

| Folder or file | What it is |
|---|---|
| `src/heart.blood`, `src/pulse.blood` | Choosing engines, replacing the ones that refuse, resting, merging, memory |
| `src/donors.blood`, `src/engines.blood` | The table of engines, and reading their answers |
| `src/net.blood`, `src/net_live.blood` | Connections, proxies, TLS |
| `src/server.blood`, `src/web.blood`, `src/assets.blood` | The web server and its pages |
| `src/api.blood`, `src/mcp.blood`, `src/page.blood` | JSON, MCP, reading a page as text |
| `src/windows.blood` | The Windows window, taskbar button and icon |
| `film/` | [The program that drew the film](film/README.md), also in Blood |
| `release/` | The files of each release |

To add an engine that answers in JSON, add one row to the table in `src/donors.blood`.

### Releases

`.github/workflows/release.yml` publishes them. On every push to `main` it reads the version in `package.blood`; if there
is no release for it yet, it makes one with the programs in `release/VERSION/`. For the next version, raise the number and
push: without a folder for that version, the workflow builds the programs itself. `check.yml` runs the tests on every
push.

## Good to know

- Search engines change their pages without notice. When one stops being readable, Autopsy marks it and
  uses the others; `doctor` shows which.
- Blood is young, and its TLS code has not been audited. Certificates are checked, but do not
  use this for anything that needs strong guarantees.
- The Windows programs are not signed, so SmartScreen may warn the first time.
- This is not the digital forensics program that is also called Autopsy, and it is not part of the SearXNG project.

## License

AGPL-3.0-or-later. How engines are asked follows [SearXNG](https://github.com/searxng/searxng). The parts from
others are listed in `NOTICES.txt`, and the film's fonts in `film/fonts/`.
