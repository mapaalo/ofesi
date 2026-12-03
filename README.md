# Ofesi: your offline office team

Six AI staff for your business, on your own computer. They write letters, quotes
and invoices, marketing posts, bookkeeping and customer replies. Free. No account,
no subscription, and after the first start it works with no internet, even
during load-shedding on a charged laptop.

## How to start (Windows)

### 1. Download Ofesi

## [⬇ Click here to download Ofesi](https://github.com/mapaalo/ofesi/archive/refs/heads/main.zip)

A file called `ofesi-main.zip` goes into your Downloads folder. It is tiny, under 1 MB.

### 2. Unzip it

Open your Downloads folder. Right-click `ofesi-main.zip`, choose **Extract All**,
then click **Extract**. A new folder called `ofesi-main` opens.

### 3. Double-click `START OFESI`

In the `ofesi-main` folder, double-click **START OFESI**, the file with the
gear icon. You do not need to open any other folder.

The first time, Ofesi gets itself ready. You only wait:

- It downloads the AI staff once: 2.7 GB on most laptops, 5.7 GB on computers with
  16 GB of memory or more. Use Wi-Fi, not a phone bundle.
- If the power or the internet goes off, just double-click START OFESI again later.
  It carries on from where it stopped. Nothing is lost.
- When it is ready, your browser opens Ofesi by itself.

After that first time, START OFESI opens Ofesi in about a minute, with or without internet.
Keep the black window open while you work. Close it when you are done.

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

Same three steps, but in step 3 double-click **START OFESI on Mac**. The first time,
macOS may offer "Move to Trash": click **Done** instead and follow the Mac steps in
[TEST-START-HERE.txt](TEST-START-HERE.txt).

## Linux

Download and unzip the same way, then open a terminal in the `ofesi-main` folder and run:

    bash "START OFESI on Linux.sh"

Made for Ubuntu 22.04 or newer and similar systems, on Intel/AMD or ARM 64-bit. If Ofesi
says something is missing, it shows the one command that installs it
(`sudo apt install curl libgomp1`). Keep the terminal open while you work.

## Using Ofesi

Fill in "My business details" once, then type any task at the Front desk and it goes
to the right team member. More in [drive/README.txt](drive/README.txt).

Every answer has buttons to copy it, print it or save it as a PDF, save it for Word, send
it on WhatsApp, or have the team member try again. A task that is taking too long has a
Stop button.

### Updates

When you start Ofesi with the internet on, it checks whether a newer version is out and
updates itself. The update is under 1 MB and takes a few seconds. Nothing about you or
your work is sent. With no internet, Ofesi simply starts as it is. Your chats, your
business details and the AI model are not touched. To see your version, or to check by
hand, open **Advanced** at the bottom left.

### Advanced: use your own AI model

Ofesi comes with its own model and most people should leave it that way. If you already
have a model file in GGUF format, put it in the `drive/models` folder, close Ofesi and
start it again, then choose it under **Advanced** at the bottom left. If that is the only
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
http://127.0.0.1:8765. With only Ofesi's own models present the engine loads one model
(`-m`); any other `.gguf` in `drive/models` switches it to serving the folder
(`--models-dir models --models-max 1`) and the app sends the chosen model with each request.

**Shipping an update.** Copies follow GitHub Releases, not `main`. Put the new version in
`drive/app/version.txt` (for example `v0.6`), push, then publish a Release whose tag is
exactly that text. A copy whose `version.txt` differs from the latest Release tag downloads
that tag's `drive/` folder over itself at its next online start; a tag that does not match
its own `version.txt` makes every copy update again on every start. The update replaces the
app and launchers only, not the engine or the model. A git checkout never updates itself.

| Path | What it is |
|---|---|
| `START OFESI.bat`, `START OFESI on Mac.command`, `START OFESI on Linux.sh` | Shortcuts to the launchers in `drive/` |
| `drive/app/index.html` | The whole app, one file |
| `drive/app/version.txt` | This copy's version; must equal the Release tag |
| `drive/START.bat`, `drive/START-Mac.command` | Launchers (keep CRLF on the .bat). The Mac one also runs Linux, through `drive/START-Linux.sh` |
| `drive/models/` | Model download target and model licence |
| `tools/make_test_zip.py` | Builds `dist/Ofesi-test.zip` (drive folder with engine, no model) |
| `tools/pad_rope_sections.py` | Makes an Ollama Qwen3.5 GGUF load in upstream llama.cpp |

## Licences

llama.cpp is MIT (`drive/bin/LLAMA_CPP_LICENSE.txt`); Qwen3.5 weights are Apache 2.0
(`drive/models/MODEL_LICENSE.txt`). Ofesi's own code: copyright Stormbox Creative Studio, all rights reserved.
The source is public to read; no licence is granted to copy, modify or redistribute it.
