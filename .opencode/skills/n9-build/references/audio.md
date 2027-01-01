# Playing Ogg/Opus (voice messages) on the N9

Checked 1 Jan 2027. Evidence levels are in `testing-without-a-phone.md`.

- **Symptom (seen on a real N9):** Ogg/Opus voice messages did not play through QtMultimedia.
- **Cause (likely, not probed on the phone):** the phone's GStreamer 0.10 has no Opus decoder. The SDK
  sysroot has no Opus element (reproduced under qemu: "No decoder available").
- **Fix (seen on a real N9: a voice message that had failed then played):** build a **decoder-only,
  fixed-point libopus** statically into the app, decode to a WAV file and play that.

Notes for doing it:

- Size: about **105 KB of code and tables** (ARM `size` over the 63 decoder objects of libopus 1.5.2,
  `-O2`), plus a few KB for the Ogg reader. Host measurement of the ARM objects.
- Take only the decoder sources from `src/`, `celt/`, `silk/`; defines used:
  `-DOPUS_BUILD -DFIXED_POINT -DDISABLE_FLOAT_API -DVAR_ARRAYS -DENABLE_HARDENING`. Keep the BSD licence
  notice in your package and check the download against the release's checksum.
- **Ogg:** `libogg.so.0` is in the sysroot but its **headers are not** (`usr/include/ogg` is absent). A
  small own page reader was enough (RFC 3533 framing, RFC 7845 for Opus). The file comes from someone
  else, so check every length against the bytes that are there (segment table, packets that continue
  over pages, header fields) and cap input size, duration and output size. Fuzz it on the host with cut
  and damaged files under AddressSanitizer and UBSan.
- Decode on a worker thread, make it cancellable, write the WAV to a private temporary file (mode 0600)
  and delete it after playback or on failure. 24 kHz is enough for speech and halves the file against
  48 kHz.
- Pick the path by what is **in the file** (`OggS` + `OpusHead`), not by the declared media type.
- Decoding time for long messages on the phone has not been measured.
