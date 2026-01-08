#!/usr/bin/env bash

set -e

KEY_NAME="snowflake_key"
KEY_DIR="$HOME/.snowflake"

# Check if openssl is available
if ! command -v openssl &> /dev/null; then
    echo "❌ Error: openssl is not installed or not in PATH."
    echo "Install openssl:"
    echo "  - Ubuntu/Debian: sudo apt install openssl"
    echo "  - macOS: brew install openssl (usually pre-installed)"
    echo "  - Windows: Use WSL2 or Git Bash with openssl"
    exit 1
fi

# Create key directory
mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

# Warn if keys already exist
if [ -f "$KEY_DIR/${KEY_NAME}.p8" ] || [ -f "$KEY_DIR/${KEY_NAME}.pub" ]; then
    echo "⚠️  Warning: Keys already exist at $KEY_DIR/${KEY_NAME}.*"
    echo "   Existing keys will be overwritten in 2 seconds..."
    sleep 2
fi

# Generate private key (RSA 2048-bit, PKCS#8 format)
echo "🔐 Generating RSA 2048-bit key pair..."
openssl genrsa 2048 | \
  openssl pkcs8 -topk8 -inform PEM -outform PEM -nocrypt \
  -out "$KEY_DIR/${KEY_NAME}.p8" 2>/dev/null

# Generate public key from private key
openssl rsa -in "$KEY_DIR/${KEY_NAME}.p8" -pubout -outform PEM \
  -out "$KEY_DIR/${KEY_NAME}.pub" 2>/dev/null

# Secure file permissions
chmod 600 "$KEY_DIR/${KEY_NAME}.p8"
chmod 644 "$KEY_DIR/${KEY_NAME}.pub"

echo ""
echo "✅ Keys generated successfully!"
echo ""
echo "📍 Key locations:"
echo "   Private key: $KEY_DIR/${KEY_NAME}.p8"
echo "   Public key : $KEY_DIR/${KEY_NAME}.pub"
echo ""

# Display public key content (needed for Snowflake registration)
echo "📋 Public Key (copy this to register in Snowflake):"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
cat "$KEY_DIR/${KEY_NAME}.pub"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Instructions for Snowflake registration
echo "📝 To register this public key in Snowflake, run as ACCOUNTADMIN or USERADMIN:"
echo ""
echo "   ALTER USER <your_username> SET RSA_PUBLIC_KEY='<paste_public_key_above>';"
echo ""
echo "⚠️  Security Notes:"
echo "   - Private key ($KEY_NAME.p8) should NEVER be shared or committed to git"
echo "   - Public key can be safely shared"
echo "   - Keep your private key secure with proper file permissions (600)"
echo ""
