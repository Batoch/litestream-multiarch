# litestream-multiarch

[Litestream](https://litestream.io) container image for **linux/amd64,
linux/arm64 and linux/arm/v7**. The official `litestream/litestream` image has
no 32-bit ARM variant (e.g. Raspberry Pi 2).

```yaml
image: ghcr.io/batoch/litestream:0.5.20
command: ["replicate", "-config", "/etc/litestream.yml"]
```

- Built from the official release binary, verified against the release
  `checksums.txt`. Nothing is compiled or patched here.
- Same entrypoint as the official image, so it is a drop-in replacement.
- Also contains `sqlite3` and the OpenSSH client (`ssh`, `sftp`), for scripts
  that run next to Litestream in the same container. Pin the image by digest:
  a tag is rebuilt when the base image or these packages change.
- Tags: the Litestream version (e.g. `0.5.20`) and `latest`. Pin the version
  and use the same one on every machine: replicas are meant to be read by the
  version that wrote them.
- Renovate opens a pull request for each new Litestream release
  (`ARG LITESTREAM_VERSION` in the `Dockerfile`); merging it publishes the
  new image.

Litestream is licensed under the Apache License 2.0 by Ben Johnson.
