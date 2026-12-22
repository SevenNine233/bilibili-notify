#!/usr/bin/env bash
#
# 测试镜像推完之后,往 job summary 里写一段可以直接复制的 `docker pull` 命令。
# 由 .github/workflows/test-image.yml 的 `Print pull instructions` 一步调用。本地手动跑:
#
#   GITHUB_STEP_SUMMARY=/tmp/summary.md DOCKERHUB_IMAGE=docker.io/akokk0/bilibili-notify \
#     bash .github/scripts/test-image/summarize-test-image.sh
#
# env:
#   DOCKERHUB_IMAGE  Docker Hub 镜像 repo;推 Docker Hub 时必填
#   GHCR_IMAGE       GHCR 镜像 repo;推 GHCR 时必填
#   REGISTRIES       both(默认) / ghcr / dockerhub
#
# `:test` 是浮动 tag,得跟 test-image.yml 里 build-push 的 `tags:` 保持一致。

set -euo pipefail

: "${GITHUB_STEP_SUMMARY:?GITHUB_STEP_SUMMARY env 必填(GHA 自动提供;本地跑请指向一个临时文件)}"
: "${REGISTRIES:=both}"

images=()
case "$REGISTRIES" in
	both)
		: "${DOCKERHUB_IMAGE:?推 Docker Hub 时 DOCKERHUB_IMAGE 必填}"
		: "${GHCR_IMAGE:?推 GHCR 时 GHCR_IMAGE 必填}"
		images+=("$DOCKERHUB_IMAGE" "$GHCR_IMAGE")
		;;
	dockerhub)
		: "${DOCKERHUB_IMAGE:?推 Docker Hub 时 DOCKERHUB_IMAGE 必填}"
		images+=("$DOCKERHUB_IMAGE")
		;;
	ghcr)
		: "${GHCR_IMAGE:?推 GHCR 时 GHCR_IMAGE 必填}"
		images+=("$GHCR_IMAGE")
		;;
	*)
		echo "Unsupported registry selection: $REGISTRIES" >&2
		exit 1
		;;
esac

{
	echo "### 可以拉取测试了 🐾"
	echo ""
	echo '```bash'
	for image in "${images[@]}"; do
		echo "docker pull ${image}:test"
	done
	echo '```'
} >>"$GITHUB_STEP_SUMMARY"
