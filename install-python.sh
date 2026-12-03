#!/bin/zsh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ARCH="$(uname -m)"

if [[ "$ARCH" == "arm64" ]]; then
    INSTALLER="Miniconda3-py39_25.9.1-1-MacOSX-arm64.sh"
else
    INSTALLER="Miniconda3-py39_25.9.1-1-MacOSX-x86_64.sh"
fi

INSTALL_PATH="$HOME/miniconda3"
ENV_FILE="$SCRIPT_DIR/environment-macos.yml"
if [[ ! -f "$ENV_FILE" && -f "$HOME/Downloads/environment-macos.yml" ]]; then
    ENV_FILE="$HOME/Downloads/environment-macos.yml"
fi

ENV_NAME="origo_env"

if [[ ! -x "$INSTALL_PATH/bin/conda" ]]; then
    echo "\n🚀 Downloading Miniconda3 ($ARCH)..."
    curl -fL -o "/tmp/$INSTALLER" "https://repo.anaconda.com/miniconda/$INSTALLER"
    echo "✅ Finished downloading Miniconda3."

    echo "\n📦 Installing Miniconda to $INSTALL_PATH..."
    bash "/tmp/$INSTALLER" -b -p "$INSTALL_PATH"

    echo "\n🧹 Cleaning up installer..."
    rm -f "/tmp/$INSTALLER"
else
    echo "\n✅ Miniconda3 already installed at $INSTALL_PATH."
fi

echo "\n🔧 Initializing conda..."
source "$INSTALL_PATH/bin/activate"
conda init zsh >/dev/null 2>&1 || true

echo "\n⚖️ Accepting conda terms..."
conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main >/dev/null 2>&1 || true
conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r >/dev/null 2>&1 || true

echo "\n☞ Setting up environment: $ENV_NAME..."
if [[ -f "$ENV_FILE" ]]; then
    if [[ -x "$INSTALL_PATH/envs/$ENV_NAME/bin/python" ]]; then
        echo "🔄 Updating existing environment '$ENV_NAME' from $ENV_FILE..."
        conda env update -n "$ENV_NAME" -f "$ENV_FILE" --prune
    else
        echo "✨ Creating new environment '$ENV_NAME' from $ENV_FILE..."
        conda env create -n "$ENV_NAME" -f "$ENV_FILE"
    fi
else
    echo "❌ ERROR: environment-macos.yml not found!"
    exit 1
fi

echo "\n🔍 Verifying OpenCV and MediaPipe..."
"$INSTALL_PATH/envs/$ENV_NAME/bin/python" -c "import cv2, mediapipe as mp; _ = mp.solutions.hands; _ = mp.solutions.face_mesh; print(f'Verified cv2 {cv2.__version__} and mediapipe {mp.__version__} (solutions API ready)')"

echo "\n✅ Miniconda3 installation and '$ENV_NAME' setup complete."
echo "👉 Open a new terminal tab (⌘ + T) and run: conda activate $ENV_NAME\n"
