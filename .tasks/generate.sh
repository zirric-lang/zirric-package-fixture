#!/bin/bash
set -e

# Default Envs
ENV_FORGEJO_SERVER_URL="https://code.knabel.dev"
ENV_FORGEJO_REPOSITORY_OWNER=$(basename -s .git $(dirname $(git remote get-url origin)))

if [ ! -f ".vars" ]; then
    # Default Vars
    PROJECT_REPO=$(basename -s .git $(git remote get-url origin))
    PROJECT_NAME="$PROJECT_REPO"
    PROJECT_BIN="$PROJECT_REPO"
    PROJECT_DESC=""
    FORGEJO_BASE_URL="$ENV_FORGEJO_SERVER_URL"
    FORGEJO_OWNER="$ENV_FORGEJO_REPOSITORY_OWNER"
    CONTAINER_REGISTRY=$(echo "$ENV_FORGEJO_SERVER_URL" | sed "s|https://||")
    CONTAINER_OWNER="$FORGEJO_OWNER"
    CONTAINER_IMAGE="$PROJECT_BIN"

    echo "# Vars"

    read -p "  PROJECT_REPO [$PROJECT_REPO] > " input
    PROJECT_REPO="${input:-$PROJECT_REPO}"
    echo "  PROJECT_REPO: $PROJECT_REPO"

    read -p "  PROJECT_NAME [$PROJECT_NAME] > " input
    PROJECT_NAME="${input:-$PROJECT_NAME}"
    echo "  PROJECT_NAME: $PROJECT_NAME"

    read -p "  PROJECT_BIN [$PROJECT_BIN] > " input
    PROJECT_BIN="${input:-$PROJECT_BIN}"
    echo "  PROJECT_BIN: $PROJECT_BIN"

    read -p "  PROJECT_DESC > " PROJECT_DESC
    echo "  PROJECT_DESC: $PROJECT_DESC"

    read -p "  FORGEJO_BASE_URL [$FORGEJO_BASE_URL] > " input
    FORGEJO_BASE_URL="${input:-$FORGEJO_BASE_URL}"
    echo "  FORGEJO_BASE_URL: $FORGEJO_BASE_URL"

    read -p "  FORGEJO_OWNER [$FORGEJO_OWNER] > " input
    FORGEJO_OWNER="${input:-$FORGEJO_OWNER}"
    echo "  FORGEJO_OWNER: $FORGEJO_OWNER"

    read -p "  CONTAINER_REGISTRY [$CONTAINER_REGISTRY] > " input
    CONTAINER_REGISTRY="${input:-$CONTAINER_REGISTRY}"
    echo "  CONTAINER_REGISTRY: $CONTAINER_REGISTRY"

    read -p "  CONTAINER_OWNER [$CONTAINER_OWNER] > " input
    CONTAINER_OWNER="${input:-$CONTAINER_OWNER}"
    echo "  CONTAINER_OWNER: $CONTAINER_OWNER"

    read -p "  CONTAINER_IMAGE [$CONTAINER_IMAGE] > " input
    CONTAINER_IMAGE="${input:-$CONTAINER_IMAGE}"
    echo "  CONTAINER_IMAGE: $CONTAINER_IMAGE"
fi

echo "# Secrets"

read -s -p "  FORGEJO_TOKEN > " SECRET_FORGEJO_TOKEN
echo
echo "  FORGEJO_TOKEN: [redacted]"

read -p "  FORGEJO_USER > " SECRET_FORGEJO_USER
echo "  FORGEJO_USER: $SECRET_FORGEJO_USER"

read -p "  FORGEJO_EMAIL > " SECRET_FORGEJO_EMAIL
echo "  FORGEJO_EMAIL: $SECRET_FORGEJO_EMAIL"

echo "# Write files?"
read -p "Confirm (y/n) > " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo " Abort."
    exit
fi

if [ ! -f ".vars" ]; then
    echo Writing Dockerfile
    sed "s/template/$PROJECT_BIN/g" Dockerfile > Dockerfile

    echo Writing .vars
    cat << EOF > .vars
PROJECT_REPO=$PROJECT_REPO
PROJECT_NAME=$PROJECT_NAME
PROJECT_BIN=$PROJECT_BIN
PROJECT_DESC=$PROJECT_DESC
FORGEJO_BASE_URL=$FORGEJO_BASE_URL
FORGEJO_OWNER=$FORGEJO_OWNER
CONTAINER_REGISTRY=$CONTAINER_REGISTRY
CONTAINER_OWNER=$CONTAINER_OWNER
CONTAINER_IMAGE=$CONTAINER_IMAGE
EOF
fi

echo Writing .secrets
cat << EOF > .secrets
FORGEJO_TOKEN=$SECRET_FORGEJO_TOKEN
FORGEJO_USER=$SECRET_FORGEJO_USER
FORGEJO_EMAIL=$SECRET_FORGEJO_EMAIL
EOF

if [ -f "./cmd/template/main.go" ]; then
    echo Fixing go package name
    GO_PACKAGE=$(echo "$ENV_FORGEJO_SERVER_URL" | sed "s|https://||")/$FORGEJO_OWNER/$PROJECT_REPO
    sed "s|code.knabel.dev/go-lang/template|$GO_PACKAGE|g" ./go.mod > ./go.mod

    echo Fixing go binary name
    GO_CMD=$GO_PACKAGE/$PROJECT_BIN
    sed "s|code.knabel.dev/go-lang/template|$PROJECT_BIN|g" ./cmd/template/main.go > ./cmd/template/main.go

    mv -f ./cmd/template "./cmd/$PROJECT_BIN"

    go mod tidy
fi
