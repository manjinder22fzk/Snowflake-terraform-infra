# Developer Setup Guide

This document describes the required tools and steps to get a local development environment
ready for working on the Snowflake Dynamic Tables project.

This guide is intended for Data Engineers and Platform Engineers contributing to this repository.

---

## 1. System Requirements

- macOS or Linux (Windows supported via WSL2)
- Python 3.11+
- Git
- Make (for automation)
- Access to Snowflake (DEV environment at minimum)
- Terraform 1.0+ (installation instructions below)

---

## 2. Windows Setup (WSL2) - Only for Windows Users

If you're on Windows, you **must** set up WSL2 first. Skip this section if you're on macOS or Linux.

### 2.1 Install WSL2 (Ubuntu)

Run PowerShell as Administrator:

```powershell
wsl --install
```

**Important:** Restart your computer when prompted.

After restart, open Ubuntu Terminal from Start Menu and run:

```bash
sudo apt update 
sudo apt upgrade -y
```

### 2.2 Install Build Dependencies (WSL2)

```bash
sudo apt install -y \
  build-essential \
  make \
  git \
  libssl-dev \
  zlib1g-dev \
  libbz2-dev \
  libreadline-dev \
  libsqlite3-dev \
  curl \
  llvm \
  libncursesw5-dev \
  xz-utils \
  tk-dev \
  libxml2-dev \
  libxmlsec1-dev \
  libffi-dev \
  liblzma-dev

# Verify installations
make --version
git --version
```

### 2.3 Install pyenv (Python Version Manager) - WSL2

```bash
curl https://pyenv.run | bash
```

Add to `~/.bashrc`:

```bash
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init --path)"
eval "$(pyenv init -)"
```

Reload shell:

```bash
source ~/.bashrc
```

Verify:

```bash
pyenv --version
```

---

## 2.4 Configuring AWS CLI for storing terraform backend -- This is for Window Users as we are doing it in wsl(ubuntu). 
It's pretty easy for Mac & Linux users
```
# Step 1: Navigate to your project directory (if not already there)


# Step 2: Download AWS CLI v2 installer
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"

# Step 3: Install unzip (required to extract the installer)
sudo apt update

# Step 4: Install unzip package
sudo apt install -y unzip

# Step 5: Unzip the downloaded AWS CLI installer
unzip awscliv2.zip

# Step 6: Run the AWS CLI installer
sudo ./aws/install

# Step 7: Verify AWS CLI is installed correctly
aws --version

# Step 8: Clean up the installer files (verification)
rm -rf aws awscliv2.zip

# Step 9: aws configure
Enter:

AWS Access Key ID
AWS Secret Access Key
Default region (e.g. us-east-1)
Output format: json
Make sure you have read-write access to buckets and dynamo table that our terraform is using i.e
Bucket Name -- 
Dynamo DB Name -- 
```

## 3. macOS Setup

If you're on macOS, you can use Homebrew for a simpler setup:

```bash
# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install dependencies
brew install git make python@3.11 pyenv

# Install Python via pyenv
pyenv install 3.11.6
pyenv global 3.11.6
```

---

## 4. Linux Setup (Native)

For native Linux installations:

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y \
  build-essential \
  make \
  git \
  libssl-dev \
  zlib1g-dev \
  libbz2-dev \
  libreadline-dev \
  libsqlite3-dev \
  curl \
  llvm \
  libncursesw5-dev \
  xz-utils \
  tk-dev \
  libxml2-dev \
  libxmlsec1-dev \
  libffi-dev \
  liblzma-dev

# Install pyenv
curl https://pyenv.run | bash

# Add to ~/.bashrc (same as WSL2 section 2.3)
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init --path)"
eval "$(pyenv init -)"

source ~/.bashrc
pyenv install 3.11.6
pyenv global 3.11.6
```

---

## 5. Python & Virtual Environment Setup

**Step 1:** Create virtual environment and install dependencies:

```bash
make setup
```

This command:
- Creates a `.venv` directory (isolated from system Python)
- Installs all Python packages into the virtual environment
- Does NOT touch your system Python

**Step 2:** Activate the virtual environment (required before running any Python/dbt commands):

```bash
source .venv/bin/activate  # Linux/macOS/WSL2
# On Windows PowerShell: .venv\bin\Activate
```

**Verify it worked:**
```bash
which python  # Should show: /path/to/.venv/bin/python
```

**Important:** 
- You must activate the venv in every new terminal session
- After activation, continue to **Section 6**

---

## 6. Terraform Installation

### 6.1 Windows (via Chocolatey)

First install Chocolatey (if not already installed). Open PowerShell as Administrator:

```wsl
sudo apt-get update
sudo apt-get install -y gnupg software-properties-common

curl -fsSL https://apt.releases.hashicorp.com/gpg | \
  sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt update
sudo apt install terraform -y

terraform version


```

### 6.2 macOS (via Homebrew)

```bash
brew install terraform
```

### 6.3 Linux / WSL2

```bash
# Download and install Terraform
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

### 6.4 Verify Terraform

```bash
terraform version  # Should show 1.0.0 or higher
```

---

## 7. Environment Configuration (Do This After `make setup`)

**Step 1:** Create `.env` file at the repository root (never commit this file):

```bash
touch .env
```

**Step 2:** Generate Snowflake Key Pair:

```bash
# Generate keys (or use: make generate-keys)
make generate-keys
```
Note : Above command will create public and private key.. Note their path because you would need those to configure .env file next

**Step 3:** Add your Snowflake credentials to `.env`: Below is the reference of how that file should look like

-------------------------------------------------
SNOWFLAKE_ACCOUNT=your_account_name
SNOWFLAKE_USER=your_terraform_user
SNOWFLAKE_ROLE=your_password
SNOWFLAKE_PRIVATE_KEY_PATH = path_to_private_key
--------------------------------------------------

**Important Notes:**
- Replace all `your_*` placeholders with actual values
- The `.env` file should already be in `.gitignore` - verify this
- **Next:** Continue to Section 8 to load these variables

---

## 8. Load Environment Variables & Authentication

### 8.1 Load Environment Variables (Required)

**Before running any Terraform commands**, load variables from `.env`:


```bash
make load-env
```

**Note:** You need to load `.env` variables every time you open a new terminal


## 9. Final Verification (Do This Last)

Run the automated verification:

```bash
make verify
```

This checks:
- ✅ All tools are installed (Python, Terraform, Make)
- ✅ Virtual environment exists
- ✅ Python packages are installed
- ✅ Project structure is correct

---

## Troubleshooting

### Python/pyenv Issues
- Ensure `PYENV_ROOT` and `PATH` are set correctly in your shell profile
- Restart terminal after pyenv installation
- Verify Python version: `pyenv versions`

### Terraform Issues
- Ensure environment variables are set from `.env`
- Verify Snowflake credentials are correct
- Check Terraform provider version compatibility

### Windows-Specific
- Use WSL2 for best compatibility (all scripts tested on WSL2)
- Git Bash may work but WSL2 is recommended
- PowerShell can be used for Terraform/Chocolatey steps

