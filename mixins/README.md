# Template for authoring a mixin in the extended track

The "Build your own mixin" section of [Docker sandbox extensions - Mixins](../docs/04-docker-mixins.md) uses this template. Participants copy this file to a lab folder and edit it themselves to change the text of the file that the mixin creates. The standard track uses only published mixins (`sbx/mise` and `sbx/playwright`).

`workshop-greeting.yaml` shows `schemaVersion: "3"`, `kind: mixin`, `provides`, an argument with a buildArg, and an inline build. The greeting argument accepts only lowercase English letters. The mixin writes the content to `/etc/workshop-greeting` and doesn't replace the startup command. It doesn't add credentials or runtime network capabilities. The build requires downloading a base image.

This is a derived example based on Docker's [official MOTD example](https://github.com/docker/sandbox-kit-spec/blob/f852d816048374eb0fae706836e236ff3416c23f/examples/motd/motd.yaml), with a different name, file path, and generated content. The original is Copyright 2026 Docker, Inc. and licensed under Apache-2.0. This folder keeps the [original license](LICENSE-APACHE-2.0) and [NOTICE](NOTICE). The MIT license of the workshop materials doesn't replace the original license.

The Docker Sandboxes CLI (`sbx`) builds the mixin from its source file with Docker and Buildx on HOST, or in its `sbx-kit-builder` sandbox if HOST has no `docker` command. Pass the argument to `sbx run` with `--kit-arg greeting=<lowercase-letters>`. OCI publishing isn't required.
