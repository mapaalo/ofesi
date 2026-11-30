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

## Using Ofesi

Fill in "My business details" once, then type any task at the Front desk and it goes
to the right team member. More in [drive/README.txt](drive/README.txt).

Made by Stormbox Creative Studio, Lusaka.

---

## For developers

The launchers fetch everything on first start, so nothing is installed by hand:
the official llama.cpp build named in `drive/bin/VERSION.txt` (CPU x64 zip on Windows,
macOS tar.gz on Mac) and the model (Qwen3.5 9B, or 4B under 12 GB of RAM), both pinned
and checked by SHA-256, both resumable. Nothing needs admin rights. Ofesi then runs at
http://127.0.0.1:8765.

| Path | What it is |
|---|---|
| `START OFESI.bat`, `START OFESI on Mac.command` | Shortcuts to the launchers in `drive/` |
| `drive/app/index.html` | The whole app, one file |
| `drive/START.bat`, `drive/START-Mac.command` | Launchers (keep CRLF on the .bat) |
| `drive/models/` | Model download target and model licence |
| `tools/make_test_zip.py` | Builds `dist/Ofesi-test.zip` (drive folder with engine, no model) |
| `tools/pad_rope_sections.py` | Makes an Ollama Qwen3.5 GGUF load in upstream llama.cpp |

## Licences

llama.cpp is MIT (`drive/bin/LLAMA_CPP_LICENSE.txt`); Qwen3.5 weights are Apache 2.0
(`drive/models/MODEL_LICENSE.txt`). Ofesi's own code: copyright Stormbox Creative Studio, all rights reserved.
The source is public to read; no licence is granted to copy, modify or redistribute it.
