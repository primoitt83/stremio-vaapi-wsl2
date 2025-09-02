#!/bin/bash
REPO="https://github.com/Stremio/stremio-web.git"
BRANCH=development
cd /opt

if [ "$BRANCH" = "release" ]; then
  # Descobre a última tag do repositório
  LAST_TAG=$(git ls-remote --tags --refs "$REPO" \
    | awk '{print $2}' \
    | sort -V \
    | tail -n1 \
    | cut -d/ -f3)

  # Clona usando a última tag
  git clone --depth 1 --branch "$LAST_TAG" "$REPO"
else
  # Clona usando a branch informada
  git clone --depth 1 --branch "$BRANCH" "$REPO"
fi