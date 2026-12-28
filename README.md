# less_render

Encrypted public render pipeline.

- Zero unencrypted scripts, audio, art, thumbnails, or video frames are stored in this repository or its Releases.
- Every bundle, intermediate chapter artifact, preview archive, and finished video is encrypted with `AES-256-CBC` (`PBKDF2`, `200,000` iterations, `SHA-256`) using the `RENDER_KEY` repository secret.

## Usage (local)
```bash
# Push an encrypted episode bundle & trigger parallel cloud render
./tools/push_episode.sh /path/to/episode ep06 true true

# Download & decrypt finished outputs once the Release is ready
./tools/download_and_decrypt.sh render-ep06-1 /path/to/output
```
