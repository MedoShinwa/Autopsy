<p align="center">
  <a href="media/autopsy-film.mp4"><img src="media/film-preview.webp" alt="Preview of the film: the name SearXNG falls into a pool of blood, words light up with each heart beat, and the Autopsy logo rises out of the pool" width="800"></a>
</p>

<h1 align="center">Autopsy</h1>

<p align="center">
  Your new metasearch engine for Windows and Linux, and as an experiment for the iPhone.<br>
  One small file. No container, no Python. Works with AI programs from the first start.<br>
  Written in <a href="https://github.com/anomalyco/blood">Blood</a>.
</p>

<p align="center">
  <a href="../../releases/latest"><b>Download</b></a> &nbsp;|&nbsp;
  <a href="media/autopsy-film.mp4"><b>Watch the film</b></a> (55 seconds, with sound) &nbsp;|&nbsp;
  <a href="#ai-summary"><b>AI summary</b></a> &nbsp;|&nbsp;
  <a href="#iphone-experimental"><b>iPhone</b></a>
</p>

Autopsy asks several search engines at once, merges what they find, and shows it without ads or tracking.
When an engine says "too many requests", another one takes its place in the same search. It serves web pages
for you, SearXNG-style JSON for programs, and MCP tools for AI models. If you want, your own model or Gemini
writes a short summary above the results.

<p align="center"><img src="media/results.png" alt="Search results in Autopsy" width="800"></p>

## Start it

Get the file for your system from the [latest release](../../releases/latest).

| System | File | What happens |
|---|---|---|
| Windows 10 or 11 | `Autopsy.exe` | Your browser opens. Autopsy sits in the taskbar and next to the clock. Its window opens by itself only the first time; after that, click either icon to see it. Closing the window leaves the server running. |
| Windows, command line | `autopsy-cli.exe` | The same program for a terminal, for example `autopsy-cli.exe doctor`. |
| Linux | `Autopsy-x86_64.AppImage` | `chmod +x` it, then run it. Your browser opens. Stop it on the Settings page or with Ctrl+C. |
| iPhone, experimental | `Autopsy.ipa` | A browser like Safari with Autopsy inside. [How to install it](#iphone-experimental) |

The address is <http://127.0.0.1:8866>. If the AppImage says FUSE is missing, add
`--appimage-extract-and-run`.

First, run `doctor`. It asks every engine once from your own connection and shows which ones answer:

    ./Autopsy-x86_64.AppImage doctor
    autopsy-cli.exe doctor

## AI summary

Autopsy can read the first results and write a short answer above them. Every fact links to the page it comes from,
and you can ask a follow-up question. It answers in the language you search in, and Arabic, Hebrew, Persian and Urdu
run from right to left.

<p align="center">
  <img src="media/summary.png" alt="A summary above the search results, with links to its sources and a small box for a follow-up question" width="600">
  <img src="media/summary-arabic.png" alt="The same in Arabic on a phone, from right to left" width="188">
</p>
<p align="center"><sub>Pictures with test data.</sub></p>

It is off until you choose who writes it, on the Settings page:

- **llama.cpp**: enter the address of your `llama-server`, for example `http://127.0.0.1:8080`, press "Show models" and pick
  one. With a server that holds several models, Autopsy loads the one you picked, and unloads a model again only if it
  loaded it itself.
- **Gemini**: paste an API key from [aistudio.google.com/apikey](https://aistudio.google.com/apikey) and pick a model. Your
  searches and the text of the first results then go to Google.

The context size is the one you gave `llama-server`, with `-c` or in its model settings. Autopsy reads it from the server
before every summary, has the server count the tokens, and shortens the pages until they and the answer fit. It never asks
for another size.

The summary can start with every web search or only when you ask for it. If other devices can reach your Autopsy,
these settings can only be changed in the settings file.

## iPhone (experimental)

A browser that looks and moves like Safari, with the Autopsy server running inside it. Searches go from your phone
straight to the search engines.

<p align="center"><img src="media/iphone.png" alt="Four screens of the iPhone app: a search with the address bar at the bottom, pages while they are pulled from one tab to the next, all tabs as cards, and the settings with the ad blocker and the video speed" width="800"></p>
<p align="center"><sub>Drawn on a computer from the app's own layout, with test pages.</sub></p>

- **Address and buttons at the bottom.** Pull the address sideways to change tabs, pull it up to see all of them. The bar gets
  small while you scroll down.
- **Tabs and private tabs.** Touch a card to open it, throw it to the left to close it, hold it to move it. Hold the
  tabs button for quick choices. Private tabs leave no history, cookies or pictures behind.
- **Ad blocker** with AdGuard's filter lists, also for YouTube in the browser. Switch it on or off in the settings, or
  for one site in the page menu to the left of the address.
- **One speed for all videos**, on every site, in the settings or the page menu. It uses the code of the open source
  Video Speed Controller.
- Bookmarks, history, find on page, desktop websites, text size, downloads to the Files app, dark and light.

To install `Autopsy.ipa` you need iOS 17 or newer and a program that signs apps with your Apple ID, such as
[AltStore](https://altstore.io), [SideStore](https://sidestore.io) or [Sideloadly](https://sideloadly.io). Open the `.ipa`
in it. With a free Apple ID the app has to be signed again every 7 days, which these programs can do for you. It takes the
place of "Autopsy mini" from version 1.1 and keeps its settings.

For summaries, open the page menu, Settings, "Search and AI summary". For llama.cpp, start it on your computer with
`--host 0.0.0.0`, and give the phone your computer's address, such as `http://192.168.1.20:8080`; `127.0.0.1` would be the phone
itself. iOS asks whether Autopsy may find devices on your network. Without that it cannot reach llama.cpp.

What it cannot do: an app installed this way cannot be the default browser. uBlock Origin cannot run inside an iPhone
app, which is why AdGuard's lists are used. New lists come with new versions of the app. How it is built is in
[ios/README.md](ios/README.md).

## Next to SearXNG

Both ran on the same computer and answered the same searches with the same results. SearXNG ran the way its own
container runs it.

| | SearXNG | Autopsy |
|---|---:|---:|
| Memory after a few searches | 95 MB | **6 MB** |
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
processes, for Autopsy measured again with version 1.1. Size is SearXNG's code and its Python packages, without Python, pip and caches. Processor time does not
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
| `src/summary.blood`, `src/llama.blood`, `src/gemini.blood` | The AI summary: choosing what to read, talking to the models |
| `src/brain.blood`, `src/aid.blood` | The summaries being written, and their addresses under `/ai` |
| `src/phone.blood`, `src/shield.blood` | The server and the ad blocker's site rules as a library for the iPhone app |
| `ios/` | [The iPhone app](ios/README.md) and the scripts that build it |
| `src/windows.blood` | The Windows window, taskbar button and icon |
| `film/` | [The program that drew the film](film/README.md), also in Blood |
| `release/` | The files of each release |

To add an engine that answers in JSON, add one row to the table in `src/donors.blood`.

### Releases

`.github/workflows/release.yml` publishes them. On every push to `main` it reads the version in `package.blood`; if there
is no release for it yet, it makes one with the programs in `release/VERSION/`. For the next version, raise the number and
push: without a folder for that version, the workflow builds the programs itself, and `iphone.yml` builds the iPhone app on a
Mac and adds it to the release. `check.yml` runs the tests on every push.

## Good to know

- Search engines change their pages without notice. When one stops being readable, Autopsy marks it and
  uses the others; `doctor` shows which.
- Blood is young, and its TLS code has not been audited. Certificates are checked, but do not
  use this for anything that needs strong guarantees.
- The Windows programs are not signed, so SmartScreen may warn the first time.
- An AI summary can be wrong. The links next to each sentence are there so that you can check it.
- The iPhone app has nothing to do with Apple, AdGuard or Mozilla.
- This is not the digital forensics program that is also called Autopsy, and it is not part of the SearXNG project.

## License

AGPL-3.0-or-later. How engines are asked follows [SearXNG](https://github.com/searxng/searxng). The iPhone app blocks ads
with the lists and code of [AdGuard](https://github.com/AdguardTeam) (LGPL-3.0 and GPL-3.0) and sets the speed of videos with
[Video Speed Controller](https://github.com/igrigorik/videospeed) (MIT). Files in `ios/` that come from Firefox, and the
changes to them, are under the MPL 2.0. All parts from others are listed in `NOTICES.txt`, and the film's fonts in `film/fonts/`.
