# Ofesi: your offline office team

Six AI staff for your business, on your own computer. They write letters, quotes
and invoices, marketing posts, bookkeeping and customer replies. Free. No account,
no subscription, and after the first start it works with no internet, even
during load-shedding on a charged laptop.

## How to start (Windows)

### 1. Download

## [⬇ Click here to download Ofesi](https://github.com/mapaalo/ofesi/releases/latest/download/Ofesi-Windows.zip)

### 2. Open it and double-click `START OFESI`

Open the file you downloaded, `Ofesi-Windows`, then double-click **START OFESI** inside it.

That is all. Ofesi does the rest by itself. The first time, you only wait:

- It downloads the AI staff once: 2.7 GB on most laptops, 5.7 GB on computers with
  16 GB of memory or more. Use Wi-Fi, not a phone bundle.
- If the internet drops, Ofesi waits and carries on by itself. If the power goes off,
  double-click START OFESI again later. Nothing is lost.
- When it is ready, your browser opens Ofesi by itself.

From then on, double-click the **Ofesi picture on your desktop**. It works with or without
internet. Leave the small Ofesi window open while you work. To switch Ofesi off, close it.

### If Windows shows a warning

Ofesi is new and not yet signed with Microsoft, so Windows asks you to confirm.

- A blue box **"Windows protected your PC"**: click **More info**, then **Run anyway**.
- A box **"Open File - Security Warning"**: click **Run**.

Only do this with Ofesi downloaded from this page.

### What you need

- Windows 10 or 11, with 8 GB of memory or more. No special graphics card needed.
- 8 GB of free space.
- Internet for the first start only.

## Mac

[Download Ofesi for Mac and Linux](https://github.com/mapaalo/ofesi/archive/refs/heads/main.zip),
open the `ofesi-main` folder and double-click **START OFESI on Mac**. The first time, macOS may offer "Move to Trash": click **Done** instead and follow the Mac steps in
[TEST-START-HERE.txt](TEST-START-HERE.txt).

## Linux

Download it from the Mac link above and unzip it, then open a terminal in the `ofesi-main` folder and run:

    bash "START OFESI on Linux.sh"

Made for Ubuntu 22.04 or newer and similar systems, on Intel/AMD or ARM 64-bit. If Ofesi
says something is missing, it shows the one command that installs it
(`sudo apt install curl libgomp1`). Keep the terminal open while you work.

## Using Ofesi

Tell Ofesi about your business once. Then press a picture, such as **Make a quotation**,
and answer the short questions. You can also say what you need in your own words, and it
goes to the right team member. More in [drive/README.txt](drive/README.txt).

You do not have to read or type much:

- **🔊 Listen** and **Read this to me** read things aloud, with no internet.
- **🎤 Speak** lets you talk instead of typing. The first time, it downloads 1 GB, so use
  Wi-Fi. After that it works with no internet, and your voice never leaves your computer.
  It understands English.

Every answer has buttons to hear it, send it on WhatsApp, print it or save it as a PDF, save
it for Word, copy it, or have the team member try again. A task that is taking too long has a
Stop button.

### Updates

When you start Ofesi with the internet on, it checks whether a newer version is out and
updates itself. The update is under 1 MB and takes a few seconds. Nothing about you or
your work is sent. With no internet, Ofesi simply starts as it is. Your chats, your
business details and the AI model are not touched. To see your version, or to check by
hand, open **More**, then **Advanced**, at the bottom left.

### Advanced: use your own AI model

Ofesi comes with its own model and most people should leave it that way. If you already
have a model file in GGUF format, put it in the `drive/models` folder (on Windows, inside the `Ofesi` folder in your user folder), close Ofesi and
start it again, then choose it under **More**, then **Advanced**, at the bottom left. If that is the only
model in the folder, Ofesi uses it and skips its own download. Models are loaded one at a
time; the first answer after a change takes longer. Other models can be slower and can get
Zambian facts wrong.

Made by Stormbox Creative Studio, Lusaka.

---

## For developers

The launchers fetch everything on first start, so nothing is installed by hand:
the official llama.cpp build named in `drive/bin/VERSION.txt` (CPU x64 zip on Windows,
macOS tar.gz on Mac, Ubuntu tar.gz on Linux) and the model (Qwen3.5 9B, or 4B under 12 GB of RAM), both pinned
and checked by SHA-256, both resumable. Nothing needs admin rights. Ofesi then runs at
http://127.0.0.1:8765. A second, empty engine on port 8766 does speech to text: the app
has it download Qwen3-ASR 0.6B into `drive/voice` when someone first presses Speak. It only
answers to a key made fresh at each start (`drive/app/voice.txt`). With only Ofesi's own models present the engine loads one model
(`-m`); any other `.gguf` in `drive/models` switches it to serving the folder
(`--models-dir models --models-max 1`) and the app sends the chosen model with each request.

**Shipping an update.** Copies follow GitHub Releases, not `main`. Put the new version in
`drive/app/version.txt` (for example `v0.6`), push, then publish a Release whose tag is
exactly that text. Run `python tools/make_test_zip.py` and attach `dist/Ofesi-Windows.zip`
to the Release: the download button above points at the latest Release's copy, so a Release
without it breaks the button. A copy whose `version.txt` differs from the latest Release tag downloads
that tag's `drive/` folder over itself at its next online start; a tag that does not match
its own `version.txt` makes every copy update again on every start. The update replaces the
app and launchers only, not the engine or the model. A git checkout never updates itself.

| Path | What it is |
|---|---|
| `START OFESI.bat` | Starts the launcher beside it, or, on its own or inside a zip, installs the latest Release to the user's `Ofesi` folder and starts that |
| `START OFESI on Mac.command`, `START OFESI on Linux.sh` | Shortcuts to the launchers in `drive/` |
| `drive/app/index.html` | The whole app, one file |
| `drive/app/version.txt` | This copy's version; must equal the Release tag |
| `drive/START.bat`, `drive/START-Mac.command` | Launchers (keep CRLF on the .bat). The Mac one also runs Linux, through `drive/START-Linux.sh` |
| `drive/models/` | Model download target and model licence |
| `tools/make_test_zip.py` | Builds `dist/Ofesi-Windows.zip` (the download button) and `dist/Ofesi-test.zip` (drive folder with engine, no model) |
| `tools/pad_rope_sections.py` | Makes an Ollama Qwen3.5 GGUF load in upstream llama.cpp |

## Licences

llama.cpp is MIT (`drive/bin/LLAMA_CPP_LICENSE.txt`); Qwen3.5 weights are Apache 2.0
(`drive/models/MODEL_LICENSE.txt`). Ofesi's own code: copyright Stormbox Creative Studio, all rights reserved.
The source is public to read; no licence is granted to copy, modify or redistribute it.
